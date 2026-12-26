--!optimize 2
-- Managed by NOSOUSE REJOIN v5.2 SVIP-A10: Ultra-Light Staggered Local Heartbeat Bridge (v17)
local BRIDGE_VER = 17
local okG, genv = pcall(function() return type(getgenv) == "function" and getgenv() or nil end)
if not okG then genv = nil end
if genv and genv.__NOSOUSE_CONSOLE_BRIDGE_VER == BRIDGE_VER and genv.__NOSOUSE_CONSOLE_BRIDGE_ACTIVE == true then return end
if genv then genv.__NOSOUSE_CONSOLE_BRIDGE = true; genv.__NOSOUSE_CONSOLE_BRIDGE_VER = BRIDGE_VER; genv.__NOSOUSE_CONSOLE_BRIDGE_ACTIVE = true end

task.spawn(function()
    local function clearGuard() if genv and genv.__NOSOUSE_CONSOLE_BRIDGE_VER == BRIDGE_VER then genv.__NOSOUSE_CONSOLE_BRIDGE_ACTIVE = false; genv.__NOSOUSE_CONSOLE_BRIDGE_VER = nil end end
    local function isAlive() return (not genv) or (genv.__NOSOUSE_CONSOLE_BRIDGE_VER == BRIDGE_VER and genv.__NOSOUSE_CONSOLE_BRIDGE_ACTIVE == true) end
    local okMain = pcall(function()
        if genv and genv.__NOSOUSE_BRIDGE_HB_CONN then pcall(function() genv.__NOSOUSE_BRIDGE_HB_CONN:Disconnect() end); genv.__NOSOUSE_BRIDGE_HB_CONN = nil end
        if not game:IsLoaded() then
            local loadDeadline = os.clock() + 25
            while not game:IsLoaded() and os.clock() < loadDeadline and isAlive() do task.wait(0.25) end
        end
        if not isAlive() then return end
        local Players = game:GetService("Players")
        local HttpService = game:GetService("HttpService")
        local RunService = game:GetService("RunService")
        local GuiService = game:GetService("GuiService")
        local CoreGui = nil; pcall(function() CoreGui = game:GetService("CoreGui") end)
        local ReplicatedStorage = nil; pcall(function() ReplicatedStorage = game:GetService("ReplicatedStorage") end)
        local Stats = nil; pcall(function() Stats = game:GetService("Stats") end)
        local Workspace = nil; pcall(function() Workspace = game:GetService("Workspace") end)
        local lp = Players.LocalPlayer
        while not lp and isAlive() do task.wait(0.2); lp = Players.LocalPlayer end
        if not lp or not isAlive() then return end
        local function getWriteFile() if type(writefile) == "function" then return writefile end; if genv and type(genv.writefile) == "function" then return genv.writefile end; return nil end
        local function safeIsFolder(path) local fn = (type(isfolder) == "function" and isfolder) or (genv and type(genv.isfolder) == "function" and genv.isfolder); if not fn then return false end; local ok, res = pcall(fn, path); return ok and res == true end
        local function safeMakeFolder(path) local fn = (type(makefolder) == "function" and makefolder) or (genv and type(genv.makefolder) == "function" and genv.makefolder); if not fn then return false end; return (pcall(fn, path)) == true end
        local wf, initDeadline = getWriteFile(), os.clock() + 15
        while (not wf or (tonumber(lp.UserId) or 0) <= 0) and os.clock() < initDeadline and isAlive() do task.wait(0.25); wf = wf or getWriteFile() end
        if not wf or not isAlive() then return end
        local rootDir, uidNum = "oc_bridge", math.floor(tonumber(lp.UserId) or 0)
        local uid = tostring(uidNum); local acctDir = rootDir .. "/" .. uid; local hbPath = acctDir .. "/heartbeat.json"
        local function ensureDirs() if not safeIsFolder(rootDir) then safeMakeFolder(rootDir) end; if not safeIsFolder(acctDir) then safeMakeFolder(acctDir) end end
        ensureDirs()
        local pkgHint = ""
        pcall(function()
            if genv and type(genv.__NOSOUSE_PKG_HINT) == "string" and genv.__NOSOUSE_PKG_HINT ~= "" then pkgHint = genv.__NOSOUSE_PKG_HINT
            elseif type(identifyexecutor) == "function" then local exName = identifyexecutor(); if type(exName) == "string" then pkgHint = exName end end
        end)
        local function sampleFps()
            local fps = 0
            local okBurst = pcall(function()
                if not RunService then return end
                local count, t0 = 0, os.clock()
                local conn = RunService.Heartbeat:Connect(function() count += 1 end)
                task.wait(0.55); pcall(function() conn:Disconnect() end)
                local dt = os.clock() - t0
                if dt > 0.05 and count > 0 then fps = math.floor((count / dt) + 0.5) end
            end)
            if not okBurst or fps <= 0 then
                pcall(function() if Workspace and Workspace.GetRealPhysicsFPS then local pf = tonumber(Workspace:GetRealPhysicsFPS()); if pf and pf == pf and pf > 0 and pf < 1000 then fps = math.floor(pf + 0.5) end end end)
            end
            return (type(fps) == "number" and fps == fps and fps >= 0 and fps <= 1000) and fps or 0
        end
        local cachedRpq, cachedOverlay, errCodeStreak, lastErrCode = nil, nil, 0, 0
        local function detectDisconnect()
            local hasPrompt, promptCode, promptMsg = false, "", ""
            if CoreGui then
                pcall(function()
                    local rpq = cachedRpq; if not rpq or not rpq.Parent then rpq = CoreGui:FindFirstChild("RobloxPromptGui"); cachedRpq = rpq; cachedOverlay = nil end
                    if not rpq or not rpq.Enabled then return end
                    local ov = cachedOverlay; if not ov or not ov.Parent then ov = rpq:FindFirstChild("promptOverlay"); cachedOverlay = ov end
                    if not ov or (ov:IsA("GuiObject") and not ov.Visible) then return end
                    local ep = ov:FindFirstChild("ErrorPrompt")
                    if ep and (not ep:IsA("GuiObject") or ep.Visible) then
                        hasPrompt = true
                        for _, d in ipairs(ep:GetDescendants()) do
                            if d.ClassName == "TextLabel" and type(d.Text) == "string" and d.Text ~= "" then
                                local txt = d.Text
                                if promptMsg == "" and #txt >= 6 then promptMsg = string.sub(txt, 1, 160) end
                                local hit = string.match(txt, "Error Code:%s*(%d+)") or string.match(txt, "Error%s*Code[^%d]*(%d+)") or string.match(txt, "%(%s*(%d%d%d%d?)%s*%)")
                                if hit then promptCode = hit; promptMsg = string.sub(txt, 1, 160); break end
                            end
                        end
                    end
                end)
            end
            local errCode, errMsg = 0, promptMsg
            pcall(function()
                local ec = GuiService:GetErrorCode(); if ec and ec.Value and ec.Value > 0 then errCode = ec.Value end
                if errMsg == "" and GuiService.GetErrorMessage then local gm = GuiService:GetErrorMessage(); if type(gm) == "string" and gm ~= "" then errMsg = string.sub(gm, 1, 160) end end
            end)
            if hasPrompt then errCodeStreak = 0; lastErrCode = errCode; return (promptCode ~= "" and promptCode or (errCode > 0 and tostring(errCode) or "PROMPT")), true, errMsg end
            if errCode > 0 then
                if errCode == lastErrCode then errCodeStreak += 1 else lastErrCode = errCode; errCodeStreak = 1 end
                if errCodeStreak >= 2 then return tostring(errCode), true, errMsg end
            else errCodeStreak = 0; lastErrCode = 0 end
            return "", false, ""
        end
        local cachedGameId = tonumber(game.GameId) or 0; local isPs99 = (cachedGameId == 3317771874); local libRef = nil
        local function writeHb()
            if not isAlive() then return end
            if uidNum <= 0 then local curUid = math.floor(tonumber(lp.UserId) or 0); if curUid > 0 then uidNum = curUid; uid = tostring(curUid); acctDir = rootDir .. "/" .. uid; hbPath = acctDir .. "/heartbeat.json"; ensureDirs() end end
            if cachedGameId <= 0 then local curGid = tonumber(game.GameId) or 0; if curGid > 0 then cachedGameId = curGid; isPs99 = (curGid == 3317771874) end end
            local fps = sampleFps(); if not isAlive() then return end
            local pingMs = 0; pcall(function() if lp.GetNetworkPing then local rawPing = tonumber(lp:GetNetworkPing()); if rawPing and rawPing == rawPing and rawPing >= 0 and rawPing < 60 then pingMs = math.floor(rawPing * 1000 + 0.5) end end end)
            local ramMb = 0; pcall(function() if Stats and Stats.GetTotalMemoryUsageMb then local rawMb = tonumber(Stats:GetTotalMemoryUsageMb()); if rawMb and rawMb == rawMb and rawMb >= 0 and rawMb < 65536 then ramMb = math.floor(rawMb + 0.5) end end end)
            local gameLoaded = (game:IsLoaded() == true); local worldReady = gameLoaded
            if gameLoaded and isPs99 and ReplicatedStorage then
                pcall(function() if not libRef or not libRef.Parent then libRef = ReplicatedStorage:FindFirstChild("Library") end; worldReady = (libRef ~= nil and libRef:GetAttribute("IsLoaded") == true and lp:GetAttribute("__LOADED") == true) end)
            end
            local errStr, hasPrompt, errMsg = detectDisconnect()
            local payload = { user_id = uid, username = tostring(lp.Name or ""), game_id = cachedGameId, place_id = tonumber(game.PlaceId) or 0, job_id = tostring(game.JobId or ""), fps = fps, ping_ms = pingMs, ram_mb = ramMb, headless = (genv and genv.__NOSOUSE_HEADLESS_DONE == true) or false, game_loaded = gameLoaded, world_ready = worldReady, error_prompt = hasPrompt, error_code = errStr, error_msg = errMsg, pkg_hint = pkgHint, ts = math.floor(tonumber(os.time()) or 0) }
            local okEnc, enc = pcall(HttpService.JSONEncode, HttpService, payload)
            if okEnc and type(enc) == "string" and enc ~= "" then if not pcall(wf, hbPath, enc) then ensureDirs(); pcall(wf, hbPath, enc) end end
        end
        local phase = (uidNum > 0 and (uidNum % 5)) or 0
        pcall(writeHb); if phase > 0 and isAlive() then task.wait(phase) end
        while isAlive() do task.wait(10.0); if not isAlive() then break end; pcall(writeHb) end
    end)
    if not okMain or isAlive() then clearGuard() end
end)
