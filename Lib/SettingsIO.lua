if KikitaSettingsIO and KikitaSettingsIO.apiVersion==1 and (KikitaSettingsIO.revision or 1)>=4 then return end
local H,J=KikitaSettingsIO or {},KikitaSettingsJSON
H.apiVersion=1;H.revision=4
KikitaSettingsIO=H
local function copy(value)
    if value==J.null then return value end
    if type(value)~="table" then return value end
    local result={};for k,v in pairs(value) do result[k]=copy(v) end;return result
end
local function snapshot(entry)
    local ok,data=pcall(entry.exportSettings)
    if not ok then return nil,tostring(data) end
    return J.Encode(data)
end
local voiceDefaults={key="ALT-CTRL-V",mic="",lang="ru",words="",autoSend=true,sounds=true}
local function voiceData()
    local state,saved=KikitaWoWVoice_State,KikitaWoWVoiceDB
    local source=saved and (saved.stamp or 0)>(state and state.stamp or 0) and saved or state
    local result={}
    for key,default in pairs(voiceDefaults) do
        local value=source and source[key]
        result[key]=value==nil and default or value
    end
    return result
end
function H.AttachVoice(entry)
    if not entry or entry.exportSettings then return end
    entry.settingsVersion=1
    entry.exportSettings=function()
        local data=voiceData()
        -- Device IDs are machine specific; mic selection is deliberately reset
        -- to the system default when settings move between computers.
        data.mic=nil
        return data
    end
    entry.prepareImport=function(data,schema)
        if schema~=1 then return nil,"Неподдерживаемая схема Voice: "..tostring(schema) end
        if type(data)~="table" or data==J.null then return nil,"Voice: ожидается объект настроек" end
        local normalized=copy(voiceDefaults)
        for key,default in pairs(voiceDefaults) do
            if key~="mic" and data[key]~=nil then
                if type(data[key])~=type(default) then return nil,"Voice: неверный тип "..key end
                normalized[key]=data[key]
            end
        end
        if normalized.lang~="ru" and normalized.lang~="en" and normalized.lang~="uk" then return nil,"Voice: неизвестный язык" end
        if #normalized.words>1500 or #normalized.key<1 or #normalized.key>64 or normalized.key:find('[%z\1-\31]') then return nil,"Voice: неверные слова или клавиша" end
        -- Keep this computer's microphone. It is not part of the portable export.
        normalized.mic=voiceData().mic
        local old=copy(KikitaWoWVoiceDB)
        return {summary="Voice: клавиша, язык, слова и параметры записи. Микрофон этого ПК сохраняется.",
            apply=function()
                KikitaWoWVoiceDB=copy(normalized)
                KikitaWoWVoiceDB.stamp=math.max(time(),(KikitaWoWVoice_State and KikitaWoWVoice_State.stamp or 0)+1,(old and old.stamp or 0)+1)
                KikitaWoWVoice.LoadSettings();return true
            end,
            rollback=function() KikitaWoWVoiceDB=copy(old);KikitaWoWVoice.LoadSettings();return true end}
    end
