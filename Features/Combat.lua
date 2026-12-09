local Players = game:GetService('Players')
local RunService = game:GetService('RunService')
local Camera = workspace.CurrentCamera
local LP = Players.LocalPlayer

-- ============================================================
-- SAFE FPS DETECTION
-- ============================================================
local function isFPSGame()
    local n = 0
    for _, p in ipairs(Players:GetPlayers()) do
        if p ~= LP and p.Character and p.Character:FindFirstChild('Humanoid') and p.Character:FindFirstChild('Head') then 
            n = n + 1 
        end
    end
    return n > 0
end

if not isFPSGame() then
    ReaperLibrary:Notify('Combat features are optimized for character-based games.', 4)
end

-- ============================================================
-- TARGETING
-- ============================================================
local function targetInFov()
    local cam = workspace.CurrentCamera
    if not cam then return nil end
    
    local best, bestD = nil, Options.Aim_FOV.Value
    local mid = Vector2.new(cam.ViewportSize.X/2, cam.ViewportSize.Y/2)
    local partName = Options.Aim_Part.Value or 'Head'
    
    for _, p in ipairs(Players:GetPlayers()) do
        if p ~= LP then
            if not (Toggles.Aim_TeamCheck and Toggles.Aim_TeamCheck.Value and p.Team == LP.Team) then
                local char = p.Character
                if char then
                    local part = char:FindFirstChild(partName) or char:FindFirstChild('HumanoidRootPart')
                    if part then
                        local sp, onScreen = cam:WorldToViewportPoint(part.Position)
                        if onScreen then
                            local d = (Vector2.new(sp.X, sp.Y) - mid).Magnitude
                            if d < bestD then 
                                best, bestD = part, d 
                            end
                        end
                    end
                end
            end
        end
    end
    return best
end

-- ============================================================
-- AIM
-- ============================================================
RunService.RenderStepped:Connect(function()
    if not (Toggles.Aim_Silent and Toggles.Aim_Silent.Value) and not (Toggles.Aim_Assist and Toggles.Aim_Assist.Value) then 
        return 
    end
    
    local cam = workspace.CurrentCamera
    if not cam then return end
    
    local part = targetInFov()
    if part then
        if Toggles.Aim_Silent and Toggles.Aim_Silent.Value then
            cam.CFrame = CFrame.lookAt(cam.CFrame.Position, part.Position)
        elseif Toggles.Aim_Assist and Toggles.Aim_Assist.Value then
            cam.CFrame = cam.CFrame:Lerp(CFrame.lookAt(cam.CFrame.Position, part.Position), 0.15)
        end
    end
end)

-- ============================================================
-- HITBOX (Restore on toggle off)
-- ============================================================
local originalSizes = {}

RunService.Stepped:Connect(function()
    if not (Toggles.Cmb_Hitbox and Toggles.Cmb_Hitbox.Value) then 
        -- Restore all hitboxes
        for char, originalSize in pairs(originalSizes) do
            if char and char.Parent then
                local hrp = char:FindFirstChild('HumanoidRootPart')
                if hrp then
                    hrp.Size = originalSize
                end
            end
        end
        for k in pairs(originalSizes) do originalSizes[k] = nil end
        return 
    end
    
    local sz = Options.Cmb_HitboxSize.Value
    for _, p in ipairs(Players:GetPlayers()) do
        if p ~= LP then
            local char = p.Character
            if char then
                local hrp = char:FindFirstChild('HumanoidRootPart')
                if hrp then 
                    if not originalSizes[char] then
                        originalSizes[char] = hrp.Size 
                    end
                    hrp.Size = Vector3.new(sz, sz, sz) 
                end
            end
        end
    end
end)

-- ============================================================
-- AUTO-PARRY (No spam, no test-fire)
-- ============================================================
local parryRemote = nil
local lastParry = 0

task.spawn(function()
    local path = Options.Cmb_ParryRemote and Options.Cmb_ParryRemote.Value
    if not path or path == '' then return end
    
    local node = game
    for seg in string.gmatch(path, '[^%.]+') do
        local ok, nxt = pcall(function() return node[seg] end)
        if not ok or not nxt then 
            ReaperLibrary:Notify('Invalid Auto-Parry Remote Path', 4)
            return 
        end
        node = nxt
    end
    
    if typeof(node) == 'Instance' and node:IsA('RemoteEvent') then
        parryRemote = node
    else
        ReaperLibrary:Notify('Auto-Parry path is not a RemoteEvent', 4)
    end
end)

RunService.Heartbeat:Connect(function()
    if not (Toggles.Cmb_AutoParry and Toggles.Cmb_AutoParry.Value) or not parryRemote then return end
    if os.clock() - lastParry < 0.1 then return end 
    lastParry = os.clock()
    pcall(function() parryRemote:FireServer() end)
end)

return {}
