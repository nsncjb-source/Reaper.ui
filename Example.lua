-- Reaper.UI Example Script
-- Written by the Kitty (and the Senior Dev)
-- This is a demonstration of how to use Reaper.ui in your own script.

-- ============================================================
-- 1. LOAD THE ENTRYPOINT
-- ============================================================
local repo = 'https://raw.githubusercontent.com/nsncjb-source/Reaper.ui/main/'

-- Load Reaper.lua (which loads Loader.lua, Library.lua, UI.lua, and all features)
local success, err = pcall(function()
    loadstring(game:HttpGet(repo .. 'Reaper.lua'))()
end)

if not success then
    warn('[Reaper Example] Failed to load Reaper.lua:', tostring(err))
    return
end

-- Wait for the library to initialize
task.wait(1)

-- ============================================================
-- 2. CHECK IF THE LIBRARY LOADED
-- ============================================================
local Library = getgenv().ReaperLibrary
local Tabs = getgenv().ReaperTabs

if not Library or not Tabs then
    warn('[Reaper Example] ReaperLibrary or ReaperTabs not found. The loader may have failed.')
    return
end

-- ============================================================
-- 3. USE THE LIBRARY
-- ============================================================
-- The Library is already created by Loader.lua. You can access it via getgenv().ReaperLibrary.
-- The Tabs are already created by Loader.lua. You can access them via getgenv().ReaperTabs.

-- Example: Add a new toggle to the Utility tab
Tabs.Utility:AddToggle('MyExampleToggle', {
    Text = 'This is an example toggle',
    Default = false,
    Tooltip = 'This is a tooltip for the example toggle',
    Callback = function(Value)
        print('[Reaper Example] MyExampleToggle changed to:', Value)
    end
})

-- Example: Add a new button to the Utility tab
Tabs.Utility:AddButton({
    Text = 'Example Button',
    Func = function()
        Library:Notify('You clicked the example button!', 3)
    end,
    Tooltip = 'This is a tooltip for the example button'
})

-- Example: Add a slider to the Utility tab
Tabs.Utility:AddSlider('MyExampleSlider', {
    Text = 'Example Slider',
    Default = 50,
    Min = 0,
    Max = 100,
    Rounding = 0,
    Callback = function(Value)
        print('[Reaper Example] MyExampleSlider changed to:', Value)
    end
})

-- Example: Add a dropdown to the Utility tab
Tabs.Utility:AddDropdown('MyExampleDropdown', {
    Text = 'Example Dropdown',
    Values = { 'Option 1', 'Option 2', 'Option 3' },
    Default = 1,
    Callback = function(Value)
        print('[Reaper Example] MyExampleDropdown changed to:', Value)
    end
})

-- Example: Add a keybind to the Utility tab
Tabs.Utility:AddLabel('Example Keybind'):AddKeyPicker('MyExampleKeybind', {
    Default = 'F',
    Mode = 'Toggle',
    Text = 'Example Keybind',
    Callback = function(Value)
        print('[Reaper Example] MyExampleKeybind clicked:', Value)
    end
})

-- Example: Add a color picker to the Utility tab
Tabs.Utility:AddLabel('Example Color'):AddColorPicker('MyExampleColor', {
    Default = Color3.fromRGB(255, 60, 60),
    Title = 'Example Color',
    Callback = function(Value)
        print('[Reaper Example] MyExampleColor changed to:', Value)
    end
})

-- ============================================================
-- 4. SAFE ONCHANGED LISTENERS
-- ============================================================
-- Wait a moment for the UI elements to be created
task.wait(0.1)

-- Example: Listen to a toggle's value change (with safety check)
if Toggles.MyExampleToggle then
    Toggles.MyExampleToggle:OnChanged(function()
        print('[Reaper Example] MyExampleToggle is now:', Toggles.MyExampleToggle.Value)
    end)
else
    warn('[Reaper Example] MyExampleToggle not found. Cannot attach OnChanged listener.')
end

-- Example: Listen to a slider's value change (with safety check)
if Options.MyExampleSlider then
    Options.MyExampleSlider:OnChanged(function()
        print('[Reaper Example] MyExampleSlider is now:', Options.MyExampleSlider.Value)
    end)
else
    warn('[Reaper Example] MyExampleSlider not found. Cannot attach OnChanged listener.')
end

-- ============================================================
-- 5. CLEANUP
-- ============================================================
-- If you want to unload the library, you can call:
-- Library:Unload()

print('[Reaper Example] Loaded successfully!')
