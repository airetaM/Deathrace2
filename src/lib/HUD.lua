-- HUD.lua - Heads-up display and UI functions for Deathrace2

HUD = {}
HUD.__index = HUD

function HUD:new(players)
    local h = setmetatable({}, HUD)
    h.Players = players  -- table of Player objects
    return h
end

--- Update the mission text display with player lives and kills.
function HUD:Tick()
    local text = "\n\n"

    for i = 1, #self.Players do
        local player = self.Players[i]
        if player.LivesRemaining > 0 then
            text = text .. player:GetName() .. ": "
                .. player.LivesRemaining .. " Lives   "
                .. player:GetKills() .. " Kills\n"
        else
            text = text .. "\n"
        end
    end

    UserInterface.SetMissionText(text, HSLColor.Gold)
end

--- Show the round sign on the battlefield.
function HUD:ShowRoundSign()
    -- This is called from the game engine, defined in Basics.lua
    -- Placeholder - actual implementation ties into game-specific sign actors
end

--- Show a fight starting notification.
function HUD:ShowFightSign()
    -- Called from Lighting:TurnOff
    -- Implementation depends on game-specific sign actors
end

--- Display the starting notifications for all players.
function HUD:StartingNotifications()
    Media.PlaySpeechNotification(allplayers, "GameLoaded")
    Trigger.AfterDelay(DateTime.Seconds(1), function()
        Media.DisplayMessage("Welcome to the Landing Party minigame", "Game-Brain", Red)
    end)
    Trigger.AfterDelay(DateTime.Seconds(5), function()
        Media.DisplayMessage("Please choose your action forces now", "Game-Brain", Red)
        Trigger.AfterDelay(DateTime.Seconds(4), function()
            Media.DisplayMessage(
                "Buy your favourite Units with the Supply-Trucks, just move them on the Pictures.",
                "Game-Brain", Red
            )
            Media.PlaySoundNotification(allplayers, "Beacon")
        end)
    end)
end

--- Place beacons on purchase pictures for all players.
function HUD:PlacePurchaseBeacons()
    -- This ties into the unit shop system
    -- Beacons are placed in UnitShop when shops are created
end

return HUD
