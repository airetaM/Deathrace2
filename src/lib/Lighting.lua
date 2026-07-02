-- Lighting.lua - Lighting fade in/out effects for Deathrace2

Lighting = {}
Lighting.__index = Lighting

function Lighting:new()
    local l = setmetatable({}, Lighting)
    l.Ambient = 0
    return l
end

--- Fade the ambient light up to full brightness.
function Lighting:TurnOn()
    self.Ambient = self.Ambient or 0
    Lighting.Ambient = self.Ambient
    if self.Ambient < 1 then
        self.Ambient = self.Ambient + 0.009
        Trigger.AfterDelay(1, function()
            self:TurnOn()
        end)
    end
end

--- Fade the ambient light down to near-darkness.
function Lighting:TurnOff()
    self.Ambient = self.Ambient or 0
    Lighting.Ambient = self.Ambient
    if self.Ambient > 0.05 then
        self.Ambient = self.Ambient - 0.035
        Trigger.AfterDelay(1, function()
            self:TurnOff()
        end)
    else
        -- After fade-out, show fight sign then fade back in
        Trigger.AfterDelay(23, function()
            ShowFightSign()
        end)
        Trigger.AfterDelay(102, function()
            self:TurnOn()
        end)
    end
end

return Lighting
