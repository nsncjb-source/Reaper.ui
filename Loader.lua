local Loader = {}
local HttpService = game:GetService('HttpService')

function Loader.Init(repo)
    -- 1. Download Core Libraries
    local Library = loadstring(game:HttpGet(repo .. 'Library.lua'))()
    local ThemeManager = loadstring(game:HttpGet(repo .. 'addons/ThemeManager.lua'))()
    local SaveManager = loadstring(game:HttpGet(repo .. 'addons/SaveManager.lua'))()
    
    -- 2. Expose to global environment
    getgenv().ReaperLibrary = Library
    getgenv().ReaperCaps = {
        Drawing = (typeof(Drawing) == 'table' and typeof(Drawing.new) == 'function'),
        Syn     = (typeof(syn) == 'table') and true or false,
    }
    
    -- 3. Create Window
    local Window = Library:CreateWindow({
        Title = 'Reaper', Center = true, AutoShow = true,
        TabPadding = 8, MenuFadeTime = 0.2,
    })
    
    getgenv().ReaperTabs = {
        Combat   = Window:AddTab('Combat'),
        Movement = Window:AddTab('Movement'),
        Visual   = Window:AddTab('Visual'),
        Utility  = Window:AddTab('Utility'),
        Settings = Window:AddTab('Settings'),
    }
    
    -- 4. Hook Addons
    ThemeManager:SetLibrary(Library)
    SaveManager:SetLibrary(Library)
    SaveManager:IgnoreThemeSettings()
    SaveManager:SetIgnoreIndexes({ 'MenuKeybind' })
    ThemeManager:SetFolder('Reaper')
    SaveManager:SetFolder('Reaper/configs')
    ThemeManager:ApplyToTab(ReaperTabs.Settings)
    SaveManager:BuildConfigSection(ReaperTabs.Settings)
    
    -- 5. Force Menu Open
    Library:Toggle()
    
    -- 6. Load UI Elements
    local uiSuccess, uiErr = pcall(function()
        loadstring(game:HttpGet(repo .. 'UI.lua'))()
    end)
    if not uiSuccess then
        Library:Notify('[Reaper] Failed to load UI: ' .. tostring(uiErr), 5)
        return
    end

    -- 7. Dynamically Load Features from GitHub API
    local apiUrl = 'https://api.github.com/repos/nsncjb-source/Reaper.ui/contents/Features?ref=main'
    local success, response = pcall(function() return game:HttpGet(apiUrl) end)
    
    if success then
        local decoded = HttpService:JSONDecode(response)
        if type(decoded) == 'table' then
            for _, file in ipairs(decoded) do
                if file.name:match('%.lua$') then
                    local rawUrl = repo .. 'Features/' .. file.name
                    local loadOk, err = pcall(function()
                        loadstring(game:HttpGet(rawUrl))()
                    end)
                    if not loadOk then
                        Library:Notify(('[Reaper] %s failed: %s'):format(file.name, tostring(err)), 5)
                    end
                end
            end
        end
    else
        Library:Notify('[Reaper] Failed to fetch feature list from GitHub API', 5)
    end

    -- 8. Load Config
    SaveManager:LoadAutoloadConfig()
end

return Loader
