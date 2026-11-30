local Mobile = {}
local UIS = game:GetService('UserInputService')

if not UIS.TouchEnabled then return Mobile end -- Do nothing on PC

local btn = Instance.new('TextButton')
btn.Name = 'ReaperMobileBtn'
btn.Parent = ReaperLibrary.ScreenGui
btn.Size = UDim2.new(0, 60, 0, 60)
btn.Position = UDim2.new(0, 10, 0.5, -30)
btn.BackgroundColor3 = ReaperLibrary.MainColor
btn.BorderColor3 = ReaperLibrary.AccentColor
btn.TextColor3 = ReaperLibrary.FontColor
btn.Font = ReaperLibrary.Font
btn.TextSize = 16
btn.Text = 'UI'
btn.ZIndex = 500
btn.Active = true
btn.Draggable = true

local stroke = Instance.new('UIStroke', btn)
stroke.Color = ReaperLibrary.AccentColor
stroke.Thickness = 1

btn.MouseButton1Click:Connect(function()
    task.spawn(ReaperLibrary.Toggle)
end)

-- Optional: make it semi-transparent when the menu is open
game:GetService('RunService').RenderStepped:Connect(function()
    if ReaperLibrary.Unloaded then return end
    -- Check if the main window is visible (the Outer frame is the first child)
    local mainFrame = ReaperLibrary.ScreenGui:FindFirstChildWhichIsA('Frame')
    if mainFrame and mainFrame.Visible then
        btn.BackgroundTransparency = 0.5
        btn.TextTransparency = 0.5
    else
        btn.BackgroundTransparency = 0
        btn.TextTransparency = 0
    end
end)

return Mobile
