if not ReaperCaps.Drawing then return {} end

local Players = game:GetService('Players')
local Camera = workspace.CurrentCamera
local LP = Players.LocalPlayer
local D = Drawing
local objs = {}

local function mk()
    local o = {
        box     = D.new('Square'),
        name    = D.new('Text'),
        health  = D.new('Text'),
        tracer  = D.new('Line'),
    }
    o.box.Thickness = 1
    o.name.Size, o.name.Center, o.name.Outline = 14, true, true
    o.health.Size, o.health.Outline = 14, true
    o.tracer.Thickness = 1
    return o
end

local function hide(o) for _, d in pairs(o) do d.Visible = false end end
local function destroy(o) for _, d in pairs(o) do d:Remove() end end

game:GetService('RunService').RenderStepped:Connect(function()
    for _, o in pairs(objs) do hide(o) end
    if not (Toggles.Esp_Enabled and Toggles.Esp_Enabled.Value) then return end

    local maxD   = Options.Esp_MaxDistance.Value
    local boxCol = Options.Esp_BoxColor.Value
    local trCol  = Options.Esp_TracerColor.Value
    local myPos  = Camera.CFrame.Position

    for _, p in ipairs(Players:GetPlayers()) do
        if p == LP then continue end
        if Toggles.Esp_TeamCheck.Value and p.Team == LP.Team then continue end
        local char = p.Character; if not char then continue end
        local hum  = char:FindFirstChildOfClass('Humanoid')
        local hrp  = char:FindFirstChild('HumanoidRootPart')
        if not (hum and hrp and hum.Health > 0) then continue end
        if (hrp.Position - myPos).Magnitude > maxD then continue end

        local tl, on1 = Camera:WorldToViewportPoint(hrp.Position + Vector3.new(0, 2, 0))
        local bl, on2 = Camera:WorldToViewportPoint(hrp.Position - Vector3.new(0, 2, 0))
        if not (on1 and on2) or tl.Z < 0 then continue end

        local o = objs[p]; if not o then o = mk(); objs[p] = o end
        local h = bl.Y - tl.Y
        local w = h * 0.55

        if Toggles.Esp_Box.Value then
            o.box.Size = Vector2.new(w, h)
            o.box.Position = Vector2.new(tl.X - w/2, tl.Y)
            o.box.Color = boxCol; o.box.Visible = true
        end
        if Toggles.Esp_Name.Value then
            o.name.Position = Vector2.new(tl.X, tl.Y - 16)
            o.name.Text = p.Name; o.name.Color = Color3.new(1,1,1)
            o.name.Visible = true
        end
        if Toggles.Esp_Health.Value then
            o.health.Position = Vector2.new(tl.X - w/2 - 30, tl.Y)
            o.health.Text = tostring(math.floor(hum.Health))
            o.health.Color = Color3.fromRGB(80, 255, 120)
            o.health.Visible = true
        end
        if Toggles.Esp_Tracer.Value then
            o.tracer.From = Vector2.new(Camera.ViewportSize.X/2, Camera.ViewportSize.Y)
            o.tracer.To   = Vector2.new(tl.X, tl.Y)
            o.tracer.Color = trCol; o.tracer.Visible = true
        end
    end
end)

Players.PlayerRemoving:Connect(function(p)
    if objs[p] then destroy(objs[p]); objs[p] = nil end
end)

return {}
