-- Basics.lua - Main orchestrator for Deathrace2
-- Refactored: uses lib/ classes where possible while maintaining engine compatibility.
-- Entry point: WorldLoaded() is called by the game engine.

-- ============================================================================
-- Global State
-- ============================================================================
Round = 1
NoBattle = false
AllPlayers = {}

-- Player references (engine compatibility)
Multi0 = nil; Multi1 = nil; Multi2 = nil; Multi3 = nil
France = nil; Germany = nil; England = nil; Russia = nil; Ukraine = nil
Creeps = nil; Golden = nil

-- Objectives (engine compatibility)
WinGameP1 = nil; WinGameP2 = nil; WinGameP3 = nil; WinGameP4 = nil

-- Flag state
Team1ownsFlag1 = false; Team2ownsFlag1 = false
Team1ownsFlag2 = false; Team2ownsFlag2 = false
Team1ownsFlag3 = false; Team2ownsFlag3 = false
Team1ownsFlag4 = false; Team2ownsFlag4 = false
Team1ownsallFlags = false; Team2ownsallFlags = false

-- Counters for recursive map-building
countH1 = 0; countH2 = 0; countH3 = 0; countH4 = 0; countH5 = 0; countH6 = 0
countV3 = 0; countV4 = 0; countV5 = 0; countV6 = 0
countHF1 = 0; countVF1 = 0; countHF2 = 0; countVF2 = 0

-- ============================================================================
-- Engine Entry Point
-- ============================================================================
function WorldLoaded()
    SetupPlayers()
    FactionChecker()
    ShowRoundSign()
    Trigger.AfterDelay(94, function() StartUnitChooser() end)
    WinGameP1 = Multi0.AddPrimaryObjective("Win most of the rounds!")
    WinGameP2 = Multi1.AddPrimaryObjective("Win most of the rounds!")
    WinGameP3 = Multi2.AddPrimaryObjective("Win most of the rounds!")
    WinGameP4 = Multi3.AddPrimaryObjective("Win most of the rounds!")
    StartingNotifications()
end

-- ============================================================================
-- Player Setup
-- ============================================================================
function SetupPlayers()
    France = Player.GetPlayer("france")
    Germany = Player.GetPlayer("germany")
    England = Player.GetPlayer("england")
    Russia = Player.GetPlayer("russia")
    Ukraine = Player.GetPlayer("ukraine")
    Creeps = Player.GetPlayer("Creeps")
    Golden = Creeps

    local function setupMulti(num, fb1, fb2)
        local p = Player.GetPlayer("Multi" .. num)
        if p == nil then p = Player.GetPlayer("Multi" .. fb1) end
        if p == nil then p = Player.GetPlayer("Creeps") end
        for _, a in pairs(p.GetActors()) do
            if a.Type == "mcv" then a.Destroy() end
        end
        return p
    end

    Multi0 = setupMulti(0, 1, nil)
    Multi1 = setupMulti(1, 0, nil)
    Multi2 = setupMulti(2, 3, nil)
    Multi3 = setupMulti(3, 2, nil)
    AllPlayers = { Multi0, Multi1, Multi2, Multi3 }
end

-- ============================================================================
-- Faction Detection
-- ============================================================================
function FactionChecker()
    if M0IsAllies == nil then M0IsAllies = true end
    if M1IsAllies == nil then M1IsAllies = true end
    if M2IsAllies == nil then M2IsAllies = false end
    if M3IsAllies == nil then M3IsAllies = false end
    M0IsSoviet = not M0IsAllies
    M1IsSoviet = not M1IsAllies
    M2IsSoviet = not M2IsAllies
    M3IsSoviet = not M3IsAllies
end

-- ============================================================================
-- Notifications
-- ============================================================================
function StartingNotifications()
    Media.PlaySpeechNotification(allplayers, "GameLoaded")
    Trigger.AfterDelay(DateTime.Seconds(1), function()
        Media.DisplayMessage("Welcome to the Landing Party minigame", "Game-Brain", Red)
    end)
    Trigger.AfterDelay(DateTime.Seconds(5), function()
        Media.DisplayMessage("Please choose your action forces now", "Game-Brain", Red)
        Trigger.AfterDelay(DateTime.Seconds(4), function()
            Media.DisplayMessage("Buy your favourite Units with the Supply-Trucks, just move them on the Pictures.", "Game-Brain", Red)
            Media.PlaySoundNotification(allplayers, "Beacon")
        end)
    end)
