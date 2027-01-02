local root=(arg and arg[1]) or '.'
local UF = {}
function GetLocale() return 'ruRU' end
for _,file in ipairs({'Lib/Locale','Lib/Locale-enUS','Lib/Locale-ruRU','Locales/enUS','Locales/ruRU'}) do assert(loadfile(root..'/'..file..'.lua'))('KikitaWoWWhoFilter',UF) end
assert(loadfile(root..'/Filters.lua'))('KikitaWoWWhoFilter', UF)
local tests = 0
local function check(value, message)
    assert(value, message)
    tests = tests + 1
end
local function same(actual, expected, message)
    check(actual == expected, (message or '') .. ': expected ' .. tostring(expected) .. ', got ' .. tostring(actual))
end
same(UF.Count(UF.Copy()), 0, 'defaults')
local normalized = UF.Normalize({ faction='invalid', guild='invalid', minLevel=95, maxLevel=-4 })
same(normalized.minLevel, 1, 'clamp/swap lower')
same(normalized.maxLevel, 80, 'clamp/swap upper')
same(normalized.faction, 'ALL', 'invalid faction')
same(UF.Count(UF.Normalize({faction='Horde', guild='NO', minLevel=20, maxLevel=60})), 3, 'group badge count')
for _, race in ipairs({'Дренейка','Ночная эльфийка','Human','Дворфийка'}) do same(UF.Faction(race),'Alliance','race') end
for _, race in ipairs({'Троллиха','Тауренка','Blood Elf','Нежить'}) do same(UF.Faction(race),'Horde','race') end
check(UF.Matches(UF.Copy(),{name='A',guild='',level=80,race='Unknown'}),'unknown race allowed with all')
check(not UF.Matches(UF.Normalize({faction='Horde'}),{name='A',level=80,race='Unknown'}),'unknown race excluded by faction')
check(UF.Matches(UF.Normalize({guild='NO'}),{name='A',level=1,guild='  '}),'blank guild')
check(not UF.Matches(UF.Normalize({guild='YES'}),{name='A',level=1}),'missing guild')

-- Minimal UI with strict methods. Execute the original 3.3.5a WhoList_Update
-- and row click handler downloaded from FrameXML, then run our post hooks.
local methods = {}
function methods:SetText(v) self.text=v end
function methods:GetText() return self.text end
function methods:SetWidth(v) self.width=v end
function methods:SetHeight(v) self.height=v end
function methods:SetTextColor(...) end
function methods:SetPoint(...) self.point={...} end
function methods:SetAllPoints(...) end
function methods:SetJustifyH(...) end
function methods:SetHitRectInsets(...) end
function methods:SetAutoFocus(...) end
function methods:SetNumeric(...) end
function methods:SetMaxLetters(...) end
function methods:SetBackdrop(...) end
function methods:SetFrameStrata(...) end
function methods:SetFrameLevel(v) self.frameLevel=v end
function methods:GetFrameLevel() return self.frameLevel or 1 end
function methods:SetToplevel(...) end
function methods:EnableMouse(...) end
function methods:SetMovable(...) end
function methods:SetClampedToScreen(...) end
function methods:RegisterForDrag(...) end
function methods:StartMoving() end
function methods:StopMovingOrSizing() end
function methods:Raise() end
function methods:SetTexture(...) end
function methods:SetFontObject(...) end
function methods:SetChecked(v) self.checked=v end
function methods:ClearFocus() self.focus=false end
function methods:SetFocus() self.focus=true end
function methods:GetName() return self.name end
function methods:GetID() return self.id end
function methods:Show() local was=self.shown; self.shown=true; if not was and self.scripts.OnShow then self.scripts.OnShow(self) end end
function methods:Hide() local was=self.shown; self.shown=false; if was and self.scripts.OnHide then self.scripts.OnHide(self) end end
function methods:IsShown() return self.shown end
function methods:Enable() self.enabled=true end
function methods:Disable() self.enabled=false end
function methods:LockHighlight() self.locked=true end
function methods:UnlockHighlight() self.locked=false end
function methods:SetScript(key,fn) self.scripts[key]=fn end
function methods:GetScript(key) return self.scripts[key] end
function methods:HookScript(key,fn)
    local old=self.scripts[key]
    self.scripts[key]=function(...) if old then old(...) end; fn(...) end
