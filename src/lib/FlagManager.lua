-- FlagManager.lua - Capture The Flag system for Deathrace2

local Utils = require("lib.Utils")

FlagManager = {}
FlagManager.__index = FlagManager

function FlagManager:new(players)
    local fm = setmetatable({}, FlagManager)
    fm.Players = players      -- {Multi0, Multi1, Multi2, Multi3}
    fm.Flags = {}
    fm.Ownership = {}         -- flag index -> owning team
    fm.FlagTypes = {"ctflag"}
    fm.NeutralOwners = nil    -- players that don't count for capture (France, Germany, etc.)
    return fm
end

--- Set owners that should be ignored for flag capture.
function FlagManager:SetNeutralOwners(owners)
    self.NeutralOwners = owners
end

--- Create a flag at a position owned by a specific player.
function FlagManager:CreateFlag(position, ownerPlayer, name)
    local flag = Actor.Create("ctflag", true, {
        Location = position,
        Owner = ownerPlayer.Actor
    })
    if name then
        self.Flags[name] = flag
    else
        table.insert(self.Flags, flag)
    end
    return flag
end

--- Create the standard 4 flags (one per player corner).
function FlagManager:CreateStandardFlags()
    self.Flags = {}
    self.Flags[1] = Actor.Create("ctflag", true, { Location = CPos.New(10,17), Owner = self.Players[1].Actor })
    self.Flags[2] = Actor.Create("ctflag", true, { Location = CPos.New(10,38), Owner = self.Players[2].Actor })
    self.Flags[3] = Actor.Create("ctflag", true, { Location = CPos.New(45,17), Owner = self.Players[3].Actor })
    self.Flags[4] = Actor.Create("ctflag", true, { Location = CPos.New(45,38), Owner = self.Players[4].Actor })
end

--- Set up proximity triggers for all flags.
function FlagManager:SetupProximityTriggers()
    Trigger.AfterDelay(DateTime.Seconds(1), function()
        local allFlags = {}
        for _, player in ipairs(self.Players) do
            for _, flagType in ipairs(self.FlagTypes) do
                local flags = player.Actor.GetActorsByType(flagType)
                if flags then
                    Utils.JoinTables(allFlags, flags)
                end
            end
        end

        Trigger.AfterDelay(DateTime.Seconds(2), function()
            for _, flag in ipairs(allFlags) do
                self:_SetupFlagTrigger(flag)
            end
        end)
    end)
end

--- Set up a single flag's capture trigger.
function FlagManager:_SetupFlagTrigger(flag)
    Trigger.OnEnteredProximityTrigger(flag.CenterPosition, WDist.FromCells(3), function(actor, id)
        local mine = flag.Owner
        local yours = actor.Owner

        if mine ~= yours
            and not mine.IsAlliedWith(yours)
            and yours ~= Player.GetPlayer("Creeps")
            and Utils.IsValidCapturer(actor)
            and not self:_IsNeutralOwner(actor.Owner) then
            flag.Owner = yours
        end
    end)
end

--- Check if an owner is neutral (not a real player).
function FlagManager:_IsNeutralOwner(owner)
    if not self.NeutralOwners then return false end
    for _, neutral in ipairs(self.NeutralOwners) do
        if owner == neutral then return true end
    end
    return false
end

--- Check flag ownership and determine if any team owns all flags.
function FlagManager:CheckOwnership()
    if #self.Flags == 0 then return end

    -- Team 1 = Players 1&2, Team 2 = Players 3&4
    local team1Players = { self.Players[1].Actor, self.Players[2].Actor }
    local team2Players = { self.Players[3].Actor, self.Players[4].Actor }

    local team1OwnsAll = true
    local team2OwnsAll = true

    for _, flag in ipairs(self.Flags) do
        local owner = flag.Owner
        local isTeam1 = (owner == team1Players[1] or owner == team1Players[2])
        local isTeam2 = (owner == team2Players[1] or owner == team2Players[2])

        if not isTeam1 then team1OwnsAll = false end
        if not isTeam2 then team2OwnsAll = false end
    end

    self.Team1OwnsAllFlags = team1OwnsAll
    self.Team2OwnsAllFlags = team2OwnsAll
end

--- Start periodic flag ownership checking.
function FlagManager:StartPeriodicCheck()
    local function check()
        if not NoBattle then
            self:CheckOwnership()
            Trigger.AfterDelay(DateTime.Seconds(1), check)
        end
    end
    check()
end

return FlagManager
