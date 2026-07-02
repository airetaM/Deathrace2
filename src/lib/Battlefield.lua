-- Battlefield.lua - Battlefield/map generation for Deathrace2
-- Handles tile placement, battleground creation, and mid-cover generation.

Battlefield = {}
Battlefield.__index = Battlefield

function Battlefield:new()
    local bf = setmetatable({}, Battlefield)
    bf.France = nil
    bf.Round = 1
    bf.GroundNumber = 0
    return bf
end

--- Set the current round number (affects tile layouts).
function Battlefield:SetRound(round)
    self.Round = round
end

--- Initialize the France player reference.
function Battlefield:InitFrance()
    if not self.France then
        self.France = Player.GetPlayer("france")
    end
end

--- Create tiles from a position table.
function Battlefield:_CreateTiles(tileType, positions)
    for _, pos in ipairs(positions) do
        Actor.Create(tileType, true, { Location = pos, Owner = self.France })
    end
end

--- Create a single tile.
function Battlefield:_CreateTile(tileType, pos)
    Actor.Create(tileType, true, { Location = pos, Owner = self.France })
end

--- Generate a random ground number (1 or 2).
function Battlefield:_RollGroundNumber()
    self.GroundNumber = Utils.RandomInteger(1, 2)
end

--- Create the standard battlefield floor border tiles.
function Battlefield:CreateBattleFloor()
    -- Creates the floor tiles along edges
    local function makeRow(hCount, vCount, maxH, maxV, stepH, stepV)
        if vCount < maxV then
            local pos = CPos.New(8, 8)
            self:_CreateTile("maptile13", pos + CVec.New(hCount, vCount))
            self:_CreateTile("maptile13", CPos.New(36, 8) + CVec.New(hCount, vCount))
            -- recursive continuation via callback
        end
    end
end

--- Mid-cover generation (the central barrier tiles).
function Battlefield:CreateMidCover()
    self:_RollGroundNumber()

    -- Build the mid-section based on round and ground number
    local mids = self:_GetMidTiles()

    -- Render the 4x8 grid of mid tiles
    for row = 0, 7 do
        for col = 0, 3 do
            local idx = row * 4 + col + 1
            local tileType = mids[idx]
            if tileType and tileType ~= "dummyactor" then
                self:_CreateTile(tileType, CPos.New(20 + col * 4, 12 + row * 4))
            end
        end
    end
end

