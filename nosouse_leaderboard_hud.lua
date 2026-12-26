--!optimize 2
-- Managed by NOSOUSE REJOIN v5.2 SVIP-A10: Ultra-Light PS99 Auto Leaderboard HUD (v6)
local LB_HUD_VER = 6
local okG, genv = pcall(function() return type(getgenv) == "function" and getgenv() or nil end)
if not okG then genv = nil end
local userCfg = (genv and type(genv.__NOSOUSE_LB_CFG) == "table" and genv.__NOSOUSE_LB_CFG) or {}
local PS99_GAME_ID = tonumber(userCfg.game_id) or 3317771874
local HEAD_START_DELAY = tonumber(userCfg.head_start_delay) or 20
if genv and genv.__NOSOUSE_LB_HUD_VER == LB_HUD_VER and genv.__NOSOUSE_LB_HUD_ACTIVE == true then return end
if genv and type(genv.__NOSOUSE_LB_HUD_CLEANUP) == "function" then pcall(genv.__NOSOUSE_LB_HUD_CLEANUP); genv.__NOSOUSE_LB_HUD_CLEANUP = nil end
if genv then genv.__NOSOUSE_LB_HUD_VER = LB_HUD_VER; genv.__NOSOUSE_LB_HUD_ACTIVE = true end

task.spawn(function()
    local function isAlive() return (not genv) or (genv.__NOSOUSE_LB_HUD_VER == LB_HUD_VER and genv.__NOSOUSE_LB_HUD_ACTIVE == true) end
    local function clearGuard() if genv and genv.__NOSOUSE_LB_HUD_VER == LB_HUD_VER then genv.__NOSOUSE_LB_HUD_ACTIVE = false; genv.__NOSOUSE_LB_HUD_VER = nil; genv.__NOSOUSE_LB_HUD_CLEANUP = nil end end
    local okMain = pcall(function()
        if not game:IsLoaded() then pcall(function() game.Loaded:Wait() end) end
        if not isAlive() then return end
        local gid = tonumber(game.GameId) or 0
        if gid <= 0 then
            local gidEnd = os.clock() + 10
            while gid <= 0 and os.clock() < gidEnd and isAlive() do task.wait(0.25); gid = tonumber(game.GameId) or 0 end
        end
        if gid ~= PS99_GAME_ID or not isAlive() then clearGuard(); return end
        local Players = game:GetService("Players")
        local ReplicatedStorage = game:GetService("ReplicatedStorage")
        local UserInputService = game:GetService("UserInputService")
        local CoreGui = nil; pcall(function() CoreGui = game:GetService("CoreGui") end)
        local lp = Players.LocalPlayer
        while not lp and isAlive() do task.wait(0.2); lp = Players.LocalPlayer end
        if not lp or not isAlive() then clearGuard(); return end
        local ps99Deadline = os.clock() + 60
        while os.clock() < ps99Deadline and isAlive() do
            local ready = false
            pcall(function() local lib = ReplicatedStorage:FindFirstChild("Library"); ready = (lib ~= nil and lib:GetAttribute("IsLoaded") == true and lp:GetAttribute("__LOADED") == true) end)
            if ready then break end
            task.wait(0.5)
        end
        if not isAlive() then return end
        if HEAD_START_DELAY > 0 then
            local waitUntil = os.clock() + HEAD_START_DELAY
            while os.clock() < waitUntil and isAlive() do task.wait(math.min(1.0, waitUntil - os.clock())) end
        end
        if not isAlive() then return end
        local sg = Instance.new("ScreenGui"); sg.Name = "Auto_Leaderboard_HUD"; sg.ResetOnSpawn = false; sg.DisplayOrder = 1000
        local mounted = false
        for _, parentGui in ipairs({ (type(gethui) == "function" and select(2, pcall(gethui))), CoreGui, lp:FindFirstChildOfClass("PlayerGui") }) do
            if parentGui then
                pcall(function() local old = parentGui:FindFirstChild("Auto_Leaderboard_HUD"); if old then old:Destroy() end end)
                if pcall(function() sg.Parent = parentGui end) and sg.Parent == parentGui then mounted = true; break end
            end
        end
        if not mounted then pcall(function() sg:Destroy() end); clearGuard(); return end
        local frame = Instance.new("Frame"); frame.Size = UDim2.new(0, 275, 0, 110); frame.Position = UDim2.new(1, -287, 0, 56)
        frame.BackgroundColor3 = Color3.fromRGB(16, 18, 22); frame.BackgroundTransparency = 0.15; frame.BorderSizePixel = 0; frame.Active = true; frame.Parent = sg
        Instance.new("UICorner", frame).CornerRadius = UDim.new(0, 10)
        local stroke = Instance.new("UIStroke", frame); stroke.Color = Color3.fromRGB(36, 196, 255); stroke.Thickness = 1.4
        local title = Instance.new("TextLabel", frame); title.Size = UDim2.new(1, -18, 0, 20); title.Position = UDim2.new(0, 10, 0, 5); title.BackgroundTransparency = 1
        title.Text = "AUTO LB PS99 (NOSOUSE)"; title.Font = Enum.Font.GothamBold; title.TextSize = 12; title.TextColor3 = Color3.fromRGB(48, 208, 255); title.TextXAlignment = Enum.TextXAlignment.Left
        local body = Instance.new("TextLabel", frame); body.Size = UDim2.new(1, -18, 1, -26); body.Position = UDim2.new(0, 10, 0, 25); body.BackgroundTransparency = 1
        body.RichText = true; body.Text = "Đang chờ dữ liệu BXH PS99..."; body.Font = Enum.Font.GothamMedium; body.TextSize = 11; body.TextColor3 = Color3.fromRGB(242, 246, 250); body.TextXAlignment = Enum.TextXAlignment.Left; body.TextYAlignment = Enum.TextYAlignment.Top; body.TextWrapped = true
        while sg.Parent and isAlive() do task.wait(10.0) end
        clearGuard()
    end)
    if not okMain then clearGuard() end
end)
