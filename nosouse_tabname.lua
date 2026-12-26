--!optimize 2
-- Managed by NOSOUSE REJOIN v5.2 SVIP-A10: Zero-Loop Static Account Name Overlay (v3)
local TAB_VER = 3
local okG, genv = pcall(function() return type(getgenv) == "function" and getgenv() or nil end)
if not okG then genv = nil end
if genv and genv.__NOSOUSE_TAB_OVERLAY_VER == TAB_VER and genv.__NOSOUSE_TAB_OVERLAY_ACTIVE == true then return end
if genv then genv.__NOSOUSE_TAB_OVERLAY = true; genv.__NOSOUSE_TAB_OVERLAY_VER = TAB_VER; genv.__NOSOUSE_TAB_OVERLAY_ACTIVE = true end

task.spawn(function()
    local function clearGuard() if genv and genv.__NOSOUSE_TAB_OVERLAY_VER == TAB_VER then genv.__NOSOUSE_TAB_OVERLAY_ACTIVE = false; genv.__NOSOUSE_TAB_OVERLAY_VER = nil end end
    local ok = pcall(function()
        if not game:IsLoaded() then pcall(function() game.Loaded:Wait() end) end
        local Players = game:GetService("Players")
        local CoreGui = nil; pcall(function() CoreGui = game:GetService("CoreGui") end)
        local lp = Players.LocalPlayer
        while not lp do task.wait(0.2); lp = Players.LocalPlayer end
        local function getCandidates()
            local list = {}
            if type(gethui) == "function" then local okH, hui = pcall(gethui); if okH and hui then list[#list + 1] = hui end end
            if CoreGui and pcall(function() return CoreGui.Name end) then list[#list + 1] = CoreGui end
            local pg = lp:FindFirstChildOfClass("PlayerGui") or lp:WaitForChild("PlayerGui", 10)
            if pg then list[#list + 1] = pg end
            return list
        end
        local sg = Instance.new("ScreenGui")
        sg.Name = "NosouseTabLabel"; sg.ResetOnSpawn = false; sg.IgnoreGuiInset = false; sg.DisplayOrder = 100
        local mounted = false
        for _, parentGui in ipairs(getCandidates()) do
            pcall(function() local old = parentGui:FindFirstChild("NosouseTabLabel"); if old then old:Destroy() end end)
            if pcall(function() sg.Parent = parentGui end) and sg.Parent == parentGui then mounted = true; break end
        end
        if not mounted then pcall(function() sg:Destroy() end); clearGuard(); return end
        local lbl = Instance.new("TextLabel")
        lbl.Name = "AccountName"; lbl.Size = UDim2.new(0, 180, 0, 20); lbl.Position = UDim2.new(0.5, -90, 0, 6)
        lbl.BackgroundColor3 = Color3.fromRGB(10, 12, 16); lbl.BackgroundTransparency = 0.15; lbl.BorderSizePixel = 0
        lbl.Active = false; lbl.Selectable = false; lbl.Font = Enum.Font.GothamBold; lbl.TextSize = 11
        lbl.TextColor3 = Color3.fromRGB(255, 255, 255); lbl.TextTruncate = Enum.TextTruncate.AtEnd
        lbl.Text = "NOSOUSE | " .. tostring(lp.Name or "Unknown"); lbl.Parent = sg
        local corner = Instance.new("UICorner"); corner.CornerRadius = UDim.new(0, 5); corner.Parent = lbl
        pcall(function() sg.Destroying:Connect(clearGuard) end)
    end)
    if not ok then clearGuard() end
end)
