-- Utils.lua - General utility functions for Deathrace2

Utils = {}

--- Join two tables (array part). Returns t1 for convenience.
function Utils.JoinTables(t1, t2)
    for _, v in ipairs(t2) do
        table.insert(t1, v)
    end
    return t1
end

--- Check if an actor is a valid flag-capturing unit (not a husk, not a special actor).
function Utils.IsValidCapturer(actor)
    local t = actor.Type
    return Actor.CruiseAltitude(t) == 0
        and t ~= "1tnk.husk"
        and t ~= "2tnk.husk"
        and t ~= "3tnk.husk"
        and t ~= "4tnk.husk"
        and t ~= "harv.fullhusk"
        and t ~= "harv.emptyhusk"
        and t ~= "mcv.husk"
        and t ~= "mgg.husk"
        and t ~= "camera"
        and t ~= "camera.paradrop"
        and t ~= "camera.spyplane"
        and t ~= "stnk"
        and t ~= "bigsight"
end

--- Check if an actor is the player jeep.
function Utils.IsJeep(actor)
    return actor.Type == "jeep2"
end

--- Check if an actor is a supply truck.
function Utils.IsTruck(actor)
    return actor.Type == "truk"
end

--- Spawn multiple actors from a config table.
-- @param config { actorType, count, basePos, scatterRange, owner, extraTags }
function Utils.SpawnActors(config)
    local actors = {}
    for i = 1, config.count do
        local offset = CVec.New(
            Utils.RandomInteger(0, config.scatterRange[1]),
            Utils.RandomInteger(0, config.scatterRange[2])
        )
        local a = Actor.Create(config.actorType, true, {
            Location = config.basePos + offset,
            Owner = config.owner
        })
        if a and config.scatter then
            a.Scatter()
        end
        if a and config.extraTags then
            for _, tag in ipairs(config.extraTags) do
                a.AddTag(tag)
            end
        end
        table.insert(actors, a)
    end
    return actors
end

--- Create a tile at a position owned by France.
function Utils.CreateTile(tileType, pos)
    return Actor.Create(tileType, true, { Location = pos, Owner = Player.GetPlayer("france") })
end

--- Create tiles from a list of positions.
function Utils.CreateTilesFromPositions(tileType, positions)
    local france = Player.GetPlayer("france")
    for _, pos in ipairs(positions) do
        Actor.Create(tileType, true, { Location = pos, Owner = france })
    end
end

--- Create the standard battlefield border tiles.
function Utils.CreateBattlefieldBorders()
    local france = Player.GetPlayer("france")
    Actor.Create("maptile18", true, { Location = CPos.New(0,0), Owner = france })
    Actor.Create("maptile17", true, { Location = CPos.New(48,0), Owner = france })
    Actor.Create("maptile16", true, { Location = CPos.New(48,48), Owner = france })
    Actor.Create("maptile15", true, { Location = CPos.New(0,48), Owner = france })
end

--- Create a grid of tiles with step-based placement.
function Utils.CreateTileGrid(config)
    -- config: { tileType, startPos, stepH, stepV, countH, countV, startCountH, startCountV, callback }
    local h = config.startCountH or 0
    local v = config.startCountV or 0
    local maxH = config.maxH
    local maxV = config.maxV
    local stepH = config.stepH or 4
    local stepV = config.stepV or 4

    if v < maxV then
        Utils.CreateTile(config.tileType, config.startPos + CVec.New(h, v))
        -- recursive approach via a provided callback
        if config.callback then
            config.callback()
        end
    end
end

return Utils