--- Get the mid tile layout based on current round and ground number.
function Battlefield:_GetMidTiles()
    local round = self.Round
    local g = self.GroundNumber

    -- All possible layouts defined as data tables
    local layouts = {
        [1] = { -- Round 1
            [1] = {
                "maptile21","maptile4","maptile4","maptile28",
                "maptile20","maptile8","maptile24","dummyactor",
                "maptile7","maptile7","dummyactor","maptile19",
                "maptile1","maptile7","maptile7","maptile7",
                "maptile7","maptile7","maptile7","maptile2",
                "maptile21","maptile6","maptile7","maptile7",
                "maptile26","dummyactor","maptile4","maptile22",
                "dummyactor","maptile8","maptile8","maptile19",
            },
            [2] = {
                "maptile21","maptile22","maptile1","maptile13",
                "maptile20","maptile19","maptile13","maptile13",
                "maptile7","maptile7","maptile13","maptile13",
                "maptile13","maptile7","maptile2","maptile13",
                "maptile13","maptile2","maptile7","maptile13",
                "maptile13","maptile13","maptile7","maptile7",
                "maptile13","maptile13","maptile21","maptile22",
                "maptile13","maptile1","maptile20","maptile19",
            },
        },
        [2] = { -- Round 2
            [1] = {
                "maptile13","maptile13","maptile13","maptile13",
                "maptile1","maptile7","maptile7","maptile2",
                "maptile7","maptile29","maptile28","maptile7",
                "maptile7","dummyactor","dummyactor","maptile7",
                "maptile7","maptile26","maptile27","maptile7",
                "maptile7","dummyactor","dummyactor","maptile7",
                "maptile2","maptile7","maptile7","maptile1",
                "maptile13","maptile13","maptile13","maptile13",
            },
            [2] = {
                "maptile7","maptile21","maptile28","maptile7",
                "maptile7","maptile26","dummyactor","maptile7",
                "maptile7","dummyactor","maptile19","maptile7",
                "maptile7","maptile7","maptile2","maptile7",
                "maptile7","maptile1","maptile7","maptile7",
                "maptile7","maptile21","maptile28","maptile7",
                "maptile7","maptile26","dummyactor","maptile7",
                "maptile7","dummyactor","maptile19","maptile7",
            },
        },
        [3] = { -- Round 3
            [1] = {
                "maptile1","maptile13","maptile13","maptile2",
                "maptile13","maptile13","maptile13","maptile13",
                "maptile7","maptile7","maptile7","maptile7",
                "maptile7","maptile21","maptile22","maptile7",
                "maptile7","maptile20","maptile19","maptile7",
                "maptile7","maptile7","maptile7","maptile7",
                "maptile13","maptile13","maptile13","maptile13",
                "maptile2","maptile13","maptile13","maptile1",
            },
            [2] = {
                "maptile1","maptile7","maptile7","maptile2",
                "maptile13","maptile13","maptile13","maptile13",
                "maptile13","maptile13","maptile13","maptile13",
                "maptile2","maptile13","maptile13","maptile1",
                "maptile1","maptile13","maptile13","maptile2",
                "maptile13","maptile13","maptile13","maptile13",
                "maptile13","maptile13","maptile13","maptile13",
                "maptile2","maptile7","maptile7","maptile1",
            },
        },
    }

    return layouts[round] and layouts[round][g] or layouts[1][1]
end

