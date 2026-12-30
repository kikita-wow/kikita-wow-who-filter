local _, UF = ...
local LETTERS = {}
for letter in ("abcdefghijklmnopqrstuvwxyzабвгдеёжзийклмнопрстуфхцчшщъыьэюя"):gmatch("[%z\1-\127\194-\244][\128-\191]*") do
    LETTERS[#LETTERS + 1] = letter
end
local raceData = {
    { "Human", "Человек", "Alliance", "WARRIOR PALADIN ROGUE PRIEST DEATHKNIGHT MAGE WARLOCK" },
    { "Dwarf", "Дворф", "Alliance", "WARRIOR PALADIN HUNTER ROGUE PRIEST DEATHKNIGHT" },
    { "Night Elf", "Ночной эльф", "Alliance", "WARRIOR HUNTER ROGUE PRIEST DEATHKNIGHT DRUID" },
    { "Gnome", "Гном", "Alliance", "WARRIOR ROGUE DEATHKNIGHT MAGE WARLOCK" },
    { "Draenei", "Дреней", "Alliance", "WARRIOR PALADIN HUNTER PRIEST DEATHKNIGHT SHAMAN MAGE" },
    { "Orc", "Орк", "Horde", "WARRIOR HUNTER ROGUE DEATHKNIGHT SHAMAN WARLOCK" },
    { "Undead", "Нежить", "Horde", "WARRIOR ROGUE PRIEST DEATHKNIGHT MAGE WARLOCK" },
    { "Tauren", "Таурен", "Horde", "WARRIOR HUNTER DEATHKNIGHT SHAMAN DRUID" },
    { "Troll", "Тролль", "Horde", "WARRIOR HUNTER ROGUE PRIEST DEATHKNIGHT SHAMAN MAGE" },
    { "Blood Elf", "Эльф крови", "Horde", "PALADIN HUNTER ROGUE PRIEST DEATHKNIGHT MAGE WARLOCK" },
}
local classes = {
    WARRIOR={"Warrior","Воин"}, PALADIN={"Paladin","Паладин"}, HUNTER={"Hunter","Охотник"},
    ROGUE={"Rogue","Разбойник"}, PRIEST={"Priest","Жрец"}, DEATHKNIGHT={"Death Knight","Рыцарь смерти"},
    SHAMAN={"Shaman","Шаман"}, MAGE={"Mage","Маг"}, WARLOCK={"Warlock","Чернокнижник"}, DRUID={"Druid","Друид"},
}
UF.scan = { status = "idle", rows = {}, byName = {}, queries = 0, done = 0, queue = {}, nextAt = 0 }
local raceAliases = {
    [1]={"Human","Человек"}, [2]={"Dwarf","Дворф","Дворфийка"},
    [3]={"Night Elf","Ночной эльф","Ночная эльфийка"}, [4]={"Gnome","Гном","Гномка"},
    [5]={"Draenei","Дреней","Дренейка"}, [6]={"Orc","Орк","Орчиха"},
    [7]={"Undead","Scourge","Нежить"}, [8]={"Tauren","Таурен","Тауренка"},
    [9]={"Troll","Тролль","Троллиха"}, [10]={"Blood Elf","Эльф крови","Эльфийка крови"},
}
local raceIndex = {}
for index,names in pairs(raceAliases) do
    for _,name in ipairs(names) do raceIndex[name]=index end
end

local function matchesJob(row,job)
    return row.level and row.level>=job.low and row.level<=job.high
        and (not job.class or row.classFileName==job.class)
        and (not job.race or raceIndex[row.race]==job.race)
        and (not job.token or UF.Lower(row.name):find(UF.Lower(job.token),1,true)~=nil)
end

local function notify()
    if UF.Refresh then UF.Refresh() end
    if UF.UpdateScanControls then UF.UpdateScanControls() end
end

local function quote(value)
    return '"' .. tostring(value):gsub('["\r\n]', '') .. '"'
end

local function clone(job)
    return { low=job.low, high=job.high, race=job.race, class=job.class, token=job.token, depth=job.depth or 0 }
end

function UF.Query(job, scope)
    local locale = GetLocale() == "ruRU" and 2 or 1
    local parts = { tostring(job.low) .. "-" .. tostring(job.high) }
    if scope.zone ~= "" then parts[#parts+1] = (WHO_TAG_ZONE or "z-") .. quote(scope.zone) end
    if job.race then parts[#parts+1] = (WHO_TAG_RACE or "r-") .. quote(raceData[job.race][locale]) end
    if job.class then
        local name = LOCALIZED_CLASS_NAMES_MALE and LOCALIZED_CLASS_NAMES_MALE[job.class] or classes[job.class][locale]
        parts[#parts+1] = (WHO_TAG_CLASS or "c-") .. quote(name)
    end
    if job.token and job.token ~= "" then parts[#parts+1] = (WHO_TAG_NAME or "n-") .. quote(job.token) end
    return table.concat(parts, " ")
end

local function covered(job)
    return job.expected and job.reliable and job.found >= job.expected
end

local function skipped(job)
    local node = job.parent
    while node do
        if covered(node) then return true end
        node = node.parent
    end
    return false
end

local function children(job, scan)
    local result = {}
    local function add(child)
        child.parent = job
        child.seen, child.found = {}, 0
        result[#result+1] = child
    end
    if job.low < job.high then
        job.partition="levels"
        local middle = math.floor((job.low + job.high) / 2)
        local a, b = clone(job), clone(job)
        a.high, b.low = middle, middle + 1
        add(a); add(b)
    elseif not job.race then
        job.partition="races"
        for index, race in ipairs(raceData) do
            if scan.scope.faction == "ALL" or scan.scope.faction == race[3] then
                local child = clone(job); child.race = index; add(child)
            end
        end
    elseif not job.class then
        job.partition="classes"
        for class in raceData[job.race][4]:gmatch("%S+") do
            if class ~= "DEATHKNIGHT" or job.high >= 55 then
                local child = clone(job); child.class=class; add(child)
            end
        end
    elseif (job.depth or 0) < 12 then
        job.partition="names"
        -- Name matching is substring based, not prefix based. Extend on BOTH
        -- sides; extending only to the right would omit names ending in token.
        local seen = {}
        local token = job.token or ""
        for _, letter in ipairs(LETTERS) do
            for _, nextToken in ipairs({token .. letter, letter .. token}) do
                if not seen[nextToken] then
                    seen[nextToken] = true
                    local child = clone(job)
                    child.token, child.depth = nextToken, (job.depth or 0) + 1
                    add(child)
                end
            end
        end
    end
    return result
end

local function exhausted(job)
    if covered(job) or job.leafComplete then return true end
    if not job.children or #job.children==0 then return false end
    for _,child in ipairs(job.children) do if not exhausted(child) then return false end end
    -- Levels/races/classes are exhaustive partitions. Their complete replies
    -- supersede a stale parent count when players log in/out during scanning.
    if job.partition~="names" then return true end
    -- Name fragments overlap and the alphabet may be server specific. Keep
    -- the stronger count condition for those partitions.
    return job.expected and job.found>=job.expected and job.reliable
end

local function addRow(scan, job, row)
    if not row.name then return end
    local existing = scan.byName[row.name]
    if not existing then
        scan.rows[#scan.rows+1] = row
        scan.byName[row.name] = row
    else
        for key, value in pairs(row) do existing[key] = value end
    end
    local node = job
    while node do
        if not node.seen[row.name] then node.seen[row.name]=true; node.found=node.found+1 end
        node = node.parent
    end
    -- Name fragments overlap; credit sibling replies to every matching job.
    for _,other in ipairs(scan.overflows) do
        if not other.seen[row.name] and matchesJob(row,other) then
            other.seen[row.name]=true
            other.found=other.found+1
        end
    end
end

local function finish(scan)
    local missing = false
    for _, job in ipairs(scan.roots) do
        if not exhausted(job) then missing = true; break end
    end
    scan.status = missing and "partial" or "complete"
    if missing then scan.reason="Не все переполненные группы удалось собрать полностью"
    elseif scan.failed>0 then scan.reason="Не получены ответы на часть запросов" end
    scan.finished = GetTime()
    if UF.Who then UF.Who.Emit("scan_finished",{status=scan.status,count=#scan.rows,queries=scan.queries}) end
    notify()
end

function UF.StopScan(reason)
    local scan = UF.scan
    if scan.status ~= "running" then return end
    scan.status = "stopped"
    scan.reason = reason or "Сбор остановлен"
    -- The reply has no request ID. Do not assign a late reply to a new scan.
    if UF.Who then UF.Who.CancelTag(scan.tag) end
    scan.pending = nil
    notify()
end

function UF.StartScan(fresh)
    UF.manualView=nil
    local old = UF.scan
    if UF.Who and old.tag then UF.Who.CancelTag(old.tag) end
    local scope = UF.Copy(UF.current)
    local token = WhoFrameEditBox and WhoFrameEditBox:GetText() or ""
    token = token:gsub('["\r\n]', ''):match('^%s*(.-)%s*$')
    local root = { low=scope.minLevel, high=scope.maxLevel, seen={}, found=0, token=token }
    local queue = {root}
    if scope.faction ~= "ALL" then
        queue = {}
        for index,race in ipairs(raceData) do
            if race[3] == scope.faction then
                local job = clone(root)
                job.race,job.seen,job.found = index,{},0
                queue[#queue+1] = job
            end
        end
    end
    local roots={}
    for _,job in ipairs(queue) do roots[#roots+1]=job end
    UF.scan = { status="running", rows={}, byName={}, scope=scope, roots=roots,
        queries=0, done=0, failed=0, overflows={}, queue=queue, cacheHits=0,tag={},fresh=fresh,
        started=GetTime(), root=root }
    notify()
end

function UF.ReceiveBatch(scan,job,batch,total,meta)
    if UF.scan~=scan or scan.status~="running" then return end
    scan.pending=nil
    if meta.error then job.error=meta.error; scan.failed=scan.failed+1; notify(); return end
    local count=#batch
    -- Reject mismatching data instead of treating a different addon's reply
    -- as proof that our partition was exhausted.
    for _,row in ipairs(batch) do
        if row.name then
            if not matchesJob(row,job) or (scan.scope.zone~="" and
                not UF.Lower(row.zone):find(UF.Lower(scan.scope.zone),1,true)) then
                UF.StopScan("Ответ не совпал с запросом; повторите сбор")
                return
            end
        end
    end
    scan.pending = nil
    scan.done = scan.done + 1
    if meta.fromCache then scan.cacheHits=scan.cacheHits+1 end
    -- GetNumWhoResults reports both displayed and matched counts. Exactly
    -- 49 displayed / 49 matched is a complete response, not an overflow.
    job.expected, job.reliable = total, total>=count
    job.leafComplete = total==count
    for _, row in ipairs(batch) do addRow(scan, job, row) end
    if total > count then
        scan.overflows[#scan.overflows+1] = job
        if not covered(job) then
            local parts = children(job, scan)
            job.children=parts
            -- DFS makes it possible to exhaust a parent and skip its unused
            -- overlapping name branches instead of sending all of them.
            for index=#parts,1,-1 do table.insert(scan.queue,1,parts[index]) end
        end
    end
    notify()
end

function UF.ScanTick()
    local scan = UF.scan
    if scan.status ~= "running" then return end
    if scan.pending then return end
    local job
    repeat
        job = table.remove(scan.queue,1)
    until not job or not skipped(job)
    if not job then finish(scan); return end
    if scan.queries >= 5000 then
        scan.failed=scan.failed+1; scan.queue={}; finish(scan); return
    end
    scan.pending=job
    UF.Who.Request(UF.Query(job,scan.scope),{
        priority="scan",tag=scan.tag,maxAge=scan.fresh and 0 or 60,
        onSend=function() scan.queries=scan.queries+1; notify() end,
        callback=function(rows,total,meta) UF.ReceiveBatch(scan,job,rows,total,meta) end,
    })
    notify()
end

function UF.InitScanner()
    UF.Who.Init()
    local frame = KikitaUI.Frame("Frame")
    local elapsed = 0
    frame:SetScript("OnUpdate",function(_,delta)
        elapsed=elapsed+delta
        if elapsed>=0.2 then elapsed=0; UF.Pump() end
    end)
end

function UF.Pump()
    UF.Who.Tick()
    UF.ScanTick()
end

-- Shared WHO coordinator. Inspired by WhoLib's queues/cache/adaptive pacing;
-- implemented here for the native 3.3.5 API, without modern C_FriendList calls.
do
    local W={}
    UF.Who=W
    KikitaWho=W
    local queue,byKey,deferred,queryCache,userCache,listeners,log={},{},{},{},{},{},{}
    local pending,nativeSend,nativeMode
    local subscriptions=setmetatable({},{__mode="k"})
    local requestedMode,lastSent,quietUntil=0,-100,0
    local interval,learnedFloor=5,2.5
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
            deferred[#deferred+1]=function() if not subscriber.cancelled then safe(subscriber.callback,{},0,{error="Очередь WHO переполнена"}) end end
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
                if not exact and not meta.error then meta.error=meta.complete and "Игрок не найден" or "Поиск игрока неполный" end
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
            W.Emit("timeout",{query=request.query,error="Нет ответа сервера"})
            if active(request) and request.attempts<3 then
                queue[#queue+1]=request
                stats.retries=stats.retries+1
            else
                quietUntil=math.max(quietUntil,now+16)
                deliver(request,{},0,{query=request.query,error="Сервер не ответил после повторных попыток"})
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