end
function H.List()
    KikitaAddonsRegistry=KikitaAddonsRegistry or {}
    if not KikitaAddonsRegistry["voice-input"] and KikitaWoWVoice and KikitaWoWVoice.OpenSettings then
        local folder=IsAddOnLoaded("KikitaWoWVoiceInput") and "KikitaWoWVoiceInput" or "KikitaWoWVoice"
        KikitaAddonsRegistry["voice-input"]={addon=folder,title="Kikita WoW Voice Input",description="Голосовой ввод в чат",open=KikitaWoWVoice.OpenSettings}
    end
    H.AttachVoice(KikitaAddonsRegistry["voice-input"])
    local list={}
    for id,module in pairs(KikitaAddonsRegistry) do
        if module.addon and IsAddOnLoaded(module.addon) then
            list[#list+1]={id=id,title=module.title or id,version=GetAddOnMetadata(module.addon,"Version") or ""}
        end
    end
    table.sort(list,function(a,b)return a.id<b.id end)
    return list
end
function H.Export(id)
    local addons={}
    for _,entry in ipairs(H.List()) do
        if not id or entry.id==id then
            local module=KikitaAddonsRegistry[entry.id]
            if not module.exportSettings or not module.settingsVersion then return nil,"У "..entry.title.." нет поддержки экспорта" end
            local ok,data=pcall(module.exportSettings)
            if not ok then return nil,entry.title..": "..tostring(data) end
            addons[entry.id]={settingsVersion=module.settingsVersion,addonVersion=entry.version,data=data}
        end
    end
    if not next(addons) then return nil,"Нет установленных аддонов для экспорта" end
    return J.Encode({format="kikita-settings",formatVersion=1,addons=addons})
end
function H.Prepare(text,onlyId)
    local value,errorText=J.Decode(text)
    if not value then return nil,errorText end
    if type(value)~="table" or value.format~="kikita-settings" or value.formatVersion~=1 or type(value.addons)~="table" or value.addons==J.null then return nil,"Неизвестный формат или версия экспорта Kikita" end
    for old,new in pairs({voice="voice-input",users="who-filter",sort="bag-sort"}) do
        if value.addons[old] then
            if value.addons[new] then return nil,"Повторяющийся идентификатор аддона: "..new end
            value.addons[new]=value.addons[old];value.addons[old]=nil
        end
    end
    H.List()
    local plans,summary,skipped={}, {}, {}
    local ids={};for id in pairs(value.addons) do
        if type(id)~="string" or #id>64 then return nil,"Неверный идентификатор аддона" end
        ids[#ids+1]=id
    end;table.sort(ids)
    for _,id in ipairs(ids) do
        local entry=KikitaAddonsRegistry[id]
        local record=value.addons[id]
        if (not onlyId or onlyId==id) and entry and IsAddOnLoaded(entry.addon) then
            if type(record)~="table" or record==J.null or type(record.settingsVersion)~="number" or record.settingsVersion<1 or record.settingsVersion%1~=0 or type(record.data)~="table" or record.data==J.null then return nil,"Неверная запись настроек: "..id end
            if not entry.prepareImport or not entry.exportSettings then return nil,id..": импорт не поддерживается" end
            local ok,plan,reason=pcall(entry.prepareImport,copy(record.data),record.settingsVersion)
            if not ok then return nil,id..": "..tostring(plan) end
            if not plan then return nil,id..": "..tostring(reason) end
            if type(plan)~="table" or type(plan.apply)~="function" or type(plan.rollback)~="function" then return nil,id..": неверный план импорта" end
            -- Older Voice installations also need ReloadUI to flush SavedVariables
            -- for the desktop companion to read the imported preferences.
            if id=="voice-input" then plan.requiresReload=true end
            local exported,exportError=snapshot(entry)
            if not exported then return nil,id..": "..tostring(exportError) end
            plan.before=exported;plan.entry=entry
            plans[#plans+1]=plan;summary[#summary+1]=plan.summary or entry.title
        elseif not onlyId then skipped[#skipped+1]=id end
    end
    if #plans==0 then return nil,"В экспорте нет настроек установленных аддонов" end
    if #skipped>0 then table.insert(summary,1,"Не установлены, будут пропущены: "..table.concat(skipped,", ")) end
    return {plans=plans,summary=table.concat(summary,"\n"),source=text}
end
function H.Commit(batch)
    if InCombatLockdown() then return nil,"Импорт недоступен в бою" end
    for _,plan in ipairs(batch.plans) do
        local current,errorText=snapshot(plan.entry)
        if not current then return nil,"Не удалось проверить настройки: "..tostring(errorText) end
        if current~=plan.before then return nil,"Настройки изменились после проверки. Проверьте импорт заново." end
    end
    local applied={}
    for _,plan in ipairs(batch.plans) do
        applied[#applied+1]=plan
        local ok,result,reason=pcall(plan.apply)
        if not ok or not result then
            local errors={}
            for i=#applied,1,-1 do
                local rolled,restored,rollbackError=pcall(applied[i].rollback)
                if not rolled or not restored then errors[#errors+1]=tostring(rollbackError or restored) end
            end
            return nil,"Импорт отменён: "..tostring(reason or result)..(#errors>0 and (". Ошибка отката: "..table.concat(errors,"; ")) or ". Прежние настройки восстановлены.")
        end
    end
    return true
end

function H.OpenTransfer(importing,onlyId)
    return KikitaUI.OpenTransferWindow(importing,onlyId)
end