end

-- ============================================================================
-- Position Data
-- ============================================================================
Positions = {
    maptile_4 = { CPos.New(8,52), CPos.New(12,52), CPos.New(16,52), CPos.New(36,52), CPos.New(40,52), CPos.New(44,52), CPos.New(24,48), CPos.New(28,48) },
    maptile_8 = { CPos.New(8,0), CPos.New(12,0), CPos.New(16,0), CPos.New(36,0), CPos.New(40,0), CPos.New(44,0), CPos.New(24,4), CPos.New(28,4) },
    maptile_7 = {
        CPos.New(8,4), CPos.New(12,4), CPos.New(16,4), CPos.New(36,4), CPos.New(40,4), CPos.New(44,4),
        CPos.New(20,8), CPos.New(24,8), CPos.New(28,8), CPos.New(32,8),
        CPos.New(20,44), CPos.New(24,44), CPos.New(28,44), CPos.New(32,44),
        CPos.New(4,8), CPos.New(4,12), CPos.New(4,16), CPos.New(4,36), CPos.New(4,40), CPos.New(4,44),
        CPos.New(48,8), CPos.New(48,12), CPos.New(48,16), CPos.New(48,36), CPos.New(48,40), CPos.New(48,44),
        CPos.New(8,48), CPos.New(12,48), CPos.New(16,48), CPos.New(36,48), CPos.New(40,48), CPos.New(44,48),
    },
}
Numbers = { 1, 2 }

-- ============================================================================
-- Battlefield Construction
-- ============================================================================
function MakemidCover()
    -- Mid-cover barrier tiles based on round
    if Round == 1 then
        if countH5 < 31 then
            Actor.Create("nix03", true, { Location = CPos.New(12,15) + CVec.New(countH5, countV5), Owner = France })
            countH5 = countH5 + 3; MakemidCover()
        elseif countV5 < 24 then
            countH5 = 0; countV5 = countV5 + 3; MakemidCover()
        end
    elseif Round == 2 then
        if countH5 < 15 then
            Actor.Create("nix03", true, { Location = CPos.New(21,15) + CVec.New(countH5, countV5), Owner = France })
            countH5 = countH5 + 3; MakemidCover()
        elseif countV5 < 24 then
            countH5 = 0; countV5 = countV5 + 3; MakemidCover()
        end
    end
end

function BattleFloor()
    if countVF1 < 13 then
        Actor.Create("maptile13", true, { Location = CPos.New(0,20) + CVec.New(countHF1, countVF1), Owner = France })
        Actor.Create("maptile13", true, { Location = CPos.New(48,20) + CVec.New(countHF1, countVF1), Owner = France })
        countVF1 = countVF1 + 4
    elseif countHF1 < 5 then
        countVF1 = 0; countHF1 = countHF1 + 4
    end
    if countVF2 < 40 then
        Actor.Create("maptile13", true, { Location = CPos.New(8,8) + CVec.New(countHF2, countVF2), Owner = France })
        Actor.Create("maptile13", true, { Location = CPos.New(36,8) + CVec.New(countHF2, countVF2), Owner = France })
        countVF2 = countVF2 + 4; BattleFloor()
    elseif countHF2 < 8 then
        countVF2 = 0; countHF2 = countHF2 + 4; BattleFloor()
    end
end

