local Loader = {}

local function download(repo, path)
    local ok, source = pcall(game.HttpGet, game, repo .. path)
    if not ok then
        return nil, source
    end

    local chunk, compileErr = loadstring(source)
    if not chunk then
        return nil, compileErr
    end

    local runOk, result = pcall(chunk)
    if not runOk then
        return nil, result
    end

    return result
end

function Loader.Init(repo)
    repo = repo or 'https://raw.githubusercontent.com/nsncjb-source/Reaper.ui/main/'

    local Library, libraryErr = download(repo, 'Library.lua')
    if not Library then
        warn('[Reaper] Failed to load Library.lua: ' .. tostring(libraryErr))
        return false
    end

    local ThemeManager, themeErr = download(repo, 'addons/ThemeManager.lua')
    local SaveManager, saveErr = download(repo, 'addons/SaveManager.lua')

    if not ThemeManager or not SaveManager then
        warn('[Reaper] Failed to load managers', tostring(themeErr), tostring(saveErr))
    end

    getgenv().ReaperLibrary = Library
    getgenv().ReaperCaps = {
        Drawing = (typeof(Drawing) == 'table' and typeof(Drawing.new) == 'function'),
        Syn = (typeof(syn) == 'table'),
    }

    local Window = Library:CreateWindow({
        Title = 'Reaper',
        Center = true,
        AutoShow = true,
        TabPadding = 8,
        MenuFadeTime = 0.2,
    })

    getgenv().ReaperTabs = {
        Combat = Window:AddTab('Combat'),
        Movement = Window:AddTab('Movement'),
        Visual = Window:AddTab('Visual'),
        Utility = Window:AddTab('Utility'),
        Settings = Window:AddTab('Settings'),
    }

    if ThemeManager then
        ThemeManager:SetLibrary(Library)
        ThemeManager:SetFolder('Reaper')
        ThemeManager:ApplyToTab(ReaperTabs.Settings)
    end

    if SaveManager then
        SaveManager:SetLibrary(Library)
        SaveManager:IgnoreThemeSettings()
        SaveManager:SetIgnoreIndexes({ 'MenuKeybind' })
        SaveManager:SetFolder('Reaper/configs')
        SaveManager:BuildConfigSection(ReaperTabs.Settings)
    end

    local uiOk, uiErr = pcall(function()
        local sourceOk, source = pcall(game.HttpGet, game, repo .. 'UI.lua')
        if not sourceOk then error(source) end
        local chunk, compileErr = loadstring(source)
        if not chunk then error(compileErr) end
        return chunk()
    end)

    if not uiOk then
        Library:Notify('[Reaper] Failed to load UI: ' .. tostring(uiErr), 5)
        warn('[Reaper] UI error:', uiErr)
        return false
    end

    local features = {
        'Combat.lua',
        'Movement.lua',
        'Visual.lua',
        'Universial.lua',
        'Mobile.lua',
    }

    for _, name in ipairs(features) do
        local featureOk, featureErr = pcall(function()
            local sourceOk, source = pcall(game.HttpGet, game, repo .. 'Features/' .. name)
            if not sourceOk then error(source) end
            local chunk, compileErr = loadstring(source)
            if not chunk then error(compileErr) end
            return chunk()
        end)

        if not featureOk then
            Library:Notify(('[Reaper] %s failed: %s'):format(name, tostring(featureErr)), 5)
            warn('[Reaper]', name, 'error:', featureErr)
        end
    end

    if SaveManager then
        SaveManager:LoadAutoloadConfig()
    end

    Library:Toggle()
    return true
end

return Loader