end
function methods:RegisterEvent(event) self.event=event end
function methods:SetValue(value) self.value=value end
local frames = {}
function CreateFrame(kind,name,parent,template)
    local f=setmetatable({name=name,shown=true,scripts={},parent=parent,template=template}, {__index=methods})
    frames[#frames+1]=f
    if name then _G[name]=f end
    return f
end
function methods:CreateFontString(...) return CreateFrame('FontString') end
function methods:CreateTexture(...) return CreateFrame('Texture') end
function methods:GetFontString() self.font=self.font or self:CreateFontString(); return self.font end
UIParent=CreateFrame('Frame','UIParent')
WhoFrame=CreateFrame('Frame','WhoFrame')
FriendsFrame=CreateFrame('Frame','FriendsFrame')
WhoListScrollFrame=CreateFrame('Frame','WhoListScrollFrame')
WhoListScrollFrameScrollBar=CreateFrame('Slider','WhoListScrollFrameScrollBar')
WhoFrameDropDown=CreateFrame('Frame','WhoFrameDropDown')
FriendsDropDown=CreateFrame('Frame','FriendsDropDown')
for _,name in ipairs({'WhoFrameTotals','WhoFrameGroupInviteButton','WhoFrameAddFriendButton','WhoFrameColumnHeader2'}) do CreateFrame('Frame',name) end
WHOS_TO_DISPLAY=17; FRIENDS_FRAME_WHO_HEIGHT=16; MAX_WHOS_FROM_SERVER=50
WHO_FRAME_SHOWN_TEMPLATE='shown: %d'; WHO_FRAME_TOTAL_TEMPLATE='found: %d'
RAID_CLASS_COLORS={MAGE={r=0.1,g=0.5,b=1}}; HIGHLIGHT_FONT_COLOR={r=1,g=1,b=1}
UISpecialFrames={}; SlashCmdList={}; tinsert=table.insert; format=string.format
function FauxScrollFrame_GetOffset(f) return f.offset or 0 end
function FauxScrollFrame_SetOffset(f,v) f.offset=v end
function FauxScrollFrame_Update(f,n,visible,height) f.count=n end
function WhoFrameColumn_SetWidth(f,v) f.width=v end
function UIDropDownMenu_GetSelectedID(f) return f.selected or 1 end
function UIDropDownMenu_SetWidth(f,v) f.width=v end
function PanelTemplates_SetTab(...) end
function ShowUIPanel(f) f:Show() end
function hooksecurefunc(name,fn)
    local old=_G[name]
    assert(old,'missing hooked function '..name)
    _G[name]=function(...) old(...); fn(...) end
end
local data,total={},9596
function GetNumWhoResults() return #data,total end
function GetWhoInfo(i) if data[i] then return (table.unpack or unpack)(data[i]) end end
local menu, invited={},nil
local inGuild, permission=true,true
function IsInGuild() return inGuild end
function CanGuildInvite() return permission end
function UnitName() return 'Me' end
function GuildInvite(name) invited=name end
function CloseDropDownMenus() end
function UIDropDownMenu_CreateInfo() return {} end
function UIDropDownMenu_AddButton(info) menu[#menu+1]=info end
UIErrorsFrame={AddMessage=function() end}
UIDROPDOWNMENU_MENU_LEVEL=1
function FriendsFrameDropDown_Initialize() menu={{text='native whisper'},{text='native invite'}} end
function FriendsFrame_ShowDropdown(name)
    FriendsDropDown.name=name
    FriendsFrameDropDown_Initialize()
end
function WhoList_Update() end
function FriendsFrameWhoButton_OnClick() end
for i=1,17 do
    local b=CreateFrame('Button','WhoFrameButton'..i); b.id=i
    b:SetScript('OnClick',function(self,mouse) FriendsFrameWhoButton_OnClick(self,mouse) end)
    for _,suffix in ipairs({'Name','Level','Class','Variable'}) do CreateFrame('FontString',b.name..suffix) end
end

local now, queuedReply, sendTimes, sentQueries = 0,nil,{},{}
function GetTime() return now end
function GetLocale() return 'ruRU' end
function GetMapContinents() return 'Восточные королевства','Калимдор' end
function GetMapZones(index)
    if index==1 then return 'Стальгорн','Штормград','Даларан' end
    return 'Оргриммар','Танарис'
end
function GetRealZoneText() return 'Леса Вечной Песни' end
function UIDropDownMenu_SetText(frame,text) frame.text=text end
function UIDropDownMenu_JustifyText(frame,justify) frame.justify=justify end
function UIDropDownMenu_Initialize(frame,fn)
    frame.initialize=fn
    fn(frame,1)
end
local whoToUI
function SetWhoToUI(value) whoToUI=value end
function PlaySound(...) end
WhoFrameWhoButton=CreateFrame('Button','WhoFrameWhoButton')
WhoFrameEditBox=CreateFrame('EditBox','WhoFrameEditBox'); WhoFrameEditBox:SetText('')
for index,key in ipairs({'name','zone','level','class'}) do
    local header=_G['WhoFrameColumnHeader'..index] or CreateFrame('Button','WhoFrameColumnHeader'..index)
    header.sortType=key
end
local dataset={}
local raceNames={'Человек','Дворф','Ночной эльф','Гном','Дреней','Орк','Нежить','Таурен','Тролль','Эльф крови'}
LOCALIZED_CLASS_NAMES_MALE={WARRIOR='Воин',PALADIN='Паладин',HUNTER='Охотник',ROGUE='Разбойник',PRIEST='Жрец',DEATHKNIGHT='Рыцарь смерти',SHAMAN='Шаман',MAGE='Маг',WARLOCK='Чернокнижник',DRUID='Друид'}
local function alphabet(i)
    return string.char(97+math.floor(i/676)%26,97+math.floor(i/26)%26,97+i%26)
end
for i=1,1200 do
    local race=(i%10)+1
    local class = (race==10 and 'PALADIN' or 'WARRIOR')
    dataset[#dataset+1]={'p'..alphabet(i),'',1+(i%79),raceNames[race],class,'Даларан',class}
    if i%3==0 then dataset[#dataset][2]='Guild' end
end
-- Saturate a single level/race/class so name splitting is required.
for i=1,160 do dataset[#dataset+1]={'x'..alphabet(i),'',80,'Человек','MAGE','Стальгорн','MAGE'} end
local dropReplies=false
local forceCountOnly=false
local staleParent=false
function SendWho(query)
    sentQueries[#sentQueries+1]=query
    sendTimes[#sendTimes+1]=now
    if dropReplies then return end
    local low,high=query:match('(%d+)%-(%d+)')
    local job={low=tonumber(low) or 1,high=tonumber(high) or 80}
    local race=query:match('r%-"([^"]+)"')
    for i,label in ipairs(raceNames) do if race==label then job.race=i end end
    local class=query:match('c%-"([^"]+)"')
    if class then for key,label in pairs(LOCALIZED_CLASS_NAMES_MALE) do if class==label then job.class=key end end end
    job.token=query:match('n%-"([^"]+)"')
    local scope={zone=query:match('z%-"([^"]+)"') or ''}
    local found={}
    for _,row in ipairs(dataset) do
        if row[3]>=job.low and row[3]<=job.high
            and (not job.race or (row[8] and row[8]==job.race) or row[4]==raceNames[job.race])
            and (not job.class or row[7]==job.class)
            and (not job.token or job.token=='' or UF.Lower(row[1]):find(UF.Lower(job.token),1,true))
            and (scope.zone=='' or UF.Lower(row[6]):find(UF.Lower(scope.zone),1,true)) then
            found[#found+1]=row
        end
    end
    local response={}
    for i=1,math.min(49,#found) do response[#response+1]=found[i] end
    local reported=forceCountOnly and #response or #found
    if staleParent and job.low<job.high then reported=reported+100 end
    queuedReply={at=now+.1,rows=response,total=reported}
end
local function tick()
    now=now+.2
    if queuedReply and now>=queuedReply.at then
        data,total=queuedReply.rows,queuedReply.total
        queuedReply=nil
        FriendsFrame.scripts.OnEvent(FriendsFrame,'WHO_LIST_UPDATE')
    end
    UF.Pump()
end
local function complete(limit)
    local ticks=0
    while UF.scan.status=='running' and ticks<(limit or 200000) do tick(); ticks=ticks+1 end
    check(ticks<(limit or 200000),'scanner terminates')
end
-- Exercise the consumer through the public UI API. Rendering belongs to KikitaWoWUI.
function methods:SetSize(w,h) self.width=w;self.height=h end
function methods:SetJustifyV(v) end
local UI={apiVersion=1}
KikitaUI=UI
function UI.RegisterView() end
function UI.FocusDialog() end
UI.Frame=CreateFrame
function UI.Dialog(name,title,w,h)
    local f=CreateFrame('Frame',name);f:SetSize(w,h);f:Hide();return f
end
function UI.Label(parent,text)
    local f=CreateFrame('FontString',nil,parent);f:SetText(text);return f
end
function UI.Button(parent,opts)
    local f=CreateFrame('Button',nil,parent);f:SetText(opts.label)
    f:SetScript('OnClick',opts.onClick);return f
end
function UI.Segmented(parent,options,value,onChange)
    local f=CreateFrame('Frame',nil,parent)
    f.value=value;f.options=options;f.change=onChange
    function f:SetValue(v) self.value=v end
    return f
end
function UI.RangeSlider(parent,width,label,lo,hi,low,high,onChange)
    local f=CreateFrame('Frame',nil,parent)
    f.low=low;f.high=high;f.change=onChange
    function f:SetValues(a,b) self.low=a;self.high=b end
    return f
end
function UI.Dropdown(parent,width,value,onChange,items)
    local f=CreateFrame('Frame',nil,parent)
    f.value=value;f.items=items;f.change=onChange
    function f:SetValue(v) self.value=v end
    function f:SetItems(v) self.items=v end
    return f
end
function UI.WithBadge(target,count)
    local b=CreateFrame('Frame',nil,target)
    function b:SetCount(v) self.count=v end
    b:SetCount(count);return b
end
assert(loadfile(root..'/Scanner.lua'))('KikitaWoWWhoFilter',UF)
assert(loadfile(root..'/Core.lua'))('KikitaWoWWhoFilter',UF)
local event=frames[#frames]
assert(loadfile(root..'/Settings.lua'))('KikitaWoWWhoFilter',UF)
event.scripts.OnEvent(event,'PLAYER_LOGIN')
same(UF.Query({low=20,high=50,race=1,class='MAGE',token='ив'}, {zone='Стальгорн'}),
    '20-50 z-"Стальгорн" r-"Человек" c-"Маг" n-"ив"','localized server query')
same(UF.Normalize({zone='  "Даларан"  '}).zone,'Даларан','sanitize zone')
UF.StartScan()
complete()
same(UF.scan.status,'complete','whole scan complete')
same(#UF.scan.rows,#dataset,'all 1360 players recovered despite 49-row responses')
check(UF.scan.queries>1,'multiple server queries')
for i=2,#sendTimes do check(sendTimes[i]-sendTimes[i-1]>=2.49,'rate limit') end
same(UF.visibleCount,#dataset,'list contains over 50 players')
FauxScrollFrame_SetOffset(WhoListScrollFrame,1000); UF.Refresh()
local selected=WhoFrameButton1.kikitaRow.name
WhoFrameButton1.scripts.OnClick(WhoFrameButton1,'LeftButton')
same(WhoFrame.selectedName,selected,'select accumulated row beyond server buffer')
WhoFrameColumnHeader3.scripts.OnClick()
same(WhoFrame.selectedName,selected,'sort preserves named selection')
WhoFrameButton1.scripts.OnClick(WhoFrameButton1,'RightButton')
same(#menu,3,'native plus guild menu on accumulated data')
local context=WhoFrameButton1.kikitaRow
if not context.guild or context.guild=='' then menu[3].func(); same(invited,context.name,'invite cached name') end
UF.Apply({minLevel=20,maxLevel=50,faction='Alliance',guild='NO',zone='Даларан'})
complete()
local expected=0
for _,row in ipairs(dataset) do
    if row[3]>=20 and row[3]<=50 and UF.Faction(row[4])=='Alliance' and row[6]=='Даларан' then expected=expected+1 end
end
same(#UF.scan.rows,expected,'server filters restrict accumulated collection')
local oldQueries=UF.scan.queries
UF.Apply({minLevel=20,maxLevel=50,faction='Alliance',guild='YES',zone='Даларан'})
same(UF.scan.queries,oldQueries,'guild change reuses server results')
check(UF.visibleCount<expected,'guild filters whole cache')
UF.OpenSettings()
local f=KikitaWoWUsersFilterWindow
same(f.zone.items[1].label,'Все локации','all zones')
same(f.zone.items[2].label,'Текущая: Леса Вечной Песни','current zone')
same(f.zone.items[3].children[1].value,'Даларан','real continent zones')
f.zone.change('Стальгорн')
f.factions.change('Horde')
f.levels.change(15,45)
UF.OpenSettings()
same(f.zone.value,'Даларан','reopening retains existing draft display until sync')
f:Hide()
same(UF.current.zone,'Даларан','cancel does not apply zone')
UF.OpenSettings()
same(f.zone.value,'Даларан','reopen restores saved zone')
same(f.factions.value,'Alliance','reopen restores saved faction')
same(f.levels.low,20,'reopen restores saved minimum')
local reset
for _,frame in ipairs(frames) do if frame.text=='Сбросить' then reset=frame end end
check(reset~=nil,'reset button available')
reset.scripts.OnClick()
same(f.factions.value,'ALL','reset changes draft faction')
same(f.levels.low,1,'reset changes draft level')
same(f.zone.value,'','reset changes draft zone')
same(UF.current.zone,'Даларан','reset does not change saved zone')
f:Hide()UF.Apply({minLevel=80,maxLevel=80,faction='Alliance',zone='Стальгорн'})
complete()
same(#UF.scan.rows,160,'name subdivision covers saturated single race/class/level')
same(UF.scan.status,'complete','name subdivision completeness')
UF.Apply({minLevel=80,maxLevel=80,zone='Nonexistent'})
complete()
same(UF.visibleCount,0,'zero server matches')
same(UF.scan.status,'complete','empty scope complete')
staleParent=true
UF.Apply({minLevel=20,maxLevel=30,faction='Alliance'})
complete()
same(UF.scan.status,'complete','exhausted level partitions override stale parent count')
staleParent=false
UF.Apply({minLevel=1,maxLevel=80})
tick()
local sends=#sentQueries
UF.StopScan()
for i=1,100 do tick() end
same(#sentQueries,sends,'stop sends no further queries')
same(UF.scan.status,'stopped','stop status')
dropReplies=true
UF.StartScan(true)
complete(1000)
same(UF.scan.status,'partial','timeouts never claim complete')
same(UF.scan.queries,3,'bounded retries')
dropReplies=false
UF.StartScan()
while not UF.scan.pending do tick() end
local atRestart=now
UF.StartScan()
while now<atRestart+15 do tick() end
same(#UF.scan.rows,0,'late previous-generation reply discarded')
UF.StopScan()
UF.StartScan()
SendWho('manual query')
same(UF.scan.status,'running','manual who does not cancel background scan')
UF.StopScan()
for i=1,200 do tick() end
UF.manualView=nil
dataset={}
local russian={}
for char in ('абвгдеёжзийклмнопрстуфхцчшщъыьэюя'):gmatch('[\194-\244][\128-\191]*') do russian[#russian+1]=char end
for i=1,80 do
    dataset[#dataset+1]={'ёж'..russian[1+math.floor(i/33)]..russian[1+i%33],'',80,'Дворфийка','PRIEST','Стальгорн','PRIEST',2}
end
WhoFrameEditBox:SetText('ЁЖ')
UF.Apply({minLevel=80,maxLevel=80,faction='Alliance',zone='стальгорн'})
complete()
same(#UF.scan.rows,80,'Cyrillic names, female race, uppercase name/lowercase zone')
same(UF.scan.status,'complete','Cyrillic saturated partition complete')
same(UF.Lower('ЁЖИК ДАЛАРАН'),'ёжик даларан','Russian case folding')
WhoFrameEditBox:SetText('')
UF.StartScan(true)
while not UF.Who.Stats().pending do tick() end
queuedReply=nil
SetWhoToUI(0)
WhoFrame:Hide()
same(whoToUI,1,'hidden panel still receives short replies via WHO_LIST_UPDATE')
WhoFrame:Show()
UF.StopScan()
local restartAt=now
local beforeRestart=#sentQueries
UF.StartScan()
while now<restartAt+15 do tick() end
same(#sentQueries,beforeRestart,'stop then immediate restart quarantines late response')
while not UF.Who.Stats().pending do tick() end
queuedReply=nil
data={{'Wrong','',1,'Человек','MAGE','Даларан','MAGE'}}; total=1
FriendsFrame.scripts.OnEvent(FriendsFrame,'WHO_LIST_UPDATE')
same(UF.scan.status,'stopped','mismatching response rejected')
same(#UF.scan.rows,0,'mismatching response not cached')
dataset={}
for i=1,49 do dataset[#dataset+1]={'t'..alphabet(i),'',80,'Человек','MAGE','Даларан','MAGE'} end
UF.Apply({minLevel=80,maxLevel=80,faction='ALL'})
complete()
same(UF.scan.status,'complete','exactly 49 / 49 is complete, not overflow')
same(UF.scan.queries,1,'exactly 49 matches need one query')
GameTooltip={shown=false,lines={},owner=nil}
function GameTooltip:IsShown() return self.shown end
function GameTooltip:GetOwner() return self.owner end
function GameTooltip:SetOwner(owner) self.owner=owner end
function GameTooltip:SetText(text) self.lines={text} end
function GameTooltip:AddLine(text) self.lines[#self.lines+1]=text end
function GameTooltip:Show() self.shown=true end
function GameTooltip:Hide() self.shown=false end
local filter=KikitaWoWUsersFilterButton
filter.scripts.OnEnter(filter)
local old=UF.scan.queries
UF.scan.queries=old+1
UF.UpdateScanControls()
check(table.concat(GameTooltip.lines,'\n'):find('Отправлено запросов: '..(old+1),1,true),'visible tooltip follows query count without mouse movement')
filter.scripts.OnLeave(filter)
UF.UpdateScanControls()
check(not GameTooltip.shown,'hidden tooltip stays hidden')
GameTooltip.owner=UIParent; GameTooltip.shown=true; GameTooltip.lines={'Other tooltip'}
UF.UpdateScanControls()
same(GameTooltip.lines[1],'Other tooltip','does not overwrite another tooltip')
-- Broker: coalescing, independent copies, cache cancellation, priorities and TTL.
local W=UF.Who
local before=W.Stats()
local gotA,gotB
W.Request('80-80 z-"Даларан"',{fresh=true,callback=function(rows) gotA=rows;rows[1].name='mutated' end})
W.Request('80-80 z-"Даларан"',{fresh=true,callback=function(rows) gotB=rows end})
for i=1,200 do tick();if gotB then break end end
check(gotA and gotB and gotB[1].name~='mutated','callbacks receive independent copies')
same(W.Stats().sent-before.sent,1,'identical requests coalesced')
same(W.Stats().coalesced-before.coalesced,1,'coalescing diagnostic')
local cached
W.Request('80-80 z-"Даларан"',{callback=function(_,_,meta) cached=meta.fromCache end})
tick();same(cached,true,'query cache used')
local tag={},false
local unwanted=false
W.Request('80-80 z-"Даларан"',{tag=tag,callback=function() unwanted=true end})
W.CancelTag(tag);tick();check(not unwanted,'tag cancels deferred cached query')
W.UserInfo(gotB[1].name,{tag=tag,callback=function() unwanted=true end})
W.CancelTag(tag);tick();check(not unwanted,'tag cancels deferred cached user lookup')
local info
W.UserInfo(gotB[1].name,{callback=function(row,meta) info=row;check(meta.fromCache,'user cache metadata') end})
tick();same(info.name,gotB[1].name,'user lookup cache')
local eventCount=0
local off=W.On('result',function() eventCount=eventCount+1 end)
W.Request('80-80 n-"t"',{fresh=true,priority='scan'})
SendWho('80-80 n-"ta"')
local priorityAt=#sentQueries
for i=1,200 do tick();if UF.manualView then break end end
same(sentQueries[priorityAt+1],'80-80 n-"ta"','manual query has priority over queued scan')
check(UF.manualView and UF.manualView.query=='80-80 n-"ta"','manual response displayed separately')
UF.manualView=nil
for i=1,200 do tick();if not W.Stats().pending and W.Stats().queued==0 then break end end
check(eventCount>=2,'result events delivered');off()
local cacheSends=W.Stats().sent
now=now+61
local expired=false
W.Request('80-80 z-"Даларан"',{callback=function(_,_,meta) expired=not meta.fromCache end})
for i=1,200 do tick();if expired then break end end
check(expired and W.Stats().sent==cacheSends+1,'expired query cache uses server')
local errors=W.Stats().callbackErrors
W.Request('80-80 z-"Даларан"',{callback=function() error('intentional callback failure') end})
tick();same(W.Stats().callbackErrors,errors+1,'callback failure isolated and counted')
print('PASS: '..tests..' checks; 1360-player scan, throttling, cache, coalescing, priorities, manual WHO and generation safety')