function MakeBattleGround()
    local Groundnumber = Utils.Random(Numbers)
    BattleFloor()
    -- Border tiles
    Actor.Create("maptile3", true, { Location = CPos.New(24,0), Owner = France })
    Actor.Create("maptile3", true, { Location = CPos.New(28,0), Owner = France })
    Actor.Create("maptile3", true, { Location = CPos.New(24,52), Owner = France })
    Actor.Create("maptile3", true, { Location = CPos.New(28,52), Owner = France })
    Actor.Create("maptile18", true, { Location = CPos.New(0,0), Owner = France })
    Actor.Create("maptile17", true, { Location = CPos.New(48,0), Owner = France })
    Actor.Create("maptile16", true, { Location = CPos.New(48,48), Owner = France })
    Actor.Create("maptile15", true, { Location = CPos.New(0,48), Owner = France })
    Actor.Create("maptile24", true, { Location = CPos.New(20,0), Owner = France })
    Actor.Create("maptile25", true, { Location = CPos.New(32,0), Owner = France })
    Actor.Create("maptile5", true, { Location = CPos.New(20,48), Owner = France })
    Actor.Create("maptile6", true, { Location = CPos.New(32,48), Owner = France })
    Actor.Create("maptile27", true, { Location = CPos.New(0,12), Owner = France })
    Actor.Create("maptile28", true, { Location = CPos.New(0,36), Owner = France })
    Actor.Create("maptile26", true, { Location = CPos.New(52,12), Owner = France })
    Actor.Create("maptile29", true, { Location = CPos.New(52,36), Owner = France })
    Actor.Create("maptile9", true, { Location = CPos.New(0,8), Owner = France })
    Actor.Create("maptile9", true, { Location = CPos.New(0,44), Owner = France })
    Actor.Create("maptile10", true, { Location = CPos.New(52,8), Owner = France })
    Actor.Create("maptile10", true, { Location = CPos.New(52,44), Owner = France })
    -- Position-based tiles
    for _,v in pairs(Positions.maptile_4) do Actor.Create('maptile4', true, { Owner = France, Location = v }) end
    for _,v in pairs(Positions.maptile_7) do Actor.Create('maptile7', true, { Owner = France, Location = v }) end
    for _,v in pairs(Positions.maptile_8) do Actor.Create('maptile8', true, { Owner = France, Location = v }) end
    -- Mid tiles based on round/ground
    local mids = _GetMidTiles(Round, Groundnumber)
    for row = 0, 7 do
        for col = 0, 3 do
            local idx = row * 4 + col + 1
            if mids[idx] and mids[idx] ~= "dummyactor" then
                Actor.Create(mids[idx], true, { Location = CPos.New(20 + col * 4, 12 + row * 4), Owner = France })
            end
        end
    end
    -- Flags
    Flag1 = Actor.Create("ctflag", true, { Location = CPos.New(10,17), Owner = Multi0 })
    Flag2 = Actor.Create("ctflag", true, { Location = CPos.New(10,38), Owner = Multi1 })
    Flag3 = Actor.Create("ctflag", true, { Location = CPos.New(45,17), Owner = Multi2 })
    Flag4 = Actor.Create("ctflag", true, { Location = CPos.New(45,38), Owner = Multi3 })
    GetAndSetFlags()
end

-- ============================================================================
-- Mid Tile Layout Lookup Table
-- ============================================================================
function _GetMidTiles(round, ground)
    local layouts = {
        [1] = {
            [1] = { "maptile21","maptile4","maptile4","maptile28","maptile20","maptile8","maptile24","dummyactor","maptile7","maptile7","dummyactor","maptile19","maptile1","maptile7","maptile7","maptile7","maptile7","maptile7","maptile7","maptile2","maptile21","maptile6","maptile7","maptile7","maptile26","dummyactor","maptile4","maptile22","dummyactor","maptile8","maptile8","maptile19" },
            [2] = { "maptile21","maptile22","maptile1","maptile13","maptile20","maptile19","maptile13","maptile13","maptile7","maptile7","maptile13","maptile13","maptile13","maptile7","maptile2","maptile13","maptile13","maptile2","maptile7","maptile13","maptile13","maptile13","maptile7","maptile7","maptile13","maptile13","maptile21","maptile22","maptile13","maptile1","maptile20","maptile19" },
        },
        [2] = {
            [1] = { "maptile13","maptile13","maptile13","maptile13","maptile1","maptile7","maptile7","maptile2","maptile7","maptile29","maptile28","maptile7","maptile7","dummyactor","dummyactor","maptile7","maptile7","maptile26","maptile27","maptile7","maptile7","dummyactor","dummyactor","maptile7","maptile2","maptile7","maptile7","maptile1","maptile13","maptile13","maptile13","maptile13" },
            [2] = { "maptile7","maptile21","maptile28","maptile7","maptile7","maptile26","dummyactor","maptile7","maptile7","dummyactor","maptile19","maptile7","maptile7","maptile7","maptile2","maptile7","maptile7","maptile1","maptile7","maptile7","maptile7","maptile21","maptile28","maptile7","maptile7","maptile26","dummyactor","maptile7","maptile7","dummyactor","maptile19","maptile7" },
        },
        [3] = {
            [1] = { "maptile1","maptile13","maptile13","maptile2","maptile13","maptile13","maptile13","maptile13","maptile7","maptile7","maptile7","maptile7","maptile7","maptile21","maptile22","maptile7","maptile7","maptile20","maptile19","maptile7","maptile7","maptile7","maptile7","maptile7","maptile13","maptile13","maptile13","maptile13","maptile2","maptile13","maptile13","maptile1" },
            [2] = { "maptile1","maptile7","maptile7","maptile2","maptile13","maptile13","maptile13","maptile13","maptile13","maptile13","maptile13","maptile13","maptile2","maptile13","maptile13","maptile1","maptile1","maptile13","maptile13","maptile2","maptile13","maptile13","maptile13","maptile13","maptile13","maptile13","maptile13","maptile13","maptile2","maptile7","maptile7","maptile1" },
        },
    }
    local r = layouts[round]
    return (r and r[ground]) and r[ground] or layouts[1][1]
