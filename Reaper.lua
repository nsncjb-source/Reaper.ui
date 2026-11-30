local repo = 'https://raw.githubusercontent.com/nsncjb-source/Reaper.ui/main/'

-- capability probe (executor-agnostic)
local caps = {
    Drawing  = (typeof(Drawing) == 'table' and typeof(Drawing.new) == 'function'),
    File     = (typeof(writefile) == 'function' and typeof(isfile) == 'function'),
    Protect  = (typeof(protectgui) == 'function' or (syn and syn.protect_gui)) and true or false,
    Syn      = (typeof(syn) == 'table') and true or false,
}
getgenv().ReaperCaps = caps

local Library = loadstring(game:HttpGet(repo .. 'Library.lua'))()
local ThemeManager = loadstring(game:HttpGet(repo .. 'addons/ThemeManager.lua'))()
local SaveManager = loadstring(game:HttpGet(repo .. 'addons/SaveManager.lua'))()

local Window = Library:CreateWindow({
    Title = 'Reaper', Center = true, AutoShow = true,
    TabPadding = 8, MenuFadeTime = 0.2,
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

ThemeManager:SetLibrary(Library)
SaveManager:SetLibrary(Library)
SaveManager:IgnoreThemeSettings()
SaveManager:SetIgnoreIndexes({ 'MenuKeybind' })
ThemeManager:SetFolder('Reaper')
SaveManager:SetFolder('Reaper/configs')
ThemeManager:ApplyToTab(Tabs.Settings)
SaveManager:BuildConfigSection(Tabs.Settings)

-- ==========================================
-- THIS IS THE MISSING PART:
-- 1. Load the UI elements
-- 2. Load the feature logic
-- ==========================================

loadstring(game:HttpGet(repo .. 'UI.lua'))()

for _, name in ipairs({ 'Universal', 'Visual', 'Movement', 'Combat' }) do
    local ok, err = pcall(function()
        return loadstring(game:HttpGet(repo .. 'Features/' .. name .. '.lua'))()
    end)
    if not ok then
        Library:Notify(('[Reaper] %s failed: %s'):format(name, tostring(err)), 5)
    end
end

SaveManager:LoadAutoloadConfig()
