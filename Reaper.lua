-- Reaper.UI entrypoint
-- Loads the modular loader and initializes the complete UI and feature set.

local rawBase = 'https://raw.githubusercontent.com/nsncjb-source/Reaper.ui/main/'

-- Minimal executor fallbacks for executors that expose some drawing/file APIs only.
if not Drawing then
    getgenv().Drawing = {
        new = function()
            return {
                Visible = false,
                Remove = function() end,
                Destroy = function() end,
                PointA = Vector2.zero,
                PointB = Vector2.zero,
                PointC = Vector2.zero,
                Position = Vector2.zero,
                Size = Vector2.zero,
                Color = Color3.new(),
                Thickness = 1,
                Filled = false,
                Text = '',
                Center = false,
                Outline = false,
            }
        end
    }
end

if not writefile then getgenv().writefile = function() end end
if not appendfile then getgenv().appendfile = function() end end
if not readfile then getgenv().readfile = function() return '' end end
if not isfile then getgenv().isfile = function() return false end end
if not isfolder then getgenv().isfolder = function() return false end end
if not makefolder then getgenv().makefolder = function() end end
if not listfiles then getgenv().listfiles = function() return {} end end

local ok, Loader = pcall(function()
    return loadstring(game:HttpGet(rawBase .. 'Loader.lua'))()
end)

if not ok or type(Loader) ~= 'table' or type(Loader.Init) ~= 'function' then
    warn('[Reaper] Failed to download Loader.lua')
    return
end

local initOk, initErr = pcall(Loader.Init, rawBase)
if not initOk then
    warn('[Reaper] Initialization failed: ' .. tostring(initErr))
end
