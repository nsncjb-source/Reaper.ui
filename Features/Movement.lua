local Players = game:GetService('Players')
local UIS = game:GetService('UserInputService')
local RunService = game:GetService('RunService')
local LP = Players.LocalPlayer

-- Cache original values so we can restore them
local originalSpeed = 16
local originalJump = 50
local originalPlatformStand = false

local function hum()
    local c = LP.Character
    return c and c:FindFirstChildOfClass('Humanoid')
end

-- ============================================================
-- SPEED & JUMP (Restore on toggle off)
-- ============================================================
RunService.Stepped:Connect(function()
    local h = hum()
    if not h then return end

    if Toggles.Move_Speed and Toggles.Move_Speed.Value then 
        h.WalkSpeed = Options.Move_SpeedValue.Value 
    else
        h.WalkSpeed = originalSpeed
    end

    if Toggles.Move_Jump and Toggles.Move_Jump.Value then 
        h.JumpPower = Options.Move_JumpValue.Value
        h.UseJumpPower = true 
    else
        h.JumpPower = originalJump
    end
end)

-- ============================================================
-- NOCLIP (Efficient)
-- ============================================================
RunService.Stepped:Connect(function()
    if not (Toggles.Move_Noclip and Toggles.Move_Noclip.Value) then return end
    local c = LP.Character; if not c then return end
    for _, p in ipairs(c:GetDescendants()) do
        if p:IsA('BasePart') and p.CanCollide then
            p.CanCollide = false
        end
    end
end)

-- ============================================================
-- FLY (LinearVelocity + PlatformStand)
-- ============================================================
local fly, flyAttach, flyVel
local function startFly()
    local c = LP.Character
    local hrp = c and c:FindFirstChild('HumanoidRootPart')
    if not hrp then return end
    
    local h = hum()
    if h then 
        originalPlatformStand = h.PlatformStand
        h.PlatformStand = true 
    end

    flyAttach = Instance.new('Attachment'); flyAttach.Parent = hrp
    flyVel = Instance.new('LinearVelocity')
    flyVel.Attachment0 = flyAttach
    flyVel.MaxForce = 1e6
    flyVel.RelativeTo = Enum.ActuatorRelativeTo.World
    flyVel.Parent = hrp
    fly = { hrp = hrp, body = flyVel, att = flyAttach }
end

local function stopFly()
    if fly then
        fly.body:Destroy(); fly.att:Destroy(); fly = nil
        
        local h = hum()
        if h then 
            h.PlatformStand = originalPlatformStand 
        end
    end
end

RunService.RenderStepped:Connect(function()
    local on = (Toggles.Move_Fly and Toggles.Move_Fly.Value) 
        or (Options.Move_FlyKey and Options.Move_FlyKey:GetState())
        
    if on and not fly then 
        startFly()
    elseif not on and fly then 
        stopFly() 
    end
    
    if not fly then return end
    
    local dir = Vector3.zero
    local cf = workspace.CurrentCamera.CFrame
    if UIS:IsKeyDown(Enum.KeyCode.W) then dir += cf.LookVector end
    if UIS:IsKeyDown(Enum.KeyCode.S) then dir -= cf.LookVector end
    if UIS:IsKeyDown(Enum.KeyCode.A) then dir -= cf.RightVector end
    if UIS:IsKeyDown(Enum.KeyCode.D) then dir += cf.RightVector end
    if UIS:IsKeyDown(Enum.KeyCode.Space) then dir += Vector3.yAxis end
    if UIS:IsKeyDown(Enum.KeyCode.LeftControl) then dir -= Vector3.yAxis end
    
    fly.body.VectorVelocity = (dir.Magnitude > 0 and dir.Unit or dir) * Options.Move_FlySpeed.Value
end)

return {}
