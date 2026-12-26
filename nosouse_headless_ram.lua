--!optimize 2
-- Managed by NOSOUSE REJOIN v7.5 SVIP-A10: Android 10 Ultra-Max RAM/CPU Optimizer
-- Zero function hooking | Zero signal stripping | Cooperative Boot | Full Restore

local _pcall = pcall
local _xpcall = xpcall
local _type = type
local _tonumber = tonumber
local _tostring = tostring
local _ipairs = ipairs
local _pairs = pairs
local _clock = os.clock
local _floor = math.floor
local _max = math.max
local _min = math.min
local _format = string.format
local _tclear = table.clear
local _tcreate = table.create
local _twait = task.wait
local _tspawn = task.spawn
local _tdefer = task.defer
local _setmt = setmetatable

local genvRef = nil
if _type(getgenv) == "function" then
    local okG, g = _pcall(getgenv)
    if okG and _type(g) == "table" then
        genvRef = g
    end
end

local userCfg = (genvRef and _type(genvRef.__NOSOUSE_HEADLESS_CFG) == "table" and genvRef.__NOSOUSE_HEADLESS_CFG) or {}

local CFG = {
    SIG = "nosouse_svip_v75_a10_headless",
    BOOT_DELAY_SEC = _tonumber(userCfg.delay_sec) or 12,
    DISABLE_3D_RENDER = (userCfg.disable_3d ~= false),
    ULTRA_MAX = (userCfg.ultra_max ~= false),
    ACTIVE_FPS_CAP = _tonumber(userCfg.active_fps) or 8,
    BG_FPS_CAP = _tonumber(userCfg.bg_fps) or 6,
    PS99_DETECT_WAIT = 3.0,
    PS99_LOAD_TIMEOUT = 45.0,
    RAM_TIER1_MB = 420,
    RAM_TIER2_MB = 540,
    RAM_RELIEF_COOLDOWN = 45.0,
    QUEUE_CAP = 2048,
    FRAME_MAX_ITEMS = 64,
    FRAME_BUDGET_SEC = 0.0012,
}

local RUN_ID = 0
local runAlive = true
local F = {}

function F.safeDisconnect(c)
    if c ~= nil then
        _pcall(function() c:Disconnect() end)
    end
end

if genvRef then
    if genvRef.__NOSOUSE_HEADLESS_SIG == CFG.SIG and genvRef.__NOSOUSE_HEADLESS_ACTIVE == true then
        return
    end
    if _type(genvRef.NosouseOptiStop) == "function" and genvRef.__NOSOUSE_HEADLESS_ACTIVE == true then
        _pcall(genvRef.NosouseOptiStop, nil, true)
    end
    for _, legacyKey in _ipairs({ "__NOSOUSE_HEADLESS_CONN", "__NOSOUSE_HEADLESS_REP_CONN", "__NOSOUSE_HEADLESS_FX_NET_CONN" }) do
        if genvRef[legacyKey] ~= nil then
            F.safeDisconnect(genvRef[legacyKey])
            genvRef[legacyKey] = nil
        end
    end
    genvRef.__NOSOUSE_HEADLESS_RAM = true
    genvRef.__NOSOUSE_HEADLESS_ACTIVE = true
    genvRef.__NOSOUSE_HEADLESS_DONE = false
    genvRef.__NOSOUSE_HEADLESS_SIG = CFG.SIG
    genvRef.__NOSOUSE_HEADLESS_RUN = (_tonumber(genvRef.__NOSOUSE_HEADLESS_RUN) or 0) + 1
    RUN_ID = genvRef.__NOSOUSE_HEADLESS_RUN
end

function F.syncRunAlive()
    if not runAlive then return false end
    if genvRef and (genvRef.__NOSOUSE_HEADLESS_ACTIVE ~= true or genvRef.__NOSOUSE_HEADLESS_RUN ~= RUN_ID) then
        runAlive = false
        return false
    end
    return true
end

function F.makeWeakKeys() return _setmt({}, { __mode = "k" }) end
function F.safeGetService(name)
    local ok, sv = _pcall(game.GetService, game, name)
    return (ok and sv ~= nil) and sv or nil
end
function F.safeEnum(enumName, itemName)
    local ok, val = _pcall(function() return Enum[enumName][itemName] end)
    return ok and val or nil
end
function F.safeReadProp(inst, prop)
    if not inst then return false, nil end
    return _pcall(function() return inst[prop] end)
end
function F.safeWriteProp(inst, prop, val)
    if not inst or val == nil then return false end
    return _pcall(function() inst[prop] = val end)
end

local rawGetHidden = (_type(gethiddenproperty) == "function") and gethiddenproperty or nil
function F.safeGetHidden(inst, prop)
    if not inst then return false, nil end
    if rawGetHidden then
        local okH, valH = _pcall(rawGetHidden, inst, prop)
        if okH then return true, valH end
    end
    return F.safeReadProp(inst, prop)
end

local rawSetHidden = (_type(sethiddenproperty) == "function") and sethiddenproperty or nil
function F.safeSetHidden(inst, prop, val)
    if not inst or not rawSetHidden or val == nil then return false end
    return _pcall(sethiddenproperty, inst, prop, val)
end

local rawSetFpsCap = nil
do
    local cand = (genvRef and _type(genvRef.__NOSOUSE_ORIG_SETFPSCAP) == "function" and genvRef.__NOSOUSE_ORIG_SETFPSCAP)
        or (_type(setfpscap) == "function" and setfpscap)
        or nil
    if cand then rawSetFpsCap = cand end
end

local SVC = {}
for _, sn in _ipairs({
    "Players", "RunService", "Lighting", "Workspace", "ReplicatedStorage",
    "SoundService", "Stats", "UserInputService", "MaterialService", "VirtualUser",
}) do
    SVC[sn] = F.safeGetService(sn)
end

local RT = {
    bootClock = _clock(),
    inBootGrace = true,
    disable3D = (CFG.DISABLE_3D_RENDER == true),
    ultraMax = (CFG.ULTRA_MAX == true),
    windowBackgrounded = false,
    activeFpsCap = _max(5, _min(60, _tonumber(CFG.ACTIVE_FPS_CAP) or 8)),
    bgFpsCap = _max(5, _min(60, _tonumber(CFG.BG_FPS_CAP) or 6)),
    lastAppliedFpsCap = -1,
    lastFps = 0,
    lastRamMb = 0,
    ramTier = 0,
    lastTier1Clock = -1e9,
    lastTier2Clock = -1e9,
    ramReliefCount = 0,
    stripped = 0,
    animStopped = 0,
    queueDropped = 0,
    touchedFpsFflag = false,
    touchedFrmFflag = false,
    isPs99 = nil,
    smoothPlastic = F.safeEnum("Material", "SmoothPlastic"),
}

