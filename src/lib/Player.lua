-- Player.lua - Player management class for Deathrace2
-- Encapsulates player state: faction, lives, kills, spawn points, objectives.

local Utils = require("lib.Utils")

Player = {}
Player.__index = Player

--- Create a new Player wrapper.
-- @param index 1-4 (maps to Multi0-Multi3)
-- @param faction "allies" or "soviet"
-- @param numLives Starting number of lives
function Player:new(index, faction, numLives)
    local p = setmetatable({}, Player)
    p.Index = index
    p.Faction = faction
    p.NumLives = numLives
    p.LivesRemaining = numLives
    p.IsDead = false
    p.IsLocal = false
    p.Actor = nil  -- The Multi player actor
    p.WfSpawn = nil
    p.PlrSpawn = nil
    p.Objective = nil
    p.RoundObjective = nil
    return p
end

--- Initialize this player from the game engine.
function Player:Initialize()
    local playerName = "Multi" .. (self.Index - 1)
    self.Actor = Player.GetPlayer(playerName)

    -- Handle missing players by falling back to Creeps
    if self.Actor == nil then
        self.Actor = Player.GetPlayer("Creeps")
        local wf = Actor.Create("mcv", true, {
            Owner = self.Actor,
            Location = self.WfSpawn.Location
        })
    end

    -- Set up the weapon factory
    if self.Actor ~= Player.GetPlayer("Creeps") then
        Actor.Create("weap", true, {
            Owner = self.Actor,
            Location = self.WfSpawn.Location
        })
    end

    return self
end

--- Create the player's starting jeep.
function Player:CreateStartingJeep(livesCondition)
    if self.Actor == Player.GetPlayer("Creeps") then
        self.LivesRemaining = 0
        return nil
    end

    local plrMcv = self.Actor.GetActorsByType("mcv")[1]
    local jeep = Actor.Create("jeep2", true, {
        Owner = self.Actor,
        Location = plrMcv.Location
    })
    jeep.GrantCondition(livesCondition, 0)
    if plrMcv then plrMcv.Destroy() end

    return jeep
end

--- Check if this player belongs to Allies faction.
function Player:IsAllies()
    return self.Faction == "allies"
end

--- Check if this player belongs to Soviet faction.
function Player:IsSoviet()
    return self.Faction == "soviet"
end

--- Get the player's name.
function Player:GetName()
    return self.Actor.Name
end

--- Get the player's color.
function Player:GetColor()
    return self.Actor.Color
end

--- Get the player's kill count.
function Player:GetKills()
    return self.Actor.UnitsKilled
end

--- Destroy all actors owned by this player (except key ones).
function Player:DestroyAllActors()
    local actors = self.Actor.GetActors()
    local count = #actors
    while count > 2 do
        actors[count].Destroy()
        count = count - 1
    end
end

--- Mark this player as dead.
function Player:MarkDead()
    self.IsDead = true
end

--- Get the jeep actor for this player.
function Player:GetJeep()
    return self.Actor.GetActorsByType("jeep2")[1]
end

--- Add a primary objective for this player.
function Player:AddPrimaryObjective(text)
    self.Objective = self.Actor.AddPrimaryObjective(text)
    return self.Objective
end

--- Add a secondary objective for this player.
function Player:AddSecondaryObjective(text)
    self.RoundObjective = self.Actor.AddSecondaryObjective(text)
    return self.RoundObjective
end

--- Mark primary objective as completed.
function Player:MarkCompleted()
    if self.Objective then
        self.Actor.MarkCompletedObjective(self.Objective)
    end
end

--- Mark primary objective as failed.
function Player:MarkFailed()
    if self.Objective then
        self.Actor.MarkFailedObjective(self.Objective)
    end
end

--- Mark round objective as completed.
function Player:MarkRoundCompleted()
    if self.RoundObjective then
        self.Actor.MarkCompletedObjective(self.RoundObjective)
    end
end

--- Mark round objective as failed.
function Player:MarkRoundFailed()
    if self.RoundObjective then
        self.Actor.MarkFailedObjective(self.RoundObjective)
    end
end

--- Check if local player.
function Player:IsLocalPlayer()
    return self.Actor.IsLocalPlayer
end

return Player
