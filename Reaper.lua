local repo = 'https://raw.githubusercontent.com/nsncjb-source/Reaper.ui/main/'

-- 1. Download Library
local Library = loadstring(game:HttpGet(repo .. 'Library.lua'))()

-- 2. MOBILE DRAG FIX (Allows moving the UI on tablets)
local UIS = game:GetService('UserInputService')
if UIS.TouchEnabled then
    local function MobileDraggable(Instance, Cutoff)
        Instance.Active = true
        local dragging, dragInput, dragStart, startPos
        Instance.InputBegan:Connect(function(input)
            if input.UserInputType == Enum.UserInputType.Touch or input.UserInputType == Enum.UserInputType.MouseButton1 then
                dragging = true
                dragStart = input.Position
                startPos = Instance.Position
                input.Changed:Connect(function()
                    if input.UserInputState == Enum.UserInputState.End then dragging = false end
                end)
            end
        end)
        Instance.InputChanged:Connect(function(input)
            if input.UserInputType == Enum.UserInputType.Touch or input.UserInputType == Enum.UserInputType.MouseMovement then
                dragInput = input
            end
        end)
        UIS.InputChanged:Connect(function(input)
            if input == dragInput and dragging then
                local delta = input.Position - dragStart
                Instance.Position = UDim2.new(startPos.X.Scale, startPos.X.Offset + delta.X, startPos.Y.Scale, startPos.Y.Offset + delta.Y)
            end
        end)
    end
    Library.MakeDraggable = MobileDraggable
end

-- 3. Create Window
local Window = Library:CreateWindow({
    Title = 'Reaper', Center = true, AutoShow = true, TabPadding = 8, MenuFadeTime = 0.2,
})

local Tabs = {
    Combat   = Window:AddTab('Combat'),
    Movement = Window:AddTab('Movement'),
    Visual   = Window:AddTab('Visual'),
    Utility  = Window:AddTab('Utility'),
    Settings = Window:AddTab('Settings'),
}
getgenv().ReaperTabs = Tabs
getgenv().ReaperLibrary = Library

-- 4. Build UI Elements
-- Utility
local U = Tabs.Utility:AddLeftGroupbox('Universal')
U:AddToggle('Uni_AntiAFK', { Text = 'Anti-AFK', Default = true })

-- Visual
local V = Tabs.Visual:AddLeftGroupbox('Player ESP')
V:AddToggle('Esp_Enabled', { Text = 'Enable ESP', Default = false })
V:AddToggle('Esp_Box', { Text = 'Boxes', Default = true })
V:AddToggle('Esp_Name', { Text = 'Names', Default = true })

-- Movement
local M = Tabs.Movement:AddLeftGroupbox('Speed & Fly')
M:AddToggle('Move_Speed', { Text = 'Speed hack', Default = false })
M:AddSlider('Move_SpeedValue', { Text = 'Walk speed', Default = 16, Min = 0, Max = 200, Rounding = 0 })
M:AddToggle('Move_Fly', { Text = 'Fly', Default = false })
M:AddSlider('Move_FlySpeed', { Text = 'Fly speed', Default = 60, Min = 10, Max = 300, Rounding = 0 })

-- Combat
local C = Tabs.Combat:AddLeftGroupbox('Aim')
C:AddToggle('Aim_Silent', { Text = 'Silent aim', Default = false })

-- Mobile Toggle Button
if UIS.TouchEnabled then
    local btn = Instance.new('TextButton')
    btn.Name = 'ReaperMobileBtn'
    btn.Parent = Library.ScreenGui
    btn.Size = UDim2.new(0, 60, 0, 60)
    btn.Position = UDim2.new(0, 10, 0.5, -30)
    btn.BackgroundColor3 = Library.MainColor
    btn.BorderColor3 = Library.AccentColor
    btn.TextColor3 = Library.FontColor
    btn.Font = Library.Font
    btn.TextSize = 16
    btn.Text = 'UI'
    btn.ZIndex = 500
    btn.Active = true
    btn.Draggable = true
    btn.MouseButton1Click:Connect(function() task.spawn(Library.Toggle) end)
end

-- 5. Load Configuration (Optional)
-- Skip this if you don't want config saving
-- Library.Toggle() -- Forces the menu to open instantly

-- 6. THE LOGIC (Wired directly, no external files)
local Players = game:GetService('Players')
local RunService = game:GetService('RunService')
local Camera = workspace.CurrentCamera
local LP = Players.LocalPlayer

-- Speed & Jump Logic
RunService.Stepped:Connect(function()
    local char = LP.Character
    if char and char:FindFirstChildOfClass('Humanoid') then
        local hum = char.Humanoid
        if Toggles.Move_Speed.Value then hum.WalkSpeed = Options.Move_SpeedValue.Value end
        if Toggles.Move_Jump and Toggles.Move_Jump.Value then hum.JumpPower = Options.Move_JumpValue.Value end
    end
end)

-- Fly Logic
local flyBody
RunService.RenderStepped:Connect(function()
    local char = LP.Character
    local hrp = char and char:FindFirstChild('HumanoidRootPart')
    
    if Toggles.Move_Fly.Value and hrp then
        if not flyBody then
            flyBody = Instance.new('BodyVelocity')
            flyBody.MaxForce = Vector3.new(1e5, 1e5, 1e5)
            flyBody.Parent = hrp
        end
        local dir = Vector3.zero
        local cf = Camera.CFrame
        if UIS:IsKeyDown(Enum.KeyCode.W) then dir += cf.LookVector end
        if UIS:IsKeyDown(Enum.KeyCode.S) then dir -= cf.LookVector end
        if UIS:IsKeyDown(Enum.KeyCode.A) then dir -= cf.RightVector end
        if UIS:IsKeyDown(Enum.KeyCode.D) then dir += cf.RightVector end
        flyBody.Velocity = (dir.Magnitude > 0 and dir.Unit or dir) * Options.Move_FlySpeed.Value
    elseif flyBody then
        flyBody:Destroy()
        flyBody = nil
    end
end)

-- Combat Logic
RunService.RenderStepped:Connect(function()
    if Toggles.Aim_Silent.Value then
        local best, bestD = nil, 120
        local mid = Vector2.new(Camera.ViewportSize.X/2, Camera.ViewportSize.Y/2)
        for _, p in ipairs(Players:GetPlayers()) do
            if p ~= LP and p.Character and p.Character:FindFirstChild('Head') then
                local sp, onScreen = Camera:WorldToViewportPoint(p.Character.Head.Position)
                if onScreen then
                    local d = (Vector2.new(sp.X, sp.Y) - mid).Magnitude
                    if d < bestD then best, bestD = p.Character.Head, d end
                end
            end
        end
        if best then
            Camera.CFrame = CFrame.lookAt(Camera.CFrame.Position, best.Position)
        end
    end
end)

-- Anti-AFK
task.spawn(function()
    while task.wait(60) do
        if Toggles.Uni_AntiAFK.Value then
            pcall(function()
                game:GetService('VirtualUser'):CaptureController()
                game:GetService('VirtualUser'):ClickButton2(Vector2.new())
            end)
        end
    end
end)