local S = {
    lp = nil, conns = {}, animConns = {}, otherPlayerConns = {},
    mutedGuis = {}, disabledPostFx = {}, mutedSounds = {}, disabledSfx = {},
    hiddenDecals = {}, disabledHighlights = {}, disabledWorldGuis = {},
    hiddenOtherParts = {}, varsTableRef = nil, origPotatoMode = nil,
    hadPotatoModeKey = false, origLighting = nil, origTerrain = nil,
    origSoundSvc = nil, origRender = nil, origUgs = nil, origUse2022Mat = nil,
    backdropGui = nil, thingsWatched = F.makeWeakKeys(),
}

local FFlagCtl = { mode = nil, blocked = {}, applied = false }
local CONST = {
    PURE_FX_GUIS = { ["GUIFX Holder"] = true, ["DamageNumbers"] = true, ["ChristmasTreeFX"] = true, ["GiftsplosionFX"] = true, ["WorkshopFX"] = true },
    SAFE_DYNAMIC_FFLAGS = {
        { "DFIntDebugFRMQualityLevelOverride", "DebugFRMQualityLevelOverride", "1" },
        { "DFIntRenderClampRoughnessMax", "RenderClampRoughnessMax", "0" },
        { "DFIntRenderTextureMipBias", "RenderTextureMipBias", "4" },
        { "DFIntTextureCompositorActiveJobs", "TextureCompositorActiveJobs", "1" },
        { "DFIntTextureCompositorLowResFactor", "TextureCompositorLowResFactor", "4" },
        { "DFIntPerformanceControlTextureQualityBestUtility", "PerformanceControlTextureQualityBestUtility", "-1" },
        { "DFFlagPerformanceControlLowPowerTextureQualityEnabled", "PerformanceControlLowPowerTextureQualityEnabled", "true" },
        { "DFIntPerformanceControlLowPowerTextureQualityPercent", "PerformanceControlLowPowerTextureQualityPercent", "10" },
        { "DFIntAnimationLodCleanupIntervalSeconds", "AnimationLodCleanupIntervalSeconds", "3" },
        { "DFIntAnimationLodThrottleMaxFramesToSkip", "AnimationLodThrottleMaxFramesToSkip", "60" },
        { "DFIntTerrainGpuMeshMemoryTargetMib", "TerrainGpuMeshMemoryTargetMib", "1" },
        { "DFIntPerformanceControlSoundCacheFixedHeadroomMB", "PerformanceControlSoundCacheFixedHeadroomMB", "1" },
        { "DFIntRenderParticlesNonVisibleSimBudgetMicros", "RenderParticlesNonVisibleSimBudgetMicros", "25" },
        { "DFIntTrackCountryRegionAPIHundredthsPercent", "TrackCountryRegionAPIHundredthsPercent", "0" },
        { "DFIntHttpInfluxHundredthsPercentage", "HttpInfluxHundredthsPercentage", "0" },
        { "DFIntRenderTextureTargetPercentUsageOfRam", "RenderTextureTargetPercentUsageOfRam", "4" },
        { "DFIntRenderMeshLodMinBudgetMB", "RenderMeshLodMinBudgetMB", "2" },
        { "DFIntCSGLevelOfDetailSwitchingDistance", "CSGLevelOfDetailSwitchingDistance", "0" },
        { "DFIntFontSubsystemEvictionThresholdMs", "FontSubsystemEvictionThresholdMs", "5000" },
        { "DFIntComposeDecalCacheMaxSize", "ComposeDecalCacheMaxSize", "8" },
        { "DFIntNetworkStreamingGCMaxMicroSecondLimit", "NetworkStreamingGCMaxMicroSecondLimit", "12000" },
        { "DFIntMaxAudibleSoundChannels", "MaxAudibleSoundChannels", "2" },
        { "DFIntMinAudibleSoundChannels", "MinAudibleSoundChannels", "1" },
        { "DFIntAnimationParallelTimeBudgetUs", "AnimationParallelTimeBudgetUs", "100" },
        { "DFFlagStreamingUnsubscribedTerrainGCEveryStep", "StreamingUnsubscribedTerrainGCEveryStep", "true" },
        { "DFIntRenderPostFxBasePixelCount", "RenderPostFxBasePixelCount", "32768" },
    },
    RAM_RELIEF_FFLAGS = {
        { "DFIntRenderTextureTargetPercentUsageOfRam", "RenderTextureTargetPercentUsageOfRam", "4" },
        { "DFIntRenderTextureMipBias", "RenderTextureMipBias", "4" },
        { "DFIntPerformanceControlLowPowerTextureQualityPercent", "PerformanceControlLowPowerTextureQualityPercent", "10" },
        { "DFIntRenderMeshLodMinBudgetMB", "RenderMeshLodMinBudgetMB", "2" },
        { "DFIntFontSubsystemEvictionThresholdMs", "FontSubsystemEvictionThresholdMs", "5000" },
        { "DFIntComposeDecalCacheMaxSize", "ComposeDecalCacheMaxSize", "8" },
    },
    SINK_CLASSES = {
        ParticleEmitter = true, Trail = true, Beam = true, Fire = true, Smoke = true,
        Sparkles = true, PointLight = true, SpotLight = true, SurfaceLight = true,
        Sound = true, Animator = true, Highlight = true, Explosion = true,
    },
    BASEPART_CLASSES = {
        BasePart = true, Part = true, MeshPart = true, UnionOperation = true,
        WedgePart = true, CornerWedgePart = true, TrussPart = true,
        SpawnLocation = true, Seat = true, VehicleSeat = true,
    },
    DEBRIS_PURE_FX_CLASSES = {
        ParticleEmitter = true, Explosion = true, Beam = true, Trail = true, Sound = true,
        Fire = true, Smoke = true, Sparkles = true, PointLight = true, SpotLight = true, SurfaceLight = true,
    },
}
if CFG.ULTRA_MAX then
    CONST.SINK_CLASSES.Decal = true
    CONST.SINK_CLASSES.Texture = true
end

function F.probeFflagMode()
    if FFlagCtl.mode ~= nil then return FFlagCtl.mode end
    if _type(setfflag) ~= "function" then FFlagCtl.mode = "off"
    elseif _pcall(setfflag, "DFIntDebugFRMQualityLevelOverride", "1") then FFlagCtl.mode = "full"; RT.touchedFrmFflag = true
    elseif _pcall(setfflag, "DebugFRMQualityLevelOverride", "1") then FFlagCtl.mode = "bare"; RT.touchedFrmFflag = true
    else FFlagCtl.mode = "off" end
    return FFlagCtl.mode
