local _, UF = ...
local L=UF.L
local LETTERS, gameByLocale = {}, {}
for _,game in ipairs(UF.game) do
    gameByLocale[game.locale]=game
    for letter in game.letters:gmatch("[%z\1-\127\194-\244][\128-\191]*") do
        LETTERS[#LETTERS + 1] = letter
    end
end
-- Same order as the race names in Locales.
local client = UF.client
local raceData = client.races
UF.scan = { status = "idle", rows = {}, byName = {}, queries = 0, done = 0, queue = {}, nextAt = 0 }
local raceIndex = UF.raceIndex

local function matchesJob(row,job)
    return row.level and row.level>=job.low and row.level<=job.high
        and (not job.class or row.classFileName==job.class)
        and (not job.race or raceIndex[row.race]==job.race)
        and (not job.token or UF.Lower(row.name):find(UF.Lower(job.token),1,true)~=nil)
end

local function notify()
    if UF.Refresh then UF.Refresh() end
end

local function quote(value)
    return '"' .. tostring(value):gsub('["\r\n]', '') .. '"'
end

local function clone(job)
    return { low=job.low, high=job.high, race=job.race, class=job.class, token=job.token, depth=job.depth or 0 }
end

function UF.Query(job, scope)
    local game = gameByLocale[GetLocale()] or gameByLocale.enUS
    local parts = { tostring(job.low) .. "-" .. tostring(job.high) }
    if scope.zone ~= "" then parts[#parts+1] = (WHO_TAG_ZONE or "z-") .. quote(scope.zone) end
    if job.race then parts[#parts+1] = (WHO_TAG_RACE or "r-") .. quote(game.races[job.race][1]) end
    if job.class then
        local name = LOCALIZED_CLASS_NAMES_MALE and LOCALIZED_CLASS_NAMES_MALE[job.class] or game.classes[job.class]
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
            if scan.scope.faction == "ALL" or scan.scope.faction == race.faction then
                local child = clone(job); child.race = index; add(child)
            end
        end
    elseif not job.class then
        job.partition="classes"
        for class in raceData[job.race].classes:gmatch("%S+") do
            if job.high >= (client.classMinLevel[class] or 1) then
                local child = clone(job); child.class=class; add(child)
            end
        end
    elseif (job.depth or 0) < client.nameDepth then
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
    if scan.queueFull then scan.reason,scan.severe=L("who.full"),true
    elseif scan.failed>0 then scan.reason=L("scan.missing")
    elseif missing then scan.reason=L("scan.incomplete") end
    scan.finished = GetTime()
    if UF.Who then UF.Who.Emit("scan_finished",{status=scan.status,count=#scan.rows,queries=scan.queries}) end
    notify()
end

function UF.StopScan(reason, severe)
    local scan = UF.scan
    if scan.status ~= "running" then return end
    scan.status = "stopped"
    scan.reason = reason or L("scan.stopped")
    scan.severe = severe
    scan.finished = GetTime()
    -- The reply has no request ID. Do not assign a late reply to a new scan.
    if UF.Who then UF.Who.CancelTag(scan.tag) end
    scan.pending = nil
    notify()
end

function UF.StartScan(fresh)
    local old = UF.scan
    if UF.Who and old.tag then UF.Who.CancelTag(old.tag) end
    local scope = UF.Copy(UF.current)
    local token = UF.nameToken or ""
    token = token:gsub('["\r\n]', ''):match('^%s*(.-)%s*$')
    local root = { low=scope.minLevel, high=scope.maxLevel, seen={}, found=0, token=token }
    local queue = {root}
    if scope.faction ~= "ALL" then
        queue = {}
        for index,race in ipairs(raceData) do
            if race.faction == scope.faction then
                local job = clone(root)
                job.race,job.seen,job.found = index,{},0
                queue[#queue+1] = job
            end
        end
    end
    local roots={}
    for _,job in ipairs(queue) do job.isRoot=true; roots[#roots+1]=job end
    UF.scan = { status="running", rows={}, byName={}, scope=scope, roots=roots,
        queries=0, done=0, failed=0, overflows={}, queue=queue, cacheHits=0,tag={},fresh=fresh,
        started=GetTime(), root=root }
    notify()
end

function UF.ReceiveBatch(scan,job,batch,total,meta)
    if UF.scan~=scan or scan.status~="running" then return end
    scan.pending=nil
    if meta.error then
        scan.failed=scan.failed+1
        if meta.error==L("who.full") then scan.queueFull=true end
        notify(); return
    end
    local count=#batch
    -- Reject mismatching data instead of treating a different addon's reply
    -- as proof that our partition was exhausted.
    for _,row in ipairs(batch) do
        if row.name then
            if not matchesJob(row,job) or (scan.scope.zone~="" and
                not UF.Lower(row.zone):find(UF.Lower(scan.scope.zone),1,true)) then
                UF.StopScan(L("scan.mismatch"), true)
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
            -- Starting queries go first: until all are answered the total is
            -- unknown and no percentage can be shown.
            local at=1
            while scan.queue[at] and scan.queue[at].isRoot do at=at+1 end
            for index=#parts,1,-1 do table.insert(scan.queue,at,parts[index]) end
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
    if scan.queries >= client.queryLimit then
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

-- What the player sees: how much of the server's own total is already collected.
-- The total is known once every starting query has been answered.
function UF.Progress()
    local scan = UF.scan
    local total, known = 0, scan.roots ~= nil
    for _,job in ipairs(scan.roots or {}) do
        if job.expected then total = total + job.expected else known = false end
    end
    local result = { collected = #scan.rows }
    if scan.started then result.elapsed = (scan.finished or GetTime()) - scan.started end
    local interval, floor = UF.Who.Pace()
    result.slow = floor > UF.Who.minInterval or interval > UF.Who.startInterval
    if not known then return result end
    result.total = math.max(total, #scan.rows)
    result.fraction = result.total > 0 and #scan.rows / result.total or 1
    if #scan.rows > 0 and #scan.rows < result.total and (scan.done or 0) > 1 then
        result.eta = (result.total - #scan.rows) * result.elapsed / #scan.rows
    end
    return result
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
