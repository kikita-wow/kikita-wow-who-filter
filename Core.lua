local _, UF = ...
UF.current = UF.Copy()
local L=UF.L

-- Window.lua supplies the drawing; the logic works without it.
function UF.Refresh()
    if UF.Render then UF.Render() end
end

-- The accumulated collection, not the last 49/50-row buffer of the client.
function UF.Rows()
    local rows={}
    for _,row in ipairs(UF.scan.rows) do
        if UF.Matches(UF.current,row) then rows[#rows+1]=row end
    end
    return rows
end

local function save()
    KikitaWoWUsersFilterDB=UF.Copy(UF.current)
end

-- Guild membership is checked locally; every other field is sent to the server.
function UF.Apply(filters)
    local before=UF.current
    UF.current=UF.Normalize(filters)
    save()
    if UF.scan.status=="idle" or before.faction~=UF.current.faction
        or before.minLevel~=UF.current.minLevel or before.maxLevel~=UF.current.maxLevel
        or before.zone~=UF.current.zone then UF.StartScan()
    else UF.Refresh() end
end

function UF.SetGuild(value)
    if UF.current.guild==value then return end
    UF.current.guild=value
    save()
    UF.Refresh()
end

-- The main button: stop the collection or collect again.
function UF.MainAction()
    if UF.scan.status=="running" then UF.StopScan()
    else UF.StartScan(true) end
end

function UF.Search(text)
    UF.nameToken=text
    UF.StartScan(true)
end

local function listed(count,nameAt,name)
    for index=1,count() or 0 do
        if nameAt(index)==name then return true end
    end
end

-- What is already true about a player, so the menu does not repeat an action.
function UF.Relation(name)
    return {
        self=name==UnitName("player"),
        grouped=(UnitInParty(name) or UnitInRaid(name)) and true or false,
        friend=listed(GetNumFriends,GetFriendInfo,name) or false,
        ignored=listed(GetNumIgnores,GetIgnoreName,name) or false,
    }
end

function UF.InviteReason(row)
    if not IsInGuild() then return L("invite.noGuild") end
    if not CanGuildInvite() then return L("invite.noRank") end
    if row.name==UnitName("player") then return L("invite.self") end
    if row.guild and row.guild:find("%S") then return L("invite.guilded") end
end

function UF.GuildInvite(name)
    -- The row may have changed since the menu was opened.
    local row=UF.scan.byName[name]
    if not row then
        for _,item in ipairs(UF.Rows()) do if item.name==name then row=item; break end end
    end
    local blocked=UF.InviteReason(row or {name=name})
    if blocked then UIErrorsFrame:AddMessage(blocked,1,0.3,0.3); return end
    GuildInvite(name)
end

-- The player's own /who and the native "Who" tab keep working as in the game;
-- the reply is handed to the native list by the event hook below.
function UF.ShowManualWho(_,_,_,meta)
    if meta.error then UIErrorsFrame:AddMessage(meta.error,1,0.3,0.3); return end
    UF.nativeReply=true
end

-- Guild invitation in the native right-click menu of the "Who" list.
local function appendGuildInvite()
    if not WhoFrame:IsShown() or (UIDROPDOWNMENU_MENU_LEVEL or 1)~=1 then return end
    local row
    for index=1,(GetNumWhoResults() or 0) do
        local name,guild=GetWhoInfo(index)
        if name and name==FriendsDropDown.name then row={name=name,guild=guild}; break end
    end
    if not row then return end
    local info=UIDropDownMenu_CreateInfo()
    info.text=L("invite.menu")
    info.notCheckable=true
    local reason=UF.InviteReason(row)
    info.disabled=reason~=nil
    if reason then info.tooltipTitle=info.text; info.tooltipText=reason; info.tooltipOnButton=true end
    info.func=function() CloseDropDownMenus(); UF.GuildInvite(row.name) end
    UIDropDownMenu_AddButton(info,1)
end

local function install()
    UF.current=UF.Normalize(KikitaWoWUsersFilterDB)
    UF.InitScanner()
    local originalEvent=FriendsFrame:GetScript("OnEvent")
    FriendsFrame:SetScript("OnEvent",function(self,event,...)
        if event=="WHO_LIST_UPDATE" then
            -- Replies of the background collection stay away from the native list.
            UF.nativeReply=false
            UF.Who.Receive()
            if not UF.nativeReply then return end
            PanelTemplates_SetTab(FriendsFrame,2)
            ShowUIPanel(FriendsFrame)
            if originalEvent then originalEvent(self,event,...) end
            if FriendsFrame_Update then FriendsFrame_Update() end
            return
        end
        if originalEvent then originalEvent(self,event,...) end
    end)
    hooksecurefunc("FriendsFrameDropDown_Initialize",appendGuildInvite)
    UF.BuildSettings()
    if UF.AddWhoButton then UF.AddWhoButton() end
end

local events=KikitaUI.Frame("Frame")
events:RegisterEvent("PLAYER_LOGIN")
events:SetScript("OnEvent",install)