end

-- ============================================================================
-- Flag System
-- ============================================================================
CTFFLagtypes = {"ctflag"}

function GetNearFlag(flag)
    Trigger.OnEnteredProximityTrigger(flag.CenterPosition, WDist.FromCells(3), function(a, id)
        local mine = flag.Owner; local yours = a.Owner
        if mine ~= yours and not mine.IsAlliedWith(yours) and yours ~= Creeps
            and Actor.CruiseAltitude(a.Type) == 0
            and a.Type ~= "1tnk.husk" and a.Type ~= "2tnk.husk" and a.Type ~= "3tnk.husk" and a.Type ~= "4tnk.husk"
            and a.Type ~= "harv.fullhusk" and a.Type ~= "harv.emptyhusk" and a.Type ~= "mcv.husk"
            and a.Type ~= "mgg.husk" and a.Type ~= "camera" and a.Type ~= "camera.paradrop"
            and a.Type ~= "camera.spyplane" and a.Type ~= "stnk" and a.Type ~= "bigsight"
            and a.Owner ~= France and a.Owner ~= Germany and a.Owner ~= England
            and a.Owner ~= Russia and a.Owner ~= Ukraine and a.Owner ~= Golden then
            flag.Owner = yours
        end
    end)
end

function GetAndSetFlags()
    CTFlags = {}
    Trigger.AfterDelay(DateTime.Seconds(1), function()
        for _, ft in ipairs(CTFFLagtypes) do
            for _, p in ipairs({Multi0, Multi1, Multi2, Multi3}) do
                local f = p.GetActorsByType(ft)
                if f then joinMyTables(CTFlags, f) end
            end
        end
    end)
    Trigger.AfterDelay(DateTime.Seconds(2), function()
        for _, v in ipairs(CTFlags) do GetNearFlag(v) end
    end)
end

function joinMyTables(t1, t2)
    for _, v in ipairs(t2) do table.insert(t1, v) end
    return t1
end

function CheckFlagOwners()
    if NoBattle then return end
    Trigger.AfterDelay(DateTime.Seconds(1), function() CheckFlagOwners() end)
    local isT1 = function(o) return o == Multi0 or o == Multi1 end
    local isT2 = function(o) return o == Multi2 or o == Multi3 end
    if Flag1 and Flag2 and Flag3 and Flag4 then
        Team1ownsFlag1 = isT1(Flag1.Owner); Team2ownsFlag1 = isT2(Flag1.Owner)
        Team1ownsFlag2 = isT1(Flag2.Owner); Team2ownsFlag2 = isT2(Flag2.Owner)
        Team1ownsFlag3 = isT1(Flag3.Owner); Team2ownsFlag3 = isT2(Flag3.Owner)
        Team1ownsFlag4 = isT1(Flag4.Owner); Team2ownsFlag4 = isT2(Flag4.Owner)
        Team1ownsallFlags = Team1ownsFlag1 and Team1ownsFlag2 and Team1ownsFlag3 and Team1ownsFlag4
        Team2ownsallFlags = Team2ownsFlag1 and Team2ownsFlag2 and Team2ownsFlag3 and Team2ownsFlag4
    end
end

