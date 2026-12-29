local addonName, UF = ...
local window, draft, filterButton
local widgets = 0

-- Keep the catalog in this existing file: some 3.3.5 clients don't discover a
-- newly added Lua file until a full restart, even after reloading the TOC.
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
    for first=1,#extras,18 do
        local zones={}
        for index=first,math.min(first+17,#extras) do zones[#zones+1]=extras[index] end
        local title="Другие локации"
        if #extras>18 then title=title.." ("..math.ceil(first/18)..")" end
        groups[#groups+1]={name=title,zones=zones}
    end
    return groups
end
local function widgetName()
    widgets = widgets + 1
    return "KikitaWoWUsersFilterWidget" .. widgets
end

-- Same Blizzard textures, fonts, geometry and widgets as Kikita WoW Voice Input.
local function label(parent, text, x, y, font)
    local s = parent:CreateFontString(nil, "ARTWORK", font or "GameFontNormal")
    s:SetPoint("TOPLEFT", x, y)
    s:SetJustifyH("LEFT")
    s:SetText(text)
    return s
end

local function button(parent, text, width, x, y)
    local b = CreateFrame("Button", widgetName(), parent, "UIPanelButtonTemplate")
    b:SetWidth(width)
    b:SetHeight(24)
    b:SetPoint("TOPLEFT", x, y)
    b:SetText(text)
    return b
end

local function radio(parent, text, x, y, width, onClick)
    local b = CreateFrame("CheckButton", widgetName(), parent, "UIRadioButtonTemplate")
    b:SetWidth(20)
    b:SetHeight(20)
    b:SetPoint("TOPLEFT", x, y)
    b.label = b:CreateFontString(nil, "ARTWORK", "GameFontHighlight")
    b.label:SetPoint("LEFT", b, "RIGHT", 4, 0)
    b.label:SetWidth(width)
    b.label:SetHeight(14)
    b.label:SetJustifyH("LEFT")
    b.label:SetText(text)
    b:SetHitRectInsets(0, -width, 0, 0)
    b:SetScript("OnClick", onClick)
    return b
end

local function levelBox(parent, x, y)
    local box = CreateFrame("EditBox", widgetName(), parent, "InputBoxTemplate")
    box:SetWidth(60)
    box:SetHeight(24)
    box:SetPoint("TOPLEFT", x, y)
    box:SetAutoFocus(false)
    box:SetNumeric(true)
    box:SetMaxLetters(2)
    box:SetScript("OnEscapePressed", function(self) self:ClearFocus(); window:Hide() end)
    return box
end

local function sync()
    for _, r in ipairs(window.factions) do r:SetChecked(r.value == draft.faction) end
    for _, r in ipairs(window.guilds) do r:SetChecked(r.value == draft.guild) end
    window.minLevel:SetText(tostring(draft.minLevel))
    window.maxLevel:SetText(tostring(draft.maxLevel))
    UIDropDownMenu_SetText(window.zone,draft.zone~="" and draft.zone or "Все локации")
end

function UF.UpdateScanControls()
    local scan = UF.scan
    if WhoFrameWhoButton then WhoFrameWhoButton:SetText(UF.manualView and "К сбору" or (scan.status == "running" and "Стоп" or "Обновить")) end
    if not UF.scanLabel then return end
    local text
    if UF.manualView then text="Ручной /who"
    elseif scan.status == "running" then text = "Сбор: " .. scan.queries .. " запросов"
    elseif scan.status == "complete" then text = "Готово: " .. scan.queries .. " запросов"
    elseif scan.status == "idle" then text = ""
    else text = "Неполный: " .. scan.queries .. " запросов" end
    UF.scanLabel:SetText(text)
    UF.scanLabel:SetTextColor(scan.status == "partial" and 1 or 0.8,scan.status == "partial" and 0.5 or 0.8,0.6)
    -- A tooltip stays visible while the mouse rests on the button. Refresh it
    -- on state changes, without reopening hidden or unrelated tooltips.
    if filterButton and GameTooltip and GameTooltip:IsShown() and GameTooltip:GetOwner()==filterButton then
        filterButton:GetScript("OnEnter")(filterButton)
    end
end

function UF.UpdateBadge()
    if not filterButton then return end
    local count = UF.Count(UF.current)
    filterButton.badge.text:SetText(count)
    if count > 0 then filterButton.badge:Show() else filterButton.badge:Hide() end
end

function UF.OpenSettings()
    draft = UF.Copy(UF.current)
    sync()
    window:Show()
    window:Raise()
end

function UF.BuildSettings()
    draft=UF.Copy(UF.current)
    -- The small blank strip below the Who title, above the column headers.
    filterButton = CreateFrame("Button", "KikitaWoWUsersFilterButton", WhoFrame, "UIPanelButtonTemplate")
    filterButton:SetWidth(94)
    filterButton:SetHeight(22)
    filterButton:SetPoint("TOPRIGHT", WhoFrame, "TOPRIGHT", -43, -45)
    filterButton:SetText("Фильтры")
    filterButton:GetFontString():SetPoint("CENTER", 8, 0)
    local icon = filterButton:CreateTexture(nil, "ARTWORK")
    icon:SetTexture("Interface\\AddOns\\" .. addonName .. "\\Media\\Filter")
    icon:SetWidth(16)
    icon:SetHeight(16)
    icon:SetPoint("LEFT", 7, 0)
    local badge = CreateFrame("Frame", nil, filterButton)
    badge:SetWidth(18)
    badge:SetHeight(18)
    badge:SetPoint("TOPRIGHT", 6, 6)
    badge:SetFrameLevel(filterButton:GetFrameLevel() + 3)
    local background = badge:CreateTexture(nil, "BACKGROUND")
    background:SetAllPoints(badge)
    background:SetTexture("Interface\\AddOns\\" .. addonName .. "\\Media\\Badge")
    badge.text = badge:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall")
    badge.text:SetPoint("CENTER", 0, 0)
    badge.text:SetTextColor(0.15, 0.08, 0.02)
    filterButton.badge = badge
    filterButton:SetScript("OnClick", function()
        if window:IsShown() then window:Hide() else UF.OpenSettings() end
    end)
    filterButton:SetScript("OnEnter", function(self)
        GameTooltip:SetOwner(self, "ANCHOR_RIGHT")
        GameTooltip:SetText("Фильтры игроков")
        GameTooltip:AddLine("Активно: " .. UF.Count(UF.current) .. " из 4", 1, 1, 1)
        GameTooltip:AddLine("Поиск на сервере, результаты нескольких запросов объединяются.", 0.8, 0.8, 0.8, true)
        local scope=UF.scan.scope or UF.current
        local faction=({ALL="Все фракции",Alliance="Альянс",Horde="Орда"})[scope.faction]
        GameTooltip:AddLine(string.format("%s, уровни %d–%d",faction,scope.minLevel,scope.maxLevel),1,1,1,true)
        GameTooltip:AddLine("Локация: "..(scope.zone~="" and scope.zone or "все"),1,1,1,true)
        GameTooltip:AddLine("Гильдия: "..({ALL="любая",YES="есть",NO="нет"})[UF.current.guild],1,1,1,true)
        GameTooltip:AddLine("Отправлено запросов: "..UF.scan.queries,1,1,1)
        local metrics=UF.Who.Stats()
        GameTooltip:AddLine(string.format("Интервал: %.1f с; повторов: %d",metrics.interval,metrics.retries),1,1,1,true)
        GameTooltip:AddLine("Ответов из кэша: "..(UF.scan.cacheHits or 0),1,1,1)
        if UF.scan.status == "running" then
            GameTooltip:AddLine("Получено ответов: " .. UF.scan.done .. "; в очереди: " .. #UF.scan.queue,1,1,1,true)
        elseif UF.scan.reason then GameTooltip:AddLine(UF.scan.reason,1,0.6,0.3,true) end
        GameTooltip:Show()
    end)
    filterButton:SetScript("OnLeave", function() GameTooltip:Hide() end)
    UF.scanLabel = label(WhoFrame,"",80,-49,"GameFontHighlightSmall")
    UF.scanLabel:SetWidth(155)
    UF.scanLabel:SetHeight(14)

    local f = CreateFrame("Frame", "KikitaWoWUsersFilterWindow", UIParent)
    window = f
    f:Hide()
    f:SetWidth(400)
    f:SetHeight(450)
    f:SetPoint("CENTER")
    f:SetFrameStrata("DIALOG")
    f:SetToplevel(true)
    f:SetBackdrop({
        bgFile = "Interface\\DialogFrame\\UI-DialogBox-Background",
        edgeFile = "Interface\\DialogFrame\\UI-DialogBox-Border",
        tile = true, tileSize = 32, edgeSize = 32,
        insets = { left = 11, right = 12, top = 12, bottom = 11 },
    })
    f:EnableMouse(true)
    f:SetMovable(true)
    f:SetClampedToScreen(true)
    f:RegisterForDrag("LeftButton")
    f:SetScript("OnDragStart", f.StartMoving)
    f:SetScript("OnDragStop", f.StopMovingOrSizing)
    f:SetScript("OnHide", function()
        f.minLevel:ClearFocus()
        f.maxLevel:ClearFocus()
        CloseDropDownMenus()
    end)
    tinsert(UISpecialFrames, "KikitaWoWUsersFilterWindow")
    local close = CreateFrame("Button", widgetName(), f, "UIPanelCloseButton")
    close:SetPoint("TOPRIGHT", -6, -6)
    label(f, "Фильтры игроков", 22, -20, "GameFontNormalLarge")
    label(f, "Kikita WoW Who Filter", 22, -43, "GameFontHighlightSmall")
    label(f, "Фракция", 22, -70)
    f.factions = {}
    for index, option in ipairs({ { "ALL", "Все" }, { "Alliance", "Альянс" }, { "Horde", "Орда" } }) do
        local value = option[1]
        local r = radio(f, option[2], 22 + (index - 1) * 118, -90, 85, function()
            draft.faction = value
            sync()
        end)
        r.value = value
        f.factions[#f.factions + 1] = r
    end
    label(f, "Уровень", 22, -126)
    label(f, "От", 22, -154, "GameFontHighlight")
    f.minLevel = levelBox(f, 50, -148)
    label(f, "до", 130, -154, "GameFontHighlight")
    f.maxLevel = levelBox(f, 160, -148)
    label(f, "1–80", 240, -154, "GameFontHighlightSmall")
    -- Keep edits in the draft so changing a radio never discards typed levels.
    f.minLevel:SetScript("OnTextChanged", function(self) if draft then draft.minLevel = self:GetText() end end)
    f.maxLevel:SetScript("OnTextChanged", function(self) if draft then draft.maxLevel = self:GetText() end end)
    f.minLevel:SetScript("OnTabPressed", function(self) self:ClearFocus(); f.maxLevel:SetFocus() end)
    f.maxLevel:SetScript("OnTabPressed", function(self) self:ClearFocus(); f.minLevel:SetFocus() end)
    label(f, "Гильдия", 22, -190)
    f.guilds = {}
    for index, option in ipairs({ { "ALL", "Все" }, { "YES", "Есть" }, { "NO", "Нет" } }) do
        local value = option[1]
        local r = radio(f, option[2], 22 + (index - 1) * 118, -210, 85, function()
            draft.guild = value
            sync()
        end)
        r.value = value
        f.guilds[#f.guilds + 1] = r
    end
    label(f,"Локация",22,-246)
    f.zone = CreateFrame("Frame",widgetName(),f,"UIDropDownMenuTemplate")
    f.zone:SetPoint("TOPLEFT",6,-263)
    UIDropDownMenu_SetWidth(f.zone,322)
    UIDropDownMenu_JustifyText(f.zone,"LEFT")
    local function chooseZone(zone)
        draft.zone=zone
        sync()
        CloseDropDownMenus()
    end
    UIDropDownMenu_Initialize(f.zone,function(_,level,menuList)
        level=level or 1
        local function item(text,zone)
            local info=UIDropDownMenu_CreateInfo()
            info.text=text
            info.checked=draft.zone==zone
            info.func=function() chooseZone(zone) end
            UIDropDownMenu_AddButton(info,level)
        end
        if level==1 then
            item("Все локации","")
            local current=GetRealZoneText()
            if current and current~="" then item("Текущая: "..current,current) end
            for _,group in ipairs(UF.ZoneGroups()) do
                local info=UIDropDownMenu_CreateInfo()
                info.text=group.name
                info.hasArrow=true
                info.notCheckable=true
                info.value=group
                info.menuList=group.zones
                UIDropDownMenu_AddButton(info,level)
            end
            if draft.zone~="" then item("Выбрано: "..draft.zone,draft.zone) end
        elseif level==2 then
            local selected=menuList or UIDROPDOWNMENU_MENU_VALUE
            local zones=selected and (selected.zones or selected) or {}
            for _,zone in ipairs(zones) do item(zone,zone) end
        end
    end)
    local hint = label(f, "Выберите локацию или «Все локации». Поиск на сервере.\nСбор большой выборки занимает время.", 22, -310, "GameFontHighlightSmall")
    hint:SetWidth(356)
    hint:SetHeight(32)
    local reset = button(f, "Сбросить", 108, 22, -368)
    reset:SetScript("OnClick", function()
        UF.Apply(UF.defaults)
        draft = UF.Copy(UF.current)
        sync()
    end)
    local cancel = button(f, "Отмена", 108, 146, -368)
    cancel:SetScript("OnClick", function() f:Hide() end)
    local apply = button(f, "Применить", 108, 270, -368)
    local function commit()
        UF.Apply(draft)
        f:Hide()
    end
    apply:SetScript("OnClick", commit)
    f.minLevel:SetScript("OnEnterPressed", commit)
    f.maxLevel:SetScript("OnEnterPressed", commit)
    button(f,"Экспорт",108,22,-406):SetScript("OnClick",function() KikitaSettingsIO.OpenTransfer(false,"who-filter") end)
    button(f,"Импорт",108,146,-406):SetScript("OnClick",function() KikitaSettingsIO.OpenTransfer(true,"who-filter") end)
    WhoFrame:HookScript("OnHide", function() f:Hide() end)
    SLASH_KIKITAUSERSFILTER1 = "/kiuf"
    SlashCmdList.KIKITAUSERSFILTER = UF.OpenSettings
    UF.UpdateBadge()
    UF.UpdateScanControls()
end

KikitaAddonsRegistry=KikitaAddonsRegistry or {}
function UF.ExportSettings() return UF.Copy(UF.current) end
function UF.PrepareImport(data,schema)
    if schema~=1 then return nil,"Неподдерживаемая схема Users Filter: "..tostring(schema) end
    if type(data)~="table" then return nil,"Ожидается объект фильтров" end
    for key,default in pairs(UF.defaults) do
        if data[key]~=nil and type(data[key])~=type(default) then return nil,"Неверный тип фильтра: "..key end
    end
    if data.faction and data.faction~="ALL" and data.faction~="Alliance" and data.faction~="Horde" then return nil,"Неизвестная фракция" end
    if data.guild and data.guild~="ALL" and data.guild~="YES" and data.guild~="NO" then return nil,"Неизвестный фильтр гильдии" end
    for _,key in ipairs({"minLevel","maxLevel"}) do
        if data[key] and (data[key]<1 or data[key]>80 or data[key]%1~=0) then return nil,"Уровень должен быть целым числом от 1 до 80" end
    end
    if data.zone and (#data.zone>128 or data.zone:find('[%z\1-\31]')) then return nil,"Неверная локация" end
    local normalized=UF.Normalize(data)
    if (data.minLevel or 1)>(data.maxLevel or 80) then return nil,"Минимальный уровень больше максимального" end
    local old=UF.Copy(UF.current)
    local saved=KikitaWoWUsersFilterDB and UF.Copy(KikitaWoWUsersFilterDB)
    local function assign(value,db)
        UF.current=UF.Copy(value);KikitaWoWUsersFilterDB=db and UF.Copy(db)
        UF.UpdateBadge();UF.Refresh();return true
    end
    return {summary="Users Filter: фракция, уровень, гильдия и локация.",apply=function() return assign(normalized,normalized) end,
        rollback=function() return assign(old,saved) end}
end
KikitaAddonsRegistry["who-filter"]={addon=addonName,title="Kikita WoW Who Filter",description="Фильтры списка игроков и поиск на сервере",open=function() UF.OpenSettings() end,
    settingsVersion=1,exportSettings=UF.ExportSettings,prepareImport=UF.PrepareImport}
