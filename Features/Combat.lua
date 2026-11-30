local Players = game:GetService('Players')
local RunService = game:GetService('RunService')
local Camera = workspace.CurrentCamera
local LP = Players.LocalPlayer

-- crude FPS detector: if the game has no player characters with Humanoid heads, bail
local function isFPSGame()
    local n = 0
    for _, p in ipairs(Players:GetPlayers()) do
        if p ~= LP and p.Character and p.Character:FindFirstChild('Head') then n = n + 1 end
    end
    return n > 0
end

if not isFPSGame() then
    ReaperLibrary:Notify('Combat features require a character-based FPS game', 4)
end

local function targetInFov()
    local best, bestD = nil, Options.Aim_FOV.Value
    local mid = Vector2.new(Camera.ViewportSize.X/2, Camera.ViewportSize.Y/2)
    local partName = Options.Aim_Part.Value or 'Head'
    for _, p in ipairs(Players:GetPlayers()) do
        if p == LP then continue end
        if Toggles.Aim_TeamCheck.Value and p.Team == LP.Team then continue end
        local char = p.Character; if not char then continue end
        local part = char:FindFirstChild(partName) or char:FindFirstChild('HumanoidRootPart')
        if not part then continue end
        local sp, onScreen = Camera:WorldToViewportPoint(part.Position)
        if not onScreen then continue end
        local d = (Vector2.new(sp.X, sp.Y) - mid).Magnitude
        if d < bestD then best, bestD = part, d end
    end
    return best
end

RunService.RenderStepped:Connect(function()
    if Toggles.Aim_Silent.Value then
        local part = targetInFov()
        if part then
            Camera.CFrame = CFrame.lookAt(Camera.CFrame.Position, part.Position)
        end
    end
    if Toggles.Aim_Assist.Value then
        local part = targetInFov()
        if part then
            Camera.CFrame = Camera.CFrame:Lerp(
                CFrame.lookAt(Camera.CFrame.Position, part.Position), 0.15)
        end
    end
end)

RunService.Stepped:Connect(function()
    if not Toggles.Cmb_Hitbox.Value then return end
    local sz = Options.Cmb_HitboxSize.Value
    for _, p in ipairs(Players:GetPlayers()) do
        if p == LP then continue end
        local char = p.Character; if not char then continue end
        local hrp = char:FindFirstChild('HumanoidRootPart')
        if hrp then hrp.Size = Vector3.new(sz, sz, sz) end
    end
end)

-- Auto-parry: user-supplied remote path
local parryRemote
task.spawn(function()
    local path = Options.Cmb_ParryRemote and Options.Cmb_ParryRemote.Value
    if not path or path == '' then return end
    local node = game
    for seg in string.gmatch(path, '[^%.]+') do
        local ok, nxt = pcall(function() return node[seg] end)
        if not ok or not nxt then return end
        node = nxt
    end
    if typeof(node) == 'Instance' and node:IsA('RemoteEvent') then
        parryRemote = node
    end
end)
RunService.Heartbeat:Connect(function()
    if not Toggles.Cmb_AutoParry.Value or not parryRemote then return end
    pcall(function() parryRemote:FireServer() end)
end)

return {}