-- ============================================================================
-- Choose Ground (purchase area barriers)
-- ============================================================================
function MakeChooseGround()
    -- Horizontal barriers top/bottom
    for x = 1, 20 do
        Actor.Create("nix01", true, { Location = CPos.New(x, 1), Owner = France })
        Actor.Create("nix01", true, { Location = CPos.New(x, 55), Owner = France })
        Actor.Create("nix01", true, { Location = CPos.New(x + 35, 1), Owner = France })
        Actor.Create("nix01", true, { Location = CPos.New(x + 35, 55), Owner = France })
    end
    -- Vertical barriers sides
    for y = 1, 11 do
        Actor.Create("nix01", true, { Location = CPos.New(1, y), Owner = France })
        Actor.Create("nix01", true, { Location = CPos.New(1, y + 44), Owner = France })
        Actor.Create("nix01", true, { Location = CPos.New(55, y), Owner = France })
        Actor.Create("nix01", true, { Location = CPos.New(55, y + 44), Owner = France })
    end
    -- Horizontal nix03 dividers
    for x = 1, 55, 3 do
        Actor.Create("nix03", true, { Location = CPos.New(x, 12), Owner = France })
        Actor.Create("nix03", true, { Location = CPos.New(x, 27), Owner = France })
        Actor.Create("nix03", true, { Location = CPos.New(x, 42), Owner = France })
    end
    -- Thin horizontal nix01
    for x = 1, 55, 2 do
        Actor.Create("nix01", true, { Location = CPos.New(x, 18), Owner = France })
        Actor.Create("nix01", true, { Location = CPos.New(x, 23), Owner = France })
        Actor.Create("nix01", true, { Location = CPos.New(x, 33), Owner = France })
        Actor.Create("nix01", true, { Location = CPos.New(x, 38), Owner = France })
    end
    -- Vertical dividers in purchase zones
    for y = 0, 4 do
        for x = 4, 52, 4 do
            Actor.Create("nix01", true, { Location = CPos.New(x, 15 + y), Owner = France })
            Actor.Create("nix01", true, { Location = CPos.New(x, 23 + y), Owner = France })
            Actor.Create("nix01", true, { Location = CPos.New(x, 30 + y), Owner = France })
            Actor.Create("nix01", true, { Location = CPos.New(x, 38 + y), Owner = France })
        end
    end
    -- Mid-vertical nix03
    for y = 1, 11, 3 do
        Actor.Create("nix03", true, { Location = CPos.New(21, y), Owner = France })
        Actor.Create("nix03", true, { Location = CPos.New(21, y + 44), Owner = France })
    end
    -- Center blockages
    Actor.Create("nix03", true, { Location = CPos.New(27, 18), Owner = France })
    Actor.Create("nix03", true, { Location = CPos.New(27, 21), Owner = France })
    Actor.Create("nix03", true, { Location = CPos.New(27, 33), Owner = France })
    Actor.Create("nix03", true, { Location = CPos.New(27, 36), Owner = France })
    -- Round-dependent barriers
    if Round < 2 then
        for _, pos in ipairs({CPos.New(11,18), CPos.New(11,21), CPos.New(11,33), CPos.New(11,36),
                              CPos.New(43,18), CPos.New(43,21), CPos.New(43,33), CPos.New(43,36)}) do
            Actor.Create("nix03", true, { Location = pos, Owner = France })
        end
    end
    if Round < 3 then
        for _, pos in ipairs({CPos.New(19,18), CPos.New(19,21), CPos.New(19,33), CPos.New(19,36),
                              CPos.New(35,18), CPos.New(35,21), CPos.New(35,33), CPos.New(35,36)}) do
            Actor.Create("nix03", true, { Location = pos, Owner = France })
        end
    end
end

