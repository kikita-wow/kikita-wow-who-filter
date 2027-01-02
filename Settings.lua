local addonName, UF = ...
local L=UF.L

function UF.ExportSettings() return UF.Copy(UF.current) end

function UF.PrepareImport(data,schema)
    if schema~=1 then return nil,L("import.schema",tostring(schema)) end
    if type(data)~="table" then return nil,L("import.object") end
    for key,default in pairs(UF.defaults) do
        if data[key]~=nil and type(data[key])~=type(default) then return nil,L("import.type",key) end
    end
    if data.faction and data.faction~="ALL" and data.faction~="Alliance" and data.faction~="Horde" then return nil,L("import.faction") end
    if data.guild and data.guild~="ALL" and data.guild~="YES" and data.guild~="NO" then return nil,L("import.guild") end
    local maxLevel=UF.client.maxLevel
    for _,key in ipairs({"minLevel","maxLevel"}) do
        if data[key] and (data[key]<1 or data[key]>maxLevel or data[key]%1~=0) then return nil,L("import.level",maxLevel) end
    end
    if data.zone and (#data.zone>128 or data.zone:find('[%z\1-\31]')) then return nil,L("import.zone") end
    local normalized=UF.Normalize(data)
    if (data.minLevel or 1)>(data.maxLevel or maxLevel) then return nil,L("import.range") end
    local old=UF.Copy(UF.current)
    local saved=KikitaWoWUsersFilterDB and UF.Copy(KikitaWoWUsersFilterDB)
    local function assign(value,db)
        UF.current=UF.Copy(value);KikitaWoWUsersFilterDB=db and UF.Copy(db)
        if UF.SyncFilters then UF.SyncFilters() end
        UF.Refresh()
        return true
    end
    return {summary=L("import.summary"),apply=function() return assign(normalized,normalized) end,
        rollback=function() return assign(old,saved) end}
end

function UF.BuildSettings()
    SLASH_KIKITAUSERSFILTER1="/kiuf"
    SlashCmdList.KIKITAUSERSFILTER=function() if UF.Open then UF.Open() end end
    KikitaAddonsRegistry=KikitaAddonsRegistry or {}
    KikitaAddonsRegistry["who-filter"]={addon=addonName,title="Kikita WoW Who Filter",description=L("addon.description"),
        open=function() if UF.Open then UF.Open() end end,
        settingsVersion=1,exportSettings=UF.ExportSettings,prepareImport=UF.PrepareImport}
end
