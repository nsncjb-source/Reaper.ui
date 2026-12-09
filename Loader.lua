local Loader = {}

local function download(repo, path)
    local sourceOk, source = pcall(game.HttpGet, game, repo .. path)
    if not sourceOk then return nil, source end

    local chunk, compileErr = loadstring(source)
    if not chunk then return nil, compileErr end

    local runOk, result = pcall(chunk)
    if not runOk then return nil, result end

    return result
end

function Loader.Init(repo)
    repo = repo or 'https://raw.githubusercontent.com/nsncjb-source/Reaper.ui/main/'

    -- Make sure the repo string ends with a slash so path concatenation works
    if not repo:match('/$') then
        repo = repo .. '/'
    end

    -- ============================================================
    -- LOAD LIBRARY
    -- ============================================================
    local Library, libraryErr = download(repo, 'Library.lua')
    if not Library then
        warn('[Reaper] Failed to load Library.lua:', tostring(libraryErr))
        return false
    end

    getgenv().ReaperLibrary = Library
    getgenv().ReaperCaps = {
        Drawing = (not getgenv().__ReaperFakeDrawing)
            and (typeof(Drawing) == 'table' and typeof(Drawing.new) == 'function'),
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

    -- ============================================================
    -- LOAD ADDONS (ThemeManager / SaveManager)
    -- ============================================================
    local ThemeManager = download(repo, 'addons/ThemeManager.lua')
    local SaveManager = download(repo, 'addons/SaveManager.lua')

    if ThemeManager then
        local ok, err = pcall(function()
            ThemeManager:SetLibrary(Library)
            ThemeManager:SetFolder('Reaper')
            ThemeManager:ApplyToTab(ReaperTabs.Settings)
        end)
        if not ok then warn('[Reaper] ThemeManager error:', err) end
    else
        warn('[Reaper] ThemeManager unavailable')
    end

    if SaveManager then
        local ok, err = pcall(function()
            SaveManager:SetLibrary(Library)
            SaveManager:IgnoreThemeSettings()
            SaveManager:SetIgnoreIndexes({ 'MenuKeybind' })
            SaveManager:SetFolder('Reaper/configs')
            SaveManager:BuildConfigSection(ReaperTabs.Settings)
        end)
        if not ok then warn('[Reaper] SaveManager error:', err) end
    else
        warn('[Reaper] SaveManager unavailable')
    end

    -- ============================================================
    -- LOAD UI
    -- ============================================================
    local uiOk, uiErr = pcall(function()
        local sourceOk, source = pcall(game.HttpGet, game, repo .. 'UI.lua')
        if not sourceOk then error(source) end

        local chunk, compileErr = loadstring(source)
        if not chunk then error(compileErr) end
        chunk()
    end)

    if not uiOk then
        warn('[Reaper] Failed to load UI:', tostring(uiErr))
        Library:Notify('[Reaper] Failed to load UI: ' .. tostring(uiErr), 5)
        return false
    end

    -- ============================================================
    -- LOAD FEATURE MODULES
    -- ============================================================
    local features = {
        'Combat.lua',
        'Movement.lua',
        'Visual.lua',
        'Universal.lua', -- FIXED: was 'Universial.lua'
        'Mobile.lua',
    }

    for _, name in ipairs(features) do
        local featureOk, featureErr = pcall(function()
            local sourceOk, source = pcall(game.HttpGet, game, repo .. 'Features/' .. name)
            if not sourceOk then error(source) end

            local chunk, compileErr = loadstring(source)
            if not chunk then error(compileErr) end
            chunk()
        end)

        if not featureOk then
            warn('[Reaper]', name, 'error:', tostring(featureErr))
            Library:Notify(('[Reaper] %s failed: %s'):format(name, tostring(featureErr)), 5)
        end
    end

    -- ============================================================
    -- LOAD AUTOLOAD CONFIG
    -- ============================================================
    if SaveManager then
        local ok, err = pcall(SaveManager.LoadAutoloadConfig, SaveManager)
        if not ok then warn('[Reaper] Autoload config error:', err) end
    end

    Library:Notify('[Reaper] Loaded successfully', 3)
    return true
end

return Loader
