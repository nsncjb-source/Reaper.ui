local Mobile = {}
local UIS = game:GetService('UserInputService')
local RunService = game:GetService('RunService')

if not UIS.TouchEnabled then return Mobile end -- Do nothing on PC

-- ============================================================
-- FLOATING MENU BUTTON
-- ============================================================
local btn = Instance.new('TextButton')
btn.Name = 'ReaperMobileBtn'
btn.Parent = ReaperLibrary.ScreenGui
btn.Size = UDim2.new(0, 60, 0, 60)
btn.Position = UDim2.new(0, 10, 0.5, -30) -- Start on the left middle
btn.BackgroundColor3 = ReaperLibrary.MainColor
btn.BorderColor3 = ReaperLibrary.AccentColor
btn.TextColor3 = ReaperLibrary.FontColor
btn.Font = ReaperLibrary.Font
btn.TextSize = 16
btn.Text = 'UI'
btn.ZIndex = 500
btn.Active = true
btn.ClipsDescendants = true
btn.AutoButtonColor = false

local stroke = Instance.new('UIStroke', btn)
stroke.Color = ReaperLibrary.AccentColor
stroke.Thickness = 1

-- ============================================================
-- CLICK HANDLER (Reliable on mobile)
-- ============================================================
btn.Activated:Connect(function()
    task.spawn(ReaperLibrary.Toggle)
end)

-- ============================================================
-- DRAG HANDLER (Replaces deprecated .Draggable)
-- ============================================================
local dragging = false
local dragStart, startPos

btn.InputBegan:Connect(function(input)
    if input.UserInputType == Enum.UserInputType.Touch or input.UserInputType == Enum.UserInputType.MouseButton1 then
        dragging = true
        dragStart = input.Position
        startPos = btn.Position
        
        input.Changed:Connect(function()
            if input.UserInputState == Enum.UserInputState.End then
                dragging = false
            end
        end)
    end
end)

btn.InputChanged:Connect(function(input)
    if input.UserInputType == Enum.UserInputType.Touch or input.UserInputType == Enum.UserInputType.MouseMovement then
        if dragging then
            local delta = input.Position - dragStart
            -- Clamp so the button doesn't go off-screen
            local newX = math.clamp(startPos.X.Offset + delta.X, 0, workspace.CurrentCamera.ViewportSize.X - 60)
            local newY = math.clamp(startPos.Y.Offset + delta.Y, 0, workspace.CurrentCamera.ViewportSize.Y - 60)
            btn.Position = UDim2.new(0, newX, 0, newY)
        end
    end
end)

-- ============================================================
-- TRANSPARENCY LOOP (Safe check)
-- ============================================================
RunService.RenderStepped:Connect(function()
    if not ReaperLibrary or not ReaperLibrary.ScreenGui or ReaperLibrary.Unloaded then return end
    
    local mainFrame = ReaperLibrary.ScreenGui:FindFirstChildWhichIsA('Frame')
    if mainFrame and mainFrame.Visible then
        btn.BackgroundTransparency = 0.5
        btn.TextTransparency = 0.5
        stroke.Transparency = 0.5
    else
        btn.BackgroundTransparency = 0
        btn.TextTransparency = 0
        stroke.Transparency = 0
    end
end)

return Mobile
