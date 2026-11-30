local Universal = {}
local caps = ReaperCaps

local VirtualUser = game:GetService('VirtualUser')
local HttpService = game:GetService('HttpService')

-- Anti-AFK
task.spawn(function()
    while task.wait(60) do
        if Toggles.Uni_AntiAFK and Toggles.Uni_AntiAFK.Value then
            pcall(function()
                VirtualUser:CaptureController()
                VirtualUser:ClickButton2(Vector2.new())
            end)
        end
    end
end)

function Universal.hop()
    local ok, res = pcall(function()
        return HttpService:JSONDecode(game:HttpGet(
            ('https://games.roblox.com/v1/games/%d/servers/Public?limit=100'):format(game.PlaceId)
        ))
    end)
    if not ok or not res or not res.data then
        return ReaperLibrary:Notify('Server hop failed', 3)
    end
    for _, s in ipairs(res.data) do
        if s.playing < s.maxPlayers and s.id ~= game.JobId then
            pcall(function()
                game:GetService('TeleportService'):TeleportToPlaceInstance(game.PlaceId, s.id)
            end)
            return
        end
    end
    ReaperLibrary:Notify('No open servers found', 3)
end

-- death-triggered hop
local Players = game:GetService('Players')
local function watchHum(char)
    local h = char:WaitForChild('Humanoid', 5)
    if not h then return end
    h.Died:Connect(function()
        if Toggles.Uni_ServerHop and Toggles.Uni_ServerHop.Value then
            task.wait(2); Universal.hop()
        end
    end)
end
if Players.LocalPlayer.Character then watchHum(Players.LocalPlayer.Character) end
Players.LocalPlayer.CharacterAdded:Connect(watchHum)

getgenv().ReaperFeatures = getgenv().ReaperFeatures or {}
getgenv().ReaperFeatures.Universal = Universal
return Universal
