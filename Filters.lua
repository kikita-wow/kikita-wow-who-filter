local _, UF = ...

local lowerLetters = {}
local asciiLower = {}
for code=65,90 do asciiLower[string.char(code)]=string.char(code+32) end
local upper = "АБВГДЕЁЖЗИЙКЛМНОПРСТУФХЦЧШЩЪЫЬЭЮЯ"
local lower = "абвгдеёжзийклмнопрстуфхцчшщъыьэюя"
for index=1,#upper,2 do lowerLetters[upper:sub(index,index+1)] = lower:sub(index,index+1) end
function UF.Lower(text)
    -- string.lower uses the Windows C locale in Lua 5.1 and can corrupt UTF-8
    -- bytes on a Russian Windows installation. Fold only explicit alphabets.
    return (tostring(text or ""):gsub("[A-Z]",asciiLower):gsub("[\208\209][\128-\191]",lowerLetters))
end

UF.defaults = { faction = "ALL", guild = "ALL", minLevel = 1, maxLevel = 80, zone = "" }

function UF.Copy(source)
    local result = {}
    for key, value in pairs(UF.defaults) do
        result[key] = source and source[key] or value
    end
    return result
end

function UF.Normalize(source)
    local result = UF.Copy(source)
    if result.faction ~= "Alliance" and result.faction ~= "Horde" then result.faction = "ALL" end
    if result.guild ~= "YES" and result.guild ~= "NO" then result.guild = "ALL" end
    result.zone = tostring(result.zone):gsub('["\r\n]', ''):match('^%s*(.-)%s*$')
    result.minLevel = math.max(1, math.min(80, math.floor(tonumber(result.minLevel) or 1)))
    result.maxLevel = math.max(1, math.min(80, math.floor(tonumber(result.maxLevel) or 80)))
    if result.minLevel > result.maxLevel then
        result.minLevel, result.maxLevel = result.maxLevel, result.minLevel
    end
    return result
end

function UF.Count(filters)
    local count = 0
    if filters.faction ~= "ALL" then count = count + 1 end
    if filters.guild ~= "ALL" then count = count + 1 end
    if filters.minLevel ~= 1 or filters.maxLevel ~= 80 then count = count + 1 end
    if filters.zone and filters.zone ~= "" then count = count + 1 end
    return count
end

-- GetWhoInfo in 3.3.5a returns a localized race, not a faction or race ID.
-- Cover both client languages in use on Circle, including feminine race names.
local races = {
    Alliance = {
        "Human", "Dwarf", "Night Elf", "Gnome", "Draenei",
        "Человек", "Дворф", "Дворфийка", "Ночной эльф", "Ночная эльфийка",
        "Гном", "Гномка", "Дреней", "Дренейка",
    },
    Horde = {
        "Orc", "Undead", "Scourge", "Tauren", "Troll", "Blood Elf",
        "Орк", "Орчиха", "Нежить", "Таурен", "Тауренка", "Тролль", "Троллиха",
        "Эльф крови", "Эльфийка крови",
    },
}
local factionByRace = {}
for faction, names in pairs(races) do
    for _, race in ipairs(names) do factionByRace[race] = faction end
end

function UF.Faction(race)
    return factionByRace[race]
end

function UF.Matches(filters, row)
    if not row.name then return false end
    if filters.faction ~= "ALL" and UF.Faction(row.race) ~= filters.faction then return false end
    local level = tonumber(row.level)
    if not level or level < filters.minLevel or level > filters.maxLevel then return false end
    local hasGuild = row.guild and row.guild:find("%S") ~= nil
    if filters.guild == "YES" and not hasGuild then return false end
    if filters.guild == "NO" and hasGuild then return false end
    return true
end
