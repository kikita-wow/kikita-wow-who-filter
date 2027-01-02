-- Kikita localisation, API 1. Keep identical in every addon's Lib.
-- One versioned global; each addon keeps its own set in its private namespace.
if KikitaLocale and KikitaLocale.apiVersion==1 and (KikitaLocale.revision or 1)>=1 then return end
local K=KikitaLocale or {}
K.apiVersion=1;K.revision=1
KikitaLocale=K

-- L(key, ...) picks the GetLocale() language, then English, then the key itself.
-- A table value holds plural forms; the first argument is the number.
function K.New()
    local languages={}
    local set={languages=languages}
    -- An older copy of the same strings may load later: it only fills gaps.
    function set.Add(locale,strings,plural,revision)
        local language=languages[locale] or {strings={},revision=0}
        languages[locale]=language
        revision=revision or 1
        local newer=revision>=language.revision
        for key,value in pairs(strings) do
            if newer or language.strings[key]==nil then language.strings[key]=value end
        end
        if newer then language.revision=revision;language.plural=plural or language.plural end
    end
    return setmetatable(set,{__call=function(_,key,...)
        local language=languages[GetLocale()]
        local value=language and language.strings[key]
        if value==nil then
            language=languages.enUS
            value=language and language.strings[key]
        end
        if value==nil then return key end
        if type(value)=="table" then value=value[language.plural(math.abs((...)))] or value[#value] end
        if select("#",...)==0 then return value end
        return string.format(value,...)
    end})
end
-- Strings of the shared files (UI, Json, SettingsIO, TransferUI).
K.Shared=K.Shared or K.New()
