local _, UF = ...

-- Everything specific to the supported client (wotlk-335a) lives here.
UF.client = {
    maxLevel = 80,
    -- Seconds between WHO queries. Measured on 2027-01-02: 50 of 50 answered
    -- at 5 s and more, 4 of 12 lost below it.
    whoInterval = 5,
    nameLength = 12,
    -- Safety limits of one collection.
    queryLimit = 5000,
    nameDepth = 12,
    classMinLevel = { DEATHKNIGHT = 55 },
    -- Same order as the race names in Locales.
    races = {
        { faction="Alliance", classes="WARRIOR PALADIN ROGUE PRIEST DEATHKNIGHT MAGE WARLOCK" }, -- Human
        { faction="Alliance", classes="WARRIOR PALADIN HUNTER ROGUE PRIEST DEATHKNIGHT" }, -- Dwarf
        { faction="Alliance", classes="WARRIOR HUNTER ROGUE PRIEST DEATHKNIGHT DRUID" }, -- Night Elf
        { faction="Alliance", classes="WARRIOR ROGUE DEATHKNIGHT MAGE WARLOCK" }, -- Gnome
        { faction="Alliance", classes="WARRIOR PALADIN HUNTER PRIEST DEATHKNIGHT SHAMAN MAGE" }, -- Draenei
        { faction="Horde", classes="WARRIOR HUNTER ROGUE DEATHKNIGHT SHAMAN WARLOCK" }, -- Orc
        { faction="Horde", classes="WARRIOR ROGUE PRIEST DEATHKNIGHT MAGE WARLOCK" }, -- Undead
        { faction="Horde", classes="WARRIOR HUNTER DEATHKNIGHT SHAMAN DRUID" }, -- Tauren
        { faction="Horde", classes="WARRIOR HUNTER ROGUE PRIEST DEATHKNIGHT SHAMAN MAGE" }, -- Troll
        { faction="Horde", classes="PALADIN HUNTER ROGUE PRIEST DEATHKNIGHT MAGE WARLOCK" }, -- Blood Elf
    },
}
