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
local UI=KikitaUI
assert(UI and UI.apiVersion==1,"KikitaWoWUI API 1 required")
local function label(parent,text,x,y,font)
    local l=UI.Label(parent,text,nil,nil,font or "GameFontHighlight")
    l:SetPoint("TOPLEFT",x,y)
    l:SetJustifyH("LEFT")
    return l
end
local function button(parent,text,width,x,y,click,variant)
    local b=UI.Button(parent,{label=text,width=width,variant=variant,onClick=click})
    b:SetPoint("TOPLEFT",x,y)
    return b
end
local function zoneItems()
    local items={{value="",label="Все локации"}}
    local current=GetRealZoneText()
    if current and current~="" then items[#items+1]={value=current,label="Текущая: "..current} end
    for _,group in ipairs(UF.ZoneGroups()) do
        local children={}
        for _,zone in ipairs(group.zones) do children[#children+1]={value=zone,label=zone} end
        if #children>0 then items[#items+1]={label=group.name,children=children} end
    end
    if draft and draft.zone~="" then items[#items+1]={value=draft.zone,label="Выбрано: "..draft.zone} end
    return items
end
local function sync()
    window.factions:SetValue(draft.faction)
    window.guilds:SetValue(draft.guild)
    window.levels:SetValues(draft.minLevel,draft.maxLevel)
    window.zone:SetItems(zoneItems())
    window.zone:SetValue(draft.zone)
end
local function showFilterTooltip(self)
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
        showFilterTooltip(filterButton)
    end
end

function UF.UpdateBadge()
    if filterButton and filterButton.badge then
        filterButton.badge:SetCount(UF.Count(UF.current))
    end
end

local function saveGuild(value)
    if UF.current.guild==value then return end
    UF.current.guild=value
    KikitaWoWUsersFilterDB=UF.Copy(UF.current)
    if UF.UpdateBadge then UF.UpdateBadge() end
    UF.Refresh()
end
function UF.RefreshSettings()
    if window and window:IsShown() then
        draft=UF.Copy(UF.current)
        sync()
    end
end
function UF.OpenSettings()
    if not window then return end
    if window:IsShown() then UI.FocusDialog(window);return end
    draft=UF.Copy(UF.current)
    sync()
    window:Show();UI.FocusDialog(window)
end

function UF.BuildSettings()
    if window then return end
    draft=UF.Copy(UF.current)
    filterButton=UI.Button(WhoFrame,{label="Фильтры",width=94,iconTex="Interface\\AddOns\\"..addonName.."\\Media\\Filter",
        onClick=function() UF.OpenSettings() end})
    KikitaWoWUsersFilterButton=filterButton
    filterButton:SetPoint("TOPRIGHT",WhoFrame,"TOPRIGHT",-43,-45)
    filterButton.badge=UI.WithBadge(filterButton,1)
    filterButton:HookScript("OnEnter",showFilterTooltip)
    filterButton:HookScript("OnLeave",function() GameTooltip:Hide() end)
    UF.scanLabel=label(WhoFrame,"",80,-49,"GameFontHighlightSmall")
    UF.scanLabel:SetWidth(155);UF.scanLabel:SetHeight(14)
    local f=UI.Dialog("KikitaWoWUsersFilterWindow","Фильтры игроков",392,430,"Kikita WoW Who Filter — 0.3.0")
    window=f
    f:HookScript("OnHide",function() draft=nil end)
    label(f,"Фракция",16,-66)
    f.factions=UI.Segmented(f,{{"ALL","Все"},{"Alliance","Альянс"},{"Horde","Орда"}},draft.faction,
        function(value) if draft then draft.faction=value end end,360)
    f.factions:SetPoint("TOPLEFT",16,-85)
    f.levels=UI.RangeSlider(f,360,"Уровень",1,80,draft.minLevel,draft.maxLevel,
        function(low,high) if draft then draft.minLevel=low;draft.maxLevel=high end end)
    f.levels:SetPoint("TOPLEFT",16,-131)
    label(f,"Гильдия",16,-188)
    f.guilds=UI.Segmented(f,{{"ALL","Все"},{"YES","Есть"},{"NO","Нет"}},draft.guild,
        function(value) if draft then draft.guild=value;saveGuild(value) end end,360)
    f.guilds:SetPoint("TOPLEFT",16,-207)
    label(f,"Локация",16,-253)
    f.zone=UI.Dropdown(f,360,draft.zone,function(value) if draft then draft.zone=value end end,zoneItems())
    f.zone:SetPoint("TOPLEFT",16,-272)
    local hint=UI.Label(f,"Изменения фракции, уровня и локации требуют поиска.",11,"textMuted","GameFontHighlightSmall")
    hint:SetPoint("TOPLEFT",16,-312)
    local reset=UI.Button(f,{label="Сбросить",width=108,onClick=function()
        if not draft then return end
        draft=UF.Copy(UF.defaults);saveGuild(draft.guild);sync()
    end})
    reset:SetPoint("TOPLEFT",16,-330)
    local apply=UI.Button(f,{label="Применить",width=160,variant="primary",onClick=function()
        if draft then UF.Apply(draft);draft=UF.Copy(UF.current);sync() end
    end})
    apply:SetPoint("TOPRIGHT",-16,-330)
    local ex=UI.Button(f,{label="Экспорт",width=176,onClick=function() KikitaSettingsIO.OpenTransfer(false,"who-filter") end})
    ex:SetPoint("BOTTOMLEFT",16,12)
    local im=UI.Button(f,{label="Импорт",width=176,onClick=function() KikitaSettingsIO.OpenTransfer(true,"who-filter") end})
    im:SetPoint("BOTTOMRIGHT",-16,12)
    WhoFrame:HookScript("OnHide",function() f:Hide() end)
    SLASH_KIKITAUSERSFILTER1="/kiuf"
    SlashCmdList.KIKITAUSERSFILTER=UF.OpenSettings
    UF.UpdateBadge();UF.UpdateScanControls()
end
UI.RegisterView("who-filter",function()
    KikitaWoWUsersFilterDB=KikitaWoWUsersFilterDB or UF.Copy(UF.current)
    return KikitaWoWUsersFilterDB
end,function() return UI.CaptureDialog(window) end,function(state)
    UF.OpenSettings();UI.RestoreDialog(window,state)
end)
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
        UF.UpdateBadge();UF.Refresh();UF.RefreshSettings();return true
    end
    return {summary="Users Filter: фракция, уровень, гильдия и локация.",apply=function() return assign(normalized,normalized) end,
        rollback=function() return assign(old,saved) end}
end
KikitaAddonsRegistry["who-filter"]={addon=addonName,title="Kikita WoW Who Filter",description="Фильтры списка игроков и поиск на сервере",open=function() UF.OpenSettings() end,
    settingsVersion=1,exportSettings=UF.ExportSettings,prepareImport=UF.PrepareImport}
