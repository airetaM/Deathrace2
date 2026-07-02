-- SpawnManager.lua - Handles player respawning logic for Deathrace2

local Utils = require("lib.Utils")

SpawnManager = {}
SpawnManager.__index = SpawnManager

function SpawnManager:new(players, plrSpawns, livesConditions)
    local sm = setmetatable({}, SpawnManager)
    sm.Players = players        -- table of Player objects (indexed 1-4)
    sm.PlrSpawns = plrSpawns    -- spawn point actors
    sm.LivesConditions = livesConditions -- condition names for lives display
    sm.NumLives = 0
    return sm
end

--- Set the total number of lives per player.
function SpawnManager:SetNumLives(n)
    self.NumLives = n
end

--- Initialize all players with starting lives.
function SpawnManager:InitializePlayers()
    for i = 1, #self.Players do
        self.Players[i]:Initialize()
    end

    for i = 1, #self.Players do
        local player = self.Players[i]
        player.LivesRemaining = self.NumLives
        local jeep = player:CreateStartingJeep(self.LivesConditions[self.NumLives])
        if jeep then
            self:_WatchJeep(jeep, i)
        end
    end
end

--- Watch a jeep for destruction and trigger respawn.
function SpawnManager:_WatchJeep(jeep, playerIndex)
    local player = self.Players[playerIndex]
    Trigger.OnKilled(jeep, function()
        Trigger.AfterDelay(55, function()
            self:SpawnNewJeep(playerIndex)
        end)
    end)
end

--- Spawn a new jeep for the given player.
function SpawnManager:SpawnNewJeep(playerIndex)
    local player = self.Players[playerIndex]
    player:DestroyAllActors()

    local doSpawn = self:_UpdateLives(playerIndex)
    if not doSpawn then
        return
    end

    local spawnPoint = self:_FindSafeSpawn()
    local newJeep = Actor.Create("jeep2", true, {
        Owner = player.Actor,
        Location = spawnPoint.Location
    })
    newJeep.GrantCondition(self.LivesConditions[player.LivesRemaining], 0)
    Beacon.New(player.Actor, newJeep.CenterPosition, 120, true)

    Media.FloatingText(player:GetName(), newJeep.CenterPosition, 60, player:GetColor())
    Trigger.AfterDelay(DateTime.Seconds(1), function()
        if not newJeep.IsDead then
            local livesLeft = self.NumLives - player.Actor.UnitsLost
            Media.FloatingText(tostring(livesLeft) .. "  lives", newJeep.CenterPosition, 60, player:GetColor())
        end
    end)

    Trigger.AfterDelay(5, function()
        self:_SetCameraToPlayer(playerIndex)
    end)

    self:_WatchJeep(newJeep, playerIndex)
end

--- Set the camera to the player's jeep.
function SpawnManager:_SetCameraToPlayer(playerIndex)
    local player = self.Players[playerIndex]
    for i = 1, #self.Players do
        local p = self.Players[i]
        if p:IsLocalPlayer() then
            local jeep = p:GetJeep()
            if jeep then
                Camera.Position = jeep.CenterPosition
            end
            break
        end
    end
end

--- Find the safest spawn point (fewest enemy jeeps nearby).
function SpawnManager:_FindSafeSpawn()
    local minJeeps = 1000
    local safeSpawnNum = 1
    local safeSpawns = {}
    local safeSpawnTracker = 1

    for i = 1, #self.PlrSpawns do
        local jeepsInVicinity = Map.ActorsInCircle(
            self.PlrSpawns[i].CenterPosition,
            WDist.New(6144),
            Utils.IsJeep
        )
        if #jeepsInVicinity <= minJeeps then
            safeSpawnNum = i
            if #jeepsInVicinity == minJeeps then
                safeSpawns[safeSpawnTracker] = self.PlrSpawns[i]
                safeSpawnTracker = safeSpawnTracker + 1
            end
            minJeeps = #jeepsInVicinity
        end
    end

    if #safeSpawns > 1 then
        local randomSpawn = Utils.RandomInteger(1, #safeSpawns)
        return safeSpawns[randomSpawn]
    end
    return self.PlrSpawns[safeSpawnNum]
end

--- Update lives for a player, returns true if still alive.
function SpawnManager:_UpdateLives(playerIndex)
    local player = self.Players[playerIndex]
    player.LivesRemaining = player.LivesRemaining - 1

    if player.LivesRemaining > 0 then
        return true
    end

    -- Player is dead - destroy their weapon factory
    local weaps = player.Actor.GetActorsByType("weap")
    if weaps[1] then weaps[1].Destroy() end

    Trigger.AfterDelay(DateTime.Seconds(3), function()
        Media.DisplayMessage("i am dead!", player:GetName(), player:GetColor())
        player:MarkDead()
        self:_CheckTeamElimination()
    end)

    return false
end

--- Check if an entire team has been eliminated.
function SpawnManager:_CheckTeamElimination()
    local p1, p2, p3, p4 = self.Players[1], self.Players[2], self.Players[3], self.Players[4]

    -- Team 1 (Players 1 & 2) vs Team 2 (Players 3 & 4)
    if p1.IsDead and p2.IsDead then
        p1:MarkFailed()
        p2:MarkFailed()
        p3:MarkCompleted()
        p4:MarkCompleted()
    elseif p3.IsDead and p4.IsDead then
        p3:MarkFailed()
        p4:MarkFailed()
        p1:MarkCompleted()
        p2:MarkCompleted()
    end
end

return SpawnManager
