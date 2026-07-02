-- UnitData.lua - Unit definitions and configuration for Deathrace2
-- Centralizes all unit spawning data that was previously duplicated across rounds.

UnitData = {}

--- Unit category definitions with their spawn configurations.
-- Each entry: { unitType, count, picType, triggerType, ownerFaction, spawnPos, scatterRange }
UnitData.Categories = {
    -- ALLIES TIER 1
    medi = {
        unitType = "medi", count = 2, picType = "medipic",
        triggerType = "meditrigger", faction = "allies",
        spawnPos = nil, scatterRange = {17, 8},
    },
    civ = {
        unitType = "civ", count = 2, picType = "civpic",
        triggerType = "civtrigger", faction = "allies",
        spawnPos = nil, scatterRange = {17, 8},
    },
    jeep = {
        unitType = "jeep", count = 2, picType = "jeeppic",
        triggerType = "jeeptrigger", faction = "allies",
        spawnPos = nil, scatterRange = {17, 8},
    },
    tnk1 = {
        unitType = "1tnk", count = 2, picType = "1tnkpic",
        triggerType = "1tnktrigger", faction = "allies",
        spawnPos = nil, scatterRange = {17, 8},
    },
    -- SOVIET TIER 1
    e4 = {
        unitType = "e4", count = 2, picType = "e4pic",
        triggerType = "e4trigger", faction = "soviet",
        spawnPos = nil, scatterRange = {17, 8},
    },
    dog = {
        unitType = "dog", count = 2, picType = "dogpic",
        triggerType = "dogtrigger", faction = "soviet",
        spawnPos = nil, scatterRange = {17, 8},
    },
    apc = {
        unitType = "apc", count = 2, picType = "apcpic",
        triggerType = "apctrigger", faction = "soviet",
        spawnPos = nil, scatterRange = {17, 8},
    },
    ftrk = {
        unitType = "ftrk", count = 2, picType = "ftrkpic",
        triggerType = "ftrktrigger", faction = "soviet",
        spawnPos = nil, scatterRange = {17, 8},
    },
    -- ALLIES TIER 2
    tnk2 = {
        unitType = "2tnk", count = 4, picType = "2tnkpic",
        triggerType = "2tnktrigger", faction = "allies",
        spawnPos = nil, scatterRange = {17, 8}, recursive = true,
    },
    arty = {
        unitType = "arty", count = 5, picType = "artypic",
        triggerType = "artytrigger", faction = "allies",
        spawnPos = nil, scatterRange = {17, 8}, recursive = true,
    },
    mech = {
        unitType = "mech", count = 9, picType = "mechpic",
        triggerType = "mechtrigger", faction = "allies",
        spawnPos = nil, scatterRange = {17, 8}, extraActors = {
            { type = "mrj", count = 2 },
            { type = "mnly", count = 2, tags = {"crushingunit"} },
        },
    },
    hind = {
        unitType = "hind", count = 3, picType = "hindpic",
        triggerType = "hindtrigger", faction = "allies",
        spawnPos = nil, scatterRange = {17, 8}, recursive = true,
        requiresPad = true,
    },
    -- SOVIET TIER 2
    tnk3 = {
        unitType = "3tnk", count = 4, picType = "3tnkpic",
        triggerType = "3tnktrigger", faction = "soviet",
        spawnPos = nil, scatterRange = {17, 8}, recursive = true,
    },
    v2rl = {
        unitType = "v2rl", count = 5, picType = "v2rlpic",
        triggerType = "v2rltrigger", faction = "soviet",
        spawnPos = nil, scatterRange = {17, 8}, recursive = true,
    },
    e2 = {
        unitType = "e2", count = 9, picType = "e2pic",
        triggerType = "e2trigger", faction = "soviet",
        spawnPos = nil, scatterRange = {17, 8}, extraActors = {
            { type = "hijacker", count = 2 },
            { type = "mnly", count = 2, tags = {"crushingunit"} },
        },
    },
    yak = {
        unitType = "yak", count = 3, picType = "yakpic",
        triggerType = "yaktrigger", faction = "soviet",
        spawnPos = nil, scatterRange = {17, 8}, recursive = true,
        requiresPad = true,
    },
    -- GERMANY
    e7 = {
        unitType = "e7", count = 1, picType = "e7pic",
        triggerType = "e7trigger", faction = "germany",
        spawnPos = nil, scatterRange = {17, 8}, extraActors = {
            { type = "tran", count = 1 },
        },
    },
    heli = {
        unitType = "heli", count = 2, picType = "helipic",
        triggerType = "helitrigger", faction = "germany",
        spawnPos = nil, scatterRange = {17, 8}, recursive = true,
        requiresPad = true,
    },
    ctnk = {
        unitType = "ctnk", count = 4, picType = "ctnkpic",
        triggerType = "ctnktrigger", faction = "germany",
        spawnPos = nil, scatterRange = {17, 8}, recursive = true,
    },
    pdox = {
        unitType = "fastpdox", count = 1, picType = "warppic",
        triggerType = nil, faction = "germany",
        spawnPos = nil, scatterRange = {17, 8},
    },
    -- FRANCE
    mgg = {
        unitType = "mgg", count = 2, picType = "mggpic",
        triggerType = "gaptrigger", faction = "france",
        spawnPos = nil, scatterRange = {17, 8},
    },
    mslo = {
        unitType = "mslo", count = 1, picType = "mslopic",
        triggerType = nil, faction = "france",
        spawnPos = nil, scatterRange = {17, 8},
    },
}

--- Get spawn configuration for a player index and unit category.
-- @param playerIndex 1-4
-- @param category Key in UnitData.Categories
-- @return { basePos, owner } spawn config
function UnitData.GetSpawnConfig(playerIndex, category)
    local spawnZones = {
        { base = CPos.New(3, 3),   owner = Player.GetPlayer("germany") },  -- M0
        { base = CPos.New(3, 46),  owner = Player.GetPlayer("england") },  -- M1
        { base = CPos.New(37, 3),  owner = Player.GetPlayer("russia") },   -- M2
        { base = CPos.New(37, 46), owner = Player.GetPlayer("ukraine") },  -- M3
    }
    return spawnZones[playerIndex]
end

--- Tier definitions per round.
UnitData.RoundTiers = {
    [1] = { -- Round 1: Basic units only
        allies = {"medi", "civ", "jeep", "tnk1"},
        soviet = {"e4", "dog", "apc", "ftrk"},
    },
    [2] = { -- Round 2: Adds tier 2
        allies = {"tnk2", "arty", "mech", "hind"},
        soviet = {"tnk3", "v2rl", "e2", "yak"},
        germany = {"e7", "heli", "ctnk", "pdox"},
    },
    [3] = { -- Round 3: Adds special units
        allies = {"tnk2", "arty", "mech", "hind"},
        soviet = {"tnk3", "v2rl", "e2", "yak"},
        france = {"e7", "heli", "mgg", "mslo"},
    },
}

--- Get available unit categories for a given round and faction.
function UnitData.GetCategoriesForRound(round, faction)
    local tiers = UnitData.RoundTiers[round]
    if not tiers then return {} end
    return tiers[faction] or {}
end

return UnitData
