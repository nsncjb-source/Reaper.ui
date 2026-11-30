local repo = 'https://raw.githubusercontent.com/nsncjb-source/Reaper.ui/main/'
local success, loaderCode = pcall(function()
    return game:HttpGet(repo .. 'Loader.lua')
end)

if success then
    local Loader = loadstring(loaderCode)()
    Loader.Init(repo)
else
    print('[Reaper] Failed to fetch Loader.lua from GitHub.')
end
