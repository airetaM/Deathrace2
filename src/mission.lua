-- mission.lua - Game lifecycle: tick, player init, spawning, lighting, alternate battlefields
-- Refactored: helper functions extracted, reduced duplication.

-- ============================================================================
-- Player Data Tables
-- ============================================================================
players = {}
wfSpawns = {}
plrSpawns = {}
livesConditions = {}
playersLives = {}
numLives = 0

-- ============================================================================
-- Tick (called every frame by engine)
-- ============================================================================
function Tick()
    local text = "\n\n"
    for i = 1, 4 do
        if playersLives[i] and playersLives[i] > 0 then
            text = text .. players[i].Name .. ": " .. playersLives[i] .. " Lives   " .. players[i].UnitsKilled .. " Kills\n"
        else
            text = text .. "\n"
        end
    end
    UserInterface.SetMissionText(text, HSLColor.Gold)
end

-- ============================================================================
-- Game Initialization
-- ============================================================================
function InitializeGame()
    Creeps = Player.GetPlayer("Creeps")
    players[1] = Player.GetPlayer("Multi0")
    players[2] = Player.GetPlayer("Multi1")
    players[3] = Player.GetPlayer("Multi2")
    players[4] = Player.GetPlayer("Multi3")
    wfSpawns[1] = pl1wf; wfSpawns[2] = pl2wf; wfSpawns[3] = pl3wf; wfSpawns[4] = pl4wf
    plrSpawns[1] = spwn1; plrSpawns[2] = spwn2; plrSpawns[3] = spwn3; plrSpawns[4] = spwn4

    -- Build lives condition names
    for i = 1, 20 do
        livesConditions[i] = "livescntr" .. i
    end

    -- Handle missing players (replace with Creeps MCV)
    for i = 1, 4 do
        if players[i] == nil then
            players[i] = Player.GetPlayer("Creeps")
            Actor.Create("mcv", true, { Owner = Creeps, Location = wfSpawns[i].Location })
        end
    end
end

function InitializePlayers()
    for i = 1, #players do
        playersLives[i] = numLives
        Actor.Create("weap", true, { Owner = players[i], Location = wfSpawns[i].Location })
        local plrMcv = players[i].GetActorsByType("mcv")[1]
        if players[i] ~= Player.GetPlayer("Creeps") then
            local jeep = Actor.Create("jeep2", true, { Owner = players[i], Location = plrMcv.Location })
            jeep.GrantCondition(livesConditions[numLives], 0)
            plrMcv.Destroy()
            Trigger.OnKilled(jeep, function() SpawnNewJeep(i) end)
        else
            playersLives[i] = 0
        end
    end
end

-- ============================================================================
-- Respawn System
-- ============================================================================
function SpawnNewJeep(playerNum)
    DestroyAllPowersAndMines(players[playerNum])
    local doSpawn = UpdateLives(playerNum)
    if not doSpawn then return end

    local spawnPoint = FindSafeSpawn()
    local newJeep = Actor.Create("jeep2", true, { Owner = players[playerNum], Location = spawnPoint.Location })
    newJeep.GrantCondition(livesConditions[playersLives[playerNum]], 0)
    Beacon.New(players[playerNum], newJeep.CenterPosition, 120, true)
    Media.FloatingText(players[playerNum].Name, newJeep.CenterPosition, 60, players[playerNum].Color)

    Trigger.AfterDelay(DateTime.Seconds(1), function()
        if not newJeep.IsDead then
            Media.FloatingText((numLives - players[playerNum].UnitsLost) .. "  lives", newJeep.CenterPosition, 60, players[playerNum].Color)
        end
    end)
    Trigger.AfterDelay(5, function() SetCameraToLocalPlayer() end)
    Trigger.OnKilled(newJeep, function()
        Trigger.AfterDelay(55, function() SpawnNewJeep(playerNum) end)
    end)
end

function SetCameraToLocalPlayer()
    for i = 1, 4 do
        local p = players[i]
        if p and p.IsLocalPlayer then
            local jeep = p.GetActorsByType("jeep2")[1]
            if jeep then Camera.Position = jeep.CenterPosition end
            break
        end
    end