--- Create the full battlefield including borders, floor, and mid cover.
function Battlefield:CreateBattleGround()
    self:InitFrance()

    -- Standard border corners
    self:_CreateTile("maptile18", CPos.New(0, 0))
    self:_CreateTile("maptile17", CPos.New(48, 0))
    self:_CreateTile("maptile16", CPos.New(48, 48))
    self:_CreateTile("maptile15", CPos.New(0, 48))

    -- Entry/exit tiles
    self:_CreateTile("maptile3", CPos.New(24, 0))
    self:_CreateTile("maptile3", CPos.New(28, 0))
    self:_CreateTile("maptile3", CPos.New(24, 52))
    self:_CreateTile("maptile3", CPos.New(28, 52))

    -- Side markers
    self:_CreateTile("maptile24", CPos.New(20, 0))
    self:_CreateTile("maptile25", CPos.New(32, 0))
    self:_CreateTile("maptile5", CPos.New(20, 48))
    self:_CreateTile("maptile6", CPos.New(32, 48))

    -- Edge decorations
    self:_CreateTile("maptile27", CPos.New(0, 12))
    self:_CreateTile("maptile28", CPos.New(0, 36))
    self:_CreateTile("maptile26", CPos.New(52, 12))
    self:_CreateTile("maptile29", CPos.New(52, 36))

    self:_CreateTile("maptile9", CPos.New(0, 8))
    self:_CreateTile("maptile9", CPos.New(0, 44))
    self:_CreateTile("maptile10", CPos.New(52, 8))
    self:_CreateTile("maptile10", CPos.New(52, 44))

    -- Fixed position tiles
    local fixedTiles = {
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

    for tileType, positions in pairs(fixedTiles) do
        self:_CreateTiles(tileType, positions)
    end

    -- Create the randomized mid cover
    self:CreateMidCover()
end

--- Create the full battlefield variant 1 (more complex layout).
function Battlefield:CreateBattleGround1()
    self:InitFrance()

    local positions = {
        maptile_3 = { CPos.New(30,36), CPos.New(52,1), CPos.New(48,1), CPos.New(48,4), CPos.New(28,36), CPos.New(24,16), CPos.New(1,48), CPos.New(4,48), CPos.New(1,52), CPos.New(5,52), CPos.New(8,52), CPos.New(44,0) },
        maptile_4 = { CPos.New(44,52), CPos.New(40,52), CPos.New(36,52), CPos.New(32,52), CPos.New(28,52), CPos.New(24,52), CPos.New(20,52), CPos.New(16,52), CPos.New(24,12) },
        maptile_7 = { CPos.New(36,40), CPos.New(40,36), CPos.New(12,16), CPos.New(16,12), CPos.New(36,4), CPos.New(32,4), CPos.New(28,4), CPos.New(24,4), CPos.New(20,4), CPos.New(16,4), CPos.New(12,4), CPos.New(8,4), CPos.New(44,48), CPos.New(40,48), CPos.New(36,48), CPos.New(28,48), CPos.New(24,48), CPos.New(20,48), CPos.New(16,48), CPos.New(4,36), CPos.New(16,36), CPos.New(12,36), CPos.New(8,32), CPos.New(48,44), CPos.New(4,8), CPos.New(32,12), CPos.New(32,16), CPos.New(32,20), CPos.New(40,8), CPos.New(44,12), CPos.New(8,40), CPos.New(12,44), CPos.New(20,32), CPos.New(20,36), CPos.New(20,40), CPos.New(32,48), CPos.New(48,16), CPos.New(44,20), CPos.New(40,16), CPos.New(36,16) },
        maptile_8 = { CPos.New(8,0), CPos.New(28,40), CPos.New(36,0), CPos.New(32,0), CPos.New(28,0), CPos.New(24,0), CPos.New(20,0), CPos.New(16,0), CPos.New(12,0) },
        maptile_9 = { CPos.New(40,28), CPos.New(0,8), CPos.New(0,12), CPos.New(0,16), CPos.New(0,20), CPos.New(0,24), CPos.New(0,28), CPos.New(0,32), CPos.New(0,36) },
        maptile_10 = { CPos.New(12,24), CPos.New(52,44), CPos.New(52,40), CPos.New(52,36), CPos.New(52,32), CPos.New(52,28), CPos.New(52,24), CPos.New(52,20), CPos.New(52,16) },
        maptile_13 = { CPos.New(44,16), CPos.New(40,12), CPos.New(36,12), CPos.New(36,8), CPos.New(32,8), CPos.New(20,44), CPos.New(16,44), CPos.New(16,40), CPos.New(12,40), CPos.New(8,36), CPos.New(4,32), CPos.New(4,28), CPos.New(8,28), CPos.New(8,24), CPos.New(4,24), CPos.New(4,20), CPos.New(8,20), CPos.New(48,20), CPos.New(44,24), CPos.New(48,24), CPos.New(44,28), CPos.New(48,28), CPos.New(44,32), CPos.New(48,32), CPos.New(44,36), CPos.New(48,36), CPos.New(44,40), CPos.New(48,40), CPos.New(44,44), CPos.New(8,8), CPos.New(12,8), CPos.New(16,8), CPos.New(8,12), CPos.New(8,16), CPos.New(4,16), CPos.New(4,12), CPos.New(36,44), CPos.New(40,44), CPos.New(20,8), CPos.New(24,8), CPos.New(28,8), CPos.New(24,44), CPos.New(28,44), CPos.New(32,44) },
    }

    for tileType, positionsList in pairs(positions) do
        self:_CreateTiles(tileType, positionsList)
    end

    -- Additional fixed-position tiles
    local extraTiles = {
        {"maptile1", CPos.New(40,40)}, {"maptile1", CPos.New(12,12)},
        {"maptile2", CPos.New(24,28)}, {"maptile2", CPos.New(28,24)},
        {"maptile5", CPos.New(32,24)}, {"maptile5", CPos.New(28,28)}, {"maptile5", CPos.New(36,20)},
        {"maptile6", CPos.New(8,44)}, {"maptile6", CPos.New(12,48)},
        {"maptile12", CPos.New(36,28)}, {"maptile12", CPos.New(16,24)},
        {"maptile15", CPos.New(0,40)},
        {"maptile16", CPos.New(48,48)}, {"maptile16", CPos.New(16,16)},
        {"maptile17", CPos.New(48,8)},
        {"maptile18", CPos.New(0,0)}, {"maptile18", CPos.New(32,32)},
        {"maptile19", CPos.New(40,32)}, {"maptile19", CPos.New(28,20)}, {"maptile19", CPos.New(32,40)},
        {"maptile21", CPos.New(20,12)}, {"maptile21", CPos.New(12,20)}, {"maptile21", CPos.New(24,32)},
        {"maptile24", CPos.New(44,4)}, {"maptile24", CPos.New(40,0)},
        {"maptile25", CPos.New(20,24)}, {"maptile25", CPos.New(24,20)}, {"maptile25", CPos.New(16,28)},
        {"maptile26", CPos.New(24,36)}, {"maptile26", CPos.New(12,28)},
        {"maptile28", CPos.New(28,12)}, {"maptile28", CPos.New(40,20)},
    }

    for _, t in ipairs(extraTiles) do
        self:_CreateTile(t[1], t[2])
    end
end

--- Create the choosing ground (the purchase area with barriers).
function Battlefield:CreateChooseGround()
    self:InitFrance()

    -- Top/bottom horizontal barriers
    for x = 1, 20 do
        self:_CreateTile("nix01", CPos.New(x, 1))
        self:_CreateTile("nix01", CPos.New(x, 55))
        self:_CreateTile("nix01", CPos.New(x + 35, 1))
        self:_CreateTile("nix01", CPos.New(x + 35, 55))
    end

    -- Vertical barriers
    for y = 1, 11 do
        self:_CreateTile("nix01", CPos.New(1, y))
        self:_CreateTile("nix01", CPos.New(1, y + 44))
        self:_CreateTile("nix01", CPos.New(55, y))
        self:_CreateTile("nix01", CPos.New(55, y + 44))
    end

    -- Horizontal dividers (nix03)
    for x = 1, 55, 3 do
        self:_CreateTile("nix03", CPos.New(x, 12))
        self:_CreateTile("nix03", CPos.New(x, 27))
        self:_CreateTile("nix03", CPos.New(x, 42))
    end

    -- Thin horizontal barriers
    for x = 1, 55, 2 do
        self:_CreateTile("nix01", CPos.New(x, 18))
        self:_CreateTile("nix01", CPos.New(x, 23))
        self:_CreateTile("nix01", CPos.New(x, 33))
        self:_CreateTile("nix01", CPos.New(x, 38))
    end

    -- Vertical dividers in purchase areas
    for y = 0, 4 do
        for x = 4, 52, 4 do
            self:_CreateTile("nix01", CPos.New(x, 15 + y))
            self:_CreateTile("nix01", CPos.New(x, 23 + y))
            self:_CreateTile("nix01", CPos.New(x, 30 + y))
            self:_CreateTile("nix01", CPos.New(x, 38 + y))
        end
    end

    -- Mid-vertical nix03 barriers
    for y = 1, 11, 3 do
        self:_CreateTile("nix03", CPos.New(21, y))
        self:_CreateTile("nix03", CPos.New(21, y + 44))
    end

    -- Central blockages
    self:_CreateTile("nix03", CPos.New(27, 18))
    self:_CreateTile("nix03", CPos.New(27, 21))
    self:_CreateTile("nix03", CPos.New(27, 33))
    self:_CreateTile("nix03", CPos.New(27, 36))

    -- Round-dependent barriers
    if self.Round < 2 then
        -- Extra barriers for round 1
        for _, pos in ipairs({CPos.New(11,18), CPos.New(11,21), CPos.New(11,33), CPos.New(11,36),
                              CPos.New(43,18), CPos.New(43,21), CPos.New(43,33), CPos.New(43,36)}) do
            self:_CreateTile("nix03", pos)
        end
    end

    if self.Round < 3 then
        for _, pos in ipairs({CPos.New(19,18), CPos.New(19,21), CPos.New(19,33), CPos.New(19,36),
                              CPos.New(35,18), CPos.New(35,21), CPos.New(35,33), CPos.New(35,36)}) do
            self:_CreateTile("nix03", pos)
        end
    end
end

return Battlefield