end

function F.setDynamicFflag(fullName, bareName, valStr)
    local m = F.probeFflagMode()
    if m == "off" then return false end
    local k = (m == "full") and fullName or bareName
    if FFlagCtl.blocked[k] then return false end
    local ok = _pcall(setfflag, k, valStr)
    if not ok then FFlagCtl.blocked[k] = true end
    return ok
end

function F.applySafeDynamicFflags()
    if FFlagCtl.applied or F.probeFflagMode() == "off" then return end
    FFlagCtl.applied = true
    for i = 1, #CONST.SAFE_DYNAMIC_FFLAGS do
        local f = CONST.SAFE_DYNAMIC_FFLAGS[i]
        local ok = F.setDynamicFflag(f[1], f[2], f[3])
        if ok and f[1] == "DFIntDebugFRMQualityLevelOverride" then RT.touchedFrmFflag = true end
    end
end

function F.isPs99Game()
    if RT.isPs99 == true then return true end
    local rs = SVC.ReplicatedStorage
    if not rs then return false end
    local lib = rs:FindFirstChild("Library")
    if not lib then return false end
    local cli = lib:FindFirstChild("Client")
    local detected = (lib:FindFirstChild("Variables") ~= nil) or (cli ~= nil and cli:FindFirstChild("Variables") ~= nil)
    if detected then RT.isPs99 = true end
    return detected
end

function F.isPs99WorldReady(lp)
    if not lp or not SVC.ReplicatedStorage then return false end
    local lib = SVC.ReplicatedStorage:FindFirstChild("Library")
    if not lib then return false end
    local okL, libLoaded = _pcall(lib.GetAttribute, lib, "IsLoaded")
    local okP, lpLoaded = _pcall(lp.GetAttribute, lp, "__LOADED")
    return (okL and libLoaded == true and okP and lpLoaded == true)
end

function F.desiredFpsCap()
    if RT.inBootGrace then return nil end
    if not RT.disable3D then return _max(30, RT.activeFpsCap) end
    if RT.windowBackgrounded or RT.ramTier >= 2 then return RT.bgFpsCap end
    return RT.activeFpsCap
end

function F.applyFpsCap(force)
    local capNow = F.desiredFpsCap()
    if capNow == nil or (not force and capNow == RT.lastAppliedFpsCap) then return end
    RT.lastAppliedFpsCap = capNow; RT.lastFps = capNow
    if rawSetFpsCap then _pcall(rawSetFpsCap, capNow) end
    if F.setDynamicFflag("DFIntTaskSchedulerTargetFps", "TaskSchedulerTargetFps", _tostring(capNow)) then
        RT.touchedFpsFflag = true
    end
end

function F.cleanupAnimatorEntry(anim)
    local e = S.animConns[anim]; if not e then return end
    S.animConns[anim] = nil
    F.safeDisconnect(e.play); F.safeDisconnect(e.dest); F.safeDisconnect(e.anc)
end

function F.cleanupOtherPlayerEntry(plr)
    local e = S.otherPlayerConns[plr]; if not e then return end
    S.otherPlayerConns[plr] = nil
    F.safeDisconnect(e.charAdded); F.safeDisconnect(e.desc)
end