end

function FindSafeSpawn()
    local minJeeps = 1000
    local safeSpawnNum = 1
    local safeSpawns = {}
    local safeSpawnTracker = 1

    for i = 1, #plrSpawns do
        local jeepsInVicinity = Map.ActorsInCircle(plrSpawns[i].CenterPosition, WDist.New(6144), IsJeep)
        if #jeepsInVicinity <= minJeeps then
            safeSpawnNum = i
            if #jeepsInVicinity == minJeeps then
                safeSpawns[safeSpawnTracker] = plrSpawns[i]
                safeSpawnTracker = safeSpawnTracker + 1
            end
            minJeeps = #jeepsInVicinity
        end
    end

    if #safeSpawns > 1 then
        return safeSpawns[Utils.RandomInteger(1, #safeSpawns)]
    end
    return plrSpawns[safeSpawnNum]
end

function IsJeep(actor)
    return actor.Type == "jeep2"
end

-- ============================================================================
-- Life Management
-- ============================================================================
function UpdateLives(playerNum)
    playersLives[playerNum] = playersLives[playerNum] - 1
    if playersLives[playerNum] > 0 then return true end

    -- Player eliminated
    players[playerNum].GetActorsByType("weap")[1].Destroy()
    Trigger.AfterDelay(DateTime.Seconds(3), function()
        Media.DisplayMessage("i am dead!", players[playerNum].Name, players[playerNum].Color)

        if playerNum == 1 then
            P1isDead = true
            if P2isDead then _AwardTeam2Victory() end
        elseif playerNum == 2 then
            P2isDead = true
            if P1isDead then _AwardTeam2Victory() end
        elseif playerNum == 3 then
            P3isDead = true
            if P4isDead then _AwardTeam1Victory() end
        elseif playerNum == 4 then
            P4isDead = true
            if P3isDead then _AwardTeam1Victory() end
        end
    end)
    return false
end

function _AwardTeam1Victory()
    Multi0.MarkCompletedObjective(WinGameP1); Multi1.MarkCompletedObjective(WinGameP2)
    Multi2.MarkFailedObjective(WinGameP3); Multi3.MarkFailedObjective(WinGameP4)
end

function _AwardTeam2Victory()
    Multi0.MarkFailedObjective(WinGameP1); Multi1.MarkFailedObjective(WinGameP2)
    Multi2.MarkCompletedObjective(WinGameP3); Multi3.MarkCompletedObjective(WinGameP4)
end

function DestroyAllPowersAndMines(player)
    local plractors = player.GetActors()
    local looper = #plractors
    while looper > 2 do
        plractors[looper].Destroy()
        looper = looper - 1
    end
end

-- ============================================================================
-- Lighting System
-- ============================================================================
Light = 0

function turnOn()
    Lighting.Ambient = Light
    if Light < 1 then
        Light = Light + 0.009
        Trigger.AfterDelay(1, function() turnOn() end)
    end
end

function turnOff()
    Lighting.Ambient = Light
    if Light > 0.05 then
        Light = Light - 0.035
        Trigger.AfterDelay(1, function() turnOff() end)
    else
        Trigger.AfterDelay(23, function() ShowFightSign() end)
        Trigger.AfterDelay(102, function() turnOn() end)
    end
end

-- ============================================================================
-- Player Setup (duplicate for engine - kept for compatibility)
-- ============================================================================
function SetupPlayers()
    France = Player.GetPlayer("france")
    Multi0 = _getOrFallback("Multi0", "Multi1")
    _destroyMcvs(Multi0)
    Multi1 = _getOrFallback("Multi1", "Multi0")
    _destroyMcvs(Multi1)
    Multi2 = _getOrFallback("Multi2", "Multi3")
    _destroyMcvs(Multi2)
    Multi3 = _getOrFallback("Multi3", "Multi2")
    _destroyMcvs(Multi3)
    AllPlayers = { Multi0, Multi1, Multi2, Multi3 }
end

function _getOrFallback(name, fallback)
    local p = Player.GetPlayer(name)
    if p == nil then p = Player.GetPlayer(fallback) end
    if p == nil then p = Player.GetPlayer("Creeps") end
    return p
end

function _destroyMcvs(player)
    for _, a in pairs(player.GetActors()) do
        if a.Type == "mcv" then a.Destroy() end
    end
end

-- ============================================================================
-- Alternate Battlefield Layout 1
-- ============================================================================
function MakeBattleGround1()
    local positions = {
        maptile_3 = { CPos.New(30,36), CPos.New(52,1), CPos.New(48,1), CPos.New(48,4), CPos.New(28,36), CPos.New(24,16), CPos.New(1,48), CPos.New(4,48), CPos.New(1,52), CPos.New(5,52), CPos.New(8,52), CPos.New(44,0) },
        maptile_4 = { CPos.New(44,52), CPos.New(40,52), CPos.New(36,52), CPos.New(32,52), CPos.New(28,52), CPos.New(24,52), CPos.New(20,52), CPos.New(16,52), CPos.New(24,12) },
        maptile_7 = { CPos.New(36,40), CPos.New(40,36), CPos.New(12,16), CPos.New(16,12), CPos.New(36,4), CPos.New(32,4), CPos.New(28,4), CPos.New(24,4), CPos.New(20,4), CPos.New(16,4), CPos.New(12,4), CPos.New(8,4), CPos.New(44,48), CPos.New(40,48), CPos.New(36,48), CPos.New(28,48), CPos.New(24,48), CPos.New(20,48), CPos.New(16,48), CPos.New(4,36), CPos.New(16,36), CPos.New(12,36), CPos.New(8,32), CPos.New(48,44), CPos.New(4,8), CPos.New(32,12), CPos.New(32,16), CPos.New(32,20), CPos.New(40,8), CPos.New(44,12), CPos.New(8,40), CPos.New(12,44), CPos.New(20,32), CPos.New(20,36), CPos.New(20,40), CPos.New(32,48), CPos.New(48,16), CPos.New(44,20), CPos.New(40,16), CPos.New(36,16) },
        maptile_8 = { CPos.New(8,0), CPos.New(28,40), CPos.New(36,0), CPos.New(32,0), CPos.New(28,0), CPos.New(24,0), CPos.New(20,0), CPos.New(16,0), CPos.New(12,0) },
        maptile_9 = { CPos.New(40,28), CPos.New(0,8), CPos.New(0,12), CPos.New(0,16), CPos.New(0,20), CPos.New(0,24), CPos.New(0,28), CPos.New(0,32), CPos.New(0,36) },
        maptile_10 = { CPos.New(12,24), CPos.New(52,44), CPos.New(52,40), CPos.New(52,36), CPos.New(52,32), CPos.New(52,28), CPos.New(52,24), CPos.New(52,20), CPos.New(52,16) },
        maptile_13 = { CPos.New(44,16), CPos.New(40,12), CPos.New(36,12), CPos.New(36,8), CPos.New(32,8), CPos.New(20,44), CPos.New(16,44), CPos.New(16,40), CPos.New(12,40), CPos.New(8,36), CPos.New(4,32), CPos.New(4,28), CPos.New(8,28), CPos.New(8,24), CPos.New(4,24), CPos.New(4,20), CPos.New(8,20), CPos.New(48,20), CPos.New(44,24), CPos.New(48,24), CPos.New(44,28), CPos.New(48,28), CPos.New(44,32), CPos.New(48,32), CPos.New(44,36), CPos.New(48,36), CPos.New(44,40), CPos.New(48,40), CPos.New(44,44), CPos.New(8,8), CPos.New(12,8), CPos.New(16,8), CPos.New(8,12), CPos.New(8,16), CPos.New(4,16), CPos.New(4,12), CPos.New(36,44), CPos.New(40,44), CPos.New(20,8), CPos.New(24,8), CPos.New(28,8), CPos.New(24,44), CPos.New(28,44), CPos.New(32,44) },
    }

    local france = Player.GetPlayer("france")
    for tileType, posList in pairs(positions) do
        for _, pos in ipairs(posList) do
            Actor.Create(tileType, true, { Owner = france, Location = pos })
        end
    end

    -- Fixed individual tiles
    local tiles = {
        {"maptile1", CPos.New(40,40)}, {"maptile1", CPos.New(12,12)},
        {"maptile2", CPos.New(24,28)}, {"maptile2", CPos.New(28,24)},
        {"maptile5", CPos.New(32,24)}, {"maptile5", CPos.New(28,28)}, {"maptile5", CPos.New(36,20)},
        {"maptile6", CPos.New(8,44)}, {"maptile6", CPos.New(12,48)},
        {"maptile12", CPos.New(36,28)}, {"maptile12", CPos.New(16,24)},
        {"maptile15", CPos.New(0,40)}, {"maptile16", CPos.New(48,48)}, {"maptile16", CPos.New(16,16)},
        {"maptile17", CPos.New(48,8)}, {"maptile18", CPos.New(0,0)}, {"maptile18", CPos.New(32,32)},
        {"maptile19", CPos.New(40,32)}, {"maptile19", CPos.New(28,20)}, {"maptile19", CPos.New(32,40)},
        {"maptile21", CPos.New(20,12)}, {"maptile21", CPos.New(12,20)}, {"maptile21", CPos.New(24,32)},
        {"maptile24", CPos.New(44,4)}, {"maptile24", CPos.New(40,0)},
        {"maptile25", CPos.New(20,24)}, {"maptile25", CPos.New(24,20)}, {"maptile25", CPos.New(16,28)},
        {"maptile26", CPos.New(24,36)}, {"maptile26", CPos.New(12,28)},
        {"maptile28", CPos.New(28,12)}, {"maptile28", CPos.New(40,20)},
    }
    for _, t in ipairs(tiles) do
        Actor.Create(t[1], true, { Owner = france, Location = t[2] })
    end
end

-- Battlefield counters (recursive building)
countHF1 = 0; countVF1 = 0; countHF2 = 0; countVF2 = 0

-- ============================================================================
-- Alternate Battlefield Layout 3 (recursive)
-- ============================================================================
function MakeBattleGround3()
    local france = Player.GetPlayer("france")
    if countHF1 < 1 then
        Actor.Create("maptile18", true, { Location = CPos.New(0,0), Owner = france })
        Actor.Create("maptile17", true, { Location = CPos.New(48,0), Owner = france })
        Actor.Create("maptile15", true, { Location = CPos.New(0,48), Owner = france })
        Actor.Create("maptile16", true, { Location = CPos.New(48,48), Owner = france })
        Actor.Create("maptile3", true, { Location = CPos.New(24,24), Owner = france })
        Actor.Create("maptile3", true, { Location = CPos.New(24,28), Owner = france })
        Actor.Create("maptile3", true, { Location = CPos.New(28,24), Owner = france })
        Actor.Create("maptile3", true, { Location = CPos.New(28,28), Owner = france })
    end

    local function makeQuad(h, v)
        Actor.Create("maptile21", true, { Location = CPos.New(8,8) + CVec.New(h, v), Owner = france })
        Actor.Create("maptile22", true, { Location = CPos.New(12,8) + CVec.New(h, v), Owner = france })
        Actor.Create("maptile20", true, { Location = CPos.New(8,12) + CVec.New(h, v), Owner = france })
        Actor.Create("maptile19", true, { Location = CPos.New(12,12) + CVec.New(h, v), Owner = france })
    end

    if countVF2 < 35 then
        makeQuad(countHF2, countVF2)
        countVF2 = countVF2 + 16
    elseif countHF2 < 35 then
        countVF2 = 0; countHF2 = countHF2 + 16
    end

    if countHF1 < 38 then
        -- Vertical strip tiles
        Actor.Create("maptile8", true, { Location = CPos.New(8,0) + CVec.New(countHF1, countVF1), Owner = france })
        Actor.Create("maptile7", true, { Location = CPos.New(8,4) + CVec.New(countHF1, countVF1), Owner = france })
        Actor.Create("maptile7", true, { Location = CPos.New(8,48) + CVec.New(countHF1, countVF1), Owner = france })
        for _, y in ipairs({16, 20, 32, 36}) do
            Actor.Create("maptile13", true, { Location = CPos.New(8, y) + CVec.New(countHF1, countVF1), Owner = france })
        end
        -- Horizontal strip tiles (swapped coords)
        for _, x in ipairs({16, 20, 32, 36}) do
            Actor.Create("maptile13", true, { Location = CPos.New(x, 8) + CVec.New(countVF1, countHF1), Owner = france })
        end
        Actor.Create("maptile4", true, { Location = CPos.New(8,52) + CVec.New(countHF1, countVF1), Owner = france })
        Actor.Create("maptile9", true, { Location = CPos.New(0,8) + CVec.New(countVF1, countHF1), Owner = france })
        Actor.Create("maptile10", true, { Location = CPos.New(52,8) + CVec.New(countVF1, countHF1), Owner = france })
        Actor.Create("maptile7", true, { Location = CPos.New(4,8) + CVec.New(countVF1, countHF1), Owner = france })
        Actor.Create("maptile7", true, { Location = CPos.New(48,8) + CVec.New(countVF1, countHF1), Owner = france })
        countHF1 = countHF1 + 4
        MakeBattleGround3()
    end
end

-- ============================================================================
-- Alternate Battlefield Layout 2
-- ============================================================================
function MakeBattleGround2()
    local france = Player.GetPlayer("france")
    Actor.Create("maptile17", true, { Location = CPos.New(48,0), Owner = france })
    Actor.Create("maptile16", true, { Location = CPos.New(48,36), Owner = france })
    Actor.Create("maptile26", true, { Location = CPos.New(16,32), Owner = france })

    local positions = {
        maptile_7 = {
            CPos.New(20,4), CPos.New(24,4), CPos.New(28,4), CPos.New(32,4), CPos.New(36,4),
            CPos.New(16,48), CPos.New(20,48), CPos.New(24,48), CPos.New(28,48), CPos.New(32,48),
            CPos.New(48,16), CPos.New(12,16), CPos.New(16,12), CPos.New(40,36), CPos.New(36,40),
            CPos.New(12,48), CPos.New(4,44), CPos.New(4,40), CPos.New(4,36), CPos.New(4,32),
            CPos.New(4,28), CPos.New(4,24), CPos.New(4,20), CPos.New(8,16), CPos.New(16,16),
            CPos.New(16,8), CPos.New(36,44), CPos.New(44,36), CPos.New(36,36), CPos.New(48,32),
            CPos.New(48,28), CPos.New(48,24), CPos.New(48,20), CPos.New(16,40), CPos.New(20,40),
            CPos.New(24,40), CPos.New(28,40), CPos.New(28,36), CPos.New(28,32), CPos.New(32,28),
            CPos.New(36,28), CPos.New(40,28), CPos.New(40,24), CPos.New(40,20), CPos.New(40,16),
            CPos.New(36,12), CPos.New(32,12), CPos.New(28,12), CPos.New(24,12), CPos.New(24,16),
            CPos.New(24,19), CPos.New(20,23), CPos.New(16,23), CPos.New(12,23), CPos.New(12,27),
            CPos.New(12,31), CPos.New(12,36), CPos.New(12,32), CPos.New(8,48),
            CPos.New(40,4), CPos.New(44,4), CPos.New(48,8), CPos.New(48,12),
        },
        maptile_4 = {
            CPos.New(32,52), CPos.New(28,52), CPos.New(24,52), CPos.New(20,52), CPos.New(16,52),
            CPos.New(12,52), CPos.New(8,52), CPos.New(32,16), CPos.New(20,27),
        },
        maptile_8 = {
            CPos.New(20,36), CPos.New(20,0), CPos.New(24,0), CPos.New(28,0), CPos.New(32,0),
            CPos.New(36,0), CPos.New(40,0), CPos.New(44,0), CPos.New(32,24),
        },
        maptile_10 = {
            CPos.New(28,20), CPos.New(16,31), CPos.New(52,16), CPos.New(52,20), CPos.New(52,24),
            CPos.New(52,28), CPos.New(52,32), CPos.New(52,8), CPos.New(52,12),
        },
        maptile_9 = {
            CPos.New(24,32), CPos.New(0,36), CPos.New(0,32), CPos.New(0,28), CPos.New(0,24),
            CPos.New(0,20), CPos.New(0,40), CPos.New(0,44),
        },
        maptile_13 = {
            CPos.New(44,16), CPos.New(36,8), CPos.New(32,8), CPos.New(20,44), CPos.New(16,44),
            CPos.New(8,36), CPos.New(8,28), CPos.New(8,24), CPos.New(8,20), CPos.New(44,24),
            CPos.New(44,28), CPos.New(44,32), CPos.New(20,8), CPos.New(24,8), CPos.New(28,8),
            CPos.New(24,44), CPos.New(28,44), CPos.New(32,44), CPos.New(8,40), CPos.New(8,44),
            CPos.New(12,44), CPos.New(8,32), CPos.New(12,20), CPos.New(16,20), CPos.New(20,20),
            CPos.New(20,16), CPos.New(20,12), CPos.New(40,8), CPos.New(44,8), CPos.New(44,12),
            CPos.New(44,20), CPos.New(40,32), CPos.New(36,32), CPos.New(32,32), CPos.New(32,36),
            CPos.New(32,40), CPos.New(12,40), CPos.New(40,12),
        },
        maptile_25 = { CPos.New(8,8), CPos.New(12,4), CPos.New(16,0), CPos.New(28,24) },
        maptile_1 = { CPos.New(40,40), CPos.New(12,12) },
        nix01 = { CPos.New(20,31), CPos.New(21,31), CPos.New(22,31), CPos.New(23,31), CPos.New(24,31), CPos.New(25,31), CPos.New(26,31), CPos.New(27,31) },
        maptile_12 = { CPos.New(20,32), CPos.New(32,20) },
        maptile_3 = { CPos.New(1,1), CPos.New(5,1), CPos.New(9,1), CPos.New(12,1), CPos.New(1,5), CPos.New(5,5), CPos.New(9,5), CPos.New(3,7), CPos.New(3,8), CPos.New(4,8), CPos.New(48,44), CPos.New(52,44), CPos.New(44,48), CPos.New(48,48), CPos.New(52,48), CPos.New(40,52), CPos.New(44,52), CPos.New(48,52), CPos.New(52,52), CPos.New(0,8) },
        maptile_5 = { CPos.New(24,23), CPos.New(44,40), CPos.New(40,44), CPos.New(36,48) },
    }

    for tileType, posList in pairs(positions) do
        for _, pos in ipairs(posList) do
            Actor.Create(tileType, true, { Owner = france, Location = pos })
        end
    end

    -- Extra individual tiles
    local extraTiles = {
        {"maptile15", CPos.New(0,48)}, {"maptile28", CPos.New(36,16)},
        {"maptile18", CPos.New(0,12)}, {"maptile21", CPos.New(28,16)}, {"maptile21", CPos.New(16,27)},
        {"maptile19", CPos.New(36,24)}, {"maptile19", CPos.New(24,36)},
    }
    for _, t in ipairs(extraTiles) do
        Actor.Create(t[1], true, { Owner = france, Location = t[2] })
    end
end

function MakeBattleGround31()
    local france = Player.GetPlayer("france")
    local positions = {
        maptile_7 = {
            CPos.New(20,4), CPos.New(24,4), CPos.New(28,4), CPos.New(32,4), CPos.New(36,4),
            CPos.New(16,48), CPos.New(20,48), CPos.New(24,48), CPos.New(28,48), CPos.New(32,48),
            CPos.New(48,16), CPos.New(48,8), CPos.New(44,4), CPos.New(40,4), CPos.New(48,12),
            CPos.New(8,48), CPos.New(12,48), CPos.New(4,44), CPos.New(4,40), CPos.New(4,36),
        },
    }
    for tileType, posList in pairs(positions) do
        for _, pos in ipairs(posList) do
            Actor.Create(tileType, true, { Owner = france, Location = pos })
        end
    end
end
