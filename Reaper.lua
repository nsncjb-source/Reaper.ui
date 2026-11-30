-- Reaper.UI entrypoint
local rawBase = 'https://raw.githubusercontent.com/nsncjb-source/Reaper.ui/main/'

-- These fallbacks keep the interface usable on executors with partial APIs.
if not Drawing then
    getgenv().__ReaperFakeDrawing = true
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
if not readfile then getgenv().readfile = function() return '' end end
if not isfile then getgenv().isfile = function() return false end end
if not isfolder then getgenv().isfolder = function() return false end end
if not makefolder then getgenv().makefolder = function() end end
if not listfiles then getgenv().listfiles = function() return {} end end

local ok, result = pcall(function()
    local source = game:HttpGet(rawBase .. 'Loader.lua')
    local chunk, compileErr = loadstring(source)
    if not chunk then error(compileErr) end
    return chunk()
end)

if not ok or type(result) ~= 'table' or type(result.Init) ~= 'function' then
    warn('[Reaper] Could not load Loader.lua:', tostring(result))
    return
end

local initOk, initErr = pcall(result.Init, rawBase)
if not initOk then
    warn('[Reaper] Initialization failed:', tostring(initErr))
end