function F.trackConn(c) if c ~= nil then S.conns[#S.conns + 1] = c end; return c end

function F.ensureBackdrop(enabled)
    local lp = S.lp; if not lp then return end
    local okPg, pg = _pcall(lp.FindFirstChildOfClass, lp, "PlayerGui")
    if not okPg or not pg then return end
    local bd = S.backdropGui
    if not bd or not bd.Parent then bd = pg:FindFirstChild("NosouseNo3dBackdrop") end
    if not bd and enabled then
        _pcall(function()
            local sg = Instance.new("ScreenGui")
            sg.Name = "NosouseNo3dBackdrop"; sg.DisplayOrder = -2147483648
            sg.IgnoreGuiInset = true; sg.ResetOnSpawn = false; sg.Enabled = true
            local fr = Instance.new("Frame")
            fr.Name = "Backdrop"; fr.Size = UDim2.fromScale(1, 1); fr.BorderSizePixel = 0
            fr.BackgroundColor3 = Color3.fromRGB(10, 12, 16); fr.Active = false; fr.Parent = sg
            sg.Parent = pg; bd = sg
        end)
    end
    if bd then S.backdropGui = bd; F.safeWriteProp(bd, "Enabled", enabled == true) end
end

local Q = { buf = _tcreate(CFG.QUEUE_CAP), set = F.makeWeakKeys(), head = 1, tail = 0, len = 0, draining = false }
function F.clearQueue() _tclear(Q.buf); Q.set = F.makeWeakKeys(); Q.head = 1; Q.tail = 0; Q.len = 0; Q.draining = false end

function F.stopInternal(restoreFps, isRestart)
    runAlive = false
    if genvRef and genvRef.__NOSOUSE_HEADLESS_RUN == RUN_ID then
        genvRef.__NOSOUSE_HEADLESS_ACTIVE = false; genvRef.__NOSOUSE_HEADLESS_DONE = false
        genvRef.__NOSOUSE_HEADLESS_SIG = nil; genvRef.__NOSOUSE_HEADLESS_RUN = RUN_ID + 1
    end
    for i = 1, #S.conns do F.safeDisconnect(S.conns[i]) end; _tclear(S.conns)
    for plr in _pairs(S.otherPlayerConns) do F.cleanupOtherPlayerEntry(plr) end
    for anim in _pairs(S.animConns) do F.cleanupAnimatorEntry(anim) end
    F.clearQueue()
    if S.varsTableRef ~= nil then
        local vt, hadKey, origPm = S.varsTableRef, S.hadPotatoModeKey, S.origPotatoMode
        S.varsTableRef = nil; S.origPotatoMode = nil; S.hadPotatoModeKey = false
        _pcall(function() vt.PotatoMode = hadKey and origPm or nil end)
    end
    for sg, v in _pairs(S.mutedGuis) do if sg and sg.Parent then F.safeWriteProp(sg, "Enabled", v) end; S.mutedGuis[sg] = nil end
    for wg, v in _pairs(S.disabledWorldGuis) do if wg and wg.Parent then F.safeWriteProp(wg, "Enabled", v) end; S.disabledWorldGuis[wg] = nil end
    for hl, v in _pairs(S.disabledHighlights) do if hl and hl.Parent then F.safeWriteProp(hl, "Enabled", v) end; S.disabledHighlights[hl] = nil end
    for dec, v in _pairs(S.hiddenDecals) do if dec and dec.Parent then F.safeWriteProp(dec, "Transparency", v) end; S.hiddenDecals[dec] = nil end
    for part, v in _pairs(S.hiddenOtherParts) do if part and part.Parent then F.safeWriteProp(part, "LocalTransparencyModifier", (_type(v) == "number") and v or 0) end; S.hiddenOtherParts[part] = nil end
    for inst, v in _pairs(S.disabledPostFx) do if inst and inst.Parent then F.safeWriteProp(inst, "Enabled", v) end; S.disabledPostFx[inst] = nil end
    if S.origLighting and SVC.Lighting then for p, v in _pairs(S.origLighting) do F.safeWriteProp(SVC.Lighting, p, v) end; S.origLighting = nil end
    if S.origTerrain and SVC.Workspace then
        local okT, ter = _pcall(SVC.Workspace.FindFirstChildOfClass, SVC.Workspace, "Terrain")
        if okT and ter then
            for p, v in _pairs(S.origTerrain) do
                if p == "Decoration" then F.safeSetHidden(ter, "Decoration", v) else F.safeWriteProp(ter, p, v) end
            end
        end
        S.origTerrain = nil
    end
    if S.origUse2022Mat ~= nil and SVC.MaterialService then F.safeSetHidden(SVC.MaterialService, "Use2022Materials", S.origUse2022Mat); S.origUse2022Mat = nil end
    if S.origSoundSvc and SVC.SoundService then for p, v in _pairs(S.origSoundSvc) do F.safeWriteProp(SVC.SoundService, p, v) end; S.origSoundSvc = nil end
    for s, v in _pairs(S.mutedSounds) do if s and s.Parent then F.safeWriteProp(s, "Volume", v) end; S.mutedSounds[s] = nil end
    for sfx, v in _pairs(S.disabledSfx) do if sfx and sfx.Parent then F.safeWriteProp(sfx, "Enabled", v) end; S.disabledSfx[sfx] = nil end
    if S.origRender then _pcall(function() for p, v in _pairs(S.origRender) do F.safeWriteProp(settings().Rendering, p, v) end end); S.origRender = nil end
    if S.origUgs then _pcall(function() local ugs = UserSettings():GetService("UserGameSettings"); for p, v in _pairs(S.origUgs) do F.safeWriteProp(ugs, p, v) end end); S.origUgs = nil end
    if S.backdropGui then local bd = S.backdropGui; S.backdropGui = nil; _pcall(function() if bd.Parent then bd:Destroy() end end) end
    if not isRestart then
        if SVC.RunService then _pcall(SVC.RunService.Set3dRenderingEnabled, SVC.RunService, true) end
        local targetRestore = _max(30, _min(240, _tonumber(restoreFps) or 60))
        if rawSetFpsCap then _pcall(rawSetFpsCap, targetRestore) end
        if RT.touchedFpsFflag then F.setDynamicFflag("DFIntTaskSchedulerTargetFps", "TaskSchedulerTargetFps", _tostring(targetRestore)); RT.touchedFpsFflag = false end
        if RT.touchedFrmFflag then F.setDynamicFflag("DFIntDebugFRMQualityLevelOverride", "DebugFRMQualityLevelOverride", "0"); RT.touchedFrmFflag = false end
    end
    return true
end

if genvRef then
    genvRef.NosouseOptiStop = function(restoreFps, isRestart) return F.stopInternal(restoreFps, isRestart == true) end
    genvRef.NosouseToggle3D = function(forceState)
        if not F.syncRunAlive() then return false end
        if forceState ~= nil then RT.disable3D = not (forceState == true) else RT.disable3D = not RT.disable3D end
        if SVC.RunService then _pcall(SVC.RunService.Set3dRenderingEnabled, SVC.RunService, not RT.disable3D) end
        F.ensureBackdrop(RT.disable3D)
        if not RT.inBootGrace then F.applyFpsCap(true) end
        return not RT.disable3D
    end
    genvRef.NosouseStats = function()
        local ramMb = RT.lastRamMb
        if SVC.Stats then
            local okM, mem = _pcall(SVC.Stats.GetTotalMemoryUsageMb, SVC.Stats)
            if okM and _type(mem) == "number" then ramMb = _floor(mem + 0.5); RT.lastRamMb = ramMb end
        end
        local info = _format("[NOSOUSE SVIP V7.5-A10] 3D=%s | Ultra=%s | Grace=%s | FPS=%d | RAM=%dMB (T%d/R%d) | Strip=%d | Anim=%d | QDrop=%d",
            _tostring(not RT.disable3D), _tostring(RT.ultraMax), _tostring(RT.inBootGrace), RT.lastFps, ramMb, RT.ramTier, RT.ramReliefCount, RT.stripped, RT.animStopped, RT.queueDropped)
        print(info)
        return info
    end
end

function F.isLocalPlayerDescendant(inst)
    local lp = S.lp; if not lp or not inst then return false end
    local ch = lp.Character
    if ch then
        if inst == ch then return true end
        local okD, isD = _pcall(inst.IsDescendantOf, inst, ch)
        if okD and isD then return true end
    end
    local okCls, cls = F.safeReadProp(inst, "ClassName")
    local okN, nm = F.safeReadProp(inst, "Name")
    if okCls and cls == "Model" and okN and nm == lp.Name then return true end
    local okA, anc = _pcall(inst.FindFirstAncestorOfClass, inst, "Model")
    return (okA and anc and anc.Name == lp.Name)
end

function F.isInsideThings(inst)
    if not inst or not SVC.Workspace then return false end
    local tf = SVC.Workspace:FindFirstChild("__THINGS")
    if not tf then return false end
    if inst == tf then return true end
    local okD, isD = _pcall(inst.IsDescendantOf, inst, tf)
    return (okD and isD == true)
end

function F.stopTrackZero(trk) if trk then _pcall(function() trk:Stop(0) end) end end

function F.silenceAnimatorSafe(anim)
    if not anim or not anim.Parent or S.animConns[anim] or F.isLocalPlayerDescendant(anim) then return end
    F.safeWriteProp(anim, "PreferLodEnabled", true)
    local okT, trks = _pcall(anim.GetPlayingAnimationTracks, anim)
    if okT and _type(trks) == "table" then for i = 1, #trks do F.stopTrackZero(trks[i]) end end
    local okP, playC = _pcall(function() return anim.AnimationPlayed:Connect(function(trk) if F.syncRunAlive() then F.stopTrackZero(trk) end end) end)
    if not okP or not playC then return end
    local okD, destC = _pcall(function() return anim.Destroying:Connect(function() F.cleanupAnimatorEntry(anim) end) end)
    local okA, ancC = _pcall(function() return anim.AncestryChanged:Connect(function(_, np) if np == nil then F.cleanupAnimatorEntry(anim) end end) end)
    S.animConns[anim] = { play = playC, dest = okD and destC or nil, anc = okA and ancC or nil }
    RT.animStopped += 1
end

function F.stripSinkSafe(inst)
    if not inst or not inst.Parent then return end
    local okC, cls = F.safeReadProp(inst, "ClassName")
    if not okC or not cls then return end
    if cls == "ParticleEmitter" then
        F.safeWriteProp(inst, "Enabled", false); F.safeWriteProp(inst, "Rate", 0); _pcall(function() inst:Clear() end); RT.stripped += 1
    elseif cls == "Trail" or cls == "Beam" or cls == "Fire" or cls == "Smoke" or cls == "Sparkles" then
        F.safeWriteProp(inst, "Enabled", false); RT.stripped += 1
    elseif cls == "PointLight" or cls == "SpotLight" or cls == "SurfaceLight" then
        F.safeWriteProp(inst, "Enabled", false); F.safeWriteProp(inst, "Shadows", false); RT.stripped += 1
    elseif cls == "Highlight" then
        if not F.isLocalPlayerDescendant(inst) then
            local okE, en = F.safeReadProp(inst, "Enabled")
            if okE and en == true then S.disabledHighlights[inst] = S.disabledHighlights[inst] or true; F.safeWriteProp(inst, "Enabled", false); RT.stripped += 1 end
        end
    elseif cls == "Explosion" then F.safeWriteProp(inst, "Visible", false); RT.stripped += 1
    elseif cls == "Decal" or cls == "Texture" then
        if CFG.ULTRA_MAX and not F.isLocalPlayerDescendant(inst) then
            local okT, tr = F.safeReadProp(inst, "Transparency")
            if okT and _type(tr) == "number" and tr < 1 then if S.hiddenDecals[inst] == nil then S.hiddenDecals[inst] = tr end; F.safeWriteProp(inst, "Transparency", 1); RT.stripped += 1 end
        end
    elseif cls == "Sound" then
        local okV, vol = F.safeReadProp(inst, "Volume")
        if okV and _type(vol) == "number" and vol > 0 then if S.mutedSounds[inst] == nil then S.mutedSounds[inst] = vol end; F.safeWriteProp(inst, "Volume", 0); RT.stripped += 1 end
    elseif cls == "Animator" then F.silenceAnimatorSafe(inst)
    else
        local okSfx, isSfx = _pcall(inst.IsA, inst, "SoundEffect")
        if okSfx and isSfx then
            local okE, en = F.safeReadProp(inst, "Enabled")
            if okE and en == true then S.disabledSfx[inst] = S.disabledSfx[inst] or true; F.safeWriteProp(inst, "Enabled", false); RT.stripped += 1 end
        end
    end
end

function F.processSweepInstance(inst, isStaticWorld)
    if not inst or not inst.Parent then return end
    local okC, cls = F.safeReadProp(inst, "ClassName")
    if not okC or not cls then return end
    if CONST.SINK_CLASSES[cls] then F.stripSinkSafe(inst); return end
    if not CFG.ULTRA_MAX then return end
    if CONST.BASEPART_CLASSES[cls] then
        if not F.isLocalPlayerDescendant(inst) then
            F.safeWriteProp(inst, "CastShadow", false); F.safeWriteProp(inst, "Reflectance", 0)
            if RT.smoothPlastic ~= nil then F.safeWriteProp(inst, "Material", RT.smoothPlastic) end
            RT.stripped += 1
        end
    elseif cls == "SurfaceGui" and isStaticWorld then
        if not F.isLocalPlayerDescendant(inst) and not F.isInsideThings(inst) then
            local okE, en = F.safeReadProp(inst, "Enabled")
            if okE and en == true then S.disabledWorldGuis[inst] = S.disabledWorldGuis[inst] or true; F.safeWriteProp(inst, "Enabled", false); RT.stripped += 1 end
        end
    end
end

function F.hideOtherPartOrSink(inst)
    if not CFG.ULTRA_MAX or not inst or not inst.Parent or not F.syncRunAlive() or F.isLocalPlayerDescendant(inst) then return end
    local okC, cls = F.safeReadProp(inst, "ClassName")
    if not okC or not cls then return end
    if CONST.BASEPART_CLASSES[cls] then
        if S.hiddenOtherParts[inst] == nil then
            local okLtm, curLtm = F.safeReadProp(inst, "LocalTransparencyModifier")
            S.hiddenOtherParts[inst] = (okLtm and _type(curLtm) == "number") and curLtm or 0
        end
        F.safeWriteProp(inst, "LocalTransparencyModifier", 1); RT.stripped += 1
    elseif CONST.SINK_CLASSES[cls] then F.stripSinkSafe(inst) end
end

function F.hideOtherCharacter(plr, char)
    if not CFG.ULTRA_MAX or not plr or plr == S.lp or not char or not char.Parent or not F.syncRunAlive() or F.isLocalPlayerDescendant(char) then return end
    local entry = S.otherPlayerConns[plr]
    if entry and entry.desc then F.safeDisconnect(entry.desc); entry.desc = nil end
    F.hideOtherPartOrSink(char)
    local okD, desc = _pcall(char.GetDescendants, char)
    if okD and _type(desc) == "table" then for i = 1, #desc do if not F.syncRunAlive() then return end; F.hideOtherPartOrSink(desc[i]) end end
    if entry and F.syncRunAlive() then
        local okDC, cDC = _pcall(function() return char.DescendantAdded:Connect(function(d) F.hideOtherPartOrSink(d) end) end)
        if okDC and cDC then entry.desc = cDC end
    end
end

function F.bindOtherPlayer(plr)
    if not CFG.ULTRA_MAX or not plr or plr == S.lp or S.otherPlayerConns[plr] or not F.syncRunAlive() then return end
    local entry = { charAdded = nil, desc = nil }; S.otherPlayerConns[plr] = entry
    local okCA, cCA = _pcall(function() return plr.CharacterAdded:Connect(function(ch) if F.syncRunAlive() then F.hideOtherCharacter(plr, ch) end end) end)
    if okCA and cCA then entry.charAdded = cCA end
    local okCh, curChar = F.safeReadProp(plr, "Character")
    if okCh and curChar then F.hideOtherCharacter(plr, curChar) end
end

function F.bindOtherPlayers()
    if not CFG.ULTRA_MAX or not SVC.Players or not F.syncRunAlive() then return end
    local okList, list = _pcall(SVC.Players.GetPlayers, SVC.Players)
    if okList and _type(list) == "table" then for i = 1, #list do if list[i] and list[i] ~= S.lp then F.bindOtherPlayer(list[i]) end end end
    local okPA, cPA = _pcall(function() return SVC.Players.PlayerAdded:Connect(function(plr) if F.syncRunAlive() and plr and plr ~= S.lp then F.bindOtherPlayer(plr) end end) end)
    if okPA then F.trackConn(cPA) end
    local okPR, cPR = _pcall(function() return SVC.Players.PlayerRemoving:Connect(function(plr) if plr then F.cleanupOtherPlayerEntry(plr) end end) end)
    if okPR then F.trackConn(cPR) end
end

function F.drainQueue()
    _pcall(function()
        while F.syncRunAlive() and Q.len > 0 do
            local t0, worked = _clock(), 0
            while F.syncRunAlive() and Q.len > 0 and worked < CFG.FRAME_MAX_ITEMS do
                if worked > 0 and (worked % 16) == 0 and (_clock() - t0) >= CFG.FRAME_BUDGET_SEC then break end
                local inst = Q.buf[Q.head]; Q.buf[Q.head] = nil; Q.head = (Q.head % CFG.QUEUE_CAP) + 1; Q.len -= 1
                if inst ~= nil then Q.set[inst] = nil; if inst.Parent ~= nil then F.stripSinkSafe(inst) end end
                worked += 1
            end
            if Q.len == 0 then Q.head = 1; Q.tail = 0; break end
            if F.syncRunAlive() then _twait() end
        end
    end)
    if not F.syncRunAlive() then F.clearQueue(); return end
    Q.draining = false
    if Q.len > 0 then Q.draining = true; _tdefer(F.drainQueue) end
end

function F.enqueueSink(inst)
    if not F.syncRunAlive() or not inst or Q.set[inst] then return end
    if Q.len >= CFG.QUEUE_CAP then RT.queueDropped += 1; return end
    Q.tail = (Q.tail % CFG.QUEUE_CAP) + 1; Q.buf[Q.tail] = inst; Q.set[inst] = true; Q.len += 1
    if not Q.draining then Q.draining = true; _tdefer(F.drainQueue) end
end

function F.sweepSinksChunked(container, isStaticWorld)
    if not container or not container.Parent or not F.syncRunAlive() then return end
    F.processSweepInstance(container, isStaticWorld)
    local okD, desc = _pcall(container.GetDescendants, container)
    if not okD or _type(desc) ~= "table" then return end
    local t0 = _clock()
    for i = 1, #desc do
        if not F.syncRunAlive() then return end
        F.processSweepInstance(desc[i], isStaticWorld)
        if (i % 64) == 0 and ((_clock() - t0) >= CFG.FRAME_BUDGET_SEC or (i % 192) == 0) then _twait(); t0 = _clock() end
    end
end

function F.muteSoundServiceDescendants()
    local ss = SVC.SoundService; if not ss then return end
    local okD, desc = _pcall(ss.GetDescendants, ss)
    if not okD or _type(desc) ~= "table" then return end
    for i = 1, #desc do
        local inst = desc[i]
        local okCls, cls = F.safeReadProp(inst, "ClassName")
        if okCls and (cls == "Sound" or cls == "SoundGroup") then
            local okV, vol = F.safeReadProp(inst, "Volume")
            if okV and _type(vol) == "number" and vol > 0 then if S.mutedSounds[inst] == nil then S.mutedSounds[inst] = vol end; F.safeWriteProp(inst, "Volume", 0) end
        else F.stripSinkSafe(inst) end
    end
end

function F.applySafeEngineSettings()
    _pcall(function()
        local rs = settings().Rendering; S.origRender = S.origRender or {}
        local qLvl = F.safeEnum("QualityLevel", "Level01")
        if qLvl then local ok0, cur0 = F.safeReadProp(rs, "QualityLevel"); if ok0 and S.origRender.QualityLevel == nil then S.origRender.QualityLevel = cur0 end; F.safeWriteProp(rs, "QualityLevel", qLvl) end
        local mLvl = F.safeEnum("MeshPartDetailLevel", "Level01")
        if mLvl then local ok1, cur1 = F.safeReadProp(rs, "MeshPartDetailLevel"); if ok1 and S.origRender.MeshPartDetailLevel == nil then S.origRender.MeshPartDetailLevel = cur1 end; F.safeWriteProp(rs, "MeshPartDetailLevel", mLvl) end
    end)
    _pcall(function()
        local ugs = UserSettings():GetService("UserGameSettings"); S.origUgs = S.origUgs or {}
        local function setUgs(prop, val) if val == nil then return end; local okR, cur = F.safeReadProp(ugs, prop); if okR and S.origUgs[prop] == nil then S.origUgs[prop] = cur end; F.safeWriteProp(ugs, prop, val) end
        setUgs("MasterVolume", 0); setUgs("SavedQualityLevel", F.safeEnum("SavedQualitySetting", "QualityLevel1")); setUgs("ReducedMotion", true); setUgs("VignetteEnabled", false)
    end)
    local ws = SVC.Workspace
    if ws then
        local animThrottle = F.safeEnum("ClientAnimatorThrottlingMode", "Enabled")
        if animThrottle then F.safeSetHidden(ws, "ClientAnimatorThrottling", animThrottle) end
        local okT, ter = _pcall(ws.FindFirstChildOfClass, ws, "Terrain")
        if okT and ter then
            S.origTerrain = S.origTerrain or {}
            local function setTer(prop, val) local okR, cur = F.safeReadProp(ter, prop); if okR and S.origTerrain[prop] == nil then S.origTerrain[prop] = cur end; F.safeWriteProp(ter, prop, val) end
            setTer("WaterWaveSize", 0); setTer("WaterWaveSpeed", 0); setTer("WaterReflectance", 0)
            if S.origTerrain.Decoration == nil then local okDec, curDec = F.safeGetHidden(ter, "Decoration"); if okDec and _type(curDec) == "boolean" then S.origTerrain.Decoration = curDec end end
            F.safeSetHidden(ter, "Decoration", false)
        end
    end
    if SVC.MaterialService then
        if S.origUse2022Mat == nil then local okM, curM = F.safeGetHidden(SVC.MaterialService, "Use2022Materials"); if okM and _type(curM) == "boolean" then S.origUse2022Mat = curM end end
        F.safeSetHidden(SVC.MaterialService, "Use2022Materials", false)
    end
    if SVC.Lighting then
        S.origLighting = S.origLighting or {}
        local function setLt(prop, val) local okR, cur = F.safeReadProp(SVC.Lighting, prop); if okR and S.origLighting[prop] == nil then S.origLighting[prop] = cur end; F.safeWriteProp(SVC.Lighting, prop, val) end
        setLt("GlobalShadows", false); setLt("FogEnd", 9e9); setLt("EnvironmentDiffuseScale", 0); setLt("EnvironmentSpecularScale", 0)
        local okCh, children = _pcall(SVC.Lighting.GetChildren, SVC.Lighting)
        if okCh and _type(children) == "table" then
            for i = 1, #children do
                local c = children[i]
                local okP, isPost = _pcall(c.IsA, c, "PostEffect")
                local okCls, cls = F.safeReadProp(c, "ClassName")
                if (okP and isPost) or (okCls and cls == "Clouds") then
                    local okEn, en = F.safeReadProp(c, "Enabled")
                    if okEn and en == true then S.disabledPostFx[c] = S.disabledPostFx[c] or true; F.safeWriteProp(c, "Enabled", false) end
                end
            end
        end
    end
    if SVC.SoundService then
        S.origSoundSvc = S.origSoundSvc or {}
        local function setSs(prop, val) if val == nil then return end; local okR, cur = F.safeReadProp(SVC.SoundService, prop); if okR and S.origSoundSvc[prop] == nil then S.origSoundSvc[prop] = cur end; F.safeWriteProp(SVC.SoundService, prop, val) end
        setSs("AmbientReverb", F.safeEnum("ReverbType", "NoReverb")); setSs("DopplerScale", 0); setSs("RolloffScale", 0)
        F.muteSoundServiceDescendants()
    end
end

function F.applyPs99PotatoModeSafe()
    if not CFG.ULTRA_MAX or not F.isPs99Game() or not F.isPs99WorldReady(S.lp) or S.varsTableRef ~= nil then return end
    local rs = SVC.ReplicatedStorage; local lib = rs and rs:FindFirstChild("Library"); if not lib then return end
    local cli = lib:FindFirstChild("Client")
    local varsMod = (cli and cli:FindFirstChild("Variables")) or lib:FindFirstChild("Variables")
    if not varsMod then return end
    local done, reqOk, reqRes = false, false, nil
    _tspawn(function() local okR, res = _pcall(require, varsMod); reqOk = okR; reqRes = res; done = true end)
    local deadline = _clock() + 2.0
    while not done and F.syncRunAlive() and _clock() < deadline do _twait(0.05) end
    if not F.syncRunAlive() or not done or not reqOk or _type(reqRes) ~= "table" then return end
    local okCur, curVal = _pcall(function() return reqRes.PotatoMode end)
    if not okCur or (curVal ~= nil and _type(curVal) ~= "boolean") then return end
    if _pcall(function() reqRes.PotatoMode = true end) then S.varsTableRef = reqRes; S.origPotatoMode = (curVal == true); S.hadPotatoModeKey = (curVal ~= nil) end
end

function F.mutePureFxGuisOnce()
    if not F.isPs99Game() or not S.lp then return end
    local okPg, pg = _pcall(S.lp.FindFirstChildOfClass, S.lp, "PlayerGui")
    if not okPg or not pg then return end
    local okCh, children = _pcall(pg.GetChildren, pg)
    if not okCh or _type(children) ~= "table" then return end
    for i = 1, #children do
        local sg = children[i]
        local okC, cls = F.safeReadProp(sg, "ClassName")
        local okN, nm = F.safeReadProp(sg, "Name")
        if okC and cls == "ScreenGui" and okN and CONST.PURE_FX_GUIS[nm] then
            local okE, en = F.safeReadProp(sg, "Enabled")
            if okE and en == true then S.mutedGuis[sg] = S.mutedGuis[sg] or true; F.safeWriteProp(sg, "Enabled", false) end
        end
    end
end

function F.pruneDeadTrackingMaps()
    for anim in _pairs(S.animConns) do if not anim or not anim.Parent then F.cleanupAnimatorEntry(anim) end end
    for _, tbl in _ipairs({ S.mutedSounds, S.disabledSfx, S.mutedGuis, S.disabledPostFx, S.hiddenDecals, S.disabledHighlights, S.disabledWorldGuis, S.hiddenOtherParts }) do
        for k in _pairs(tbl) do if not k or not k.Parent then tbl[k] = nil end end
    end
end

function F.runRamTier1Relief(nowClk, force)
    if not force and (nowClk - RT.lastTier1Clock) < CFG.RAM_RELIEF_COOLDOWN then return false end
    RT.lastTier1Clock = nowClk
    for i = 1, #CONST.RAM_RELIEF_FFLAGS do local f = CONST.RAM_RELIEF_FFLAGS[i]; F.setDynamicFflag(f[1], f[2], f[3]) end
    local debris = SVC.Workspace and SVC.Workspace:FindFirstChild("__DEBRIS")
    if debris then
        local okD, desc = _pcall(debris.GetDescendants, debris)
        if okD and _type(desc) == "table" then
            for i = 1, #desc do
                local inst = desc[i]; local okC, cls = F.safeReadProp(inst, "ClassName")
                if okC and cls == "ParticleEmitter" then F.safeWriteProp(inst, "Enabled", false); F.safeWriteProp(inst, "Rate", 0); _pcall(function() inst:Clear() end) end
            end
        end
    end
    F.muteSoundServiceDescendants(); F.pruneDeadTrackingMaps(); RT.ramReliefCount += 1; return true
end

function F.runRamTier2Relief(nowClk)
    if (nowClk - RT.lastTier2Clock) < CFG.RAM_RELIEF_COOLDOWN then return false end
    RT.lastTier2Clock = nowClk
    F.runRamTier1Relief(nowClk, true)
    if RT.disable3D and not RT.inBootGrace then F.applyFpsCap(true) end
    local debris = SVC.Workspace and SVC.Workspace:FindFirstChild("__DEBRIS")
    if debris then
        local okCh, children = _pcall(debris.GetChildren, debris)
        if okCh and _type(children) == "table" then
            for i = 1, #children do
                local ch = children[i]; local okC, cls = F.safeReadProp(ch, "ClassName")
                if okC and cls and CONST.DEBRIS_PURE_FX_CLASSES[cls] then
                    local hasProtected = false
                    local okSub, subDesc = _pcall(ch.GetDescendants, ch)
                    if okSub and _type(subDesc) == "table" then
                        for j = 1, #subDesc do
                            local okSC, scls = F.safeReadProp(subDesc[j], "ClassName")
                            if okSC and (scls == "Script" or scls == "LocalScript" or scls == "ModuleScript" or scls == "TouchTransmitter" or CONST.BASEPART_CLASSES[scls]) then hasProtected = true; break end
                        end
                    end
                    if not hasProtected then _pcall(function() ch:Destroy() end); RT.stripped += 1 end
                end
            end
        end
    end
    return true
end

function F.bindThingsFolder(tf)
    if not tf or S.thingsWatched[tf] then return end
    S.thingsWatched[tf] = true
    _tspawn(function() if F.syncRunAlive() then F.sweepSinksChunked(tf, false) end end)
end

function F.runBoot()
    while not game:IsLoaded() and F.syncRunAlive() do _twait(0.15) end
    if not F.syncRunAlive() then return end
    local players = SVC.Players or F.safeGetService("Players"); SVC.Players = players; if not players then return end
    local lp = players.LocalPlayer
    while not lp and F.syncRunAlive() do _twait(0.15); lp = players.LocalPlayer end
    if not lp or not F.syncRunAlive() then return end
    S.lp = lp
    if SVC.VirtualUser then
        local okI, cI = _pcall(function() return lp.Idled:Connect(function() if F.syncRunAlive() then _pcall(function() SVC.VirtualUser:CaptureController(); SVC.VirtualUser:ClickButton2(Vector2.zero) end) end end) end)
        if okI then F.trackConn(cI) end
    end
    if SVC.UserInputService then
        local okR, cR = _pcall(function() return SVC.UserInputService.WindowFocusReleased:Connect(function() if F.syncRunAlive() then RT.windowBackgrounded = true; if not RT.inBootGrace then F.applyFpsCap(true) end end end) end)
        if okR then F.trackConn(cR) end
        local okF, cF = _pcall(function() return SVC.UserInputService.WindowFocused:Connect(function() if F.syncRunAlive() then RT.windowBackgrounded = false; if not RT.inBootGrace then F.applyFpsCap(true) end end end) end)
        if okF then F.trackConn(cF) end
    end
    local tDetect = _clock()
    while F.syncRunAlive() and not F.isPs99Game() and (_clock() - tDetect) < CFG.PS99_DETECT_WAIT do _twait(0.25) end
    if not F.syncRunAlive() then return end
    if F.isPs99Game() then
        local tLoad = _clock()
        while F.syncRunAlive() and (_clock() - tLoad) < CFG.PS99_LOAD_TIMEOUT do if F.isPs99WorldReady(lp) then break end; _twait(0.25) end
    end
    if not F.syncRunAlive() then return end
    local delaySec = _max(0, _min(120, _tonumber(CFG.BOOT_DELAY_SEC) or 12))
    local tDelayEnd = _clock() + delaySec
    while F.syncRunAlive() and _clock() < tDelayEnd do _twait(_min(0.25, _max(0.05, tDelayEnd - _clock()))) end
    if not F.syncRunAlive() then return end
    RT.inBootGrace = false
    F.applySafeDynamicFflags(); F.applySafeEngineSettings(); F.applyFpsCap(true)
    if RT.disable3D and SVC.RunService then F.ensureBackdrop(true); _pcall(SVC.RunService.Set3dRenderingEnabled, SVC.RunService, false) end
    F.applyPs99PotatoModeSafe(); F.mutePureFxGuisOnce()
    if CFG.ULTRA_MAX then F.bindOtherPlayers() end
    local ws = SVC.Workspace
    if ws then
        local okChC, cCh = _pcall(function() return ws.ChildAdded:Connect(function(ch) if F.syncRunAlive() and ch and ch.Name == "__THINGS" then F.bindThingsFolder(ch) end end) end)
        if okChC then F.trackConn(cCh) end
        local okDescC, cDesc = _pcall(function() return ws.DescendantAdded:Connect(function(inst) if not F.syncRunAlive() or not inst then return end; local okC, cls = F.safeReadProp(inst, "ClassName"); if okC and cls and CONST.SINK_CLASSES[cls] then F.enqueueSink(inst) end end) end)
        if okDescC then F.trackConn(cDesc) end
        local existingThings = ws:FindFirstChild("__THINGS"); if existingThings then F.bindThingsFolder(existingThings) end
        _tspawn(function()
            if not F.syncRunAlive() then return end
            local okTop, topList = _pcall(ws.GetChildren, ws)
            if not okTop or _type(topList) ~= "table" then return end
            for i = 1, #topList do
                if not F.syncRunAlive() then return end
                local top = topList[i]; local okCls, cls = F.safeReadProp(top, "ClassName")
                if okCls and cls ~= "Camera" and cls ~= "Terrain" and not S.thingsWatched[top] then F.sweepSinksChunked(top, true); _twait() end
            end
        end)
    end
    if genvRef and F.syncRunAlive() then genvRef.__NOSOUSE_HEADLESS_DONE = true end
    local tick = 0
    while F.syncRunAlive() do
        _twait(15); if not F.syncRunAlive() then break end; tick += 1
        F.applyFpsCap(false)
        if (tick % 2) == 0 then F.pruneDeadTrackingMaps() end
        if SVC.Stats then
            local okM, mem = _pcall(SVC.Stats.GetTotalMemoryUsageMb, SVC.Stats)
            if okM and _type(mem) == "number" then
                local totMb, nowClk = _floor(mem + 0.5), _clock(); RT.lastRamMb = totMb
                if totMb >= CFG.RAM_TIER2_MB then RT.ramTier = 2; F.runRamTier2Relief(nowClk); F.applyFpsCap(false)
                elseif totMb >= CFG.RAM_TIER1_MB then RT.ramTier = 1; F.runRamTier1Relief(nowClk, false); F.applyFpsCap(false)
                elseif RT.ramTier > 0 and totMb < (CFG.RAM_TIER1_MB - 60) then RT.ramTier = 0; F.applyFpsCap(false) end
            end
        end
    end
end

_tspawn(function()
    local ok = _xpcall(F.runBoot, function(err) _pcall(warn, "[NOSOUSE SVIP V7.5-A10] Headless boot error: " .. _tostring(err)); return err end)
    if not ok then _pcall(F.stopInternal, nil, false) end
end)
