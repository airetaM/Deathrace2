-- UnitShop.lua - Unit purchasing/shop system for Deathrace2
-- Replaces the massive duplication of CreateM* functions across Round files.

local UnitData = require("lib.UnitData")

UnitShop = {}
UnitShop.__index = UnitShop

--- Create a new UnitShop for a specific player.
-- @param player The Player object
-- @param playerIndex 1-4
-- @param quadrant "topleft", "bottomleft", "topright", "bottomright"
function UnitShop:new(player, playerIndex, quadrant)
    local shop = setmetatable({}, UnitShop)
    shop.Player = player
    shop.PlayerIndex = playerIndex
    shop.Quadrant = quadrant
    shop.TriggersSetup = {}  -- track which triggers have been set up
    shop.Counters = {}       -- purchase counters per unit type
    shop.MaxCounts = {}      -- max purchases per unit type
    shop.Pictures = {}       -- picture actors
    return shop
end

--- Define trigger positions based on quadrant and player index.
function UnitShop:_GetTriggerPositions()
    local positions = {
        topleft = {
            { CPos.New(2,18), CPos.New(2,23), CPos.New(6,18), CPos.New(6,23), CPos.New(10,18), CPos.New(10,23), CPos.New(14,18), CPos.New(14,23), CPos.New(18,18), CPos.New(18,23) },
            { CPos.New(22,18), CPos.New(22,23), CPos.New(26,18), CPos.New(26,23) },
        },
        bottomleft = {
            { CPos.New(2,33), CPos.New(2,38), CPos.New(6,33), CPos.New(6,38), CPos.New(10,33), CPos.New(10,38), CPos.New(14,33), CPos.New(14,38), CPos.New(18,33), CPos.New(18,38) },
            { CPos.New(22,33), CPos.New(22,38), CPos.New(26,33), CPos.New(26,38) },
        },
        topright = {
            { CPos.New(54,18), CPos.New(54,23), CPos.New(50,18), CPos.New(50,23), CPos.New(46,18), CPos.New(46,23), CPos.New(42,18), CPos.New(42,23), CPos.New(38,18), CPos.New(38,23) },
            { CPos.New(34,18), CPos.New(34,23), CPos.New(30,18), CPos.New(30,23) },
        },
        bottomright = {
            { CPos.New(54,33), CPos.New(54,38), CPos.New(50,33), CPos.New(50,38), CPos.New(46,33), CPos.New(46,38), CPos.New(42,33), CPos.New(42,38), CPos.New(38,33), CPos.New(38,38) },
            { CPos.New(34,33), CPos.New(34,38), CPos.New(30,33), CPos.New(30,38) },
        },
    }
    return positions[self.Quadrant] or positions.topleft
end

--- Get the picture position offsets based on quadrant.
function UnitShop:_GetPictureOffsets()
    local offsets = {
        topleft      = { {6,16}, {6,25}, {10,16}, {10,25}, {14,16}, {14,25}, {17,16}, {18,25} },
        bottomleft   = { {6,31}, {6,40}, {10,31}, {10,40}, {14,31}, {14,40}, {17,31}, {18,40} },
        topright     = { {50,16}, {50,25}, {46,16}, {46,25}, {42,16}, {42,25}, {37,16}, {38,25} },
        bottomright  = { {50,31}, {50,40}, {46,31}, {46,40}, {42,31}, {42,40}, {37,31}, {38,40} },
    }
    return offsets[self.Quadrant] or offsets.topleft
end

--- Create the shop UI (pictures and triggers) for the given categories.
function UnitShop:CreateShop(categories, prefix)
    local triggers = self:_GetTriggerPositions()
    local offsets = self:_GetPictureOffsets()

    for i, catKey in ipairs(categories) do
        local cat = UnitData.Categories[catKey]
        if not cat then goto continue end

        local picPos = CPos.New(offsets[i][1], offsets[i][2])
        local triggerIdx = i

        -- Create picture actor
        self.Pictures[catKey] = Actor.Create(cat.picType, true, {
            Location = picPos, Owner = self.Player.Actor
        })

        -- Create trigger actor if needed
        if cat.triggerType then
            local trigPos = triggers[1][triggerIdx]
            if trigPos then
                Actor.Create(cat.triggerType, true, {
                    Location = trigPos, Owner = self.Player.Actor
                })
            end
        end

        -- Initialize counters
        local counterKey = prefix .. catKey
        self.Counters[catKey] = 0
        self.MaxCounts[catKey] = cat.count

        -- Set up the purchase trigger
        self:_SetupPurchaseTrigger(catKey, triggers[1][triggerIdx], prefix)

        ::continue::
    end
