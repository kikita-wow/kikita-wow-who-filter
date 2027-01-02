-- Shared WHO coordinator. Inspired by WhoLib's queues/cache/adaptive pacing;
-- implemented here for the native 3.3.5 API, without modern C_FriendList calls.
local _, UF = ...
local L=UF.L

do
    local W={}
    UF.Who=W
    KikitaWho=W
    local queue,byKey,deferred,queryCache,userCache,listeners,log={},{},{},{},{},{},{}
    local pending,nativeSend,nativeMode
    local subscriptions=setmetatable({},{__mode="k"})
    local requestedMode,lastSent,quietUntil=0,-100,0
    W.startInterval,W.minInterval=UF.client.whoInterval,UF.client.whoInterval
    local interval,learnedFloor=W.startInterval,W.minInterval
    local priority={user=1,quiet=2,scan=3}
    local stats={sent=0,received=0,timeouts=0,retries=0,cacheHits=0,coalesced=0,callbackErrors=0}
    local function copy(value)
        if type(value)~="table" then return value end
        local result={}
        for key,item in pairs(value) do result[key]=copy(item) end
        return result
    end
    local function safe(callback,...)
        if callback then
            local ok=pcall(callback,...)
            if not ok then stats.callbackErrors=stats.callbackErrors+1 end
        end
    end
    function W.On(event,callback)
        assert(type(callback)=="function","callback required")
        listeners[event]=listeners[event] or {}
        listeners[event][callback]=true
        return function() W.Off(event,callback) end
    end
    function W.Off(event,callback)
        if listeners[event] then listeners[event][callback]=nil end
    end
    function W.Emit(event,data)
        log[#log+1]={time=GetTime(),event=event,query=data.query,status=data.status,count=data.count,error=data.error}
        if #log>100 then table.remove(log,1) end
        for callback in pairs(listeners[event] or {}) do safe(callback,copy(data)) end
    end
    -- Current pause between queries and the floor it was raised to by timeouts.
    function W.Pace() return interval,learnedFloor end
    function W.Stats()
        local result=copy(stats)
        result.interval,result.minimum=interval,learnedFloor
        result.queued=#queue
        result.pending=pending and pending.query or nil
        result.log=copy(log)
        return result
    end
    local function active(request)
        for _,subscriber in ipairs(request.subscribers) do if not subscriber.cancelled then return true end end
        return false
    end
    local function deliver(request,rows,total,meta)
        byKey[request.key]=nil
        for _,subscriber in ipairs(request.subscribers) do
            if not subscriber.cancelled then safe(subscriber.callback,copy(rows),total,copy(meta)) end
        end
    end
    local function cacheRows(rows)
        local now=GetTime()
        for _,row in ipairs(rows) do userCache[UF.Lower(row.name)]={row=copy(row),time=now} end
        if stats.received%20==0 then
            for key,item in pairs(userCache) do if now-item.time>300 then userCache[key]=nil end end
            for key,item in pairs(queryCache) do if now-item.time>60 then queryCache[key]=nil end end
        end
    end
    function W.CachedUserInfo(name,maxAge)
        local item=userCache[UF.Lower(name)]
        if item and GetTime()-item.time<=(maxAge or 60) then return copy(item.row),GetTime()-item.time end
    end
    function W.Request(query,options)
        local opts=options or {}
        query=tostring(query or ""):match("^%s*(.-)%s*$")
        local key=UF.Lower(query)
        local subscriber={callback=opts.callback,onSend=opts.onSend,tag=opts.tag}
        subscriptions[subscriber]=true
        local function cancel() subscriber.cancelled=true end
        local existing=byKey[key]
        if existing then
            existing.subscribers[#existing.subscribers+1]=subscriber
            existing.priority=math.min(existing.priority,priority[opts.priority] or 3)
            stats.coalesced=stats.coalesced+1
            return cancel
        end
        local cached=queryCache[key]
        local age=cached and GetTime()-cached.time
        if not opts.fresh and (opts.maxAge or 60)>0 and cached and age<=(opts.maxAge or 60) then
            stats.cacheHits=stats.cacheHits+1
            deferred[#deferred+1]=function()
                if not subscriber.cancelled then
                    safe(subscriber.callback,copy(cached.rows),cached.total,{fromCache=true,age=age,complete=cached.complete,query=query})
                    W.Emit("cache_hit",{query=query,count=#cached.rows})
                end
            end
            return cancel
        end
        if #queue>=256 then
            deferred[#deferred+1]=function() if not subscriber.cancelled then safe(subscriber.callback,{},0,{error=L("who.full")}) end end
            return cancel
        end
        local request={key=key,query=query,priority=priority[opts.priority] or 3,subscribers={subscriber},attempts=0}
        byKey[key]=request
        queue[#queue+1]=request
        W.Emit("queued",{query=query})
        return cancel
    end
    function W.CancelTag(tag)
        if not tag then return end
        for subscriber in pairs(subscriptions) do
            if subscriber.tag==tag then subscriber.cancelled=true end
        end
    end
    function W.UserInfo(name,options)
        local opts=options or {}
        local row,age=W.CachedUserInfo(name,opts.maxAge)
        if row and not opts.fresh then
            stats.cacheHits=stats.cacheHits+1
            local subscriber={tag=opts.tag}
            subscriptions[subscriber]=true
            deferred[#deferred+1]=function() if not subscriber.cancelled then safe(opts.callback,row,{fromCache=true,age=age}) end end
            return function() subscriber.cancelled=true end
        end
        return W.Request((WHO_TAG_NAME or "n-")..'"'..tostring(name):gsub('["\r\n]',"")..'"',{
            priority=opts.priority or "quiet",fresh=opts.fresh,maxAge=opts.maxAge,tag=opts.tag,
            callback=function(rows,_,meta)
                local exact
                for _,candidate in ipairs(rows) do if UF.Lower(candidate.name)==UF.Lower(name) then exact=candidate; break end end
                if not exact and not meta.error then meta.error=meta.complete and L("who.notFound") or L("who.incomplete") end
                safe(opts.callback,exact,meta)
            end,
        })
    end
    function W.Receive()
        local request=pending
        if not request then return false end
        pending=nil
        local count,total=GetNumWhoResults()
        local rows={}
        for index=1,(count or 0) do
            local name,guild,level,race,class,zone,classFileName=GetWhoInfo(index)
            if name then rows[#rows+1]={name=name,guild=guild,level=level,race=race,class=class,zone=zone,classFileName=classFileName} end
        end
        total=total or #rows
        stats.received=stats.received+1
        interval=math.max(learnedFloor,interval-0.5)
        local complete=total==#rows
        local cachedCount=0
        for _ in pairs(queryCache) do cachedCount=cachedCount+1 end
        if cachedCount>=128 and not queryCache[request.key] then
            local oldestKey,oldestTime
            for key,item in pairs(queryCache) do if not oldestTime or item.time<oldestTime then oldestKey,oldestTime=key,item.time end end
            if oldestKey then queryCache[oldestKey]=nil end
        end
        queryCache[request.key]={rows=copy(rows),total=total,complete=complete,time=GetTime()}
        cacheRows(rows)
        nativeMode(requestedMode)
        W.Emit("result",{query=request.query,count=#rows,total=total,complete=complete})
        deliver(request,rows,total,{query=request.query,complete=complete,fromCache=false,age=0})
        return true
    end
    function W.Tick()
        local ready=deferred
        deferred={}
        for _,callback in ipairs(ready) do safe(callback) end
        local now=GetTime()
        if pending then
            if now-pending.sentAt<16 then return end
            local request=pending
            pending=nil
            stats.timeouts=stats.timeouts+1
            if request.requestGap and request.requestGap<10 then
                learnedFloor=math.max(learnedFloor,math.min(30,request.requestGap+0.5))
            end
            interval=math.min(30,math.max(learnedFloor,interval*1.5))
            quietUntil=now+interval
            W.Emit("timeout",{query=request.query,error=L("who.noReply")})
            if active(request) and request.attempts<3 then
                queue[#queue+1]=request
                stats.retries=stats.retries+1
            else
                quietUntil=math.max(quietUntil,now+16)
                deliver(request,{},0,{query=request.query,error=L("who.gaveUp")})
            end
            nativeMode(requestedMode)
            return
        end
        if now<math.max(lastSent+interval,quietUntil) then return end
        local chosen
        for index=#queue,1,-1 do
            if not active(queue[index]) then byKey[queue[index].key]=nil; table.remove(queue,index) end
        end
        for index,request in ipairs(queue) do
            if not chosen or request.priority<queue[chosen].priority then chosen=index end
        end
        if not chosen then return end
        local request=table.remove(queue,chosen)
        pending=request
        request.attempts=request.attempts+1
        request.sentAt=now
        request.requestGap=lastSent>=0 and now-lastSent or nil
        lastSent=now
        nativeMode(1)
        stats.sent=stats.sent+1
        for _,subscriber in ipairs(request.subscribers) do if not subscriber.cancelled then safe(subscriber.onSend,request.attempts) end end
        W.Emit("sent",{query=request.query})
        nativeSend(request.query)
    end
    function W.Init()
        nativeSend,nativeMode=SendWho,SetWhoToUI
        SetWhoToUI=function(mode)
            requestedMode=mode
            if not pending then nativeMode(mode) end
        end
        SendWho=function(query)
            W.Request(query,{priority="user",fresh=true,callback=function(rows,total,meta)
                if UF.ShowManualWho then UF.ShowManualWho(query,rows,total,meta) end
            end})
        end
    end
end
