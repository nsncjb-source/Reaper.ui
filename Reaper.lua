-- Reaper.UI entrypoint
local rawBase = 'https://raw.githubusercontent.com/nsncjb-source/Reaper.ui/main/'

-- ============================================================
-- SAFE FALLBACKS FOR PARTIAL EXECUTORS
-- ============================================================
if not Drawing then
    getgenv().__ReaperFakeDrawing = true
    local FakeObject = {}
    FakeObject.__index = FakeObject

    function FakeObject:Remove() end
    function FakeObject:Destroy() end

    getgenv().Drawing = {
        new = function()
            return setmetatable({
                Visible = false,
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
            }, FakeObject)
        end
    }
end

if not writefile then getgenv().writefile = function() end end
if not readfile then getgenv().readfile = function() return '' end end
if not isfile then getgenv().isfile = function() return false end end
if not isfolder then getgenv().isfolder = function() return false end end
if not makefolder then getgenv().makefolder = function() end end
if not listfiles then getgenv().listfiles = function() return {} end end
-- ============================================================

-- ============================================================
-- LOAD LOADER.LUA
-- ============================================================
local ok, result = pcall(function()
    local source = game:HttpGet(rawBase .. 'Loader.lua')
    local chunk, compileErr = loadstring(source)
    if not chunk then error(compileErr) end
    return chunk()
end)

if not ok then
    warn('[Reaper] Failed to load Loader.lua:', tostring(result))
    return
end

if type(result) ~= 'table' or type(result.Init) ~= 'function' then
    warn('[Reaper] Loader.lua did not return a valid Init function.')
    return
end

-- ============================================================
-- INITIALIZE
-- ============================================================
local initOk, initErr = pcall(result.Init, rawBase)

if not initOk then
    warn('[Reaper] Initialization failed:', tostring(initErr))
end
