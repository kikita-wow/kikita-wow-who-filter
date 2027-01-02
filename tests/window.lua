-- Used by ui-integration.cjs. First part: the client the addon runs in.
UF={}
GameTooltip.SetText=function(self,text) self.title=text end
function GetMapContinents() return "Калимдор" end
function GetMapZones() return "Оргриммар","Танарис" end
function GetRealZoneText() return "Танарис" end
function GetTime() return clock or 0 end
function UnitName() return "Me" end
function IsInGuild() return true end
function CanGuildInvite() return true end
function GuildInvite(name) invited=name end
function InviteUnit(name) grouped=name end
function AddFriend(name) friended=name end
function AddIgnore(name) ignored=name end
function DelIgnore(name) if ignored==name then ignored=nil end end
function UnitInParty(name) return name==grouped end
function UnitInRaid() end
function GetNumFriends() return friended and 1 or 0 end
function GetFriendInfo() return friended end
function GetNumIgnores() return ignored and 1 or 0 end
function GetIgnoreName() return ignored end
function ChatFrame_SendTell(name) told=name end
function PanelTemplates_SetTab(frame,tab) frame.selectedTab=tab end
function HideUIPanel(frame) frame:Hide() end
function ShowUIPanel() shownPanel=true end
FriendsDropDown={}
function hooksecurefunc() end
nativeEvents=0
function DEFAULT_CHAT_FRAME:AddMessage(text) chat=text end
function SendWho() end
function SetWhoToUI() end
RAID_CLASS_COLORS={MAGE={r=.4,g=.8,b=.9}}
UIErrorsFrame={AddMessage=function() end}
local data={}
function replyWith(rows) data=rows end
function GetNumWhoResults() return #data,#data end
function GetWhoInfo(i) local row=data[i];if row then return unpack(row) end end
FriendsFrame=CreateFrame("Frame","FriendsFrame")
FriendsFrame:SetScript("OnEvent",function() nativeEvents=nativeEvents+1 end)
WhoFrame=CreateFrame("Frame","WhoFrame");WhoFrame:Hide()
--[[split]]
FireEvent("PLAYER_LOGIN")
local window
local function pump(times)
    for i=1,times or 100 do clock=(clock or 0)+1;UF.Pump() end
end
local function shown(name) return window.empty[name]:IsShown() end

-- The native tab stays as it is; its button opens our window.
FriendsFrame:Show();WhoFrame:Show()
assert(FriendsFrame:IsShown() and not KikitaWoWUsersFilterWindow,"native tab untouched")
UF.whoButton:Click()
window=assert(KikitaWoWUsersFilterWindow,"window built")
assert(window:IsShown() and FriendsFrame:IsShown(),"button opens the window")
assert(UF.scan.status=="idle" and shown("idle") and not UF.Who.Stats().pending,"opening sends nothing")
window.main:Click()
assert(UF.scan.status=="running" and shown("loading") and window.spinner:IsShown(),"loading")
assert(window.main:GetText()==UF.L("button.stop"))

replyWith({{"Бета","Гильдия",80,"Человек","Маг","Даларан","MAGE"},{"Альфа","",70,"Орк","Воин","Танарис","WARRIOR"}})
while UF.scan.status=="running" do
    clock=(clock or 0)+1;UF.Pump()
    if UF.Who.Stats().pending then FriendsFrame.scripts.OnEvent(FriendsFrame,"WHO_LIST_UPDATE") end
end
assert(UF.scan.status=="complete" and UF.visibleCount==2,"complete: "..UF.scan.status)
assert(window.count:GetText()==UF.L("status.found",2,2),"count line")
for name in pairs(window.empty) do assert(not shown(name),name) end

-- Sorting, guild mark and the row menu.
local row=window.table.body.rows[1]
assert(row.item.id=="Альфа" and row.cells[4]:GetText()=="—","sorted by name, no guild marked")
row:Click()
local items
local openMenu=KikitaUI.Menu
KikitaUI.Menu=function(owner,title,list) items=list;return openMenu(owner,title,list) end
row:Click("RightButton")
assert(not items[2].disabled and not items[3].disabled and items[4].label==UF.L("menu.ignore"),"fresh player")
items[2].func();items[3].func();items[4].func()
row:Click("RightButton")
assert(items[2].disabled and items[2].label==UF.L("menu.grouped"),"already grouped")
assert(items[3].disabled and items[3].label==UF.L("menu.befriended"),"already a friend")
assert(items[4].label==UF.L("menu.unignore"),"ignored player")
items[4].func();assert(ignored==nil,"stop ignoring")
KikitaUI.Menu=openMenu
KikitaUI.CloseAllMenus()

-- Guild filter empties the list without a new search; reset brings it back.
UF.SetGuild("YES");assert(UF.visibleCount==1)
UF.current.minLevel=1;UF.current.maxLevel=10;UF.Refresh()
assert(shown("nomatch"),"nothing matches")
window.empty.nomatch.action:Click();pump(1)
UF.StopScan();assert(window.alert:IsShown() and window.main:GetText()==UF.L("button.refresh"),"stopped")

-- No reply from the server.
UF.StartScan(true);pump(200)
assert(UF.scan.status=="partial" and shown("noreply"),"no reply: "..UF.scan.status)

