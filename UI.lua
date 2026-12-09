-- ============================================================
-- SAFETY CHECKS (Prevents the UI from crashing if Loader failed)
-- ============================================================
local ReaperLibrary = getgenv().ReaperLibrary
local ReaperTabs = getgenv().ReaperTabs
local ReaperCaps = getgenv().ReaperCaps or {}

if not ReaperLibrary or not ReaperTabs then
    warn('[Reaper] UI.lua loaded without ReaperLibrary or ReaperTabs. Aborting.')
    return
end

local L, T = ReaperLibrary, ReaperTabs
local caps = ReaperCaps

-- ============================================================
-- UNIVERSAL
-- ============================================================
local U = T.Utility:AddLeftGroupbox('Universal')
U:AddToggle('Uni_AntiAFK', { Text = 'Anti-AFK', Default = true })
U:AddToggle('Uni_ServerHop', { Text = 'Server hop on death', Default = false })

U:AddButton({ Text = 'Hop now', Func = function()
    local Universal = getgenv().ReaperFeatures and getgenv().ReaperFeatures.Universal
    if Universal and Universal.hop then
        Universal.hop()
    else
        L:Notify('Universal module not loaded yet!', 3)
    end
end })

U:AddButton({ Text = 'Rejoin', Func = function()
    pcall(function()
        game:GetService('TeleportService'):TeleportToPlaceInstance(game.PlaceId, game.JobId)
    end)
end })

-- ============================================================
-- VISUAL
-- ============================================================
local V = T.Visual:AddLeftGroupbox('Player ESP')
V:AddToggle('Esp_Enabled', { Text = 'Enable ESP', Default = false })
V:AddToggle('Esp_TeamCheck', { Text = 'Team check', Default = true })
V:AddToggle('Esp_Box', { Text = 'Boxes', Default = true })
V:AddToggle('Esp_Name', { Text = 'Names', Default = true })
V:AddToggle('Esp_Health', { Text = 'Health', Default = true })
V:AddToggle('Esp_Tracer', { Text = 'Tracers', Default = false })
V:AddSlider('Esp_MaxDistance', { Text = 'Max distance', Default = 500, Min = 50, Max = 2000, Rounding = 0 })
V:AddLabel('Box color'):AddColorPicker('Esp_BoxColor', { Default = Color3.fromRGB(255, 60, 60) })
V:AddLabel('Tracer color'):AddColorPicker('Esp_TracerColor', { Default = Color3.fromRGB(255, 60, 60) })

if not caps.Drawing then
    V:AddLabel('Drawing unavailable — ESP disabled on this executor')
end

-- ============================================================
-- MOVEMENT
-- ============================================================
local M = T.Movement:AddLeftGroupbox('Speed & Fly')
M:AddToggle('Move_Speed', { Text = 'Speed hack', Default = false })
M:AddSlider('Move_SpeedValue', { Text = 'Walk speed', Default = 16, Min = 0, Max = 200, Rounding = 0 })
M:AddToggle('Move_Jump', { Text = 'Jump power', Default = false })
M:AddSlider('Move_JumpValue', { Text = 'Jump power', Default = 50, Min = 0, Max = 500, Rounding = 0 })
M:AddToggle('Move_Fly', { Text = 'Fly', Default = false })
M:AddSlider('Move_FlySpeed', { Text = 'Fly speed', Default = 60, Min = 10, Max = 300, Rounding = 0 })
M:AddLabel('Fly key'):AddKeyPicker('Move_FlyKey', { Default = 'F', Mode = 'Toggle', SyncToggleState = true, Text = 'Fly' })
M:AddToggle('Move_Noclip', { Text = 'Noclip', Default = false })

-- ============================================================
-- COMBAT (FPS ONLY)
-- ============================================================
local C = T.Combat:AddLeftGroupbox('Aim')
C:AddToggle('Aim_Silent', { Text = 'Silent aim', Default = false })
C:AddToggle('Aim_Assist', { Text = 'Aim assist', Default = false })
C:AddSlider('Aim_FOV', { Text = 'FOV radius', Default = 120, Min = 20, Max = 400, Rounding = 0 })
C:AddDropdown('Aim_Part', { Text = 'Target part', Values = { 'Head', 'HumanoidRootPart', 'Torso' }, Default = 'Head' })
C:AddToggle('Aim_TeamCheck', { Text = 'Team check', Default = true })
C:AddToggle('Cmb_Hitbox', { Text = 'Hitbox expander', Default = false })
C:AddSlider('Cmb_HitboxSize', { Text = 'Hitbox size', Default = 6, Min = 2, Max = 20, Rounding = 1 })

local C2 = T.Combat:AddRightGroupbox('Triggers')
C2:AddToggle('Cmb_AutoParry', { Text = 'Auto parry', Default = false })
C2:AddInput('Cmb_ParryRemote', { 
    Text = 'Parry remote path', 
    Placeholder = 'ReplicatedStorage.Remote',
    Callback = function(Value)
        -- Safely update the combat module with the new remote path
        local Combat = getgenv().ReaperFeatures and getgenv().ReaperFeatures.Combat
        if Combat and Combat.LoadParry then
            Combat.LoadParry()
        end
    end
})
