local repo = 'https://raw.githubusercontent.com/nsncjb-source/Reaper.ui/main/'
local Library = loadstring(game:HttpGet(repo .. 'Library.lua'))()
local ThemeManager = loadstring(game:HttpGet(repo .. 'addons/ThemeManager.lua'))()
local SaveManager = loadstring(game:HttpGet(repo .. 'addons/SaveManager.lua'))()

local Window = Library:CreateWindow({ Title = 'Reaper', Center = true, AutoShow = true })
local Tabs = {
    Combat   = Window:AddTab('Combat'),
    Movement = Window:AddTab('Movement'),
    Visual   = Window:AddTab('Visual'),
    Utility  = Window:AddTab('Utility'),
    Settings = Window:AddTab('Settings'),
}
getgenv().ReaperTabs = Tabs

ThemeManager:SetLibrary(Library); SaveManager:SetLibrary(Library)
SaveManager:IgnoreThemeSettings()
SaveManager:SetIgnoreIndexes({ 'MenuKeybind' })
ThemeManager:SetFolder('Reaper'); SaveManager:SetFolder('Reaper/configs')
SaveManager:BuildConfigSection(Tabs.Settings)
ThemeManager:ApplyToTab(Tabs.Settings)