-- A search that ends with the window closed is announced.
UF.StartScan(true);window:Hide()
replyWith({{"Гамма","",80,"Человек","Маг","Даларан","MAGE"}})
for i=1,400 do
    if UF.scan.status~="running" then break end
    pump(1);if UF.Who.Stats().pending then FriendsFrame.scripts.OnEvent(FriendsFrame,"WHO_LIST_UPDATE") end
end
assert(chat and chat:find("/kiuf",1,true),"chat notice")
assert(KikitaMinimap_who_filter==nil)
local logoButton=_G["KikitaMinimap_who-filter"]
assert(logoButton and logoButton:IsShown(),"minimap notice")
logoButton:Click()
assert(window:IsShown() and not logoButton:IsShown(),"notice opens the window")

-- Without the kit the game's dropdown closes on a click anywhere.
if KikitaUI.IsNative() then
    DropDownList1=CreateFrame("Frame","DropDownList1");DropDownList1:Hide()
    local closed=0
    CloseDropDownMenus=function() closed=closed+1;DropDownList1:Hide() end
    local before=#allFrames
    window.zone:Click();DropDownList1:Show()
    local catcher
    for i=before+1,#allFrames do if allFrames[i].kind=="Button" and allFrames[i].parent==UIParent then catcher=allFrames[i] end end
    assert(catcher and catcher:IsShown(),"click catcher under the list")
    closed=0;catcher:Click()
    assert(closed>0 and not catcher:IsShown() and not DropDownList1:IsShown(),"click outside closes the list")
end

-- The player's own /who goes to the native list.
SendWho("x")
for i=1,60 do if UF.Who.Stats().pending then break end pump(1) end
assert(UF.Who.Stats().pending,"manual query sent")
FriendsFrame.scripts.OnEvent(FriendsFrame,"WHO_LIST_UPDATE")
assert(nativeEvents==1 and shownPanel,"reply reaches the native tab")

-- Search box, filters, tooltip, transfer window, import.
window.search:SetText("Ал");window.search.editBox:Fire("OnEnterPressed")
assert(UF.scan.status=="running" and UF.nameToken=="Ал","search by name")
UF.StopScan()
window.apply:Click();window.reset:Click()
for _,frame in ipairs(allFrames) do
    if frame.scripts.OnEnter and frame.parent==window and frame.w==592 then frame.scripts.OnEnter(frame) end
end
assert(GameTooltip.title==UF.L("filters.title"),"tooltip")
KikitaSettingsIO.OpenTransfer(false,"who-filter")
local plan=assert(UF.PrepareImport({guild="NO",minLevel=5},1))
assert(plan.apply() and UF.current.guild=="NO" and plan.rollback())
assert(not UF.PrepareImport({minLevel=90},1))
window:Hide();SlashCmdList.KIKITAUSERSFILTER()
assert(window:IsShown() and KikitaAddonsRegistry["who-filter"].open)

-- Stretching: the table follows, the size is the addon's own setting.
local corner=window.grips.BOTTOMRIGHT
UIParent:SetSize(1920,1080)
local px,py,down=500,500,true
IsMouseButtonDown=function() return down end
GetCursorPosition=function() return px,py end
local scale=window:GetEffectiveScale()
corner.scripts.OnMouseDown(corner,"LeftButton")
px,py=500+(1180-window:GetWidth())*scale,500-(766-window:GetHeight())*scale
corner.scripts.OnUpdate(corner,.1)
down=false;corner.scripts.OnUpdate(corner,.1)
assert(KikitaWoWUsersFilterUI.width==1180 and KikitaWoWUsersFilterUI.height==766,"size saved")
assert(window.table:GetWidth()==892 and window.table:GetHeight()==508,"table follows the window")
assert(window.search:GetWidth()==784 and window.limit:GetWidth()==892,"header and caption follow")
assert(window.table.headers[3]:GetWidth()>100 and window.table.headers[2]:GetWidth()==44,"text columns get wider")
window:SetSize(880,566)
assert(window.table:GetWidth()==592 and window.table.headers[3]:GetWidth()==100,"back to the built size")

-- The size goes with the exported settings and is cut to a smaller screen.
UIParent:SetSize(1920,1080)
KikitaWoWUsersFilterUI={width=1180,height=766};window.LoadSize()
local data=UF.ExportSettings()
assert(data.window.width==1180 and data.window.height==766,"size exported")
assert(not UF.PrepareImport({window={width="1180",height=766}},1),"broken size refused")
local plan=assert(UF.PrepareImport({window={width=3000,height=2000}},1))
assert(plan.apply())
assert(window:GetWidth()<=1920 and window:GetHeight()<=1080 and KikitaWoWUsersFilterUI.width==3000,"fits the screen")
assert(plan.rollback() and window:GetWidth()==1180 and KikitaWoWUsersFilterUI.width==1180,"rolled back")
local plain=assert(UF.PrepareImport({guild="ALL"},1))
assert(plain.apply() and window:GetWidth()==1180,"an export without a size keeps the window")
KikitaWoWUsersFilterUI=nil
assert(UF.ExportSettings().window==nil,"an untouched window is not exported")