end

--- Set up the trigger for purchasing a specific unit type.
function UnitShop:_SetupPurchaseTrigger(catKey, triggerPos, prefix)
    local triggerKey = prefix .. catKey
    if self.TriggersSetup[triggerKey] then return end
    self.TriggersSetup[triggerKey] = true

    local cat = UnitData.Categories[catKey]
    if not cat or not triggerPos then return end

    Trigger.OnEnteredFootprint({triggerPos}, function(actor, id)
        if actor.Type ~= "truk" or actor.Owner == Golden then return end

        self.Counters[catKey] = (self.Counters[catKey] or 0) + 1

        -- Check if max reached - then remove the nix01 blocker
        if self.Counters[catKey] >= self.MaxCounts[catKey] then
            -- The nix01 is placed at triggerPos (converted to the actual game cell)
            Actor.Create("nix01", true, {
                Location = triggerPos,
                Owner = Player.GetPlayer("france")
            })
        end

        Media.FloatingText("$", actor.CenterPosition, 35, self.Player:GetColor())
        actor.Owner = Golden
        actor.Stop()
        actor.Destroy()

        -- Spawn the purchased units
        self:_SpawnUnits(catKey)
    end)
end

--- Spawn units for a purchased category.
function UnitShop:_SpawnUnits(catKey)
    local cat = UnitData.Categories[catKey]
    if not cat then return end

    local spawnCfg = UnitData.GetSpawnConfig(self.PlayerIndex, catKey)
    if not spawnCfg then return end

    local basePos = spawnCfg.base
    local owner = spawnCfg.owner

    -- Handle recursive spawning
    if cat.recursive then
        self:_SpawnRecursive(cat.unitType, cat.count, basePos, owner, cat.scatterRange)
    else
        for i = 1, cat.count do
            local offset = CVec.New(
                Utils.RandomInteger(0, cat.scatterRange[1]),
                Utils.RandomInteger(0, cat.scatterRange[2])
            )
            local a = Actor.Create(cat.unitType, true, {
                Location = basePos + offset, Owner = owner
            })
            if a then a.Scatter() end
        end
    end

    -- Spawn extra actors
    if cat.extraActors then
        for _, extra in ipairs(cat.extraActors) do
            for j = 1, (extra.count or 1) do
                local offset = CVec.New(
                    Utils.RandomInteger(0, cat.scatterRange[1]),
                    Utils.RandomInteger(0, cat.scatterRange[2])
                )
                local a = Actor.Create(extra.type, true, {
                    Location = basePos + offset, Owner = owner
                })
                if a and extra.tags then
                    for _, tag in ipairs(extra.tags) do
                        a.AddTag(tag)
                    end
                end
            end
        end
    end

    -- Handle helipad requirement
    if cat.requiresPad then
        self:_CreateHelipadIfNeeded(basePos, cat.scatterRange)
    end
end

--- Spawn units recursively (one at a time with scatter).
function UnitShop:_SpawnRecursive(unitType, count, basePos, owner, scatterRange)
    local counter = 0
    local function spawnNext()
        if counter < count then
            local offset = CVec.New(
                Utils.RandomInteger(0, scatterRange[1]),
                Utils.RandomInteger(0, scatterRange[2])
            )
            local a = Actor.Create(unitType, true, {
                Location = basePos + offset, Owner = owner
            })
            if a then a.Scatter() end
            counter = counter + 1
            spawnNext()
        end
    end
    spawnNext()
end

--- Create a helipad if one hasn't been placed yet.
function UnitShop:_CreateHelipadIfNeeded(basePos, scatterRange)
    local padKey = "hpad_" .. self.PlayerIndex .. "_" .. self.Quadrant
    if not self[padKey] then
        self[padKey] = true
        local offset = CVec.New(
            Utils.RandomInteger(0, scatterRange[1]),
            Utils.RandomInteger(0, scatterRange[2])
        )
        Actor.Create("norehpad", true, {
            Location = basePos + offset,
            Owner = self.Player.Actor
        })
    end
end

--- Place beacons on all picture actors.
function UnitShop:PlaceBeacons()
    for _, pic in pairs(self.Pictures) do
        Beacon.New(self.Player.Actor, pic.CenterPosition, Utils.RandomInteger(100, 300), true)
    end
end

return UnitShop
