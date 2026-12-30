local _, UF = ...
UF.current = UF.Copy()
local refreshing, selectedName, contextRow
local sortKey, reverseSort = "name", false

local function selectionButtons(enabled)
    for _,button in ipairs({WhoFrameGroupInviteButton,WhoFrameAddFriendButton}) do
        if enabled then button:Enable() else button:Disable() end
    end
end

local function statusText(matches)
    local scan = UF.scan
    if UF.manualView then return string.format("Ручной поиск: %d / найдено: %d",matches,UF.manualView.total) end
    if scan.status == "idle" then
        return "Нажмите «Обновить» для поиска игроков"
    end
    return string.format("Найдено: %d / собрано: %d",matches,#scan.rows)
end

-- Render the accumulated collection instead of the last 49/50-row buffer.
-- Actions use names; API indices change after every background query.
function UF.Refresh()
    if refreshing or not WhoFrame or not WhoFrame:IsShown() then return end
    refreshing = true
    local rows, selected = {}, nil
    for _,row in ipairs(UF.manualView and UF.manualView.rows or UF.scan.rows) do
        if UF.manualView or UF.Matches(UF.current,row) then rows[#rows+1]=row end
    end
    table.sort(rows,function(a,b)
        local av,bv=a[sortKey] or "",b[sortKey] or ""
        if av==bv then return a.name<b.name end
        if reverseSort then return av>bv end
        return av<bv
    end)
    for _,row in ipairs(rows) do if row.name==selectedName then selected=row; break end end
    if not selected then selectedName=nil end
    WhoFrame.selectedName=selectedName
    WhoFrame.selectedWho=nil
    selectionButtons(selected~=nil)
    local visible=WHOS_TO_DISPLAY or 17
    local rowHeight=FRIENDS_FRAME_WHO_HEIGHT or 16
    local scroll=WhoListScrollFrame
    local offset=math.min(FauxScrollFrame_GetOffset(scroll) or 0,math.max(0,#rows-visible))
    if offset~=(FauxScrollFrame_GetOffset(scroll) or 0) then
        FauxScrollFrame_SetOffset(scroll,offset)
        local bar=_G[scroll:GetName().."ScrollBar"]
        if bar then bar:SetValue(offset*rowHeight) end
    end
    FauxScrollFrame_Update(scroll,#rows,visible,rowHeight)
    local hasScroll=#rows>visible
    local column=UIDropDownMenu_GetSelectedID(WhoFrameDropDown) or 1
    for index=1,visible do
        local button=_G["WhoFrameButton"..index]
        local row=rows[offset+index]
        if button then
            button.kikitaRow=row
            button.whoIndex=nil
            if row then
                local prefix=button:GetName()
                _G[prefix.."Name"]:SetText(row.name)
                _G[prefix.."Level"]:SetText(row.level)
                _G[prefix.."Class"]:SetText(row.class)
                local color=RAID_CLASS_COLORS[row.classFileName] or HIGHLIGHT_FONT_COLOR
                _G[prefix.."Class"]:SetTextColor(color.r,color.g,color.b)
                local variable=_G[prefix.."Variable"]
                variable:SetText(({row.zone or "",row.guild or "",row.race or ""})[column])
                variable:SetWidth(hasScroll and 95 or 110)
                if row.name==selectedName then button:LockHighlight() else button:UnlockHighlight() end
                button:Show()
            else button:UnlockHighlight(); button:Hide() end
        end
    end
    WhoFrameColumn_SetWidth(WhoFrameColumnHeader2,hasScroll and 105 or 120)
    UIDropDownMenu_SetWidth(WhoFrameDropDown,hasScroll and 80 or 95)
    WhoFrameTotals:SetText(statusText(#rows))
    UF.visibleCount=#rows
    if UF.UpdateBadge then UF.UpdateBadge() end
    refreshing=false
end

local function resetScroll()
    FauxScrollFrame_SetOffset(WhoListScrollFrame,0)
    local bar=_G[WhoListScrollFrame:GetName().."ScrollBar"]
    if bar then bar:SetValue(0) end
end

function UF.Apply(filters)
    UF.manualView=nil
    local before=UF.current
    UF.current=UF.Normalize(filters)
    KikitaWoWUsersFilterDB=UF.Copy(UF.current)
    resetScroll()
    if UF.UpdateBadge then UF.UpdateBadge() end
    -- Guild membership is local; every other field is sent to the server.
    if UF.scan.status=="idle" or before.faction~=UF.current.faction
        or before.minLevel~=UF.current.minLevel or before.maxLevel~=UF.current.maxLevel
        or before.zone~=UF.current.zone then UF.StartScan()
    else UF.Refresh() end
end

local function inviteReason(row)
    if not IsInGuild() then return "Вы не состоите в гильдии" end
    if not CanGuildInvite() then return "У вашего звания нет права приглашать" end
    if row.name==UnitName("player") then return "Нельзя пригласить себя" end
    if row.guild and row.guild:find("%S") then return "Игрок уже состоит в гильдии" end
end

local function appendGuildInvite()
    if not contextRow or (UIDROPDOWNMENU_MENU_LEVEL or 1)~=1 then return end
    local row=contextRow
    if FriendsDropDown.name~=row.name then return end
    local info=UIDropDownMenu_CreateInfo()
    info.text="Пригласить в гильдию"
    info.notCheckable=true
    local reason=inviteReason(row)
    info.disabled=reason~=nil
    if reason then info.tooltipTitle=info.text; info.tooltipText=reason; info.tooltipOnButton=true end
    info.func=function()
        CloseDropDownMenus()
        local latest=UF.scan.byName[row.name] or row
        local blocked=inviteReason(latest)
        if blocked then UIErrorsFrame:AddMessage(blocked,1,0.3,0.3); return end
        GuildInvite(row.name)
    end
    UIDropDownMenu_AddButton(info,1)
end

local function refreshClick()
    if UF.manualView then UF.manualView=nil; UF.Refresh(); UF.UpdateScanControls(); return end
    if UF.scan.status=="running" then UF.StopScan() else resetScroll(); UF.StartScan(true) end
end

function UF.ShowManualWho(query,rows,total,meta)
    if meta.error then UIErrorsFrame:AddMessage(meta.error,1,0.3,0.3); return end
    UF.manualView={query=query,rows=rows,total=total,complete=meta.complete}
    selectedName=nil
    resetScroll()
    PanelTemplates_SetTab(FriendsFrame,2)
    ShowUIPanel(FriendsFrame)
    if FriendsFrame_Update then FriendsFrame_Update() end
    UF.Refresh()
    UF.UpdateScanControls()
end

local function install()
    UF.current=UF.Normalize(KikitaWoWUsersFilterDB)
    UF.InitScanner()
    WhoList_Update=UF.Refresh
    local originalEvent=FriendsFrame:GetScript("OnEvent")
    FriendsFrame:SetScript("OnEvent",function(self,event,...)
        if event=="WHO_LIST_UPDATE" then
            UF.Who.Receive()
            return
        end
        if originalEvent then originalEvent(self,event,...) end
    end)
    hooksecurefunc("FriendsFrameDropDown_Initialize",appendGuildInvite)
    for index=1,(WHOS_TO_DISPLAY or 17) do
        local button=_G["WhoFrameButton"..index]
        if button then
            button:SetScript("OnClick",function(self,mouse)
                local row=self.kikitaRow
                if not row then return end
                if mouse=="LeftButton" then selectedName=row.name; UF.Refresh()
                else
                    contextRow=row
                    FriendsFrame_ShowDropdown(row.name,1)
                    contextRow=nil
                end
                PlaySound("igMainMenuOptionCheckBoxOn")
            end)
        end
    end
    for index=1,4 do
        local header=_G["WhoFrameColumnHeader"..index]
        if header and header.sortType then
            local key=header.sortType
            header:SetScript("OnClick",function()
                if sortKey==key then reverseSort=not reverseSort else sortKey=key; reverseSort=false end
                UF.Refresh()
            end)
        end
    end
    WhoFrameWhoButton:SetScript("OnClick",refreshClick)
    WhoFrameEditBox:SetMaxLetters(12)
    WhoFrameEditBox:SetScript("OnEnterPressed",function(self)
        self:ClearFocus()
        resetScroll()
        UF.StartScan(true)
    end)
    WhoFrameEditBox:SetScript("OnEnter",function(self)
        GameTooltip:SetOwner(self,"ANCHOR_RIGHT")
        GameTooltip:SetText("Поиск по имени")
        GameTooltip:AddLine("Введите часть имени или оставьте поле пустым. Enter запускает сбор с текущими фильтрами.",1,1,1,true)
        GameTooltip:Show()
    end)
    WhoFrameEditBox:SetScript("OnLeave",function() GameTooltip:Hide() end)
    WhoFrame:HookScript("OnShow",function()
        if UF.scan.status=="idle" and not UF.manualView then UF.StartScan() else UF.Refresh() end
    end)
    -- The native OnHide resets this flag. Keep short replies in WHO_LIST_UPDATE
    -- even when the player closes the panel during a background scan.
    UF.BuildSettings()
    UF.Refresh()
end

local events=KikitaUI.Frame("Frame")
events:RegisterEvent("PLAYER_LOGIN")
events:SetScript("OnEvent",install)
