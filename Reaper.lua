local repo = 'https://raw.githubusercontent.com/nsncjb-source/Reaper.ui/main/'

-- 1. DELTA BYPASS: We fake the Drawing library so Linoria doesn't crash
if not Drawing then
    getgenv().Drawing = {
        new = function(type)
            return {
                Visible = false, Remove = function() end, 
                PointA = Vector2.zero, PointB = Vector2.zero, PointC = Vector2.zero,
                Color = Color3.new(), Thickness = 1, Filled = false
            }
        end
    }
end

-- Fake the file system if Delta blocks it
if not writefile then
    getgenv().writefile = function() end
    getgenv().readfile = function() return "" end
    getgenv().isfile = function() return false end
    getgenv().makefolder = function() end
end

-- 2. Load the Core Libraries
local Library = loadstring(game:HttpGet(repo .. 'Library.lua'))()
local ThemeManager = loadstring(game:HttpGet(repo .. 'addons/ThemeManager.lua'))()
local SaveManager = loadstring(game:HttpGet(repo .. 'addons/SaveManager.lua'))()

-- 3. Mobile Drag Fix (Overwrite Linoria's PC drag logic)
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

-- 4. Create the Hub Window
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

-- 5. Hook up Theme & Save Managers
ThemeManager:SetLibrary(Library)
SaveManager:SetLibrary(Library)
SaveManager:IgnoreThemeSettings()
ThemeManager:SetFolder('Reaper')
SaveManager:SetFolder('Reaper/configs')
ThemeManager:ApplyToTab(Tabs.Settings)
SaveManager:BuildConfigSection(Tabs.Settings)

-- 6. Build the Features (UI only)
local U = Tabs.Utility:AddLeftGroupbox('Universal')
U:AddToggle('Uni_AntiAFK', { Text = 'Anti-AFK', Default = true })

local V = Tabs.Visual:AddLeftGroupbox('Player ESP')
V:AddToggle('Esp_Enabled', { Text = 'Enable ESP', Default = false })

local M = Tabs.Movement:AddLeftGroupbox('Speed & Fly')
M:AddToggle('Move_Speed', { Text = 'Speed hack', Default = false })
M:AddSlider('Move_SpeedValue', { Text = 'Walk speed', Default = 16, Min = 0, Max = 200, Rounding = 0 })
M:AddToggle('Move_Fly', { Text = 'Fly', Default = false })
M:AddSlider('Move_FlySpeed', { Text = 'Fly speed', Default = 60, Min = 10, Max = 300, Rounding = 0 })

-- 7. Mobile Toggle Button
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

-- Force UI to stay open
Library:Toggle()

-- Let UI settle before logic
task.wait(1)

-- 8. THE LOGIC
local Players = game:GetService('Players')
local RunService = game:GetService('RunService')
local Camera = workspace.CurrentCamera
local LP = Players.LocalPlayer

RunService.Stepped:Connect(function()
    local char = LP.Character
    if char and char:FindFirstChildOfClass('Humanoid') then
        local hum = char.Humanoid
        if Toggles.Move_Speed and Toggles.Move_Speed.Value then 
            hum.WalkSpeed = Options.Move_SpeedValue.Value 
        end
    end
end)

local flyBody
RunService.RenderStepped:Connect(function()
    local char = LP.Character
    local hrp = char and char:FindFirstChild('HumanoidRootPart')
    
    if Toggles.Move_Fly and Toggles.Move_Fly.Value and hrp then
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
        if UIS:IsKeyDown(Enum.KeyCode.Space) then dir += Vector3.new(0,1,0) end
        
        if dir.Magnitude > 0 then
            flyBody.Velocity = dir.Unit * Options.Move_FlySpeed.Value
        else
            flyBody.Velocity = Vector3.zero
        end
    elseif flyBody then
        flyBody:Destroy()
        flyBody = nil
    end
end)

task.spawn(function()
    while task.wait(60) do
        if Toggles.Uni_AntiAFK and Toggles.Uni_AntiAFK.Value then
            pcall(function()
                game:GetService('VirtualUser'):CaptureController()
                game:GetService('VirtualUser'):ClickButton2(Vector2.new())
            end)
        end
    end
end)