-- ============================================================================
-- Unit Chooser / Shop Entry
-- ============================================================================
function StartUnitChooser()
    T1TruckMove1 = 8; T2TruckMove1 = 48; T1TruckMove2 = 6; T2TruckMove2 = 50
    T1TruckMove3 = 4; T2TruckMove3 = 52; T1TruckMove4 = 4; T2TruckMove4 = 52

    if Round == 2 then
        T1TruckMove1 = 16; T2TruckMove1 = 40; T1TruckMove2 = 12; T2TruckMove2 = 44
        T1TruckMove3 = 8; T2TruckMove3 = 48
    end

    local rp = Utils.Random(AllPlayers)
    Actor.Create("landingpartysign", true, { Location = CPos.New(24,1), Owner = rp })
    Actor.Create("landingpartysign", true, { Location = CPos.New(24,53), Owner = rp })

    MakemidCover()
    MakeChooseGround()

    if not TriggersSet then TriggersSet = true; SetTriggers() end
    TriggerUnits()

    Trigger.AfterDelay(63, function()
        turnOn()
        AllPlayerReady = false
        chooseTime = true
    end)

    -- Dummy actors
    Actor.Create("dummyactor", true, { Location = CPos.New(21,11), Owner = Multi0 })
    Actor.Create("dummyactor", true, { Location = CPos.New(21,44), Owner = Multi1 })
    Actor.Create("dummyactor", true, { Location = CPos.New(33,11), Owner = Multi2 })
    Actor.Create("dummyactor", true, { Location = CPos.New(33,44), Owner = Multi3 })

    -- Round objectives
    if Round == 1 then
        WinRound1P1 = Multi0.AddSecondaryObjective("Win Round 1")
        WinRound1P2 = Multi1.AddSecondaryObjective("Win Round 1")
        WinRound1P3 = Multi2.AddSecondaryObjective("Win Round 1")
        WinRound1P4 = Multi3.AddSecondaryObjective("Win Round 1")
    elseif Round == 2 then
        WinRound2P1 = Multi0.AddSecondaryObjective("Win Round 2")
        WinRound2P2 = Multi1.AddSecondaryObjective("Win Round 2")
        WinRound2P3 = Multi2.AddSecondaryObjective("Win Round 2")
        WinRound2P4 = Multi3.AddSecondaryObjective("Win Round 2")
    end

    -- Create shops per faction (Round 1 items)
    if M0IsAllies then CreateM0Allies1() else CreateM0Soviet1() end
    if M1IsAllies then CreateM1Allies1() else CreateM1Soviet1() end
    if M2IsAllies then CreateM2Allies1() else CreateM2Soviet1() end
    if M3IsAllies then CreateM3Allies1() else CreateM3Soviet1() end

    -- Faction flags (rounds 1-2)
    if Round < 3 then
        _PlaceFactionFlag(CPos.New(11,8), M0IsAllies, Multi0)
        _PlaceFactionFlag(CPos.New(11,50), M1IsAllies, Multi1)
        _PlaceFactionFlag(CPos.New(45,8), M2IsAllies, Multi2)
        _PlaceFactionFlag(CPos.New(45,50), M3IsAllies, Multi3)
    end

    -- Round 2+ structures and shops
    if Round > 1 then
        _CreatePowerStructures()
        if M0IsAllies then CreateM0Allies2() else CreateM0Soviet2() end
        if M1IsAllies then CreateM1Allies2() else CreateM1Soviet2() end
        if M2IsAllies then CreateM2Allies2() else CreateM2Soviet2() end
        if M3IsAllies then CreateM3Allies2() else CreateM3Soviet2() end
    end

    -- Round 3 special shops
    if Round == 3 then
        if M0IsAllies then CreateM0German() else CreateM0France() end
        if M1IsAllies then CreateM1German() else CreateM1France() end
        if M2IsAllies then CreateM2German() else CreateM2France() end
        if M3IsAllies then CreateM3German() else CreateM3France() end
    end
end

function _PlaceFactionFlag(pos, isAllies, owner)
    Actor.Create(isAllies and "alliesflag" or "sovietflag", true, { Location = pos, Owner = owner })
end

function _CreatePowerStructures()
    local structures = {
        {"much.apwr", CPos.New(21,11), Multi0}, {"much.apwr", CPos.New(21,44), Multi1},
        {"much.apwr", CPos.New(33,11), Multi2}, {"much.apwr", CPos.New(33,44), Multi3},
        {"noredome", CPos.New(21,2), Multi0}, {"noredome", CPos.New(21,52), Multi1},
        {"noredome", CPos.New(34,2), Multi2}, {"noredome", CPos.New(34,52), Multi3},
        {"fix", CPos.New(21,5), Multi0}, {"fix", CPos.New(21,49), Multi1},
        {"fix", CPos.New(33,5), Multi2}, {"fix", CPos.New(33,49), Multi3},
    }
    for _, s in ipairs(structures) do
        Actor.Create(s[1], true, { Location = s[2], Owner = s[3] })
    end
end
