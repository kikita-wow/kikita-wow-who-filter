local addonName, UF = ...
local L=UF.L
local UI=KikitaUI
assert(UI and UI.apiVersion==1,"KikitaWoWUI API 1 required")

local WIDTH, HEIGHT = 880, 566
local LEFT, SIDE, RIGHT, MAIN = 16, 240, 272, 592
local window, draft
local minimap, lastStatus
local logo="Interface\\AddOns\\"..addonName.."\\Lib\\Kikita-logo"

-- Inside a round frame the drawing is shrunk: the black edge of the file fills
-- the space around it, and the ring covers the corners.
local function fitLogo(texture)
    texture:SetTexture(logo)
    texture:SetTexCoord(-0.22,1.22,-0.22,1.22)
end
local rowsByName = {}

local function place(frame,x,y) frame:SetPoint("TOPLEFT",window,"TOPLEFT",x,-y); return frame end
local function label(text,x,y,tone)
    return place(UI.Label(window,text,13,tone,"GameFontHighlightSmall"),x,y)
end
local function button(text,width,x,y,click,variant)
    return place(UI.Button(window,{label=text,width=width,variant=variant,onClick=click}),x,y)
end
local function setShown(frame,shown) if shown then frame:Show() else frame:Hide() end end

-- Continents and zones come from the client; dungeons and other places from the replies.
function UF.ZoneGroups()
    local groups,known={},{}
    for index,continent in ipairs({GetMapContinents()}) do
        local zones={GetMapZones(index)}
        table.sort(zones)
        for _,zone in ipairs(zones) do known[zone]=true end
        groups[#groups+1]={name=continent,zones=zones}
    end
    local extras={}
    for _,row in ipairs(UF.scan.rows) do
        local zone=row.zone
        if zone and zone~="" and not known[zone] then known[zone]=true; extras[#extras+1]=zone end
    end
    table.sort(extras)
    local page=18
    for first=1,#extras,page do
        local zones={}
        for index=first,math.min(first+page-1,#extras) do zones[#zones+1]=extras[index] end
        local title=L("zone.other")
        if #extras>page then title=title.." ("..math.ceil(first/page)..")" end
        groups[#groups+1]={name=title,zones=zones}
    end
    return groups
end

local function zoneItems()
    local items={{value="",label=L("zone.all")}}
    local current=GetRealZoneText()
    if current and current~="" then items[#items+1]={value=current,label=L("zone.current",current)} end
    for _,group in ipairs(UF.ZoneGroups()) do
        local children={}
        for _,zone in ipairs(group.zones) do children[#children+1]={value=zone,label=zone} end
        if #children>0 then items[#items+1]={label=group.name,children=children} end
    end
    if draft.zone~="" then items[#items+1]={value=draft.zone,label=L("zone.selected",draft.zone)} end
    return items
end

-- The controls show the draft; it starts from the saved filters.
function UF.SyncFilters()
    if not window then return end
    draft=UF.Copy(UF.current)
    window.factions:SetValue(draft.faction)
    window.guilds:SetValue(draft.guild)
    window.levels:SetValues(draft.minLevel,draft.maxLevel)
    window.zone:SetItems(zoneItems())
    window.zone:SetValue(draft.zone)
end

local function duration(seconds)
    if seconds<60 then return L("time.underMinute") end
    return L("time.minutes",math.ceil(seconds/60))
end

local function showProgressTooltip(self)
    local scope=UF.scan.scope or UF.current
    GameTooltip:SetOwner(self,"ANCHOR_BOTTOMRIGHT")
    GameTooltip:SetText(L("filters.title"))
    GameTooltip:AddLine(L("filters.active",UF.Count(UF.current)),1,1,1)
    GameTooltip:AddLine(L("filters.about"),0.8,0.8,0.8,true)
    GameTooltip:AddLine(L("filters.scope",L("faction."..scope.faction),scope.minLevel,scope.maxLevel),1,1,1,true)
    GameTooltip:AddLine(L("filters.zone",scope.zone~="" and scope.zone or L("filters.zoneAny")),1,1,1,true)
    GameTooltip:AddLine(L("filters.guild",L("guild."..UF.current.guild)),1,1,1,true)
    GameTooltip:Show()
end

local function menu(row)
    local name=row.name
    local reason=UF.InviteReason(rowsByName[name] or row)
    local has=UF.Relation(name)
    local items={
        {label=L("menu.whisper"),func=function() ChatFrame_SendTell(name) end},
        {label=L(has.grouped and not has.self and "menu.grouped" or "menu.group"),
            disabled=has.grouped or has.self,func=function() InviteUnit(name) end},
        {label=L(has.friend and "menu.befriended" or "menu.friend"),
            disabled=has.friend or has.self,func=function() AddFriend(name) end},
        {label=L(has.ignored and "menu.unignore" or "menu.ignore"),disabled=has.self,
            func=function() if has.ignored then DelIgnore(name) else AddIgnore(name) end end},
        {separator=true},
        {label=L("invite.menu"),disabled=reason~=nil,func=function() UF.GuildInvite(name) end},
    }
    if reason then items[#items+1]={label=reason,title=true} end
    UI.Menu(nil,name,items)
end

local function classColor(row)
    local color=RAID_CLASS_COLORS[row.classFile or ""]
    return color and {color.r,color.g,color.b}
end

-- One message in the middle of the table for each way of having nothing to show.
local function buildEmpty(parent)
    local function empty(title,text,action,click)
        local f=UI.Empty(parent,MAIN,title,text,action,click)
        f:SetPoint("TOP",parent,"TOP",0,-56)
        f:Hide()
        return f
    end
    window.empty={
        idle=empty(L("empty.idle"),L("status.idle"),L("button.refresh"),function() UF.StartScan(true) end),
        loading=empty(L("empty.loading"),L("empty.loadingText")),
        nomatch=empty(L("empty.nomatch"),"",L("button.resetFilters"),function() UF.Apply(UF.defaults);UF.SyncFilters() end),
        noreply=empty(L("empty.noreply"),L("who.gaveUp"),L("button.refresh"),function() UF.StartScan(true) end),
    }
    window.spinner=UI.Spinner(parent,28)
    window.spinner:SetPoint("TOP",parent,"TOP",0,-48)
end

local function build()
    window=UI.Dialog("KikitaWoWUsersFilterWindow",L("window.title"),WIDTH,HEIGHT,"Kikita WoW Who Filter")

    label(L("label.faction"),LEFT,76)
    window.factions=place(UI.Segmented(window,{{"ALL",L("option.all")},{"Alliance",L("faction.Alliance")},{"Horde",L("faction.Horde")}},
        "ALL",function(value) draft.faction=value end,SIDE),LEFT,94)
    window.levels=place(UI.RangeSlider(window,SIDE,L("label.level"),1,UF.client.maxLevel,1,UF.client.maxLevel,
        function(low,high) draft.minLevel,draft.maxLevel=low,high end),LEFT,140)
    label(L("label.guild"),LEFT,204)
    window.guilds=place(UI.Segmented(window,{{"ALL",L("option.any")},{"YES",L("option.yes")},{"NO",L("option.no")}},
        "ALL",function(value) draft.guild=value;UF.SetGuild(value) end,SIDE),LEFT,222)
    label(L("label.zone"),LEFT,268)
    window.zone=place(UI.Dropdown(window,SIDE,"",function(value) draft.zone=value end,{}),LEFT,286)
    local hint=label(L("filters.hint"),LEFT,328,"textMuted")
    hint:SetWidth(SIDE);hint:SetJustifyH("LEFT")
    window.reset=button(L("button.reset"),88,LEFT,370,function()
        draft=UF.Copy(UF.defaults)
        UF.SetGuild(draft.guild)
        window.factions:SetValue(draft.faction)
        window.guilds:SetValue(draft.guild)
        window.levels:SetValues(draft.minLevel,draft.maxLevel)
        window.zone:SetValue(draft.zone)
    end)
    window.apply=button(L("button.apply"),SIDE-96,LEFT+96,370,function()
        window.table.body:ScrollTo(0)
        UF.Apply(draft)
        UF.SyncFilters()
    end,"primary")
    -- These stay at the bottom edge when the window is stretched.
    local function bottom(frame,x,y) frame:ClearAllPoints();frame:SetPoint("TOPLEFT",window,"BOTTOMLEFT",x,HEIGHT-y);return frame end
    bottom(label(L("transfer.caption"),LEFT,494,"textMuted"),LEFT,494)
    bottom(button(L("button.export"),116,LEFT,516,function() KikitaSettingsIO.OpenTransfer(false,"who-filter") end),LEFT,516)
    bottom(button(L("button.import"),116,LEFT+124,516,function() KikitaSettingsIO.OpenTransfer(true,"who-filter") end),LEFT+124,516)

    window.search=place(UI.Search(window,MAIN-108,L("search.hint"),function(text) UF.nameToken=text end),RIGHT,76)
    window.search:SetMaxLetters(UF.client.nameLength)
    window.search.onEnter=function(text) window.table.body:ScrollTo(0);UF.Search(text) end
    window.main=button(L("button.refresh"),100,RIGHT+MAIN-100,76,function()
        if UF.scan.status~="running" then window.table.body:ScrollTo(0) end
        UF.MainAction()
    end,"primary")

    window.count=label("",RIGHT,122)
    window.status=UI.Label(window,"",13,"textMuted","GameFontHighlightSmall")
    window.status:SetPoint("TOPRIGHT",window,"TOPRIGHT",-16,-122)
    window.progress=place(UI.Progress(window,MAIN,0),RIGHT,142)
    window.detail=label("",RIGHT,158,"textMuted")
    window.alert=place(UI.Alert(window,MAIN,"","warn"),RIGHT,154)
    local hover=place(UI.Frame("Frame",nil,window),RIGHT,120)
    hover:SetSize(MAIN,32);hover:EnableMouse(true)
    hover:SetScript("OnEnter",showProgressTooltip)
    hover:SetScript("OnLeave",function() GameTooltip:Hide() end)

    window.table=place(UI.Table(window,MAIN,308,{
        {key="name",title=L("column.name"),width=108,grow=1},
        {key="level",title=L("column.level"),width=44},
        {key="class",title=L("column.class"),width=100,color=classColor,grow=1},
        {key="guild",title=L("column.guild"),width=120,grow=1},
        {key="zone",title=L("column.zone"),width=108,grow=1},
        {key="race",title=L("column.race")},
    },{},nil,{sortKey="name",onMenu=menu}),RIGHT,196)
    buildEmpty(window.table)

    window.limit=label(L("filters.limit"),RIGHT,516,"textMuted")
    window.limit:SetWidth(MAIN);window.limit:SetJustifyH("LEFT")
    bottom(window.limit,RIGHT,516)
    -- Older kits have no stretching; the window then keeps its size.
    if UI.Resizable then
        window.main:ClearAllPoints();window.main:SetPoint("TOPRIGHT",window,"TOPRIGHT",-16,-76)
        UI.Resizable(window,{
            store=function()
                KikitaWoWUsersFilterUI=KikitaWoWUsersFilterUI or {}
                return KikitaWoWUsersFilterUI
            end,
            onResize=function(width,height)
                local main=width-RIGHT-16
                window.search:SetWidth(main-108)
                window.progress:SetWidth(main);window.progress:Refresh()
                window.alert:SetWidth(main);window.alert:Refresh()
                hover:SetWidth(main);window.limit:SetWidth(main)
                window.table:Resize(main,height-(HEIGHT-308))
            end,
        })
    end
    window:HookScript("OnShow",function() UF.Refresh() end)
end

-- The collection goes on with the window closed; the end of it is announced
-- in the chat and by a blinking logo at the minimap.
local function announce()
    local key=UF.scan.status=="complete" and "notify.done" or "notify.partial"
    DEFAULT_CHAT_FRAME:AddMessage("|cffffd100Who Filter:|r "..L(key,#UF.Rows()))
    if not minimap then
        minimap=UI.MinimapButton("who-filter",{icon=logo,title=L("window.title"),text=L("notify.hint"),
            onClick=function() UF.Open() end})
        fitLogo(minimap.icon)
        local blink=UI.Frame("Frame",nil,minimap)
        blink:SetScript("OnUpdate",function()
            minimap.icon:SetAlpha(0.35+0.65*math.abs(math.sin(GetTime()*3)))
        end)
    end
    minimap:Show()
end

function UF.Render()
    local status=UF.scan.status
    local ended=lastStatus=="running" and status~="running"
    lastStatus=status
    if not window or not window:IsShown() then
        if ended then announce() end
        return
    end
    local scan=UF.scan
    local running=scan.status=="running"
    local rows,items=UF.Rows(),{}
    rowsByName={}
    for index,row in ipairs(rows) do
        rowsByName[row.name]=row
        items[index]={id=row.name,name=row.name,level=row.level,class=row.class,classFile=row.classFileName,
            guild=row.guild and row.guild~="" and row.guild or "—",zone=row.zone or "",race=row.race or ""}
    end
    window.table:SetRows(items)
    UF.visibleCount=#rows

    local progress=UF.Progress()
    local count,status,detail,alert,tone,bar,kind="","","",nil,"warn",nil,"accent"
    if scan.status=="idle" then
        count=L("status.collected",0)
    elseif running then
        status=L("scan.running")
        if progress.total then
            count=L("status.progress",progress.collected,progress.total,#rows)
            bar=progress.fraction
            detail=L("scan.percent",math.floor(progress.fraction*100))
            if progress.eta then detail=detail..", "..L("scan.eta",duration(progress.eta)) end
        else
            count=L("status.found",#rows,progress.collected)
            bar=false
            detail=L("scan.counting")
        end
        if progress.slow then detail=detail..", "..L("scan.slow") end
    else
        count=L("status.found",#rows,progress.collected)
        bar=progress.fraction or 0
        if scan.status=="complete" then
            status,bar,kind=L("scan.complete"),1,"ok"
            detail=L("scan.took",duration(progress.elapsed or 0))
        else
            status,kind=L("scan.partial"),"warn"
            alert,tone=scan.reason,scan.severe and "danger" or "warn"
        end
    end
    window.count:SetText(count)
    window.status:SetText(status)
    window.detail:SetText(detail)
    setShown(window.detail,not alert)
    if alert then window.alert:Set(alert,tone);window.alert:Show() else window.alert:Hide() end
    -- bar: nil hides, false runs without a known share.
    setShown(window.progress,bar~=nil)
    if bar==false then window.progress:SetValue(nil,nil,kind) elseif bar then window.progress:SetValue(bar,nil,kind) end

    window.main:SetText(running and L("button.stop") or L("button.refresh"))

    local empty
    if #rows==0 then
        if scan.status=="idle" then empty="idle"
        elseif progress.collected>0 then
            empty="nomatch"
            window.empty.nomatch:Set(L("empty.nomatch"),L("empty.nomatchText",progress.collected))
        elseif running then empty="loading"
        elseif (scan.failed or 0)>0 then empty="noreply"
        else
            empty="nomatch"
            window.empty.nomatch:Set(L("empty.nomatch"),L("empty.server"))
        end
    end
    for name,frame in pairs(window.empty) do setShown(frame,name==empty) end
    setShown(window.spinner,empty=="loading")
end

function UF.LoadWindowSize()
    if window and window.LoadSize then window.LoadSize() end
end

-- Opening never sends anything by itself; the player starts the search.
function UF.Open()
    if not window then build() end
    if window:IsShown() then UI.FocusDialog(window)
    else
        UF.SyncFilters()
        window:Show()
        UI.FocusDialog(window)
    end
    if minimap then minimap:Hide() end
    UF.Refresh()
end

-- The native "Who" tab stays; the round logo in its corner opens our window,
-- drawn like the game's icons around the minimap, without a button background.
function UF.AddWhoButton()
    local open=UI.Frame("Button",nil,WhoFrame)
    open:SetSize(32,32)
    open:SetPoint("TOPRIGHT",WhoFrame,"TOPRIGHT",-42,-36)
    -- Layout of the game's MiniMapTracking button (FrameXML/Minimap.xml).
    local back=open:CreateTexture(nil,"BACKGROUND")
    back:SetTexture("Interface\\Minimap\\UI-Minimap-Background")
    back:SetSize(25,25);back:SetPoint("TOPLEFT",open,"TOPLEFT",2,-4);back:SetAlpha(.6)
    local icon=open:CreateTexture(nil,"ARTWORK")
    local function press(offset) icon:ClearAllPoints();icon:SetPoint("TOPLEFT",open,"TOPLEFT",offset,-offset) end
    icon:SetSize(20,20);press(6)
    open:SetScript("OnMouseDown",function() press(8) end)
    open:SetScript("OnMouseUp",function() press(6) end)
    -- SetPortraitToTexture draws nothing with a TGA in this client.
    fitLogo(icon)
    local ring=open:CreateTexture(nil,"OVERLAY")
    ring:SetTexture("Interface\\Minimap\\MiniMap-TrackingBorder")
    ring:SetSize(54,54);ring:SetPoint("TOPLEFT",open,"TOPLEFT",0,0)
    local glow=open:CreateTexture(nil,"HIGHLIGHT")
    glow:SetTexture("Interface\\Minimap\\UI-Minimap-ZoomButton-Highlight")
    glow:SetBlendMode("ADD");glow:SetAllPoints(open)
    open:SetScript("OnClick",function() UF.Open() end)
    UI.Tooltip(open,L("window.title"),L("addon.description"))
    UF.whoButton=open
end

UI.RegisterView("who-filter",function()
    KikitaWoWUsersFilterDB=KikitaWoWUsersFilterDB or UF.Copy(UF.current)
    return KikitaWoWUsersFilterDB
end,function() return UI.CaptureDialog(window) end,function(state)
    UF.Open();UI.RestoreDialog(window,state)
end)
