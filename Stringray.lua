local Players = game:GetService("Players")
local UserInputService = game:GetService("UserInputService")
local RunService = game:GetService("RunService")
local Lighting = game:GetService("Lighting")
local TweenService = game:GetService("TweenService")
local StarterGui = game:GetService("StarterGui")
local HttpService = game:GetService("HttpService")
local LocalPlayer = Players.LocalPlayer
local PlayerGui = LocalPlayer:WaitForChild("PlayerGui")
local Camera = workspace.CurrentCamera
local CONFIG = {
    NAME = "Stringray",
    THEME = Color3.fromRGB(235, 48, 58),
    BG = Color3.fromRGB(18, 19, 25),
    PANEL = Color3.fromRGB(29, 30, 39),
    PANEL2 = Color3.fromRGB(39, 40, 51),
    TEXT = Color3.fromRGB(245, 245, 248),
    MUTED = Color3.fromRGB(160, 162, 174),
}

local ICON_EMOJI = {
    minus="➖", close="✖️", clear="🧹", check="✔️", eye="👁️", roll="🎲", move="🏃", chaos="💥", spark="✨",
    parts="🧩", formation="🔮", tilt="🔄", rotate="🔁", orbit="🪐",
    visual="👁️", crosshair="🎯", emote="💃", recent="🕘", random="🎲",
    highlight="🔍", pulse="💓", reset="↩️", stop="⏹️", fps="📊",
    position="📍", opacity="🫥", sun="☀️", star="⭐", staroff="☆",
    fire="🔥", flight="🕊️", speed="🏃", jump="🦘", gravity="🌎",
    noclip="👻", shield="🛡️", players="👥", ring="⭕", sphere="🔵",
    tornado="🌪️", wave="🌊", float="🎈", dna="🧬", crown="👑", blackhole="🕳️",
}
local originalGravity = workspace.Gravity
local originalHumanoidSettings = {}
local gui
local legacyState = {
    playerEspEnabled = false,
    tiltX = 0, tiltY = 0, tiltZ = 0,
    previewMode = "Ring",
    previewNodes = {},
    customWalkSpeed = nil,
    customJumpPower = nil,
    customControlsEnabled = false,
    customControlConnections = {},
    customMoveVector = Vector3.zero,
    activeJoystickTouch = nil,
    activeJoystickTouchId = nil,
    activeJumpTouch = nil,
    jumpHeld = false,
    jumpRequested = false,
    jumpPadVisibleRequested = false,
    customJoystick = nil,
    customJoystickThumb = nil,
    customJoystickRing = nil,
    customJoystickMiddles = {},
    customJoystickRadius = 20,
    customJoystickVisualRadius = 44,
    customJoystickDeadZone = 2,
    customJoystickThumbstickSize = 45,
    customJoystickRingSize = 20,
    customJoystickMiddleSize = 10,
    customJoystickMiddleSpacing = 14,
    nativeTouchGui = nil,
    nativeTouchGuiEnabled = nil,
    partOriginalCollision = {},
    cameraFreestyleTouchInput = nil,
    cameraRaycastParams = RaycastParams.new(),
    cameraOrbitToggle = nil,
    cameraFreestyleToggle = nil,
    cameraPhaseThroughToggle = nil,
    cameraAntiJitterToggle = nil,
    cameraInputLockToggle = nil,
    cameraFollowToggle = nil,
    fovPulseToggle = nil,
    draggableButtons = {},
    draggableRegistered = {},
    fhEmoteAnchor = nil,
    activeEmoteTrack = nil,
    activeEmoteAnimation = nil,
    activeEmoteId = nil,
    emoteOverrideEnabled = false,
    emoteOverrideToggle = nil,
    emoteRetryAt = 0,
    tiltOverrideEnabled = false,
    tiltOverrideToggle = nil,
    poseSelectedJoint = nil,
    poseSelectedLabel = nil,
    poseOriginalC0 = {},
    posePosition = Vector3.zero,
    poseRotation = Vector3.zero,
    emotePage = nil,
    poseRigLabel = nil,
    posePickButton = nil,
    searchBox = nil,
    emoteList = nil,
    emoteLayout = nil,
    emoteScroll = nil,
    emotes = {},
    playEmote = nil,
    rebuildEmotes = nil,
    customIdBox = nil,
    miniHolder = nil,
    flamePixels = {},
    miniDisc = nil,
    fireIcon = nil,
    mini = nil,
    draggingMain = false,
    dragStart = nil,
    mainDragStartPos = nil,
    setMinimized = nil,
    activeTouches = {},
    cleanup = nil,
    fhReleaseEmote = nil,
    fhHoldEmote = nil,
    minimized = false,
    fovPulse = false,
    cameraOrbit = false,
    cameraFreestyle = false,
    cameraAntiJitter = false,
    cameraPhaseThrough = false,
    screenShake = false,
    randomRoll = false,
    crosshairEnabled = false,
    fpsEnabled = false,
    positionEnabled = false,
    fullbrightEnabled = false,
    nearbyHighlightEnabled = false,
    tiltEnabled = false,
    formationEnabled = false,
    hideParticlesEnabled = false,
}
legacyState.fhSoundEvent = function() end
local particleStates = {}
local savedCollide = {}
local playerHighlights = {}
local emoteConnections = {}
local noclipEnabled = false
-- Selective collision filtering is local-client only. Original CanCollide values
-- are saved and restored when a category is deselects or the feature is stopped.
local selectiveFilterEnabled = false
local collisionFilterChoices = {Walls = false, NPCs = false, Players = false}
local collisionFilterOriginals = {}
local manualWallParts = {}
local wallPickMode = false
local nextCollisionFilterScan = 0
local flyEnabled = false
local flySpeed = 60
local flyUpHeld, flyDownHeld = false, false
local flyUpButton, flyDownButton
local flyAttachment, flyVelocity, flyAlign = nil, nil, nil
local controlModule = nil
local playerModuleControls = nil
pcall(function()
    local playerModule = require(LocalPlayer:WaitForChild("PlayerScripts"):WaitForChild("PlayerModule"))
    if playerModule and type(playerModule.GetControls) == "function" then
        playerModuleControls = playerModule:GetControls()
    end
    controlModule = playerModuleControls
    if controlModule and type(controlModule.GetMoveVector) ~= "function" then controlModule = nil end
    -- A previous interrupted FireHazard session may have left PlayerModule disabled.
    -- Always restore the Roblox control module at startup; movement-lock is opt-in.
    if playerModuleControls and type(playerModuleControls.Enable) == "function" then
        pcall(function() playerModuleControls:Enable() end)
    end
end)
local connections = {}
local toggleControls = {}
local highlights = {}
local favorites = {}
local commandFavorites = {}
local customCommands = {}
local recentEmotes = {}
local FAVORITES_FILE = "FireHazard_Favorites.json"
local function loadFavoriteData()
    if type(readfile) ~= "function" or type(isfile) ~= "function" then return end
    local okExists, exists = pcall(isfile, FAVORITES_FILE)
    if not okExists or not exists then return end
    local okRead, raw = pcall(readfile, FAVORITES_FILE)
    if not okRead or type(raw) ~= "string" then return end
    local okDecode, data = pcall(function() return HttpService:JSONDecode(raw) end)
    if okDecode and type(data) == "table" then
        if type(data.commands) == "table" then commandFavorites = data.commands end
        if type(data.emotes) == "table" then favorites = data.emotes end
    end
end
local function saveFavoriteData()
    if type(writefile) ~= "function" then return end
    local ok, encoded = pcall(function() return HttpService:JSONEncode({commands=commandFavorites, emotes=favorites}) end)
    if ok then pcall(writefile, FAVORITES_FILE, encoded) end
end
loadFavoriteData()
local destroyed = false
local playerMovementLocked = false
local characterControlRestoreConnection
pcall(function()
    characterControlRestoreConnection = LocalPlayer.CharacterAdded:Connect(function()
        task.wait(0.35)
        if destroyed then return end
        if legacyState.resetCustomJoystick then legacyState.resetCustomJoystick() end
        legacyState.activeJumpTouch = nil
        legacyState.activeJumpTouchId = nil
        legacyState.jumpHeld = false
        legacyState.jumpRequested = false
        pcall(function()
            local scripts = LocalPlayer:FindFirstChild("PlayerScripts")
            local moduleScript = scripts and scripts:FindFirstChild("PlayerModule")
            if moduleScript then
                local module = require(moduleScript)
                if module and type(module.GetControls) == "function" then
                    playerModuleControls = module:GetControls()
                    controlModule = playerModuleControls
                    if playerModuleControls then
                        if playerMovementLocked or legacyState.customControlsEnabled then
                            playerModuleControls:Disable()
                            if legacyState.hideNativeTouchGui then legacyState.hideNativeTouchGui() end
                        else
                            playerModuleControls:Enable()
                            if legacyState.restoreNativeTouchGui then legacyState.restoreNativeTouchGui() end
                        end
                    end
                end
            end
        end)
    end)
end)
local freestyleYaw, freestylePitch = 0, 0
legacyState.freestyleTouchSensitivity = 0.008 -- doubled from 0.004
legacyState.freestyleMouseSensitivity = 0.006 -- doubled from 0.003
local freestylePosition = nil
local freestyleLastTouch = nil
local smoothedCameraCFrame = nil
local cameraInputLocked = false
local cameraFollowTarget = false
local cameraFollowOffset = Vector3.new(0, 5, 12)
local selectedTarget = nil
local cameraPadMove = Vector3.zero
local cameraPadVertical = 0
local mobilePlacementLocked = true
local mobileDragTarget, mobileDragInput, mobileDragStart, mobileDragOrigin = nil, nil, nil, nil
local spinAutoFlyOwned = false
local originalLighting = {}
local originalCameraType = Camera and Camera.CameraType
local originalCameraSubject = Camera and Camera.CameraSubject
local originalFOV = (Camera and Camera.FieldOfView) or 70
local initialFOV = originalFOV
local orbitAngle = 0
local shakeTime = 0
local lastFrame = os.clock()
local fps = 0
local selectedTab = "Move"
local emoteSearch = ""
local rebuildFavorites
local crosshair, fpsLabel, positionLabel
local function track(conn)
    table.insert(connections, conn)
    return conn
end
local function make(className, props, parent)
    local obj = Instance.new(className)
    for k, v in pairs(props or {}) do
        obj[k] = v
    end
    obj.Parent = parent
    return obj
end
local function corner(parent, radius)
    return make("UICorner", {CornerRadius = UDim.new(0, radius or 10)}, parent)
end
local function stroke(parent, color, thickness, transparency)
    return make("UIStroke", {
        Color = color or CONFIG.THEME,
        Thickness = thickness or 1,
        Transparency = transparency or 0,
    }, parent)
end
local function tween(obj, info, props)
    local t = TweenService:Create(obj, info, props)
    t:Play()
    return t
end
local function notify(message)
    pcall(function()
        StarterGui:SetCore("SendNotification", {
            Title = CONFIG.NAME,
            Text = message,
            Duration = 3
        })
    end)
end

local function getCharacterParts()
    local character = LocalPlayer.Character
    local humanoid = character and character:FindFirstChildOfClass("Humanoid")
    local root = character and character:FindFirstChild("HumanoidRootPart")
    return character, humanoid, root
end

local function rememberHumanoid(humanoid)
    if not humanoid or originalHumanoidSettings[humanoid] then return end
    originalHumanoidSettings[humanoid] = {
        WalkSpeed = humanoid.WalkSpeed,
        JumpPower = humanoid.JumpPower,
        JumpHeight = humanoid.JumpHeight,
        UseJumpPower = humanoid.UseJumpPower,
        PlatformStand = humanoid.PlatformStand,
        BreakJointsOnDeath = humanoid.BreakJointsOnDeath,
        FallingDownEnabled = humanoid:GetStateEnabled(Enum.HumanoidStateType.FallingDown),
        RagdollEnabled = humanoid:GetStateEnabled(Enum.HumanoidStateType.Ragdoll),
    }
end

local function applySavedPartProperty(state, propertyName, savedTable)
    local character = LocalPlayer.Character
    if state then
        if not character then return end
        for _, obj in ipairs(character:GetDescendants()) do
            if obj:IsA("BasePart") then
                if savedTable[obj] == nil then savedTable[obj] = obj[propertyName] end
                obj[propertyName] = false
            end
        end
    else
        for part, oldValue in pairs(savedTable) do
            if part and part.Parent then
                pcall(function() part[propertyName] = oldValue end)
            end
        end
        table.clear(savedTable)
    end
end

local function setNoclip(state)
    noclipEnabled = state
    applySavedPartProperty(state, "CanCollide", savedCollide)
end

local function restoreSelectiveCollision()
    for part, oldValue in pairs(collisionFilterOriginals) do
        if part and part.Parent then
            pcall(function() part.CanCollide = oldValue end)
        end
    end
    table.clear(collisionFilterOriginals)
end

local function collisionCategoryFor(part)
    local model = part:FindFirstAncestorOfClass("Model")
    if model then
        local humanoid = model:FindFirstChildOfClass("Humanoid")
        if humanoid then
            if Players:GetPlayerFromCharacter(model) then return "Players" end
            return "NPCs"
        end
    end

    -- Detect wall-like geometry in the part's actual orientation, not only
    -- parts whose Size.Y happens to be the tallest dimension. This catches
    -- rotated walls and many MeshParts/UnionOperations while excluding floors.
    if part.Anchored and part.CanCollide then
        local size = part.Size
        local cf = part.CFrame
        local verticalExtent = math.abs(cf.UpVector.Y) * size.Y
            + math.abs(cf.RightVector.Y) * size.X
            + math.abs(cf.LookVector.Y) * size.Z
        local horizontalExtent = math.max(size.X, size.Z, size.Y) - math.min(size.X, size.Y, size.Z)
        local thickness = math.min(size.X, size.Y, size.Z)
        if verticalExtent >= 4 and horizontalExtent >= 3 and thickness <= 3.5 then
            return "Walls"
        end
    end
    return nil
end

local function scanSelectiveCollision()
    if not selectiveFilterEnabled then
        restoreSelectiveCollision()
        return
    end
    local character, _, root = getCharacterParts()
    if not root then return end
    local stillFiltered = {}
    local overlap = OverlapParams.new()
    pcall(function() overlap.FilterType = Enum.RaycastFilterType.Exclude end)
    if overlap.FilterType == nil then pcall(function() overlap.FilterType = Enum.RaycastFilterType.Blacklist end) end
    overlap.FilterDescendantsInstances = character and {character} or {}
    overlap.MaxParts = 1200
    local nearby = {}
    local ok = pcall(function()
        nearby = workspace:GetPartBoundsInRadius(root.Position, 240, overlap)
    end)
    -- Older clients may lack the radius query; also fall back if a successful
    -- query returns nothing. Always exclude our own character in both paths.
    if not ok or type(nearby) ~= "table" or #nearby == 0 then
        nearby = {}
        local descendantsOk, descendants = pcall(function() return workspace:GetDescendants() end)
        if descendantsOk and descendants then
            for _, obj in ipairs(descendants) do
                if obj:IsA("BasePart")
                    and not (character and obj:IsDescendantOf(character))
                    and (obj.Position-root.Position).Magnitude <= 240 then
                    nearby[#nearby+1] = obj
                    if #nearby >= 1200 then break end
                end
            end
        else
            notify("Collision scan unavailable in this client")
            return
        end
    end
    for _, obj in ipairs(nearby) do
        if obj:IsA("BasePart") and not (character and obj:IsDescendantOf(character)) then
            local category = manualWallParts[obj] and "Walls" or collisionCategoryFor(obj)
            if category and collisionFilterChoices[category] then
                stillFiltered[obj] = true
                if collisionFilterOriginals[obj] == nil then
                    local ringOriginal = legacyState.partOriginalCollision[obj]
                    if ringOriginal ~= nil then
                        collisionFilterOriginals[obj] = ringOriginal
                    elseif obj.CanCollide then
                        collisionFilterOriginals[obj] = obj.CanCollide
                    end
                end
                if collisionFilterOriginals[obj] ~= nil then
                    pcall(function() obj.CanCollide = false end)
                end
            end
        end
    end
    for part, oldValue in pairs(collisionFilterOriginals) do
        if not part or not part.Parent or not stillFiltered[part] then
            if part and part.Parent then pcall(function() part.CanCollide = oldValue end) end
            collisionFilterOriginals[part] = nil
        end
    end
end

local function setSelectiveFilter(state)
    selectiveFilterEnabled = state
    if not state then
        restoreSelectiveCollision()
    else
        nextCollisionFilterScan = 0
        scanSelectiveCollision()
    end
end

local function cleanupFly()
    if flyVelocity then flyVelocity:Destroy(); flyVelocity = nil end
    if flyAlign then flyAlign:Destroy(); flyAlign = nil end
    if flyAttachment then flyAttachment:Destroy(); flyAttachment = nil end
    local _, humanoid, root = getCharacterParts()
    if root then root.AssemblyLinearVelocity = Vector3.zero end
    if humanoid then
        local old = originalHumanoidSettings[humanoid]
        humanoid.PlatformStand = old and old.PlatformStand or false
    end
end

local function setFly(state)
    flyEnabled = state
    flyUpHeld, flyDownHeld = false, false
    legacyState.flyUpInput, legacyState.flyDownInput = nil, nil
    if flyUpButton then flyUpButton.Visible = state end
    if flyDownButton then flyDownButton.Visible = state end
    cleanupFly()
    if not state then return end
    local _, humanoid, root = getCharacterParts()
    if not humanoid or not root then
        flyEnabled = false
        notify("Character is not ready for fly")
        return
    end
    rememberHumanoid(humanoid)
    humanoid.PlatformStand = true
    flyAttachment = Instance.new("Attachment")
    flyAttachment.Name = "FireHazardFlyAttachment"
    flyAttachment.Parent = root
    flyVelocity = Instance.new("LinearVelocity")
    flyVelocity.Name = "FireHazardFlyVelocity"
    flyVelocity.Attachment0 = flyAttachment
    flyVelocity.RelativeTo = Enum.ActuatorRelativeTo.World
    flyVelocity.MaxForce = math.huge
    flyVelocity.VectorVelocity = Vector3.zero
    flyVelocity.Parent = root
    flyAlign = Instance.new("AlignOrientation")
    flyAlign.Name = "FireHazardFlyOrientation"
    flyAlign.Attachment0 = flyAttachment
    flyAlign.Mode = Enum.OrientationAlignmentMode.OneAttachment
    flyAlign.MaxTorque = math.huge
    flyAlign.Responsiveness = 35
    flyAlign.CFrame = (workspace.CurrentCamera and workspace.CurrentCamera.CFrame) or root.CFrame
    flyAlign.Parent = root
end

local function clearPlayerHighlights()
    for player, h in pairs(playerHighlights) do
        if h and h.Parent then h:Destroy() end
        playerHighlights[player] = nil
    end
end

local function refreshPlayerHighlights()
    if not legacyState.playerEspEnabled then
        clearPlayerHighlights()
        return
    end
    for _, player in ipairs(Players:GetPlayers()) do
        if player ~= LocalPlayer and player.Character then
            local existing = playerHighlights[player]
            if not existing or not existing.Parent or existing.Adornee ~= player.Character then
                if existing then existing:Destroy() end
                local h = Instance.new("Highlight")
                h.Name = "FireHazardPlayerESP"
                h.Adornee = player.Character
                h.DepthMode = Enum.HighlightDepthMode.AlwaysOnTop
                h.FillColor = CONFIG.THEME
                h.FillTransparency = 0.68
                h.OutlineColor = Color3.fromRGB(255, 225, 225)
                h.OutlineTransparency = 0.05
                h.Parent = player.Character
                playerHighlights[player] = h
            end
        elseif playerHighlights[player] then
            playerHighlights[player]:Destroy()
            playerHighlights[player] = nil
        end
    end
    for player, h in pairs(playerHighlights) do
        if player.Parent ~= Players then
            if h then h:Destroy() end
            playerHighlights[player] = nil
        end
    end
end

-- Emotes must never anchor the character. Root anchoring prevents movement,
-- interrupts flight, and makes normal character physics behave incorrectly.
legacyState.fhReleaseEmote = function()
    legacyState.fhEmoteAnchor = nil
end
legacyState.fhHoldEmote = function(_humanoid)
    -- Kept as a compatibility hook for older call sites; intentionally no-op.
    legacyState.fhEmoteAnchor = nil
end
local function stopActiveEmote()
    legacyState.fhReleaseEmote()
    legacyState.activeEmoteId = nil
    if legacyState.activeEmoteTrack then pcall(function() legacyState.activeEmoteTrack:Stop() end) end
    legacyState.activeEmoteTrack = nil
    if legacyState.activeEmoteAnimation then legacyState.activeEmoteAnimation:Destroy() end
    legacyState.activeEmoteAnimation = nil
end

local function playRobloxEmote(assetId, silent)
    local _, humanoid = getCharacterParts()
    assetId = tonumber(assetId)
    if not humanoid or not assetId or assetId <= 0 then
        notify("Character or emote ID is invalid")
        return false
    end
    stopActiveEmote()
    legacyState.activeEmoteId = assetId
    local ok, result = pcall(function()
        return humanoid:PlayEmoteAndGetAnimTrackById(assetId)
    end)
    if ok and result then
        pcall(function() result.Priority = Enum.AnimationPriority.Action4 end)
        legacyState.activeEmoteTrack = result
        legacyState.fhHoldEmote(humanoid)
        if not silent then notify("Emote playback started") end
        return true
    end
    local animator = humanoid:FindFirstChildOfClass("Animator")
    if not animator then
        animator = Instance.new("Animator")
        animator.Parent = humanoid
    end
    local animation = Instance.new("Animation")
    animation.AnimationId = "rbxassetid://" .. tostring(assetId)
    local loaded, trackResult = pcall(function() return animator:LoadAnimation(animation) end)
    if loaded and trackResult then
        legacyState.activeEmoteAnimation = animation
        legacyState.activeEmoteTrack = trackResult
        local played = pcall(function()
            trackResult.Priority = Enum.AnimationPriority.Action4
            trackResult:Play()
        end)
        if played then
            legacyState.fhHoldEmote(humanoid)
            if not silent then notify("Emote playback started") end
            return true
        end
        pcall(function() trackResult:Destroy() end)
        animation:Destroy()
        legacyState.activeEmoteAnimation = nil
        legacyState.activeEmoteTrack = nil
    end
    animation:Destroy()
    legacyState.activeEmoteId = nil
    notify("This emote may be unavailable in this experience")
    return false
end

-- Do not stop emotes merely because the player moves, jumps, or flies.
-- The animation track's own lifetime and the explicit Stop button control playback.
local function restoreTiltJoint()
    if legacyState.tiltJoint and legacyState.tiltJoint.Parent and legacyState.tiltBaseC0 then
        pcall(function() legacyState.tiltJoint.C0 = legacyState.tiltBaseC0 end)
    end
    legacyState.tiltJoint = nil
    legacyState.tiltBaseC0 = nil
end

local function updateTilt()
    local character = LocalPlayer.Character
    if not character then return end
    local lowerTorso = character:FindFirstChild("LowerTorso")
    local root = character:FindFirstChild("HumanoidRootPart")
    -- R15 uses LowerTorso.Root; R6 uses HumanoidRootPart.RootJoint.
    local joint = (lowerTorso and lowerTorso:FindFirstChild("Root")) or (root and root:FindFirstChild("RootJoint"))
    if not joint or not joint:IsA("Motor6D") then return end
    if legacyState.tiltJoint ~= joint then
        restoreTiltJoint()
        legacyState.tiltJoint = joint
        legacyState.tiltBaseC0 = joint.C0
    end
    if not legacyState.tiltBaseC0 then legacyState.tiltBaseC0 = joint.C0 end
    -- C0 is used instead of Transform because the Animator overwrites Transform
    -- every animation frame. Multiplying the saved base avoids cumulative drift.
    joint.C0 = legacyState.tiltBaseC0 * CFrame.Angles(math.rad(legacyState.tiltX), math.rad(legacyState.tiltY), math.rad(legacyState.tiltZ))
end

local function clearPreview()
    if legacyState.previewFolder then legacyState.previewFolder:Destroy() end
    legacyState.previewFolder = nil
    table.clear(legacyState.previewNodes)
end

local function ensurePreview()
    if legacyState.previewFolder and legacyState.previewFolder.Parent then return end
    clearPreview()
    legacyState.previewFolder = Instance.new("Folder")
    legacyState.previewFolder.Name = "FireHazardLocalPreview"
    legacyState.previewFolder.Parent = workspace
    for i = 1, 20 do
        local part = Instance.new("Part")
        part.Name = "LocalPreviewNode"
        part.Anchored = true
        part.CanCollide = false
        part.CanTouch = false
        part.CanQuery = false
        part.Size = Vector3.new(0.65, 0.65, 0.65)
        part.Material = Enum.Material.Neon
        part.Color = CONFIG.THEME
        part.Transparency = 0.24
        part.Parent = legacyState.previewFolder
        legacyState.previewNodes[i] = part
    end
end

local _, initialHumanoid = getCharacterParts()
rememberHumanoid(initialHumanoid)

local function updatePreview(root)
    if not legacyState.formationEnabled or not root then
        if legacyState.previewFolder then clearPreview() end
        return
    end
    ensurePreview()
    local count = #legacyState.previewNodes
    local now = os.clock()
    for i, part in ipairs(legacyState.previewNodes) do
        local ratio = (i - 1) / math.max(1, count - 1)
        local theta = (i / count) * math.pi * 2 + now * 0.7
        local offset
        if legacyState.previewMode == "Sphere" then
            local phi = math.acos(1 - 2 * ((i - 0.5) / count))
            offset = Vector3.new(math.sin(phi) * math.cos(theta) * 5, math.cos(phi) * 5 + 1.5, math.sin(phi) * math.sin(theta) * 5)
        elseif legacyState.previewMode == "Tornado" then
            local radius = 1.5 + ratio * 4
            offset = Vector3.new(math.cos(theta * 2) * radius, ratio * 8, math.sin(theta * 2) * radius)
        elseif legacyState.previewMode == "Wave" then
            offset = Vector3.new((ratio - 0.5) * 12, math.sin(ratio * math.pi * 4 + now * 2) * 2 + 1.5, 3)
        elseif legacyState.previewMode == "Float" then
            offset = Vector3.new(math.cos(i * 1.7 + now) * 4, 2 + math.sin(now * 1.5 + i) * 2, math.sin(i * 1.3 + now) * 4)
        elseif legacyState.previewMode == "DNA" then
            local pairRatio = math.floor((i - 1) / 2) / math.max(1, math.ceil(count / 2) - 1)
            local strand = (i % 2 == 0) and math.pi or 0
            local twist = pairRatio * math.pi * 3 + now + strand
            offset = Vector3.new(math.cos(twist) * 2.5, (pairRatio - 0.5) * 8 + 2, math.sin(twist) * 2.5)
        elseif legacyState.previewMode == "Crown" then
            offset = Vector3.new(math.cos(theta) * 4, 4 + math.abs(math.sin(theta * 5)) * 2, math.sin(theta) * 4)
        elseif legacyState.previewMode == "Blackhole" then
            local dist = (1 - ratio) * 5 + 0.5
            offset = Vector3.new(math.cos(theta * 2) * dist, math.sin(theta * 3) * 1.2 + 1.5, math.sin(theta * 2) * dist)
        else
            offset = Vector3.new(math.cos(theta) * 5, 1.5, math.sin(theta) * 5)
        end
        part.CFrame = CFrame.new(root.Position + offset)
    end
end
local function drawGraphicIcon(parent, key, color, boxSize)
    local label = make("TextLabel", {
        Size = UDim2.fromScale(1, 1),
        BackgroundTransparency = 1,
        Text = ICON_EMOJI[key] or "🔥",
        TextColor3 = color or CONFIG.TEXT,
        TextScaled = true,
        Font = Enum.Font.GothamBold,
        TextWrapped = true,
    }, parent)
    return label
end


gui = make("ScreenGui", {
    Name = "Stringray",
    ResetOnSpawn = false,
    IgnoreGuiInset = true,
    ZIndexBehavior = Enum.ZIndexBehavior.Sibling,
}, PlayerGui)
local main = make("Frame", {
    Name = "Main",
    Size = UDim2.fromOffset(640, 460),
    Position = UDim2.new(0.5, -320, 0.5, -230),
    BackgroundColor3 = CONFIG.BG,
    BorderSizePixel = 0,
}, gui)
corner(main, 16)
stroke(main, CONFIG.THEME, 1.5, 0.15)
local scale = make("UIScale", {Scale = 1}, main)
flyUpButton = make("TextButton", {
    Name = "FlyUp", Size = UDim2.fromOffset(54, 48), Position = UDim2.new(1, -68, 1, -118),
    BackgroundColor3 = CONFIG.THEME, TextColor3 = CONFIG.TEXT, Text = "▲", TextSize = 22,
    Font = Enum.Font.GothamBold, BorderSizePixel = 0, Visible = false, ZIndex = 20,
}, gui)
corner(flyUpButton, 12)
flyDownButton = make("TextButton", {
    Name = "FlyDown", Size = UDim2.fromOffset(54, 48), Position = UDim2.new(1, -68, 1, -62),
    BackgroundColor3 = CONFIG.PANEL2, TextColor3 = CONFIG.TEXT, Text = "▼", TextSize = 22,
    Font = Enum.Font.GothamBold, BorderSizePixel = 0, Visible = false, ZIndex = 20,
}, gui)
corner(flyDownButton, 12)
track(flyUpButton.InputBegan:Connect(function(input)
    if mobilePlacementLocked and not playerMovementLocked
        and (input.UserInputType == Enum.UserInputType.Touch or input.UserInputType == Enum.UserInputType.MouseButton1) then
        legacyState.flyUpInput = input
        flyUpHeld = true
    end
end))
track(flyDownButton.InputBegan:Connect(function(input)
    if mobilePlacementLocked and not playerMovementLocked
        and (input.UserInputType == Enum.UserInputType.Touch or input.UserInputType == Enum.UserInputType.MouseButton1) then
        legacyState.flyDownInput = input
        flyDownHeld = true
    end
end))
track(UserInputService.InputEnded:Connect(function(input)
    if input == legacyState.flyUpInput then
        legacyState.flyUpInput = nil
        flyUpHeld = false
    end
    if input == legacyState.flyDownInput then
        legacyState.flyDownInput = nil
        flyDownHeld = false
    end
end))

-- Mobile camera pad: independent of the Roblox character joystick.
local cameraPadButtons = {}
local cameraPadStates = {Forward=false, Back=false, Left=false, Right=false, Up=false, Down=false}
local placementLockButton = make("TextButton", {
    Name="FireHazardPlacementLock", AnchorPoint=Vector2.new(0,0),
    Position=UDim2.new(), Size=UDim2.new(1,-4,0,42),
    BackgroundColor3=CONFIG.PANEL2, TextColor3=CONFIG.TEXT,
    Text="POSITIONS LOCKED", TextSize=11, Font=Enum.Font.GothamBold,
    BorderSizePixel=0, ZIndex=5, AutoButtonColor=true, LayoutOrder=999,
}, gui)
corner(placementLockButton,9)
local function refreshPlacementLock()
    placementLockButton.Text = mobilePlacementLocked and "POSITIONS LOCKED" or "MOVE BUTTONS"
    placementLockButton.BackgroundColor3 = mobilePlacementLocked and CONFIG.PANEL2 or Color3.fromRGB(105,70,35)
end
track(placementLockButton.MouseButton1Click:Connect(function()
    mobilePlacementLocked = not mobilePlacementLocked
    mobileDragTarget = nil
    mobileDragInput = nil
    mobileDragStart = nil
    mobileDragOrigin = nil
    if not mobilePlacementLocked then
        for k in pairs(cameraPadStates) do cameraPadStates[k] = false end
        cameraPadMove = Vector3.zero
        cameraPadVertical = 0
        flyUpHeld = false
        flyDownHeld = false
        legacyState.flyUpInput, legacyState.flyDownInput = nil, nil
        if legacyState.resetCustomJoystick then legacyState.resetCustomJoystick() end
        legacyState.activeJumpTouch = nil
        legacyState.activeJumpTouchId = nil
        legacyState.jumpHeld = false
        legacyState.jumpRequested = false
        if legacyState.customJoystickThumb then
            legacyState.customJoystickThumb.Position = UDim2.fromScale(0.5, 0.5)
        end
        if legacyState.jumpPad then
            legacyState.jumpPad.ImageRectOffset = Vector2.new(1, 146)
        end
        local _, humanoid = getCharacterParts()
        if humanoid then humanoid.Jump = false end
    end
    refreshPlacementLock()
end))
local function makeCameraPadButton(key, label, x, y)
    local b = make("TextButton", {
        Name="FireHazardCamera_"..key, AnchorPoint=Vector2.new(1,1),
        Position=UDim2.new(1,x,1,y), Size=UDim2.fromOffset(48,44),
        BackgroundColor3=CONFIG.PANEL2, BackgroundTransparency=0.08,
        Text=label, TextColor3=CONFIG.TEXT, TextSize=18,
        Font=Enum.Font.GothamBold, BorderSizePixel=0, Visible=false,
        ZIndex=25, AutoButtonColor=true, Active=true,
    }, gui)
    corner(b,10)
    cameraPadButtons[key]=b
    local activeButtonInput = nil
    local function setHeld(v)
        if not mobilePlacementLocked or cameraInputLocked then
            cameraPadStates[key] = false
            return
        end
        cameraPadStates[key]=v
        local xAxis=(cameraPadStates.Right and 1 or 0)-(cameraPadStates.Left and 1 or 0)
        local zAxis=(cameraPadStates.Back and 1 or 0)-(cameraPadStates.Forward and 1 or 0)
        cameraPadMove=Vector3.new(xAxis,0,zAxis)
        cameraPadVertical=(cameraPadStates.Up and 1 or 0)-(cameraPadStates.Down and 1 or 0)
    end
    track(b.InputBegan:Connect(function(input)
        if mobilePlacementLocked and not cameraInputLocked
            and (input.UserInputType==Enum.UserInputType.Touch or input.UserInputType==Enum.UserInputType.MouseButton1) then
            activeButtonInput = input
            setHeld(true)
        end
    end))
    track(UserInputService.InputEnded:Connect(function(input)
        if input == activeButtonInput then
            activeButtonInput = nil
            setHeld(false)
        end
    end))
    return b
end
makeCameraPadButton("Forward","▲",-66,-176)
makeCameraPadButton("Back","▼",-66,-72)
makeCameraPadButton("Left","◀",-118,-124)
makeCameraPadButton("Right","▶",-14,-124)
makeCameraPadButton("Up","＋",-14,-228)
makeCameraPadButton("Down","－",-14,-72)
local function setCameraPadVisible(v)
    for _,b in pairs(cameraPadButtons) do b.Visible=v end
    if not v then
        for k in pairs(cameraPadStates) do cameraPadStates[k]=false end
        cameraPadMove=Vector3.zero
        cameraPadVertical=0
    end
end

-- One global placement lock governs every movable floating control.
legacyState.draggableButtons = {flyUpButton, flyDownButton}
for _,b in pairs(cameraPadButtons) do table.insert(legacyState.draggableButtons,b) end
legacyState.registerDraggable = function(button)
    if not button or legacyState.draggableRegistered[button] then return end
    legacyState.draggableRegistered[button] = true
    button.Active = true
    track(button.InputBegan:Connect(function(input)
        if mobilePlacementLocked then return end
        if input.UserInputType == Enum.UserInputType.Touch or input.UserInputType == Enum.UserInputType.MouseButton1 then
            mobileDragTarget = button
            mobileDragInput = input
            mobileDragStart = input.Position
            mobileDragOrigin = button.Position
        end
    end))
end
for _,b in ipairs(legacyState.draggableButtons) do legacyState.registerDraggable(b) end
legacyState.updateMobileDrag = function(input)
    if not mobileDragTarget or not mobileDragTarget.Parent or mobilePlacementLocked or not mobileDragStart or not mobileDragOrigin then return end
    local delta = input.Position - mobileDragStart
    local xScale, yScale = mobileDragOrigin.X.Scale, mobileDragOrigin.Y.Scale
    local xOffset = mobileDragOrigin.X.Offset + delta.X
    local yOffset = mobileDragOrigin.Y.Offset + delta.Y
    local camera = workspace.CurrentCamera
    if camera then
        local viewport = camera.ViewportSize
        local size = mobileDragTarget.AbsoluteSize
        local absoluteX = math.clamp(xScale * viewport.X + xOffset, 0, math.max(0, viewport.X - size.X))
        local absoluteY = math.clamp(yScale * viewport.Y + yOffset, 0, math.max(0, viewport.Y - size.Y))
        xOffset = absoluteX - xScale * viewport.X
        yOffset = absoluteY - yScale * viewport.Y
    end
    mobileDragTarget.Position = UDim2.new(xScale, xOffset, yScale, yOffset)
end
track(UserInputService.InputChanged:Connect(function(input)
    local isMatchingMouse = mobileDragInput and mobileDragInput.UserInputType == Enum.UserInputType.MouseButton1 and input.UserInputType == Enum.UserInputType.MouseMovement
    if isMatchingMouse then legacyState.updateMobileDrag(input) end
end))
track(UserInputService.TouchMoved:Connect(function(input)
    if input == mobileDragInput then legacyState.updateMobileDrag(input) end
end))
track(UserInputService.InputEnded:Connect(function(input)
    local isMatchingTouch = input == mobileDragInput
    local isMatchingMouse = mobileDragInput and mobileDragInput.UserInputType == Enum.UserInputType.MouseButton1 and input.UserInputType == Enum.UserInputType.MouseButton1
    if mobileDragTarget and (isMatchingTouch or isMatchingMouse) then
        mobileDragTarget = nil
        mobileDragInput = nil
        mobileDragStart = nil
        mobileDragOrigin = nil
    end
end))
refreshPlacementLock()

-- Hide/restore the native TouchGui separately: PlayerModule Disable() can leave
-- the separate TouchJump visual alive on some client versions.
legacyState.hideNativeTouchGui = function()
    local playerGui = LocalPlayer:FindFirstChildOfClass("PlayerGui")
    local touchGui = playerGui and playerGui:FindFirstChild("TouchGui")
    if not touchGui and playerGui then
        touchGui = playerGui:WaitForChild("TouchGui", 2)
    end
    if touchGui then
        if legacyState.nativeTouchGuiEnabled == nil then
            legacyState.nativeTouchGuiEnabled = touchGui.Enabled
        end
        legacyState.nativeTouchGui = touchGui
        touchGui.Enabled = false
    end
end
legacyState.restoreNativeTouchGui = function()
    local playerGui = LocalPlayer:FindFirstChildOfClass("PlayerGui")
    local touchGui = playerGui and playerGui:FindFirstChild("TouchGui") or legacyState.nativeTouchGui
    if touchGui and legacyState.nativeTouchGuiEnabled ~= nil then
        touchGui.Enabled = legacyState.nativeTouchGuiEnabled
    end
    legacyState.nativeTouchGui = nil
    legacyState.nativeTouchGuiEnabled = nil
end

-- Uses the same Roblox touch-control sprite sheet and image rectangles as the native controls.
legacyState.customJoystickStartPosition = nil
legacyState.resetCustomJoystick = function()
    legacyState.activeJoystickTouch = nil
    legacyState.activeJoystickTouchId = nil
    legacyState.customJoystickStartPosition = nil
    legacyState.customMoveVector = Vector3.zero
    if legacyState.customJoystickRing then legacyState.customJoystickRing.Visible = false end
    if legacyState.customJoystickThumb then
        legacyState.customJoystickThumb.Visible = false
        legacyState.customJoystickThumb.Position = UDim2.fromScale(0.5, 0.5)
    end
    for _, middle in ipairs(legacyState.customJoystickMiddles) do
        middle.Visible = false
    end
end
legacyState.updateCustomJoystick = function(position)
    local zone = legacyState.customJoystick
    local thumb = legacyState.customJoystickThumb
    local ring = legacyState.customJoystickRing
    local startPosition = legacyState.customJoystickStartPosition
    if not zone or not zone.Parent or not thumb or not ring or not startPosition then return end
    local localPosition = Vector2.new(position.X, position.Y) - zone.AbsolutePosition
    local delta = localPosition - startPosition
    local magnitude = delta.Magnitude
    local radius = math.max(1, legacyState.customJoystickRadius or 20)
    if magnitude < (legacyState.customJoystickDeadZone or 2) then
        legacyState.customMoveVector = Vector3.zero
    else
        local strength = math.clamp(magnitude / radius, 0, 1)
        local direction = delta.Unit
        legacyState.customMoveVector = Vector3.new(direction.X * strength, 0, direction.Y * strength)
    end

    -- DynamicThumbstick behavior: the visual anchor is created at the first
    -- touch point; the thumb follows the finger and the native-style connector
    -- segments expand between the anchor and thumb.
    ring.Position = UDim2.fromOffset(startPosition.X, startPosition.Y)
    thumb.Position = UDim2.fromOffset(localPosition.X, localPosition.Y)
    local vector = localPosition - startPosition
    local distance = vector.Magnitude
    local middleSize = legacyState.customJoystickMiddleSize
    local startDistance = (legacyState.customJoystickThumbstickSize / 2) + middleSize
    local distanceAvailable = distance - (legacyState.customJoystickRingSize / 2) - middleSize
    local direction = distance > 0 and vector.Unit or Vector2.zero
    local spacing = legacyState.customJoystickMiddleSpacing
    local needed = spacing * #legacyState.customJoystickMiddles
    if needed < distanceAvailable and #legacyState.customJoystickMiddles > 0 then
        spacing = distanceAvailable / #legacyState.customJoystickMiddles
    end
    for i, middle in ipairs(legacyState.customJoystickMiddles) do
        local distanceWithout = startDistance + spacing * (i - 2)
        local currentDistance = startDistance + spacing * (i - 1)
        if distanceWithout < distanceAvailable then
            local point = localPosition - direction * currentDistance
            local exposed = math.clamp(1 - ((currentDistance - distanceAvailable) / math.max(spacing, 1)), 0, 1)
            middle.Visible = true
            middle.Position = UDim2.fromOffset(point.X, point.Y)
            middle.Size = UDim2.fromOffset(middleSize * exposed, middleSize * exposed)
        else
            middle.Visible = false
        end
    end
end
legacyState.createCustomMobileControls = function()
    if legacyState.customJoystick and legacyState.customJoystick.Parent then return end
    local sheet = "rbxasset://textures/ui/Input/TouchControlsSheetV2.png"
    local viewport = Camera and Camera.ViewportSize or Vector2.new(820, 360)
    local smallScreen = math.min(viewport.X, viewport.Y) <= 500
    local portrait = viewport.X < viewport.Y
    local ringSize = smallScreen and 20 or 40
    local stickSize = ringSize * 3.7
    legacyState.customJoystickRadius = smallScreen and 20 or 40
    legacyState.customJoystickDeadZone = smallScreen and 2 or 4
    legacyState.customJoystickThumbstickSize = smallScreen and 45 or 90
    legacyState.customJoystickRingSize = ringSize
    legacyState.customJoystickMiddleSize = smallScreen and 10 or 20
    legacyState.customJoystickMiddleSpacing = legacyState.customJoystickMiddleSize + 4

    -- The invisible movement zone follows Roblox's DynamicThumbstick bounds.
    -- The visible stick itself is spawned at the user's first touch position.
    local zone = make("Frame", {
        Name = "FireHazardDynamicJoystickZone",
        AnchorPoint = Vector2.zero,
        Position = portrait and UDim2.new(0, 0, 0.6, 0) or UDim2.new(0, 0, 1/3, 0),
        Size = portrait and UDim2.new(1, 0, 0.4, 0) or UDim2.new(0.4, 0, 2/3, 0),
        BackgroundTransparency = 1,
        BorderSizePixel = 0,
        Active = true,
        ClipsDescendants = false,
        ZIndex = 23,
    }, gui)
    legacyState.customJoystick = zone

    local ring = make("ImageLabel", {
        Name = "FireHazardDynamicJoystickStart",
        AnchorPoint = Vector2.new(0.5, 0.5),
        Position = UDim2.fromScale(0.5, 0.5),
        Size = UDim2.fromOffset(stickSize, stickSize),
        BackgroundTransparency = 1,
        Image = sheet,
        ImageRectOffset = Vector2.new(1, 1),
        ImageRectSize = Vector2.new(144, 144),
        ImageColor3 = Color3.new(0, 0, 0),
        ImageTransparency = 0.08,
        Visible = false,
        Active = false,
        ZIndex = 24,
    }, zone)
    legacyState.customJoystickRing = ring

    local thumb = make("ImageLabel", {
        Name = "FireHazardDynamicJoystickThumb",
        AnchorPoint = Vector2.new(0.5, 0.5),
        Position = UDim2.fromScale(0.5, 0.5),
        Size = UDim2.fromOffset(legacyState.customJoystickThumbstickSize * 0.8, legacyState.customJoystickThumbstickSize * 0.8),
        BackgroundTransparency = 1,
        Image = sheet,
        ImageRectOffset = Vector2.new(1, 1),
        ImageRectSize = Vector2.new(144, 144),
        ImageColor3 = Color3.new(0, 0, 0),
        ImageTransparency = 0.2,
        Visible = false,
        Active = false,
        ZIndex = 26,
    }, zone)
    legacyState.customJoystickThumb = thumb

    legacyState.customJoystickMiddles = {}
    local middleTransparencies = {0.11, 0.30, 0.40, 0.50, 0.60, 0.70, 0.75}
    for i = 1, 7 do
        local middle = make("ImageLabel", {
            Name = "FireHazardDynamicJoystickMiddle" .. tostring(i),
            AnchorPoint = Vector2.new(0.5, 0.5),
            Position = UDim2.fromScale(0.5, 0.5),
            Size = UDim2.fromOffset(legacyState.customJoystickMiddleSize, legacyState.customJoystickMiddleSize),
            BackgroundTransparency = 1,
            Image = sheet,
            ImageRectOffset = Vector2.new(1, 1),
            ImageRectSize = Vector2.new(144, 144),
            ImageTransparency = middleTransparencies[i],
            Active = false,
            ZIndex = 25,
            Visible = false,
        }, zone)
        table.insert(legacyState.customJoystickMiddles, middle)
    end

    legacyState.registerDraggable(zone)
    table.insert(legacyState.customControlConnections, zone.InputBegan:Connect(function(input)
        if not mobilePlacementLocked or playerMovementLocked
            or input.UserInputType ~= Enum.UserInputType.Touch
            or input.UserInputState ~= Enum.UserInputState.Begin
            or legacyState.activeJoystickTouch then
            return
        end
        legacyState.activeJoystickTouch = input
        legacyState.activeJoystickTouchId = input.TouchId
        legacyState.customJoystickStartPosition = Vector2.new(input.Position.X, input.Position.Y) - zone.AbsolutePosition
        ring.Visible = true
        thumb.Visible = true
        ring.Position = UDim2.fromOffset(legacyState.customJoystickStartPosition.X, legacyState.customJoystickStartPosition.Y)
        thumb.Position = ring.Position
        ring.Size = UDim2.fromOffset(stickSize, stickSize)
        thumb.Size = UDim2.fromOffset(legacyState.customJoystickThumbstickSize * 0.8, legacyState.customJoystickThumbstickSize * 0.8)
        for _, middle in ipairs(legacyState.customJoystickMiddles) do middle.Visible = false end
        -- Match the default controller's brief anchor-to-thumb expansion.
        pcall(function()
            TweenService:Create(ring, TweenInfo.new(0.5, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), {
                Size = UDim2.fromOffset(0, 0),
            }):Play()
        end)
        legacyState.updateCustomJoystick(input.Position)
    end))
    table.insert(legacyState.customControlConnections, UserInputService.TouchMoved:Connect(function(input)
        local activeId = legacyState.activeJoystickTouchId
        local matchesTouch = legacyState.activeJoystickTouch and
            (input == legacyState.activeJoystickTouch or (activeId ~= nil and input.TouchId == activeId))
        if matchesTouch and legacyState.customControlsEnabled and mobilePlacementLocked and not playerMovementLocked then
            legacyState.updateCustomJoystick(input.Position)
        end
    end))
    table.insert(legacyState.customControlConnections, UserInputService.TouchEnded:Connect(function(input)
        local activeId = legacyState.activeJoystickTouchId
        if legacyState.activeJoystickTouch and
            (input == legacyState.activeJoystickTouch or (activeId ~= nil and input.TouchId == activeId)) then
            legacyState.resetCustomJoystick()
        end
    end))
end
legacyState.destroyCustomMobileControls = function()
    for _, conn in ipairs(legacyState.customControlConnections) do pcall(function() conn:Disconnect() end) end
    table.clear(legacyState.customControlConnections)
    legacyState.resetCustomJoystick()
    legacyState.activeJumpTouch = nil
    legacyState.activeJumpTouchId = nil
    legacyState.jumpHeld = false
    legacyState.jumpRequested = false
    local _, humanoid = getCharacterParts()
    if humanoid then humanoid.Jump = false end
    if legacyState.customJoystick then
        legacyState.draggableRegistered[legacyState.customJoystick] = nil
        pcall(function() legacyState.customJoystick:Destroy() end)
    end
    legacyState.customJoystick = nil
    legacyState.customJoystickRing = nil
    legacyState.customJoystickThumb = nil
    table.clear(legacyState.customJoystickMiddles)
    if legacyState.jumpPad then
        legacyState.jumpPad.Visible = legacyState.jumpPadVisibleRequested
        legacyState.jumpPad.ImageRectOffset = Vector2.new(1, 146)
    end
    mobileDragTarget = nil
    mobileDragInput = nil
    mobileDragStart = nil
    mobileDragOrigin = nil
end
legacyState.setCustomMobileControls = function(enabled)
    enabled = enabled and true or false
    if enabled == legacyState.customControlsEnabled then return end
    if enabled then
        if not UserInputService.TouchEnabled or not playerModuleControls then
            notify("Custom mobile controls need touch input and the PlayerModule controls API")
            if legacyState.customControlsToggle then legacyState.customControlsToggle.Set(false, true) end
            return
        end
        local ok = pcall(function() playerModuleControls:Disable() end)
        if ok and legacyState.hideNativeTouchGui then
            pcall(function() legacyState.hideNativeTouchGui() end)
        end
        if not ok then
            notify("Could not disable native touch controls; custom controls were not enabled")
            if legacyState.customControlsToggle then legacyState.customControlsToggle.Set(false, true) end
            return
        end
        legacyState.customControlsEnabled = true
        local created = pcall(function() legacyState.createCustomMobileControls() end)
        if not created then
            legacyState.customControlsEnabled = false
            legacyState.destroyCustomMobileControls()
            pcall(function()
                if playerMovementLocked then
                    playerModuleControls:Disable()
                    if legacyState.hideNativeTouchGui then legacyState.hideNativeTouchGui() end
                else
                    playerModuleControls:Enable()
                    if legacyState.restoreNativeTouchGui then legacyState.restoreNativeTouchGui() end
                end
            end)
            notify("Custom mobile controls could not be created; native controls restored")
            if legacyState.customControlsToggle then legacyState.customControlsToggle.Set(false, true) end
            return
        end
        if legacyState.jumpPad then legacyState.jumpPad.Visible = true end
    else
        legacyState.customControlsEnabled = false
        legacyState.destroyCustomMobileControls()
        if playerModuleControls then
            pcall(function()
                if playerMovementLocked then
                    playerModuleControls:Disable()
                    if legacyState.hideNativeTouchGui then legacyState.hideNativeTouchGui() end
                else
                    playerModuleControls:Enable()
                    if legacyState.restoreNativeTouchGui then legacyState.restoreNativeTouchGui() end
                end
            end)
        end
    end
end

local function fitMainToScreen()
    if not Camera or not main.Parent then return end
    local viewport = Camera.ViewportSize
    local margin = 10
    local fitX = (viewport.X - margin * 2) / 640
    local fitY = (viewport.Y - margin * 2) / 460
    scale.Scale = math.clamp(math.min(1, fitX, fitY), 0.42, 1)
    task.defer(function()
        if not main.Parent then return end
        local size = main.AbsoluteSize
        local maxX = math.max(margin, viewport.X - size.X - margin)
        local maxY = math.max(margin, viewport.Y - size.Y - margin)
        local pos = main.AbsolutePosition
        local x = math.clamp(pos.X, margin, maxX)
        local y = math.clamp(pos.Y, margin, maxY)
        main.Position = UDim2.fromOffset(x, y)
    end)
end
fitMainToScreen()
if Camera then
    track(Camera:GetPropertyChangedSignal("ViewportSize"):Connect(fitMainToScreen))
end
track(workspace:GetPropertyChangedSignal("CurrentCamera"):Connect(function()
    Camera = workspace.CurrentCamera
    if Camera then
        originalFOV = Camera.FieldOfView
        track(Camera:GetPropertyChangedSignal("ViewportSize"):Connect(fitMainToScreen))
        fitMainToScreen()
    end
end))
local top = make("Frame", {
    Size = UDim2.new(1, 0, 0, 52),
    BackgroundColor3 = CONFIG.PANEL,
    BorderSizePixel = 0,
}, main)
corner(top, 16)
make("Frame", {
    Position = UDim2.new(0, 0, 1, -14),
    Size = UDim2.new(1, 0, 0, 14),
    BackgroundColor3 = CONFIG.PANEL,
    BorderSizePixel = 0,
}, top)
local titleIcon = make("Frame", {
    Position = UDim2.fromOffset(12, 9),
    Size = UDim2.fromOffset(34, 34),
    BackgroundColor3 = CONFIG.THEME,
    BorderSizePixel = 0,
}, top)
corner(titleIcon, 11)
drawGraphicIcon(titleIcon, "fire", Color3.new(1, 1, 1), 25)
make("TextLabel", {
    Position = UDim2.fromOffset(56, 7),
    Size = UDim2.new(1, -160, 0, 22),
    BackgroundTransparency = 1,
    Text = CONFIG.NAME,
    TextColor3 = CONFIG.TEXT,
    TextSize = 17,
    TextXAlignment = Enum.TextXAlignment.Left,
    Font = Enum.Font.GothamBold,
}, top)
make("TextLabel", {
    Position = UDim2.fromOffset(57, 28),
    Size = UDim2.new(1, -160, 0, 15),
    BackgroundTransparency = 1,
    Text = "CLIENT VISUAL TOOLKIT",
    TextColor3 = CONFIG.MUTED,
    TextSize = 9,
    TextXAlignment = Enum.TextXAlignment.Left,
    Font = Enum.Font.GothamMedium,
}, top)
local function graphicButton(parent, symbol, size, color)
    local b = make("TextButton", {
        Size = UDim2.fromOffset(size or 34, size or 34),
        BackgroundColor3 = color or CONFIG.PANEL2,
        Text = "",
        AutoButtonColor = false,
        BorderSizePixel = 0,
    }, parent)
    corner(b, (size or 34) / 2)
    drawGraphicIcon(b, symbol, CONFIG.TEXT, (size or 34) * 0.72)
    track(b.MouseEnter:Connect(function()
        tween(b, TweenInfo.new(0.12), {BackgroundColor3 = CONFIG.THEME})
    end))
    track(b.MouseLeave:Connect(function()
        tween(b, TweenInfo.new(0.12), {BackgroundColor3 = color or CONFIG.PANEL2})
    end))
    return b
end
local minimizeButton = graphicButton(top, "minus", 32)
minimizeButton.Position = UDim2.new(1, -78, 0, 10)
local closeButton = graphicButton(top, "close", 32)
closeButton.Position = UDim2.new(1, -40, 0, 10)
closeButton.BackgroundColor3 = Color3.fromRGB(100, 34, 42)
local sidebar = make("ScrollingFrame", {
    CanvasSize = UDim2.fromOffset(0, 492), ScrollBarThickness = 2,
    Position = UDim2.fromOffset(10, 62),
    Size = UDim2.new(0, 132, 1, -72),
    BackgroundColor3 = CONFIG.PANEL,
    BorderSizePixel = 0,
}, main)
corner(sidebar, 12)
local content = make("Frame", {
    Position = UDim2.fromOffset(152, 62),
    Size = UDim2.new(1, -162, 1, -72),
    BackgroundColor3 = CONFIG.PANEL,
    BorderSizePixel = 0,
}, main)
corner(content, 12)
local tabButtons = {}
local tabPages = {}
local tabDefinitions = {
    {"Move", "🏃"},
    {"Chaos", "💥"},
    {"Parts", "🧩"},
    {"Tilt", "🔄"},
    {"Visual", "👁️"},
    {"Emotes", "💃"},
    {"Commands", "⌨️"},
    {"Fake Admin", "🛠️"},
    {"Favorites", "⭐"},
    {"Assets", "📦"},
}
local function createPage(name)
    local page = make("ScrollingFrame", {
        Name = name,
        Size = UDim2.fromScale(1, 1),
        BackgroundTransparency = 1,
        BorderSizePixel = 0,
        ScrollBarThickness = 3,
        ScrollBarImageColor3 = CONFIG.THEME,
        CanvasSize = UDim2.new(),
        AutomaticCanvasSize = Enum.AutomaticSize.Y,
        Visible = false,
    }, content)
    make("UIPadding", {
        PaddingTop = UDim.new(0, 12),
        PaddingBottom = UDim.new(0, 12),
        PaddingLeft = UDim.new(0, 12),
        PaddingRight = UDim.new(0, 12),
    }, page)
    make("UIListLayout", {
        Padding = UDim.new(0, 8),
        SortOrder = Enum.SortOrder.LayoutOrder,
    }, page)
    tabPages[name] = page
    return page
end
for i, def in ipairs(tabDefinitions) do
    local name, symbol = def[1], def[2]
    local b = make("TextButton", {
        Position = UDim2.fromOffset(8, 8 + (i - 1) * 48),
        Size = UDim2.new(1, -16, 0, 40),
        BackgroundColor3 = CONFIG.PANEL2,
        Text = "",
        AutoButtonColor = false,
        BorderSizePixel = 0,
    }, sidebar)
    corner(b, 10)
    make("TextLabel", {
        Position = UDim2.fromOffset(8, 0),
        Size = UDim2.fromOffset(28, 40),
        BackgroundTransparency = 1,
        Text = symbol,
        TextColor3 = CONFIG.THEME,
        TextSize = 20,
        Font = Enum.Font.GothamBlack,
    }, b)
    make("TextLabel", {
        Position = UDim2.fromOffset(38, 0),
        Size = UDim2.new(1, -42, 1, 0),
        BackgroundTransparency = 1,
        Text = name,
        TextColor3 = CONFIG.TEXT,
        TextSize = 12,
        TextXAlignment = Enum.TextXAlignment.Left,
        Font = Enum.Font.GothamBold,
    }, b)
    tabButtons[name] = b
    createPage(name)
end
local function selectTab(name)
    selectedTab = name
    for tab, page in pairs(tabPages) do
        page.Visible = tab == name
        local b = tabButtons[tab]
        b.BackgroundColor3 = tab == name and Color3.fromRGB(83, 32, 42) or CONFIG.PANEL2
    end
end
for name, b in pairs(tabButtons) do
    track(b.MouseButton1Click:Connect(function() selectTab(name); legacyState.fhSoundEvent("Tab") end))
end
selectTab("Move")
local function section(page, text)
    return make("TextLabel", {
        Size = UDim2.new(1, -4, 0, 24),
        BackgroundTransparency = 1,
        Text = text,
        TextColor3 = CONFIG.THEME,
        TextSize = 12,
        TextXAlignment = Enum.TextXAlignment.Left,
        Font = Enum.Font.GothamBold,
    }, page)
end
local function toggle(page, label, icon, default, callback)
    local row = make("Frame", {
        Size = UDim2.new(1, -4, 0, 44),
        BackgroundColor3 = CONFIG.PANEL2,
        BorderSizePixel = 0,
    }, page)
    corner(row, 10)
    local iconBadge = make("Frame", {
        Position = UDim2.fromOffset(7, 6),
        Size = UDim2.fromOffset(32, 32),
        BackgroundColor3 = Color3.fromRGB(83, 34, 44),
        BorderSizePixel = 0,
    }, row)
    corner(iconBadge, 16)
    drawGraphicIcon(iconBadge, icon, Color3.fromRGB(255, 190, 194), 23)
    make("TextLabel", {
        Position = UDim2.fromOffset(48, 0),
        Size = UDim2.new(1, -105, 1, 0),
        BackgroundTransparency = 1,
        Text = label,
        TextColor3 = CONFIG.TEXT,
        TextSize = 12,
        TextXAlignment = Enum.TextXAlignment.Left,
        Font = Enum.Font.GothamMedium,
    }, row)
    local state = default == true
    local switch = make("TextButton", {
        Position = UDim2.new(1, -54, 0.5, -12),
        Size = UDim2.fromOffset(44, 24),
        BackgroundColor3 = state and CONFIG.THEME or Color3.fromRGB(75, 76, 87),
        Text = "",
        AutoButtonColor = false,
        BorderSizePixel = 0,
    }, row)
    corner(switch, 14)
    local knob = make("Frame", {
        Position = state and UDim2.fromOffset(23, 3) or UDim2.fromOffset(3, 3),
        Size = UDim2.fromOffset(18, 18),
        BackgroundColor3 = Color3.new(1, 1, 1),
        BorderSizePixel = 0,
    }, switch)
    corner(knob, 10)
    local function setState(value, silent)
        state = value
        tween(switch, TweenInfo.new(0.14), {
            BackgroundColor3 = state and CONFIG.THEME or Color3.fromRGB(75, 76, 87)
        })
        tween(knob, TweenInfo.new(0.14), {
            Position = state and UDim2.fromOffset(23, 3) or UDim2.fromOffset(3, 3)
        })
        if not silent then legacyState.fhSoundEvent("Toggle") end
        if callback and not silent then callback(state) end
    end
    track(switch.MouseButton1Click:Connect(function() setState(not state, false) end))
    local control = {Set = setState, Get = function() return state end}
    table.insert(toggleControls, control)
    return control
end
local function slider(page, label, icon, min, max, initial, callback)
    local holder = make("Frame", {
        Size = UDim2.new(1, -4, 0, 60),
        BackgroundColor3 = CONFIG.PANEL2,
        BorderSizePixel = 0,
    }, page)
    corner(holder, 10)
    local valueLabel = make("TextLabel", {
        Position = UDim2.fromOffset(10, 4),
        Size = UDim2.new(1, -20, 0, 22),
        BackgroundTransparency = 1,
        Text = "[" .. icon .. "]  " .. label .. ": " .. tostring(initial),
        TextColor3 = CONFIG.TEXT,
        TextSize = 12,
        TextXAlignment = Enum.TextXAlignment.Left,
        Font = Enum.Font.GothamMedium,
    }, holder)
    local bar = make("Frame", {
        Position = UDim2.fromOffset(12, 35),
        Size = UDim2.new(1, -24, 0, 8),
        BackgroundColor3 = Color3.fromRGB(75, 76, 87),
        BorderSizePixel = 0,
    }, holder)
    corner(bar, 6)
    local fill = make("Frame", {
        Size = UDim2.new((initial - min) / (max - min), 0, 1, 0),
        BackgroundColor3 = CONFIG.THEME,
        BorderSizePixel = 0,
    }, bar)
    corner(fill, 6)
    local knob = make("TextButton", {
        AnchorPoint = Vector2.new(0.5, 0.5),
        Position = UDim2.new((initial - min) / (max - min), 0, 0.5, 0),
        Size = UDim2.fromOffset(18, 18),
        BackgroundColor3 = Color3.new(1, 1, 1),
        Text = "",
        BorderSizePixel = 0,
    }, bar)
    corner(knob, 10)
    local dragging = false
    local activeInput = nil
    local currentValue = initial
    local valueScale = 10 ^ (precision or 0)
    local function setValue(value, silent)
        local previousValue = currentValue
        currentValue = math.floor(math.clamp(value, min, max) * valueScale + 0.5) / valueScale
        if not silent and currentValue ~= previousValue then legacyState.fhSoundEvent("Slider") end
        local alpha = (currentValue - min) / (max - min)
        fill.Size = UDim2.new(alpha, 0, 1, 0)
        knob.Position = UDim2.new(alpha, 0, 0.5, 0)
        valueLabel.Text = "[" .. icon .. "]  " .. label .. ": " .. tostring(currentValue)
        if callback and not silent then callback(currentValue) end
    end
    local function setFromX(x)
        local alpha = math.clamp((x - bar.AbsolutePosition.X) / bar.AbsoluteSize.X, 0, 1)
        setValue(min + (max - min) * alpha, false)
    end
    track(knob.InputBegan:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
            dragging = true
            activeInput = input
            setFromX(input.Position.X)
        end
    end))
    track(UserInputService.InputChanged:Connect(function(input)
        local matchingMouse = activeInput and activeInput.UserInputType == Enum.UserInputType.MouseButton1 and input.UserInputType == Enum.UserInputType.MouseMovement
        if dragging and (input == activeInput or matchingMouse) then
            setFromX(input.Position.X)
        end
    end))
    track(UserInputService.InputEnded:Connect(function(input)
        local matchingMouse = activeInput and activeInput.UserInputType == Enum.UserInputType.MouseButton1 and input.UserInputType == Enum.UserInputType.MouseButton1
        if dragging and (input == activeInput or matchingMouse) then
            dragging = false
            activeInput = nil
        end
    end))
    return {Set = setValue, Get = function() return currentValue end}
end
local function actionButton(page, label, icon, callback)
    local b = make("TextButton", {
        Size = UDim2.new(1, -4, 0, 42),
        BackgroundColor3 = CONFIG.PANEL2,
        Text = "",
        AutoButtonColor = false,
        BorderSizePixel = 0,
    }, page)
    corner(b, 10)
    local badge = make("Frame", {
        Position = UDim2.fromOffset(7, 5),
        Size = UDim2.fromOffset(32, 32),
        BackgroundColor3 = Color3.fromRGB(83, 34, 44),
        BorderSizePixel = 0,
    }, b)
    corner(badge, 16)
    drawGraphicIcon(badge, icon, Color3.fromRGB(255, 190, 194), 23)
    make("TextLabel", {
        Position = UDim2.fromOffset(48, 0),
        Size = UDim2.new(1, -55, 1, 0),
        BackgroundTransparency = 1,
        Text = label,
        TextColor3 = CONFIG.TEXT,
        TextSize = 12,
        TextXAlignment = Enum.TextXAlignment.Left,
        Font = Enum.Font.GothamMedium,
    }, b)
    track(b.MouseButton1Click:Connect(function() legacyState.fhSoundEvent("Button"); callback() end))
    return b
end
local movePage = tabPages.Move
-- Keep the placement lock inside the Move menu instead of floating over gameplay.
placementLockButton.Parent = movePage
placementLockButton.LayoutOrder = 999
-- Camera controls are grouped under Visual now.


section(movePage, "MOVEMENT")
legacyState.customControlsToggle = toggle(movePage, "Custom mobile controls", "move", false, function(v)
    legacyState.setCustomMobileControls(v)
end)
toggle(movePage, "Lock player movement", "shield", false, function(v)
    playerMovementLocked = v
    if v then
        flyUpHeld, flyDownHeld = false, false
        legacyState.flyUpInput, legacyState.flyDownInput = nil, nil
        if legacyState.resetCustomJoystick then legacyState.resetCustomJoystick() end
        legacyState.jumpHeld = false
        legacyState.jumpRequested = false
        legacyState.activeJumpTouch = nil
        if legacyState.customJoystickThumb then legacyState.customJoystickThumb.Position = UDim2.fromScale(0.5, 0.5) end
        if legacyState.jumpPad then legacyState.jumpPad.ImageRectOffset = Vector2.new(1, 146) end
        local _, humanoid = getCharacterParts()
        if humanoid then humanoid.Jump = false end
    end
    if playerModuleControls then
        pcall(function()
            if v or legacyState.customControlsEnabled then
                playerModuleControls:Disable()
                if legacyState.hideNativeTouchGui then legacyState.hideNativeTouchGui() end
            else
                playerModuleControls:Enable()
                if legacyState.restoreNativeTouchGui then legacyState.restoreNativeTouchGui() end
            end
        end)
    else
        notify("Player controls API unavailable in this client")
    end
end)
legacyState.speedSlider = slider(movePage, "Walk speed", "speed", 0, 150, 16, function(v)
    legacyState.customWalkSpeed = v
    local _, humanoid = getCharacterParts()
    if humanoid then rememberHumanoid(humanoid); humanoid.WalkSpeed = v end
end)
legacyState.jumpPowerSlider = slider(movePage, "Jump power", "jump", 0, 150, 50, function(v)
    legacyState.customJumpPower = v
    local _, humanoid = getCharacterParts()
    if humanoid then rememberHumanoid(humanoid); humanoid.UseJumpPower = true; humanoid.JumpPower = v end
end)
slider(movePage, "World gravity", "gravity", 0, 300, math.floor(originalGravity + 0.5), function(v)
    workspace.Gravity = v
end)
toggle(movePage, "Noclip", "noclip", false, function(v) setNoclip(v) end)
local selectiveFilterToggle = toggle(movePage, "Local collision filter", "shield", false, function(v)
    setSelectiveFilter(v)
    if v then
        notify("Local collision filter enabled; server-controlled collisions may override it")
    else
        notify("Local filter stopped; original local collisions restored")
    end
end)
local filterInfo = make("TextLabel", {Size=UDim2.new(1,-4,0,30), BackgroundTransparency=1, Text="Client-side only — the game server may restore collisions.", TextColor3=CONFIG.MUTED, TextSize=10, TextWrapped=true, TextXAlignment=Enum.TextXAlignment.Left, Font=Enum.Font.Gotham}, movePage)
local filterPicker = make("TextButton", {
    Size = UDim2.new(1, -4, 0, 40),
    BackgroundColor3 = CONFIG.PANEL2,
    Text = "Choose filter categories  ▼",
    TextColor3 = CONFIG.TEXT,
    TextSize = 12,
    Font = Enum.Font.GothamMedium,
    AutoButtonColor = true,
    BorderSizePixel = 0,
}, movePage)
corner(filterPicker, 10)
local filterPanel = make("Frame", {
    Size = UDim2.new(1, -4, 0, 150),
    BackgroundColor3 = CONFIG.PANEL,
    BorderSizePixel = 0,
    Visible = false,
}, movePage)
corner(filterPanel, 10)
stroke(filterPanel, CONFIG.THEME, 1, 0.45)
local filterLayout = make("UIListLayout", {
    Padding = UDim.new(0, 5),
    SortOrder = Enum.SortOrder.LayoutOrder,
}, filterPanel)
make("UIPadding", {PaddingTop = UDim.new(0, 7), PaddingBottom = UDim.new(0, 7), PaddingLeft = UDim.new(0, 7), PaddingRight = UDim.new(0, 7)}, filterPanel)
local filterButtons = {}
local function updateFilterButton(category)
    local button = filterButtons[category]
    if button then
        button.Text = (collisionFilterChoices[category] and "☑  " or "☐  ") .. category
        button.TextColor3 = collisionFilterChoices[category] and Color3.fromRGB(255, 190, 194) or CONFIG.TEXT
    end
end
for _, category in ipairs({"Walls", "NPCs", "Players"}) do
    local option = make("TextButton", {
        Size = UDim2.new(1, 0, 0, 40),
        BackgroundColor3 = CONFIG.PANEL2,
        Text = "",
        TextColor3 = CONFIG.TEXT,
        TextSize = 13,
        TextXAlignment = Enum.TextXAlignment.Left,
        Font = Enum.Font.GothamMedium,
        AutoButtonColor = true,
        BorderSizePixel = 0,
    }, filterPanel)
    corner(option, 8)
    filterButtons[category] = option
    updateFilterButton(category)
    track(option.MouseButton1Click:Connect(function()
        collisionFilterChoices[category] = not collisionFilterChoices[category]
        updateFilterButton(category)
        if selectiveFilterEnabled then
            nextCollisionFilterScan = 0
            scanSelectiveCollision()
        end
    end))
end
filterPanel.Size = UDim2.new(1, -4, 0, 3 * 40 + 2 * 5 + 14)
track(filterPicker.MouseButton1Click:Connect(function()
    filterPanel.Visible = not filterPanel.Visible
    filterPicker.Text = filterPanel.Visible and "Choose filter categories  ▲" or "Choose filter categories  ▼"
end))
local wallPickButton
wallPickButton = actionButton(movePage, "Tap to select hard-to-detect walls", "shield", function()
    wallPickMode = not wallPickMode
    local label = wallPickButton and wallPickButton:FindFirstChildOfClass("TextLabel")
    if label then
        label.Text = wallPickMode and "Tap a wall in the world (active)" or "Tap to select hard-to-detect walls"
    end
    notify(wallPickMode and "Tap map wall parts to add them to Walls" or "Wall picking stopped")
end)
actionButton(movePage, "Clear manually selected walls", "clear", function()
    table.clear(manualWallParts)
    nextCollisionFilterScan = 0
    if selectiveFilterEnabled then scanSelectiveCollision() end
    notify("Manual wall selections cleared")
end)
track(UserInputService.InputBegan:Connect(function(input, processed)
    if not wallPickMode or processed then return end
    if input.UserInputType ~= Enum.UserInputType.Touch and input.UserInputType ~= Enum.UserInputType.MouseButton1 then return end
    local camera = workspace.CurrentCamera
    if not camera then return end
    local point = Vector2.new(input.Position.X, input.Position.Y)
    local ray = camera:ScreenPointToRay(point.X, point.Y)
    local params = RaycastParams.new()
    params.FilterType = Enum.RaycastFilterType.Exclude
    local character = LocalPlayer.Character
    params.FilterDescendantsInstances = character and {character} or {}
    local result = workspace:Raycast(ray.Origin, ray.Direction * 500, params)
    local hit = result and result.Instance
    if hit and hit:IsA("BasePart") and hit.Anchored and hit.CanCollide then
        manualWallParts[hit] = true
        collisionFilterChoices.Walls = true
        updateFilterButton("Walls")
        if selectiveFilterToggle then selectiveFilterToggle.Set(true) end
        nextCollisionFilterScan = 0
        scanSelectiveCollision()
        notify("Selected and filtered wall: " .. hit.Name)
    else
        notify("Tap an anchored collidable map part")
    end
end))
toggle(movePage, "Mobile fly", "flight", false, function(v) setFly(v) end)
slider(movePage, "Fly speed", "speed", 0, 150, 60, function(v) flySpeed = v end)
toggle(movePage, "Show mobile jump pad", "jump", false, function(v)
    legacyState.jumpPadVisibleRequested = v
    if legacyState.jumpPad then legacyState.jumpPad.Visible = v or legacyState.customControlsEnabled end
end)

local chaosPage = tabPages.Chaos
local loopTeleportEnabled = false
local copyTargetRotation = false
local spinFlingEnabled = false
local walkFlingEnabled = false
local flingPower = 150
local wrdWorkerRunning = false
local wrdMoveSign = 1
local partMode = "Off"
local partRadius = 15
local partHeightOffset = 0
local partAttraction = 18
local partSpinSpeed = 2
local partAngle = 0
local transferPartsToTarget = false
local cachedPhysicsParts = {}
local partControllers = {}
local nextPartScan = 0
local MAX_CONTROLLED_PARTS = 40

-- Collect nearby loose props and dead ragdoll pieces; exclude live rigs,
-- anchored map geometry, and parts far from the local player.
local function scanAutomaticParts(character, root)
    local candidates = {}
    if not root then return candidates end
    local origin = root.Position
    local ownHumanoid = character and character:FindFirstChildOfClass("Humanoid")
    local ownCharacterAlive = ownHumanoid and ownHumanoid.Health > 0
    for _, obj in ipairs(workspace:GetDescendants()) do
        if obj:IsA("BasePart") and not obj.Anchored
            and not (ownCharacterAlive and obj:IsDescendantOf(character)) then
            local model = obj:FindFirstAncestorOfClass("Model")
            local humanoid = model and model:FindFirstChildOfClass("Humanoid")
            -- Keep living humanoid rigs out, but allow dead ragdoll pieces.
            local isLivingCharacter = humanoid and humanoid.Health > 0
            if not isLivingCharacter then
                local distance = (obj.Position - origin).Magnitude
                if distance <= 120 then table.insert(candidates, {part = obj, distance = distance}) end
            end
        end
    end
    table.sort(candidates, function(a, b) return a.distance < b.distance end)
    local found = {}
    for i = 1, math.min(#candidates, MAX_CONTROLLED_PARTS) do
        table.insert(found, candidates[i].part)
    end
    return found
end

local function destroyPartController(part)
    local controller = partControllers[part]
    if not controller then return end
    for _, object in ipairs({controller.align, controller.partAttachment, controller.targetAttachment, controller.target}) do
        if object then pcall(function() object:Destroy() end) end
    end
    partControllers[part] = nil
end

local function createPartController(part)
    if not part or not part.Parent or partControllers[part] then return end
    local ok, controller = pcall(function()
        local target = Instance.new("Part")
        target.Name = "FireHazard_PartTarget"
        target.Size = Vector3.new(0.2, 0.2, 0.2)
        target.Transparency = 1
        target.Anchored = true
        target.CanCollide = false
        target.CanTouch = false
        target.CanQuery = false
        target.CFrame = part.CFrame
        target.Parent = workspace

        local partAttachment = Instance.new("Attachment")
        partAttachment.Name = "FireHazard_PartAttachment"
        partAttachment.Parent = part
        local targetAttachment = Instance.new("Attachment")
        targetAttachment.Name = "FireHazard_TargetAttachment"
        targetAttachment.Parent = target

        local align = Instance.new("AlignPosition")
        align.Name = "FireHazard_Levitate"
        align.Mode = Enum.PositionAlignmentMode.TwoAttachment
        align.Attachment0 = partAttachment
        align.Attachment1 = targetAttachment
        align.ApplyAtCenterOfMass = true
        align.RigidityEnabled = false
        align.Responsiveness = 18
        align.MaxVelocity = 90
        align.MaxForce = math.max(50000, part.AssemblyMass * workspace.Gravity * 40)
        align.Parent = part
        return {target = target, partAttachment = partAttachment, targetAttachment = targetAttachment, align = align}
    end)
    if ok and controller then partControllers[part] = controller end
end

local function stopPartsPhysics()
    partMode = "Off"
    for part, controller in pairs(partControllers) do
        destroyPartController(part)
    end
    for part, oldCanCollide in pairs(legacyState.partOriginalCollision) do
        if part and part.Parent then
            pcall(function()
                part.CanCollide = oldCanCollide
                part.AssemblyLinearVelocity = Vector3.zero
                part.AssemblyAngularVelocity = Vector3.zero
            end)
        end
    end
    table.clear(legacyState.partOriginalCollision)
    table.clear(cachedPhysicsParts)
end

local function startWrdFlingLoop()
    if wrdWorkerRunning then return end
    wrdWorkerRunning = true
    task.spawn(function()
        while spinFlingEnabled or walkFlingEnabled do
            local _, _, root = getCharacterParts()
            if root then
                local savedVelocity = root.AssemblyLinearVelocity
                local power = flingPower
                root.AssemblyLinearVelocity = savedVelocity * power + Vector3.new(0, power, 0)
                if spinFlingEnabled then
                    root.AssemblyAngularVelocity = Vector3.new(0, power * 40, 0)
                else
                    root.AssemblyAngularVelocity = Vector3.zero
                end
                RunService.RenderStepped:Wait()
                if root.Parent then
                    root.AssemblyLinearVelocity = savedVelocity
                end
                RunService.Stepped:Wait()
                if root.Parent then
                    root.AssemblyLinearVelocity = savedVelocity + Vector3.new(0, power * 0.1 * wrdMoveSign, 0)
                end
                wrdMoveSign = -wrdMoveSign
            else
                task.wait(0.1)
            end
            task.wait()
        end
        local _, _, root = getCharacterParts()
        if root and not spinFlingEnabled then
            root.AssemblyAngularVelocity = Vector3.zero
        end
        wrdWorkerRunning = false
    end)
end

local function getOtherPlayers()
    local list = {}
    for _, candidate in ipairs(Players:GetPlayers()) do
        if candidate ~= LocalPlayer then table.insert(list, candidate) end
    end
    table.sort(list, function(a, b) return a.Name:lower() < b.Name:lower() end)
    return list
end
local function cycleTarget()
    local list = getOtherPlayers()
    if #list == 0 then selectedTarget = nil; return end
    local index = table.find(list, selectedTarget) or 0
    selectedTarget = list[(index % #list) + 1]
end
local function getTargetRoot()
    local character = selectedTarget and selectedTarget.Character
    return character and character:FindFirstChild("HumanoidRootPart")
end
local targetButton
local function updateTargetLabel()
    if targetButton then
        targetButton.Text = "🎯 Target: " .. (selectedTarget and selectedTarget.DisplayName or "None") .. " (tap to cycle)"
    end
end
local function teleportToTarget()
    local _, humanoid, root = getCharacterParts()
    local targetRoot = getTargetRoot()
    if not root or not targetRoot then notify("Select a player first"); return end
    local destination = targetRoot.CFrame * CFrame.new(0, 0, 3)
    if copyTargetRotation then
        root.CFrame = destination
    else
        local _, yaw = targetRoot.CFrame:ToOrientation()
        root.CFrame = CFrame.new(destination.Position) * CFrame.Angles(0, yaw, 0)
    end
    root.AssemblyLinearVelocity = Vector3.zero
    root.AssemblyAngularVelocity = Vector3.zero
    if humanoid then humanoid:ChangeState(Enum.HumanoidStateType.GettingUp) end
end

section(chaosPage, "PLAYER TARGET")
targetButton = make("TextButton", {Size=UDim2.new(1,-4,0,40), BackgroundColor3=CONFIG.PANEL2, TextColor3=CONFIG.TEXT, Text="🎯 Target: None (tap to cycle)", TextSize=12, Font=Enum.Font.GothamBold, BorderSizePixel=0}, chaosPage)
corner(targetButton, 9)
track(targetButton.MouseButton1Click:Connect(function() cycleTarget(); updateTargetLabel() end))
actionButton(chaosPage, "Teleport to selected player", "move", teleportToTarget)
toggle(chaosPage, "Loop teleport to target", "orbit", false, function(v) loopTeleportEnabled = v end)
toggle(chaosPage, "Copy target rotation", "rotate", false, function(v) copyTargetRotation = v end)
section(chaosPage, "FLING")
toggle(chaosPage, "Spin fling", "chaos", false, function(v)
    spinFlingEnabled = v
    if v then
        if not flyEnabled then
            spinAutoFlyOwned = true
            setFly(true)
            if not flyEnabled then spinAutoFlyOwned = false end
        end
        startWrdFlingLoop()
    elseif spinAutoFlyOwned then
        spinAutoFlyOwned = false
        setFly(false)
    end
end)
toggle(chaosPage, "Walk fling", "move", false, function(v)
    walkFlingEnabled = v
    if v then startWrdFlingLoop() end
end)
slider(chaosPage, "Fling power", "speed", 25, 500, 150, function(v) flingPower = v end)

local partsPage = tabPages.Parts
section(partsPage, "MOVING PART FORMATIONS")
local partsTargetButton = make("TextButton", {Size=UDim2.new(1,-4,0,40), BackgroundColor3=CONFIG.PANEL2, TextColor3=CONFIG.TEXT, Text="🎯 Parts target: Me (tap to cycle)", TextSize=12, Font=Enum.Font.GothamBold, BorderSizePixel=0}, partsPage)
corner(partsTargetButton, 9)
local partsTarget = nil
track(partsTargetButton.MouseButton1Click:Connect(function()
    local list = getOtherPlayers()
    if #list == 0 then partsTarget = nil else
        local idx = table.find(list, partsTarget) or 0
        partsTarget = list[(idx % #list) + 1]
    end
    partsTargetButton.Text = "🎯 Parts target: " .. (partsTarget and partsTarget.DisplayName or "Me") .. " (tap to cycle)"
end))
section(partsPage, "AUTO PART DETECTION")
toggle(partsPage, "Transfer parts toward target", "move", false, function(v) transferPartsToTarget = v end)
slider(partsPage, "Formation radius", "ring", 3, 60, 15, function(v) partRadius = v end)
slider(partsPage, "Formation height offset", "move", -50, 100, 0, function(v) partHeightOffset = v end)
slider(partsPage, "Attraction strength", "speed", 1, 80, 18, function(v) partAttraction = v end)
slider(partsPage, "Rotation speed", "rotate", 0, 12, 2, function(v) partSpinSpeed = v end)
section(partsPage, "FORMATION MODE")
for _, mode in ipairs({"Ring", "Sphere", "Tornado", "Wave", "Float", "DNA", "Crown", "Blackhole", "Off"}) do
    actionButton(partsPage, mode, string.lower(mode), function()
        if mode == "Off" then
            stopPartsPhysics()
            notify("Parts mode stopped; original collisions restored")
            return
        end
        partMode = mode
        nextPartScan = 0
        notify("Parts mode: " .. mode)
    end)
end
actionButton(partsPage, "Stop parts and restore collisions", "clear", function()
    stopPartsPhysics()
    transferPartsToTarget = false
    clearPreview()
    notify("Parts stopped; original collisions restored")
end)
local tiltPage = tabPages.Tilt
section(tiltPage, "LOCAL CHARACTER POSE")
legacyState.tiltOverrideToggle = toggle(tiltPage, "Tilt Override (keep tilt while flying)", "tilt", false, function(v)
    legacyState.tiltOverrideEnabled = v
    notify(v and "Tilt Override enabled" or "Tilt Override disabled")
end)
legacyState.tiltSliders = {}
legacyState.tiltToggle = toggle(tiltPage, "Enable character tilt", "tilt", false, function(v)
    legacyState.tiltEnabled = v
    if not v then
        legacyState.tiltX, legacyState.tiltY, legacyState.tiltZ = 0, 0, 0
        for _, control in pairs(legacyState.tiltSliders) do control.Set(0, true) end
        restoreTiltJoint()
    end
end)
legacyState.tiltSliders.X = slider(tiltPage, "Tilt X", "rotate", -180, 180, 0, function(v)
    legacyState.tiltX = v; legacyState.tiltEnabled = true
    if legacyState.tiltToggle then legacyState.tiltToggle.Set(true, true) end
end)
legacyState.tiltSliders.Y = slider(tiltPage, "Tilt Y", "rotate", -180, 180, 0, function(v)
    legacyState.tiltY = v; legacyState.tiltEnabled = true
    if legacyState.tiltToggle then legacyState.tiltToggle.Set(true, true) end
end)
legacyState.tiltSliders.Z = slider(tiltPage, "Tilt Z", "rotate", -180, 180, 0, function(v)
    legacyState.tiltZ = v; legacyState.tiltEnabled = true
    if legacyState.tiltToggle then legacyState.tiltToggle.Set(true, true) end
end)
actionButton(tiltPage, "Upside down (180° X)", "tilt", function()
    legacyState.tiltX = (legacyState.tiltX == 180) and 0 or 180
    legacyState.tiltEnabled = true
    legacyState.tiltSliders.X.Set(legacyState.tiltX, true)
    if legacyState.tiltToggle then legacyState.tiltToggle.Set(true, true) end
    notify("X tilt: " .. tostring(legacyState.tiltX) .. "°")
end)
actionButton(tiltPage, "Copy selected player's rotation to Tilt", "rotate", function()
    local targetRoot = getTargetRoot()
    if not targetRoot then
        notify("Select a player in Chaos first")
        return
    end
    local rx, ry, rz = targetRoot.CFrame:ToOrientation()
    legacyState.tiltX, legacyState.tiltY, legacyState.tiltZ = math.deg(rx), math.deg(ry), math.deg(rz)
    legacyState.tiltEnabled = true
    legacyState.tiltSliders.X.Set(legacyState.tiltX, true)
    legacyState.tiltSliders.Y.Set(legacyState.tiltY, true)
    legacyState.tiltSliders.Z.Set(legacyState.tiltZ, true)
    if legacyState.tiltToggle then legacyState.tiltToggle.Set(true, true) end
    notify("Copied target rotation into Tilt")
end)
actionButton(tiltPage, "Reset character pose", "reset", function()
    legacyState.tiltX, legacyState.tiltY, legacyState.tiltZ = 0, 0, 0
    legacyState.tiltEnabled = false
    for _, control in pairs(legacyState.tiltSliders) do control.Set(0, true) end
    if legacyState.tiltToggle then legacyState.tiltToggle.Set(false, true) end
    restoreTiltJoint()
    notify("Pose reset")
end)
local visualPage = tabPages.Visual
section(visualPage, "CAMERA")
slider(visualPage, "Field of view", "visual", 50, 110, originalFOV, function(v)
    originalFOV = v
    if Camera then Camera.FieldOfView = v end
end)
legacyState.fovPulseToggle = toggle(visualPage, "Gentle FOV pulse", "pulse", false, function(v) legacyState.fovPulse = v end)
legacyState.cameraOrbitToggle = toggle(visualPage, "Auto camera orbit", "orbit", false, function(v)
    if v and legacyState.cameraFreestyle then
        legacyState.cameraFreestyle = false
        setCameraPadVisible(false)
        freestylePosition = nil
        freestyleLastTouch = nil
        legacyState.cameraFreestyleTouchInput = nil
        smoothedCameraCFrame = nil
        if Camera then
            Camera.CameraType = originalCameraType or Enum.CameraType.Custom
            Camera.CameraSubject = originalCameraSubject
        end
        if legacyState.cameraFreestyleToggle then legacyState.cameraFreestyleToggle.Set(false, true) end
    end
    if v then
        legacyState.cameraPhaseThrough = false
        cameraFollowTarget = false
        if legacyState.cameraPhaseThroughToggle then legacyState.cameraPhaseThroughToggle.Set(false, true) end
        if legacyState.cameraFollowToggle then legacyState.cameraFollowToggle.Set(false, true) end
    end
    legacyState.cameraOrbit = v
    if v and Camera then
        originalCameraType = Camera.CameraType
        originalCameraSubject = Camera.CameraSubject
        Camera.CameraType = Enum.CameraType.Scriptable
    elseif not legacyState.cameraFreestyle and Camera then
        Camera.CameraType = originalCameraType or Enum.CameraType.Custom
        Camera.CameraSubject = originalCameraSubject
    end
end)
local function setFreestyleCamera(state)
    Camera = workspace.CurrentCamera or Camera
    if state and legacyState.cameraOrbit then
        legacyState.cameraOrbit = false
        if legacyState.cameraOrbitToggle then legacyState.cameraOrbitToggle.Set(false, true) end
        if Camera then
            Camera.CameraType = originalCameraType or Enum.CameraType.Custom
            Camera.CameraSubject = originalCameraSubject
        end
    end
    legacyState.cameraFreestyle = state
    setCameraPadVisible(state)
    if state and Camera then
        originalCameraType = Camera.CameraType
        originalCameraSubject = Camera.CameraSubject
        local look = Camera.CFrame.LookVector
        freestyleYaw = math.atan2(-look.X, -look.Z)
        freestylePitch = math.asin(math.clamp(look.Y, -0.98, 0.98))
        freestylePosition = Camera.CFrame.Position
        freestyleLastTouch = nil
        legacyState.cameraFreestyleTouchInput = nil
        Camera.CameraType = Enum.CameraType.Scriptable
        smoothedCameraCFrame = Camera.CFrame
    elseif Camera and not legacyState.cameraOrbit then
        freestylePosition = nil
        freestyleLastTouch = nil
        legacyState.cameraFreestyleTouchInput = nil
        Camera.CameraType = originalCameraType or Enum.CameraType.Custom
        Camera.CameraSubject = originalCameraSubject
        smoothedCameraCFrame = nil
    end
end
legacyState.cameraFreestyleToggle = toggle(visualPage, "Camera freestyle", "orbit", false, function(v)
    setFreestyleCamera(v)
end)
legacyState.cameraPhaseThroughToggle = toggle(visualPage, "Camera phase through", "eye", false, function(v)
    legacyState.cameraPhaseThrough = v
    if v and not legacyState.cameraFreestyle then setFreestyleCamera(true) end
    if not v then notify("Camera phase-through off; camera collision is restored") end
end)
legacyState.cameraAntiJitterToggle = toggle(visualPage, "Camera anti-jitter", "shield", false, function(v)
    legacyState.cameraAntiJitter = v
    smoothedCameraCFrame = Camera and Camera.CFrame or nil
end)
legacyState.cameraInputLockToggle = toggle(visualPage, "Lock camera input", "shield", false, function(v)
    cameraInputLocked = v
    if v then
        freestyleLastTouch = nil
        legacyState.cameraFreestyleTouchInput = nil
        for name in pairs(cameraPadStates) do cameraPadStates[name] = false end
        cameraPadMove = Vector3.zero
        cameraPadVertical = 0
    end
end)
legacyState.cameraFollowToggle = toggle(visualPage, "Follow selected player in freestyle", "players", false, function(v)
    cameraFollowTarget = v
    local targetRoot = selectedTarget and selectedTarget.Character and selectedTarget.Character:FindFirstChild("HumanoidRootPart")
    if v and targetRoot and freestylePosition then
        cameraFollowOffset = freestylePosition - targetRoot.Position
        legacyState.cameraAntiJitter = true
        smoothedCameraCFrame = Camera and Camera.CFrame or nil
        if legacyState.cameraAntiJitterToggle then legacyState.cameraAntiJitterToggle.Set(true, true) end
    elseif v then
        cameraFollowTarget = false
        if legacyState.cameraFollowToggle then legacyState.cameraFollowToggle.Set(false, true) end
        notify("Select a player in Chaos first, then enable freestyle follow")
    end
end)
legacyState.resetCameraSettings = function(silent)
    legacyState.cameraOrbit = false
    legacyState.cameraFreestyle = false
    cameraInputLocked = false
    cameraFollowTarget = false
    legacyState.cameraAntiJitter = false
    legacyState.cameraPhaseThrough = false
    legacyState.screenShake = false
    legacyState.randomRoll = false
    legacyState.fovPulse = false
    freestylePosition = nil
    freestyleLastTouch = nil
    legacyState.cameraFreestyleTouchInput = nil
    cameraFollowOffset = Vector3.zero
    freestyleYaw, freestylePitch = 0, 0
    smoothedCameraCFrame = nil
    setCameraPadVisible(false)
    for _, control in pairs({
        legacyState.cameraOrbitToggle,
        legacyState.cameraFreestyleToggle,
        legacyState.cameraPhaseThroughToggle,
        legacyState.cameraAntiJitterToggle,
        legacyState.cameraInputLockToggle,
        legacyState.cameraFollowToggle,
        legacyState.fovPulseToggle,
        legacyState.screenShakeToggle,
        legacyState.randomRollToggle,
    }) do
        if control then control.Set(false, true) end
    end
    if Camera then
        Camera.FieldOfView = originalFOV
        Camera.CameraType = originalCameraType or Enum.CameraType.Custom
        Camera.CameraSubject = originalCameraSubject
    end
    if not silent then notify("Camera settings reset") end
end
actionButton(visualPage, "Reset camera settings", "reset", function()
    legacyState.resetCameraSettings(false)
end)
section(visualPage, "CAMERA EFFECTS")
legacyState.screenShakeToggle = toggle(visualPage, "Screen shake", "chaos", false, function(v) legacyState.screenShake = v end)
legacyState.randomRollToggle = toggle(visualPage, "Random camera roll", "roll", false, function(v) legacyState.randomRoll = v end)
actionButton(visualPage, "Stop all camera effects", "stop", function()
    legacyState.resetCameraSettings(false)
end)

section(visualPage, "HUD")
toggle(visualPage, "Custom crosshair", "crosshair", false, function(v)
    legacyState.crosshairEnabled = v
    crosshair.Visible = v
end)
toggle(visualPage, "FPS counter", "fps", false, function(v)
    legacyState.fpsEnabled = v
    fpsLabel.Visible = v
end)
toggle(visualPage, "Position display", "position", false, function(v)
    legacyState.positionEnabled = v
    positionLabel.Visible = v
end)
section(visualPage, "PLAYER VISUALS")
toggle(visualPage, "See players through walls", "players", false, function(v)
    legacyState.playerEspEnabled = v
    refreshPlayerHighlights()
end)
section(visualPage, "WORLD")
toggle(visualPage, "Local fullbright", "sun", false, function(v)
    legacyState.fullbrightEnabled = v
    if v then
        originalLighting.Brightness = Lighting.Brightness
        originalLighting.ClockTime = Lighting.ClockTime
        originalLighting.Ambient = Lighting.Ambient
        originalLighting.OutdoorAmbient = Lighting.OutdoorAmbient
        Lighting.Brightness = 3
        Lighting.ClockTime = 14
        Lighting.Ambient = Color3.fromRGB(180, 180, 180)
        Lighting.OutdoorAmbient = Color3.fromRGB(180, 180, 180)
    else
        for prop, value in pairs(originalLighting) do
            pcall(function() Lighting[prop] = value end)
        end
    end
end)
toggle(visualPage, "Hide local particle effects", "spark", false, function(v)
    legacyState.hideParticlesEnabled = v
    if v then
        for _, obj in ipairs(workspace:GetDescendants()) do
            if obj:IsA("ParticleEmitter") or obj:IsA("Trail") or obj:IsA("Beam") then
                if particleStates[obj] == nil then particleStates[obj] = obj.Enabled end
                obj.Enabled = false
            end
        end
    else
        for obj, old in pairs(particleStates) do
            if obj and obj.Parent then pcall(function() obj.Enabled = old end) end
            particleStates[obj] = nil
        end
    end
end)
slider(visualPage, "HUD transparency", "opacity", 0, 80, 0, function(v)
    main.BackgroundTransparency = v / 100
end)
legacyState.emotePage = tabPages.Emotes
section(legacyState.emotePage, "EMOTE PLAYBACK")
make("TextLabel", {Size=UDim2.new(1,-4,0,34), BackgroundTransparency=1, Text="Replays the selected emote if its track stops. Roblox states or experience rules can still suppress playback; visibility to other players depends on replication.", TextColor3=CONFIG.MUTED, TextSize=10, TextWrapped=true, TextXAlignment=Enum.TextXAlignment.Left, Font=Enum.Font.Gotham}, legacyState.emotePage)
legacyState.emoteOverrideToggle = toggle(legacyState.emotePage, "Emote Override (replay if interrupted)", "emote", false, function(v)
    if v and not legacyState.activeEmoteId then
        notify("Play an emote first, then enable Emote Override")
        if legacyState.emoteOverrideToggle then legacyState.emoteOverrideToggle.Set(false, true) end
        return
    end
    legacyState.emoteOverrideEnabled = v
    legacyState.emoteRetryAt = 0
    notify(v and "Emote Override enabled" or "Emote Override disabled")
end)
section(legacyState.emotePage, "LIMB POSE EDITOR")
legacyState.posePositionSliders = {}
legacyState.poseRotationSliders = {}
legacyState.poseRigLabel = make("TextLabel", {Size=UDim2.new(1,-4,0,24), BackgroundTransparency=1, Text="Rig: detecting...", TextColor3=CONFIG.MUTED, TextSize=11, TextXAlignment=Enum.TextXAlignment.Left, Font=Enum.Font.Gotham}, legacyState.emotePage)
legacyState.posePickButton = actionButton(legacyState.emotePage, "Choose Limb", "rotate", function()
    local character, humanoid = getCharacterParts()
    if not character or not humanoid then notify("Character is not ready"); return end
    local rig = humanoid.RigType == Enum.HumanoidRigType.R15 and "R15" or "R6"
    legacyState.poseRigLabel.Text = "Rig detected: " .. rig .. "  •  choose a joint below"
    local existing = legacyState.emotePage:FindFirstChild("FireHazardLimbPicker")
    if existing then existing:Destroy(); return end
    local picker = make("Frame", {Name="FireHazardLimbPicker", Size=UDim2.new(1,-4,0,190), BackgroundColor3=CONFIG.PANEL2, BorderSizePixel=0}, legacyState.emotePage)
    corner(picker, 9)
    local scroll = make("ScrollingFrame", {Position=UDim2.fromOffset(5,5), Size=UDim2.new(1,-10,1,-10), BackgroundTransparency=1, BorderSizePixel=0, ScrollBarThickness=3, AutomaticCanvasSize=Enum.AutomaticSize.Y, CanvasSize=UDim2.new()}, picker)
    make("UIListLayout", {Padding=UDim.new(0,4), SortOrder=Enum.SortOrder.LayoutOrder}, scroll)
    local map
    if rig == "R15" then
        map = {
            {"Root", "LowerTorso", "Root"}, {"Waist", "UpperTorso", "Waist"}, {"Neck", "UpperTorso", "Neck"},
            {"Left Shoulder", "UpperTorso", "LeftShoulder"}, {"Right Shoulder", "UpperTorso", "RightShoulder"},
            {"Left Elbow", "LeftUpperArm", "LeftElbow"}, {"Right Elbow", "RightUpperArm", "RightElbow"},
            {"Left Wrist", "LeftLowerArm", "LeftWrist"}, {"Right Wrist", "RightLowerArm", "RightWrist"},
            {"Left Hip", "LowerTorso", "LeftHip"}, {"Right Hip", "LowerTorso", "RightHip"},
            {"Left Knee", "LeftUpperLeg", "LeftKnee"}, {"Right Knee", "RightUpperLeg", "RightKnee"},
            {"Left Ankle", "LeftLowerLeg", "LeftAnkle"}, {"Right Ankle", "RightLowerLeg", "RightAnkle"},
        }
    else
        map = {
            {"Root", "HumanoidRootPart", "RootJoint"}, {"Neck", "Torso", "Neck"},
            {"Left Shoulder", "Torso", "Left Shoulder"}, {"Right Shoulder", "Torso", "Right Shoulder"},
            {"Left Hip", "Torso", "Left Hip"}, {"Right Hip", "Torso", "Right Hip"},
        }
    end
    local found = 0
    for _, entry in ipairs(map) do
        local part = character:FindFirstChild(entry[2])
        local joint = part and part:FindFirstChild(entry[3])
        if joint and joint:IsA("Motor6D") then
            found += 1
            local button = make("TextButton", {Size=UDim2.new(1,-4,0,30), BackgroundColor3=CONFIG.PANEL, Text=entry[1], TextColor3=CONFIG.TEXT, TextSize=11, Font=Enum.Font.GothamMedium, BorderSizePixel=0}, scroll)
            corner(button, 6)
            track(button.MouseButton1Click:Connect(function()
                legacyState.poseSelectedJoint = joint
                legacyState.poseSelectedLabel.Text = "Selected: " .. entry[1]
                legacyState.poseOriginalC0[joint] = legacyState.poseOriginalC0[joint] or joint.C0
                legacyState.posePosition = Vector3.zero
                legacyState.poseRotation = Vector3.zero
                for _, control in pairs(legacyState.posePositionSliders) do control.Set(0, true) end
                for _, control in pairs(legacyState.poseRotationSliders) do control.Set(0, true) end
                notify("Selected " .. entry[1])
                picker:Destroy()
            end))
        end
    end
    if found == 0 then notify("No compatible body joints found for " .. rig) end
end)
legacyState.poseSelectedLabel = make("TextLabel", {Size=UDim2.new(1,-4,0,24), BackgroundTransparency=1, Text="Selected: none", TextColor3=CONFIG.TEXT, TextSize=11, TextXAlignment=Enum.TextXAlignment.Left, Font=Enum.Font.GothamMedium}, legacyState.emotePage)
actionButton(legacyState.emotePage, "Apply Changes", "check", function()
    if not legacyState.poseSelectedJoint or not legacyState.poseSelectedJoint.Parent then notify("Choose a limb first"); return end
    local base = legacyState.poseOriginalC0[legacyState.poseSelectedJoint] or legacyState.poseSelectedJoint.C0
    legacyState.poseOriginalC0[legacyState.poseSelectedJoint] = base
    local ok = pcall(function()
        legacyState.poseSelectedJoint.C0 = base * CFrame.new(legacyState.posePosition) * CFrame.Angles(math.rad(legacyState.poseRotation.X), math.rad(legacyState.poseRotation.Y), math.rad(legacyState.poseRotation.Z))
    end)
    notify(ok and "Limb pose applied locally" or "Could not apply this joint pose")
end)
actionButton(legacyState.emotePage, "Reset Selected Limb", "reset", function()
    if legacyState.poseSelectedJoint and legacyState.poseOriginalC0[legacyState.poseSelectedJoint] then
        pcall(function() legacyState.poseSelectedJoint.C0 = legacyState.poseOriginalC0[legacyState.poseSelectedJoint] end)
        legacyState.poseOriginalC0[legacyState.poseSelectedJoint] = nil
        legacyState.posePosition, poseRotation = Vector3.zero, Vector3.zero
        for _, control in pairs(legacyState.posePositionSliders) do control.Set(0, true) end
        for _, control in pairs(legacyState.poseRotationSliders) do control.Set(0, true) end
        notify("Selected limb reset")
    else notify("Choose a limb first") end
end)
section(legacyState.emotePage, "POSITION OFFSET (STUDS)")
legacyState.posePositionSliders.X = slider(legacyState.emotePage, "Position X", "move", -3, 3, 0, function(v) legacyState.posePosition = Vector3.new(v, legacyState.posePosition.Y, legacyState.posePosition.Z) end, 1)
legacyState.posePositionSliders.Y = slider(legacyState.emotePage, "Position Y", "move", -3, 3, 0, function(v) legacyState.posePosition = Vector3.new(legacyState.posePosition.X, v, legacyState.posePosition.Z) end, 1)
legacyState.posePositionSliders.Z = slider(legacyState.emotePage, "Position Z", "move", -3, 3, 0, function(v) legacyState.posePosition = Vector3.new(legacyState.posePosition.X, legacyState.posePosition.Y, v) end, 1)
section(legacyState.emotePage, "ROTATION (DEGREES)")
legacyState.poseRotationSliders.X = slider(legacyState.emotePage, "Rotation X", "rotate", -180, 180, 0, function(v) legacyState.poseRotation = Vector3.new(v, legacyState.poseRotation.Y, legacyState.poseRotation.Z) end)
legacyState.poseRotationSliders.Y = slider(legacyState.emotePage, "Rotation Y", "rotate", -180, 180, 0, function(v) legacyState.poseRotation = Vector3.new(legacyState.poseRotation.X, v, legacyState.poseRotation.Z) end)
legacyState.poseRotationSliders.Z = slider(legacyState.emotePage, "Rotation Z", "rotate", -180, 180, 0, function(v) legacyState.poseRotation = Vector3.new(legacyState.poseRotation.X, legacyState.poseRotation.Y, v) end)
actionButton(legacyState.emotePage, "Reset All Edited Limbs", "clear", function()
    for joint, base in pairs(legacyState.poseOriginalC0) do
        if joint and joint.Parent then pcall(function() joint.C0 = base end) end
    end
    table.clear(legacyState.poseOriginalC0)
    legacyState.poseSelectedJoint = nil
    legacyState.poseSelectedLabel.Text = "Selected: none"
    legacyState.posePosition, poseRotation = Vector3.zero, Vector3.zero
    for _, control in pairs(legacyState.posePositionSliders) do control.Set(0, true) end
    for _, control in pairs(legacyState.poseRotationSliders) do control.Set(0, true) end
    notify("All edited limb joints reset")
end)
section(legacyState.emotePage, "EMOTE LIBRARY")
legacyState.searchBox = make("TextBox", {
    Size = UDim2.new(1, -4, 0, 38),
    BackgroundColor3 = CONFIG.PANEL2,
    TextColor3 = CONFIG.TEXT,
    PlaceholderColor3 = CONFIG.MUTED,
    PlaceholderText = "Search emotes...",
    Text = "",
    ClearTextOnFocus = false,
    Font = Enum.Font.Gotham,
    TextSize = 12,
}, legacyState.emotePage)
corner(legacyState.searchBox, 9)
legacyState.emoteList = make("Frame", {
    Size = UDim2.new(1, -4, 0, 220),
    BackgroundTransparency = 1,
}, legacyState.emotePage)
legacyState.emoteLayout = make("UIListLayout", {
    Padding = UDim.new(0, 6),
    SortOrder = Enum.SortOrder.LayoutOrder,
}, legacyState.emoteList)
legacyState.emoteScroll = make("ScrollingFrame", {
    Size = UDim2.fromScale(1, 1),
    BackgroundTransparency = 1,
    BorderSizePixel = 0,
    ScrollBarThickness = 3,
    CanvasSize = UDim2.new(),
    AutomaticCanvasSize = Enum.AutomaticSize.Y,
}, legacyState.emoteList)
make("UIListLayout", {Padding = UDim.new(0, 6)}, legacyState.emoteScroll)
legacyState.emotes = {
    {name="Hello", id=3576686446}, {name="Salute", id=3360689775},
    {name="Stadium", id=3360686498}, {name="Tilt", id=3360692915},
    {name="Point", id=3576823880}, {name="Shrug", id=3576968026},
    {name="Applaud", id=5915779043}, {name="Agree", id=4849487550},
    {name="Disagree", id=4849495710}, {name="Shy", id=3576717965},
    -- Additional Roblox SocialInteractions animations documented by Roblox Creator Hub.
    {name="Wave (Roblox)", id=3344650532},
    {name="Applaud (Roblox)", id=5911729486},
    {name="Agree (Roblox)", id=4841397952},
    {name="Disagree (Roblox)", id=4841401869},
    {name="Shrug (Roblox)", id=3334392772},
    {name="Laugh (Roblox)", id=3337966527},
    {name="Sleep (Roblox)", id=4686925579},
    {name="Tilt (Roblox)", id=3334538554},
    {name="Sad", id=4849502101}, {name="Happy", id=4849499887},
    {name="Confused", id=4940592718}, {name="Cower", id=4940597758},
    {name="Tantrum", id=5104374556}, {name="Sleep", id=4689362868},
    {name="Y (Cheer)", id=4391211308}, {name="Jumping Wave", id=4940602656},
    {name="Keeping Time", id=4646306072}, {name="Fast Hands", id=4272351660},
    {name="Power Blast", id=4849497510}, {name="Hero Landing", id=5104377791},
    {name="Zombie Walk", id=4212496830}, {name="Air Dance", id=4646302011},
    {name="Baby Dance", id=4272484885}, {name="Dorky Dance", id=4212499637},
    {name="Line Dance", id=4049646104}, {name="Floss Dance", id=5917570207},
    {name="Hype Dance", id=3696763549}, {name="Top Rock", id=3361276673},
    {name="Twirl", id=3716636630}, {name="Shuffle", id=4391208058},
    {name="Fashionable", id=3576745472}, {name="Robot", id=3576721660},
    {name="Godlike", id=3823158750}, {name="Greatest", id=3762654854},
    {name="Louder", id=3576754235}, {name="Get Out", id=3934986896},
    {name="Sneaky", id=3576751796}, {name="Fancy Feet", id=3934984583},
    {name="Curtsy", id=4646306583}, {name="Bored", id=5230661597},
    {name="Dizzy", id=3934988903}, {name="Idol", id=4102315500},
    {name="Side to Side", id=3762641826}, {name="Heel Click", id=3994130516},
    {name="/e Wave", id=507770239}, {name="/e Point", id=507770453},
    {name="/e Cheer", id=507770677}, {name="/e Laugh", id=507770818},
    {name="/e Dance 1", id=507771019}, {name="/e Dance 2", id=507776043},
    {name="/e Dance 3", id=507777268},
}
legacyState.playEmote = function(item)
    if playRobloxEmote(item.id) then
        table.insert(recentEmotes, 1, item.name)
        while #recentEmotes > 8 do table.remove(recentEmotes) end
    end
end
legacyState.rebuildEmotes = function()
    for _, conn in ipairs(emoteConnections) do pcall(function() conn:Disconnect() end) end
    table.clear(emoteConnections)
    for _, child in ipairs(legacyState.emoteScroll:GetChildren()) do
        if child:IsA("TextButton") or child:IsA("Frame") then child:Destroy() end
    end
    for _, item in ipairs(legacyState.emotes) do
        if item.name:lower():find(emoteSearch:lower(), 1, true) then
            local b = make("TextButton", {
                Size = UDim2.new(1, -4, 0, 36),
                BackgroundColor3 = CONFIG.PANEL2,
                Text = "▶  " .. item.name,
                TextColor3 = CONFIG.TEXT,
                TextXAlignment = Enum.TextXAlignment.Left,
                TextSize = 12,
                Font = Enum.Font.GothamMedium,
                BorderSizePixel = 0,
            }, legacyState.emoteScroll)
            corner(b, 8)
            local fav = make("TextButton", {
                Position = UDim2.new(1, -38, 0, 3),
                Size = UDim2.fromOffset(32, 30),
                BackgroundColor3 = Color3.fromRGB(83, 34, 44),
                Text = favorites[item.name] and "⭐" or "☆",
                TextColor3 = Color3.new(1, 1, 1),
                TextSize = 17,
                BorderSizePixel = 0,
            }, b)
            corner(fav, 15)
            table.insert(emoteConnections, fav.MouseButton1Click:Connect(function()
                favorites[item.name] = not favorites[item.name]
                saveFavoriteData()
                legacyState.rebuildEmotes()
                if rebuildFavorites then rebuildFavorites() end
            end))
            table.insert(emoteConnections, b.MouseButton1Click:Connect(function() legacyState.playEmote(item) end))
        end
    end
end
track(legacyState.searchBox:GetPropertyChangedSignal("Text"):Connect(function()
    emoteSearch = legacyState.searchBox.Text
    legacyState.rebuildEmotes()
end))
legacyState.rebuildEmotes()
legacyState.customIdBox = make("TextBox", {
    Size = UDim2.new(1, -4, 0, 36),
    BackgroundColor3 = CONFIG.PANEL2,
    TextColor3 = CONFIG.TEXT,
    PlaceholderColor3 = CONFIG.MUTED,
    PlaceholderText = "Paste Roblox emote animation ID...",
    Text = "",
    ClearTextOnFocus = false,
    Font = Enum.Font.Gotham,
    TextSize = 12,
}, legacyState.emotePage)
corner(legacyState.customIdBox, 9)
actionButton(legacyState.emotePage, "Play custom emote ID", "emote", function()
    local id = tonumber(legacyState.customIdBox.Text:match("%d+"))
    if id then
        playRobloxEmote(id)
    else
        notify("Enter a numeric animation ID")
    end
end)

legacyState.addedEmoteIds={}
actionButton(legacyState.emotePage,"Copy ID as added (save to session)","star",function()
    local id=tonumber(legacyState.customIdBox.Text:match("%d+")); if not id or id<=0 then notify("Enter a valid ID"); return end
    for _,v in ipairs(legacyState.addedEmoteIds) do if v==id then notify("Already added"); return end end
    table.insert(legacyState.addedEmoteIds,id)
    actionButton(legacyState.emotePage,"Added #"..id,"emote",function() playRobloxEmote(id) end)
    notify("Added to this session's emotes")
end)
actionButton(legacyState.emotePage, "Stop current emote", "stop", function()
    legacyState.emoteOverrideEnabled = false
    if legacyState.emoteOverrideToggle then legacyState.emoteOverrideToggle.Set(false, true) end
    stopActiveEmote()
end)
actionButton(legacyState.emotePage, "Play random emote", "random", function()
    local item = legacyState.emotes[math.random(1, #legacyState.emotes)]
    legacyState.playEmote(item)
end)
actionButton(legacyState.emotePage, "Show recent emotes", "recent", function()
    notify(#recentEmotes > 0 and table.concat(recentEmotes, ", ") or "No recent emotes yet")
end)
actionButton(legacyState.emotePage, "Show favorite count", "star", function()
    local n = 0
    for _, v in pairs(favorites) do if v then n += 1 end end
    notify("Favorite emotes: " .. n)
end)

-- FAKE ADMIN: reversible, client-local map editing tools.
-- This intentionally changes only the local client's view/state. It does not invoke
-- remotes, claim server restoration, or modify other players' characters.
local fakeAdmin = {
    tool = "Select",
    pendingMove = nil,
    undoStack = {},
    redoStack = {},
    maxHistory = 80,
    status = nil,
    historyLabel = nil,
}
local function fakeAdminStatus(message)
    if fakeAdmin.status then fakeAdmin.status.Text = tostring(message) end
end
local function fakeAdminRecord(label, undoFn, redoFn)
    table.insert(fakeAdmin.undoStack, {label=label, undo=undoFn, redo=redoFn})
    while #fakeAdmin.undoStack > fakeAdmin.maxHistory do table.remove(fakeAdmin.undoStack, 1) end
    table.clear(fakeAdmin.redoStack)
    if fakeAdmin.historyLabel then fakeAdmin.historyLabel.Text = "Undo history: " .. #fakeAdmin.undoStack .. " action(s)" end
    fakeAdminStatus(label .. " — local change recorded")
end
local function fakeAdminUndo()
    local entry = table.remove(fakeAdmin.undoStack)
    if not entry then fakeAdminStatus("Nothing to undo."); return end
    local ok, err = pcall(entry.undo)
    if ok then
        table.insert(fakeAdmin.redoStack, entry)
        if fakeAdmin.historyLabel then fakeAdmin.historyLabel.Text = "Undo history: " .. #fakeAdmin.undoStack .. " action(s)" end
        fakeAdminStatus("Undid: " .. entry.label)
    else
        table.insert(fakeAdmin.undoStack, entry)
        fakeAdminStatus("Undo failed: " .. tostring(err))
    end
end
local function fakeAdminRedo()
    local entry = table.remove(fakeAdmin.redoStack)
    if not entry then fakeAdminStatus("Nothing to redo."); return end
    local ok, err = pcall(entry.redo)
    if ok then
        table.insert(fakeAdmin.undoStack, entry)
        if fakeAdmin.historyLabel then fakeAdmin.historyLabel.Text = "Undo history: " .. #fakeAdmin.undoStack .. " action(s)" end
        fakeAdminStatus("Redid: " .. entry.label)
    else
        table.insert(fakeAdmin.redoStack, entry)
        fakeAdminStatus("Redo failed: " .. tostring(err))
    end
end
local function fakeAdminUndoAll()
    local count = 0
    while #fakeAdmin.undoStack > 0 do
        local before = #fakeAdmin.undoStack
        fakeAdminUndo()
        if #fakeAdmin.undoStack == before then break end
        count += 1
    end
    fakeAdminStatus("Undid " .. count .. " local action(s).")
end
local function fakeAdminIsCharacterPart(part)
    local model = part and part:FindFirstAncestorOfClass("Model")
    return model ~= nil and model:FindFirstChildOfClass("Humanoid") ~= nil
end
local function fakeAdminGetTarget(screenPosition)
    local camera = workspace.CurrentCamera
    if not camera then return nil end
    local ray = camera:ScreenPointToRay(screenPosition.X, screenPosition.Y)
    local params = RaycastParams.new()
    params.FilterType = Enum.RaycastFilterType.Exclude
    local excluded = {}
    if LocalPlayer.Character then table.insert(excluded, LocalPlayer.Character) end
    params.FilterDescendantsInstances = excluded
    local result = workspace:Raycast(ray.Origin, ray.Direction * 1500, params)
    local part = result and result.Instance
    if part and part:IsA("BasePart") and not fakeAdminIsCharacterPart(part) then return part, result end
    return nil, result
end
local function fakeAdminSetTool(toolName)
    fakeAdmin.tool = toolName
    fakeAdmin.pendingMove = nil
    fakeAdminStatus(toolName == "Select" and "Select mode: tap a map part to inspect it." or (toolName .. " mode: tap a map part."))
end
local function fakeAdminApplyMove(part, targetCFrame)
    if not part or not part.Parent then return false end
    local beforeLTM, beforeCollide = part.LocalTransparencyModifier, part.CanCollide
    local ok, visual = pcall(function()
        local copy = part:Clone()
        for _, child in ipairs(copy:GetDescendants()) do
            if child:IsA("Script") or child:IsA("LocalScript") or child:IsA("ModuleScript") or child:IsA("RemoteEvent") or child:IsA("RemoteFunction") then child:Destroy() end
        end
        copy.CFrame = targetCFrame
        copy.Anchored = true
        copy.CanCollide = beforeCollide
        copy.CanTouch = false
        copy.CanQuery = false
        copy.Parent = workspace
        part.LocalTransparencyModifier = 1
        part.CanCollide = false
        return copy
    end)
    if not ok or not visual then
        if typeof(visual) == "Instance" and visual.Parent then visual:Destroy() end
        return false
    end
    fakeAdminRecord("Move local visual", function()
        if visual.Parent then visual.Parent = nil end
        if part.Parent then part.LocalTransparencyModifier = beforeLTM; part.CanCollide = beforeCollide end
    end, function()
        if part.Parent then part.LocalTransparencyModifier = 1; part.CanCollide = false end
        if not visual.Parent then visual.Parent = workspace end
    end)
    return true
end
local function fakeAdminApplyHide(part)
    if not part or not part.Parent then return false end
    local beforeLTM, beforeCollide = part.LocalTransparencyModifier, part.CanCollide
    local afterLTM, afterCollide = 1, false
    part.LocalTransparencyModifier = afterLTM
    part.CanCollide = afterCollide
    fakeAdminRecord("Hide local part", function()
        if part.Parent then part.LocalTransparencyModifier = beforeLTM; part.CanCollide = beforeCollide end
    end, function()
        if part.Parent then part.LocalTransparencyModifier = afterLTM; part.CanCollide = afterCollide end
    end)
    return true
end
local function fakeAdminApplyClone(part)
    if not part or not part.Parent then return false end
    local ok, clone = pcall(function()
        local copy = part:Clone()
        for _, child in ipairs(copy:GetDescendants()) do
            if child:IsA("Script") or child:IsA("LocalScript") or child:IsA("ModuleScript") or child:IsA("RemoteEvent") or child:IsA("RemoteFunction") then
                child:Destroy()
            end
        end
        copy.Parent = workspace
        return copy
    end)
    if not ok or not clone then fakeAdminStatus("Could not create local clone."); return false end
    fakeAdminRecord("Create local clone", function() if clone.Parent then clone:Destroy() end end,
        function() if not clone.Parent then clone.Parent = workspace end end)
    return true
end
local function fakeAdminHandleTap(screenPosition)
    local part, hit = fakeAdminGetTarget(screenPosition)
    if fakeAdmin.tool == "Select" then
        fakeAdminStatus(part and ("Selected: " .. part:GetFullName()) or "No map part selected.")
    elseif fakeAdmin.tool == "Hide" then
        if part and fakeAdminApplyHide(part) then fakeAdminStatus("Part hidden locally. Undo can restore it.") else fakeAdminStatus("Tap a map BasePart to hide it.") end
    elseif fakeAdmin.tool == "Clone" then
        if part and fakeAdminApplyClone(part) then fakeAdminStatus("Local visual clone created.") else fakeAdminStatus("Tap a map BasePart to clone it.") end
    elseif fakeAdmin.tool == "Move" then
        if not fakeAdmin.pendingMove then
            if part then fakeAdmin.pendingMove = part; fakeAdminStatus("Move target selected. Tap a destination surface.")
            else fakeAdminStatus("Tap a map BasePart to select what to move.") end
        else
            local moving = fakeAdmin.pendingMove
            fakeAdmin.pendingMove = nil
            if moving and moving.Parent and hit then
                local old = moving.CFrame
                local destination = CFrame.new(hit.Position + hit.Normal * (moving.Size.Y * 0.5)) * (old - old.Position)
                if fakeAdminApplyMove(moving, destination) then fakeAdminStatus("Moved as a local visual copy. Undo is available.")
                else fakeAdminStatus("Move failed; the part may no longer exist.") end
            else fakeAdminStatus("No valid destination. Select the move target again.") end
        end
    end
end
local fakeAdminPage = tabPages["Fake Admin"]
section(fakeAdminPage, "LOCAL BUILD TOOLS")
local fakeAdminIntro = make("TextLabel", {
    Size=UDim2.new(1,-4,0,58), BackgroundColor3=CONFIG.PANEL2, TextColor3=CONFIG.MUTED,
    Text="These tools edit only your local view. They do not damage or restore the server map, and other players may see the original map.",
    TextWrapped=true, TextSize=11, Font=Enum.Font.Gotham, TextXAlignment=Enum.TextXAlignment.Left,
}, fakeAdminPage)
corner(fakeAdminIntro,8)
local fakeAdminToolRow = make("Frame", {Size=UDim2.new(1,-4,0,82), BackgroundTransparency=1}, fakeAdminPage)
local fakeAdminToolLayout = make("UIGridLayout", {CellSize=UDim2.new(0.5,-4,0,36), CellPadding=UDim2.fromOffset(6,6)}, fakeAdminToolRow)
for _, toolInfo in ipairs({{"Select","🎯"},{"Move","↔️"},{"Hide","👁️"},{"Clone","📄"}}) do
    local toolButton = make("TextButton", {BackgroundColor3=CONFIG.PANEL2, Text=toolInfo[2] .. "  " .. toolInfo[1], TextColor3=CONFIG.TEXT, TextSize=12, Font=Enum.Font.GothamBold, BorderSizePixel=0}, fakeAdminToolRow)
    corner(toolButton,8)
    track(toolButton.MouseButton1Click:Connect(function() fakeAdminSetTool(toolInfo[1]) end))
end
fakeAdmin.status = make("TextLabel", {Size=UDim2.new(1,-4,0,46), BackgroundColor3=CONFIG.PANEL2, TextColor3=CONFIG.TEXT,
    Text="Select mode: tap a map part to inspect it.", TextWrapped=true, TextSize=11, Font=Enum.Font.Gotham, TextXAlignment=Enum.TextXAlignment.Left}, fakeAdminPage)
corner(fakeAdmin.status,8)
section(fakeAdminPage, "ACTION HISTORY")
fakeAdmin.historyLabel = make("TextLabel", {Size=UDim2.new(1,-4,0,24), BackgroundTransparency=1, TextColor3=CONFIG.MUTED,
    Text="Undo history: 0 action(s)", TextSize=11, Font=Enum.Font.Gotham, TextXAlignment=Enum.TextXAlignment.Left}, fakeAdminPage)
actionButton(fakeAdminPage, "Undo", "reset", fakeAdminUndo)
actionButton(fakeAdminPage, "Redo", "reset", fakeAdminRedo)
actionButton(fakeAdminPage, "Undo All Local Actions", "clear", fakeAdminUndoAll)
actionButton(fakeAdminPage, "Clear Redo History", "clear", function() table.clear(fakeAdmin.redoStack); fakeAdminStatus("Redo history cleared.") end)
section(fakeAdminPage, "RESTORE LIMITS")
local fakeAdminRestoreNote = make("TextLabel", {Size=UDim2.new(1,-4,0,64), BackgroundTransparency=1, TextColor3=CONFIG.MUTED,
    Text="Undo reverses actions recorded by these local tools. A true server map restore requires the experience developer to implement a permission-checked snapshot/restore API; this client script cannot request or overwrite arbitrary server map state.",
    TextWrapped=true, TextSize=10, Font=Enum.Font.Gotham, TextXAlignment=Enum.TextXAlignment.Left}, fakeAdminPage)

-- Tap-to-tool interaction supports mouse and touch. UI taps are ignored via gameProcessed.
track(UserInputService.InputBegan:Connect(function(input, gameProcessed)
    if gameProcessed or selectedTab ~= "Fake Admin" then return end
    if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
        fakeAdminHandleTap(Vector2.new(input.Position.X, input.Position.Y))
    end
end))

-- FIREHAZARD COMMAND CONSOLE (local utility commands)
local function buildCommandTab()
    local commandPage = tabPages.Commands
    section(commandPage, "COMMAND CONSOLE")
    local commandInput = make("TextBox", {
        Size = UDim2.new(1, -4, 0, 40),
        BackgroundColor3 = CONFIG.PANEL2,
        TextColor3 = CONFIG.TEXT,
        PlaceholderColor3 = CONFIG.MUTED,
        PlaceholderText = "Enter a command...",
        Text = "",
        ClearTextOnFocus = false,
        Font = Enum.Font.Code,
        TextSize = 13,
    }, commandPage)
    corner(commandInput, 9)
    local commandOutput = make("TextLabel", {
        Size = UDim2.new(1, -4, 0, 190),
        BackgroundColor3 = CONFIG.PANEL2,
        BackgroundTransparency = 0.1,
        TextColor3 = CONFIG.TEXT,
        Text = "Stringray console ready.\nType help to see the expanded command list.",
        TextSize = 12,
        TextWrapped = true,
        TextXAlignment = Enum.TextXAlignment.Left,
        TextYAlignment = Enum.TextYAlignment.Top,
        Font = Enum.Font.Code,
    }, commandPage)
    corner(commandOutput, 9)
    local function commandResult(message)
        commandOutput.Text = tostring(message)
    end
    local commandAliases = {
        ws = "speed", walkspeed = "speed", jp = "jump", jumppower = "jump",
        grav = "gravity", camera = "fov", resetcamera = "camerarest",
        nc = "noclip", em = "emote", tp = "teleport", targetnext = "target",
        resetws = "speedreset", resetjp = "jumpreset", normalgrav = "gravityreset",
        coords = "position", sitdown = "sit", getup = "stand",
        camcollision = "cameracollision", stopfly = "flyoff",
    }
    local commandHelp = {
        "MOVEMENT", "speed [0-150] | ws [number] - Set walk speed",
        "speedreset - Restore default walk speed", "jump [0-150] - Set jump power",
        "jumpreset - Restore default jump power", "fly on/off - Toggle local flight",
        "flyspeed [number] - Set flight speed", "noclip on/off - Toggle local noclip",
        "gravity [0-300] - Set gravity", "gravityreset - Restore starting gravity",
        "lowgrav - Set low gravity", "normalgrav - Restore normal gravity",
        "sit - Sit down", "stand - Get up", "reset / kill - Reset your own character",
        "CAMERA & DISPLAY", "fov [50-110] - Set camera FOV", "resetfov - Restore starting FOV",
        "camerarest - Stop camera effects and restore camera", "position - Show your coordinates",
        "hidepos - Hide coordinate display", "showpos - Show coordinate display",
        "UTILITY", "target - Cycle selected player", "teleport - Move near selected player",
        "emote [name] - Play a listed emote", "customemote [id] - Play an animation ID",
        "stopemote - Stop current emote", "randomemote - Play a random listed emote",
        "fakeundo - Undo last Fake Admin action", "fakeredo - Redo last Fake Admin action",
        "fakeundoall - Undo all recorded Fake Admin actions",
        "clear - Clear console", "help - Show this command list",
        "NOTE: commands affect your local character; no other-player kill/fling commands are included.",
    }
    local function runCommand(raw)
        local args = {}
        for word in tostring(raw):gmatch("%S+") do table.insert(args, word) end
        local command = (args[1] or ""):lower():gsub("^/", "")
        local value = args[2]
        if command == "" then return end
        command = commandAliases[command] or command
        if command == "fakeundo" then
            fakeAdminUndo(); commandResult("Fake Admin: " .. (fakeAdmin.status and fakeAdmin.status.Text or "Undo complete."))
        elseif command == "fakeredo" then
            fakeAdminRedo(); commandResult("Fake Admin: " .. (fakeAdmin.status and fakeAdmin.status.Text or "Redo complete."))
        elseif command == "fakeundoall" then
            fakeAdminUndoAll(); commandResult("Fake Admin: " .. (fakeAdmin.status and fakeAdmin.status.Text or "Undo complete."))
        elseif command == "help" then
            commandResult(table.concat(commandHelp, "\n"))
        elseif command == "clear" then
            commandResult("")
        elseif command == "speed" then
            local number = tonumber(value)
            if not number then commandResult("Usage: speed [number]"); return end
            legacyState.customWalkSpeed = math.floor(math.clamp(number, 0, 150) + 0.5)
            local _, humanoid = getCharacterParts()
            if humanoid then rememberHumanoid(humanoid); humanoid.WalkSpeed = legacyState.customWalkSpeed end
            if legacyState.speedSlider then legacyState.speedSlider.Set(legacyState.customWalkSpeed, true) end
            commandResult("Walk speed set to " .. legacyState.customWalkSpeed)
        elseif command == "jump" then
            local number = tonumber(value)
            if not number then commandResult("Usage: jump [number]"); return end
            legacyState.customJumpPower = math.floor(math.clamp(number, 0, 150) + 0.5)
            local _, humanoid = getCharacterParts()
            if humanoid then rememberHumanoid(humanoid); humanoid.UseJumpPower = true; humanoid.JumpPower = legacyState.customJumpPower end
            if legacyState.jumpPowerSlider then legacyState.jumpPowerSlider.Set(legacyState.customJumpPower, true) end
            commandResult("Jump power set to " .. legacyState.customJumpPower)
        elseif command == "gravity" then
            local number = tonumber(value)
            if not number then commandResult("Usage: gravity [number]"); return end
            workspace.Gravity = math.clamp(number, 0, 300)
            commandResult("Local gravity set to " .. workspace.Gravity)
        elseif command == "fov" then
            local number = tonumber(value)
            if not number then commandResult("Usage: fov [number]"); return end
            originalFOV = math.clamp(number, 50, 110)
            if Camera then Camera.FieldOfView = originalFOV end
            commandResult("FOV set to " .. originalFOV)
        elseif command == "resetfov" then
            originalFOV = initialFOV
            if Camera then Camera.FieldOfView = initialFOV end
            commandResult("FOV restored to " .. initialFOV)
        elseif command == "flyspeed" then
            local number = tonumber(value)
            if not number then commandResult("Usage: flyspeed [number]"); return end
            flySpeed = math.clamp(number, 0, 150)
            commandResult("Fly speed set to " .. flySpeed)
        elseif command == "noclip" then
            if value == "on" then setNoclip(true); commandResult("Noclip enabled.")
            elseif value == "off" then setNoclip(false); commandResult("Noclip disabled.")
            else commandResult("Usage: noclip on/off") end
        elseif command == "fly" then
            if value == "on" then setFly(true); commandResult("Fly enabled.")
            elseif value == "off" then setFly(false); commandResult("Fly disabled.")
            else commandResult("Usage: fly on/off") end
        elseif command == "speedreset" then
            legacyState.customWalkSpeed = 16
            local _, humanoid = getCharacterParts()
            if humanoid then rememberHumanoid(humanoid); humanoid.WalkSpeed = 16 end
            if legacyState.speedSlider then legacyState.speedSlider.Set(16, true) end
            commandResult("Walk speed restored to 16")
        elseif command == "jumpreset" then
            legacyState.customJumpPower = 50
            local _, humanoid = getCharacterParts()
            if humanoid then rememberHumanoid(humanoid); humanoid.UseJumpPower = true; humanoid.JumpPower = 50 end
            if legacyState.jumpPowerSlider then legacyState.jumpPowerSlider.Set(50, true) end
            commandResult("Jump power restored to 50")
        elseif command == "gravityreset" or command == "normalgravity" then
            workspace.Gravity = originalGravity
            commandResult("Gravity restored to " .. originalGravity)
        elseif command == "lowgrav" then
            workspace.Gravity = 45
            commandResult("Gravity set to 45")
        elseif command == "sit" then
            local _, humanoid = getCharacterParts()
            if humanoid then humanoid.Sit = true; commandResult("Sitting") else commandResult("Character not ready") end
        elseif command == "stand" then
            local _, humanoid = getCharacterParts()
            if humanoid then humanoid.Sit = false; humanoid:ChangeState(Enum.HumanoidStateType.GettingUp); commandResult("Standing") else commandResult("Character not ready") end
        elseif command == "position" or command == "coords" then
            local _, _, root = getCharacterParts()
            if root then local p = root.Position; commandResult(string.format("Position: X %.1f | Y %.1f | Z %.1f", p.X, p.Y, p.Z)) else commandResult("Character not ready") end
        elseif command == "showpos" then
            legacyState.positionEnabled = true
            if positionLabel then positionLabel.Visible = true end
            commandResult("Position display enabled")
        elseif command == "hidepos" then
            legacyState.positionEnabled = false
            if positionLabel then positionLabel.Visible = false end
            commandResult("Position display disabled")
        elseif command == "camerarest" or command == "camerareset" then
            legacyState.resetCameraSettings(true)
            commandResult("Camera effects stopped and camera settings restored")
        elseif command == "randomemote" then
            if #legacyState.emotes > 0 then
                local item = legacyState.emotes[math.random(1, #legacyState.emotes)]
                legacyState.playEmote(item)
                commandResult("Playing random emote: " .. item.name)
            else commandResult("No emotes are loaded") end
        elseif command == "target" then
            cycleTarget()
            updateTargetLabel()
            commandResult(selectedTarget and ("Selected target: " .. selectedTarget.Name) or "No other players are available.")
        elseif command == "teleport" then
            if not selectedTarget then
                cycleTarget()
                updateTargetLabel()
            end
            if selectedTarget and getTargetRoot() then
                teleportToTarget()
                commandResult("Moved your character near " .. selectedTarget.Name .. ".")
            else
                commandResult("No valid target. Use target to cycle players.")
            end
        elseif command == "kill" or command == "reset" then
            local _, humanoid = getCharacterParts()
            if humanoid then
                humanoid.Health = 0
                commandResult("Reset your own character. This does not affect other players.")
            else
                commandResult("Your character is not ready.")
            end
        elseif command == "stopemote" then
            stopActiveEmote()
            commandResult("Current emote stopped.")
        elseif command == "customemote" then
            local id = tonumber(value)
            if not id then commandResult("Usage: customemote [animation ID]"); return end
            if playRobloxEmote(id) then commandResult("Custom emote started.")
            else commandResult("Could not load that animation ID.") end
        elseif command == "emote" then
            local search = table.concat(args, " ", 2):lower()
            if search == "" then commandResult("Usage: emote [emote name]"); return end
            for _, item in ipairs(legacyState.emotes) do
                if item.name:lower() == search then
                    legacyState.playEmote(item)
                    commandResult("Playing emote: " .. item.name)
                    return
                end
            end
            commandResult("Emote not found: " .. search)
        elseif command == "flyoff" then
            setFly(false)
            commandResult("Flight disabled")
        elseif command == "cameracollision" then
            legacyState.cameraPhaseThrough = false
            if legacyState.cameraPhaseThroughToggle then legacyState.cameraPhaseThroughToggle.Set(false, true) end
            commandResult("Camera collision enabled for freestyle movement.")
        elseif customCommands[command] then
            local entry = customCommands[command]
            local ok, result = pcall(entry.callback, args)
            commandResult(ok and (entry.name .. " executed.") or ("Custom command error: " .. tostring(result)))
        else
            commandResult("Unknown command: " .. command .. "\nSearch commands or register a custom slash command.")
        end
    end
    local function submitCommand()
        local raw = commandInput.Text
        commandInput.Text = ""
        runCommand(raw)
    end
    track(commandInput.FocusLost:Connect(function(enterPressed)
        if enterPressed then submitCommand() end
    end))
    actionButton(commandPage, "Execute command", "spark", submitCommand)
    actionButton(commandPage, "Show command help", "visual", function()
        commandResult(table.concat(commandHelp, "\n"))
    end)
    section(commandPage, "QUICK COMMANDS")
    for _, item in ipairs({
        {"Speed reset", "speedreset"}, {"Jump reset", "jumpreset"},
        {"Low gravity", "lowgrav"}, {"Normal gravity", "gravityreset"},
        {"Show position", "showpos"}, {"Hide position", "hidepos"},
        {"Sit", "sit"}, {"Stand", "stand"}, {"Random emote", "randomemote"},
        {"Reset camera", "camerarest"},
    }) do
        actionButton(commandPage, item[1], "spark", function() runCommand(item[2]) end)
    end

    -- Searchable command registry with guided actions and per-command favorites.
    section(commandPage, "COMMAND BROWSER")
    local commandSearchBox = make("TextBox", {
        Size = UDim2.new(1, -4, 0, 36), BackgroundColor3 = CONFIG.PANEL2,
        TextColor3 = CONFIG.TEXT, PlaceholderColor3 = CONFIG.MUTED,
        PlaceholderText = "Search commands...", Text = "", ClearTextOnFocus = false,
        Font = Enum.Font.Gotham, TextSize = 12,
    }, commandPage)
    corner(commandSearchBox, 9)
    local commandBrowser = make("ScrollingFrame", {
        Size=UDim2.new(1,-4,0,260),
        BackgroundTransparency=1,
        BorderSizePixel=0,
        ScrollBarThickness=3,
        ScrollingDirection=Enum.ScrollingDirection.Y,
        AutomaticCanvasSize=Enum.AutomaticSize.Y,
        CanvasSize=UDim2.new(0,0,0,0),
    }, commandPage)
    local commandBrowserLayout = make("UIListLayout", {Padding=UDim.new(0,5)}, commandBrowser)
    local commandBrowserConnections = {}
    local commandDefinitions = {
        {name="Fly", command="fly on", key="fly", desc="Enable local flight; adjust speed in Move."},
        {name="Stop Fly", command="fly off", key="flyoff", desc="Disable local flight."},
        {name="Noclip", command="noclip on", key="noclip", desc="Disable collision for your own character."},
        {name="Stop Noclip", command="noclip off", key="noclipoff", desc="Restore your character collisions."},
        {name="Teleport to player", command="teleport", key="teleport", desc="Select a player, then move near them."},
        {name="Select next player", command="target", key="target", desc="Cycle the selected player."},
        {name="Walk speed", command="speed 32", key="speed", desc="Set your local walk speed (0-150)."},
        {name="Jump power", command="jump 75", key="jump", desc="Set your local jump power (0-150)."},
        {name="Gravity", command="gravity 100", key="gravity", desc="Set local workspace gravity (0-300)."},
        {name="Field of view", command="fov 90", key="fov", desc="Set camera field of view (50-110)."},
        {name="Camera collision", command="cameracollision", key="cameracollision", desc="Restore wall collision in freestyle camera mode."},
        {name="Reset camera", command="camerarest", key="camerarest", desc="Stop camera effects and restore camera settings."},
        {name="Debris formations", command="", key="parts", desc="Use the Parts tab for safe local preview/physics controls."},
        {name="Random emote", command="randomemote", key="randomemote", desc="Play a random listed emote."},
    }
    local function runGuidedCommand(item)
        if item.key == "teleport" then
            local playersList = getOtherPlayers()
            if #playersList == 0 then commandResult("No other players are currently available."); return end
            cycleTarget(); updateTargetLabel()
            commandResult("Selected " .. selectedTarget.DisplayName .. ". Tap Teleport to selected player in the Chaos tab to execute.")
        elseif item.key == "fly" then
            setFly(not flyEnabled); commandResult(flyEnabled and "Fly enabled. Adjust Fly speed in Move." or "Fly disabled.")
        elseif item.key == "noclip" then
            setNoclip(not noclipEnabled); commandResult(noclipEnabled and "Noclip enabled." or "Noclip disabled.")
        elseif item.key == "noclipoff" then
            setNoclip(false); commandResult("Noclip disabled; collisions restored.")
        elseif item.key == "parts" then
            selectTab("Parts"); commandResult("Opened Parts controls.")
        elseif item.command ~= "" then
            runCommand(item.command)
        end
    end
    local function rebuildCommandBrowser()
        for _, conn in ipairs(commandBrowserConnections) do pcall(function() conn:Disconnect() end) end
        table.clear(commandBrowserConnections)
        for _, child in ipairs(commandBrowser:GetChildren()) do
            if child:IsA("Frame") then child:Destroy() end
        end
        local query = commandSearchBox.Text:lower()
        for _, item in ipairs(commandDefinitions) do
            if query == "" or item.name:lower():find(query,1,true) or item.desc:lower():find(query,1,true) then
                local row = make("Frame", {Size=UDim2.new(1,-2,0,42), BackgroundColor3=CONFIG.PANEL2, BorderSizePixel=0}, commandBrowser)
                corner(row,8)
                local run = make("TextButton", {Position=UDim2.fromOffset(5,3), Size=UDim2.new(1,-48,1,-6), BackgroundTransparency=1, Text=item.name .. "  ·  " .. item.desc, TextColor3=CONFIG.TEXT, TextSize=10, TextXAlignment=Enum.TextXAlignment.Left, TextWrapped=true, Font=Enum.Font.GothamMedium}, row)
                local fav = make("TextButton", {Position=UDim2.new(1,-39,0,4), Size=UDim2.fromOffset(34,34), BackgroundColor3=Color3.fromRGB(83,34,44), Text=commandFavorites[item.key] and "⭐" or "☆", TextColor3=CONFIG.TEXT, TextSize=17, BorderSizePixel=0}, row)
                corner(fav,17)
                table.insert(commandBrowserConnections, run.MouseButton1Click:Connect(function() runGuidedCommand(item) end))
                table.insert(commandBrowserConnections, fav.MouseButton1Click:Connect(function()
                    commandFavorites[item.key] = not commandFavorites[item.key]
                    saveFavoriteData()
                    fav.Text = commandFavorites[item.key] and "⭐" or "☆"
                    if rebuildFavorites then rebuildFavorites() end
                end))
            end
        end
        commandBrowser.CanvasPosition = Vector2.zero
    end
    track(commandSearchBox:GetPropertyChangedSignal("Text"):Connect(rebuildCommandBrowser))
    rebuildCommandBrowser()

    -- Custom slash-command importer. Imported code is compiled only after explicit registration;
    -- only paste code you wrote or have reviewed and trust.
    section(commandPage, "CUSTOM SLASH COMMAND IMPORTER")
    local customNameBox = make("TextBox", {Size=UDim2.new(1,-4,0,34), BackgroundColor3=CONFIG.PANEL2, TextColor3=CONFIG.TEXT, PlaceholderColor3=CONFIG.MUTED, PlaceholderText="Command name (e.g. MyAction)", Text="", ClearTextOnFocus=false, Font=Enum.Font.Gotham, TextSize=12}, commandPage)
    corner(customNameBox,8)
    local customSlashBox = make("TextBox", {Size=UDim2.new(1,-4,0,34), BackgroundColor3=CONFIG.PANEL2, TextColor3=CONFIG.TEXT, PlaceholderColor3=CONFIG.MUTED, PlaceholderText="Slash command (e.g. /myaction)", Text="", ClearTextOnFocus=false, Font=Enum.Font.Gotham, TextSize=12}, commandPage)
    corner(customSlashBox,8)
    local customCodeBox = make("TextBox", {Size=UDim2.new(1,-4,0,110), BackgroundColor3=CONFIG.PANEL2, TextColor3=CONFIG.TEXT, PlaceholderColor3=CONFIG.MUTED, PlaceholderText="Paste a client-side Lua function body. It runs only when you invoke the registered slash command.", Text="", ClearTextOnFocus=false, MultiLine=true, TextYAlignment=Enum.TextYAlignment.Top, Font=Enum.Font.Code, TextSize=10}, commandPage)
    corner(customCodeBox,8)
    local customRegisterButton = actionButton(commandPage, "Register custom slash command", "spark", function()
        local name = customNameBox.Text:gsub("^%s+",""):gsub("%s+$","")
        local slash = customSlashBox.Text:lower():gsub("%s+","")
        local code = customCodeBox.Text
        local key = slash:gsub("^/","")
        if name == "" or not key:match("^[%w_%-]+$") or code == "" then
            commandResult("Enter a name, a slash command such as /mycommand, and Lua source.")
            return
        end
        local compiler = loadstring
        if type(compiler) ~= "function" then
            commandResult("This executor does not expose loadstring; the command was not registered.")
            return
        end
        local chunk, compileError = compiler(code, "FireHazard:" .. key)
        if not chunk then commandResult("Lua compile error: " .. tostring(compileError)); return end
        customCommands[key] = {name=name, callback=chunk, source=code}
        commandResult("Registered /" .. key .. ". Type /" .. key .. " in the command input to run it.")
        commandDefinitions[#commandDefinitions+1] = {name=name, command="/"..key, key=key, desc="Custom imported command."}
        rebuildCommandBrowser()
    end)

    -- Two-column Favorites page: command favorites on the left, emote favorites on the right.
    local favoritesPage = tabPages.Favorites
    section(favoritesPage, "YOUR FAVORITES")
    local favoritesColumns = make("Frame", {Size=UDim2.new(1,-4,0,340), BackgroundTransparency=1}, favoritesPage)
    local commandFavColumn = make("ScrollingFrame", {Position=UDim2.new(0,0,0,0), Size=UDim2.new(0.5,-4,1,0), BackgroundColor3=CONFIG.PANEL2, BorderSizePixel=0, ScrollBarThickness=2, AutomaticCanvasSize=Enum.AutomaticSize.Y, CanvasSize=UDim2.new()}, favoritesColumns)
    corner(commandFavColumn,8)
    local emoteFavColumn = make("ScrollingFrame", {Position=UDim2.new(0.5,4,0,0), Size=UDim2.new(0.5,-4,1,0), BackgroundColor3=CONFIG.PANEL2, BorderSizePixel=0, ScrollBarThickness=2, AutomaticCanvasSize=Enum.AutomaticSize.Y, CanvasSize=UDim2.new()}, favoritesColumns)
    corner(emoteFavColumn,8)
    make("UIListLayout", {Padding=UDim.new(0,5)}, commandFavColumn)
    make("UIListLayout", {Padding=UDim.new(0,5)}, emoteFavColumn)
    local favoritesConnections = {}
    rebuildFavorites = function()
        for _, conn in ipairs(favoritesConnections) do pcall(function() conn:Disconnect() end) end
        table.clear(favoritesConnections)
        for _, container in ipairs({commandFavColumn, emoteFavColumn}) do
            for _, child in ipairs(container:GetChildren()) do if child:IsA("TextButton") or child:IsA("TextLabel") then child:Destroy() end end
        end
        make("TextLabel", {Size=UDim2.new(1,-8,0,28), BackgroundTransparency=1, Text="COMMANDS", TextColor3=CONFIG.THEME, TextSize=11, Font=Enum.Font.GothamBold}, commandFavColumn)
        make("TextLabel", {Size=UDim2.new(1,-8,0,28), BackgroundTransparency=1, Text="EMOTES", TextColor3=CONFIG.THEME, TextSize=11, Font=Enum.Font.GothamBold}, emoteFavColumn)
        local count = 0
        for _, item in ipairs(commandDefinitions) do
            if commandFavorites[item.key] then
                count += 1
                local b = make("TextButton", {Size=UDim2.new(1,-8,0,34), BackgroundColor3=CONFIG.PANEL, Text=item.name, TextColor3=CONFIG.TEXT, TextSize=10, Font=Enum.Font.Gotham, BorderSizePixel=0}, commandFavColumn)
                corner(b,7); table.insert(favoritesConnections, b.MouseButton1Click:Connect(function() runGuidedCommand(item) end))
            end
        end
        if count == 0 then make("TextLabel", {Size=UDim2.new(1,-8,0,44), BackgroundTransparency=1, Text="No command favorites yet", TextColor3=CONFIG.MUTED, TextWrapped=true, TextSize=10}, commandFavColumn) end
        local emoteCount = 0
        for _, item in ipairs(legacyState.emotes) do
            if favorites[item.name] then
                emoteCount += 1
                local b = make("TextButton", {Size=UDim2.new(1,-8,0,34), BackgroundColor3=CONFIG.PANEL, Text=item.name, TextColor3=CONFIG.TEXT, TextSize=10, Font=Enum.Font.Gotham, BorderSizePixel=0}, emoteFavColumn)
                corner(b,7); table.insert(favoritesConnections, b.MouseButton1Click:Connect(function() legacyState.playEmote(item) end))
            end
        end
        if emoteCount == 0 then make("TextLabel", {Size=UDim2.new(1,-8,0,44), BackgroundTransparency=1, Text="No emote favorites yet", TextColor3=CONFIG.MUTED, TextWrapped=true, TextSize=10}, emoteFavColumn) end
    end
    rebuildFavorites()

    section(commandPage, "SAFETY & RESET")
    actionButton(commandPage, "EMERGENCY STOP — stop active local effects", "stop", function()
        -- Stop every active local effect without destroying the GUI.
        setFly(false)
        setNoclip(false)
        setSelectiveFilter(false)
        for category in pairs(collisionFilterChoices) do
            collisionFilterChoices[category] = false
            updateFilterButton(category)
        end
        stopPartsPhysics()
        stopActiveEmote()
        restoreTiltJoint()
        legacyState.tiltEnabled = false
        legacyState.tiltX, legacyState.tiltY, legacyState.tiltZ = 0, 0, 0
        for _, control in pairs(legacyState.tiltSliders) do control.Set(0, true) end
        for joint, base in pairs(legacyState.poseOriginalC0) do
            if joint and joint.Parent then pcall(function() joint.C0 = base end) end
        end
        table.clear(legacyState.poseOriginalC0)
        legacyState.poseSelectedJoint = nil
        legacyState.posePosition, poseRotation = Vector3.zero, Vector3.zero
        for _, control in pairs(legacyState.posePositionSliders) do control.Set(0, true) end
        for _, control in pairs(legacyState.poseRotationSliders) do control.Set(0, true) end
        if legacyState.poseSelectedLabel then legacyState.poseSelectedLabel.Text = "Selected: none" end
        legacyState.formationEnabled = false
        clearPreview()
        wallPickMode = false
        table.clear(manualWallParts)
        playerMovementLocked = false
        legacyState.customControlsEnabled = false
        legacyState.destroyCustomMobileControls()
        legacyState.jumpPadVisibleRequested = false
        if playerModuleControls then pcall(function() playerModuleControls:Enable() end) end
        if legacyState.restoreNativeTouchGui then pcall(function() legacyState.restoreNativeTouchGui() end) end
        legacyState.resetCameraSettings(true)
        mobileDragTarget, mobileDragInput, mobileDragStart, mobileDragOrigin = nil, nil, nil, nil
        spinAutoFlyOwned = false
        legacyState.screenShake, legacyState.randomRoll, fovPulse = false, false, false
        loopTeleportEnabled, spinFlingEnabled, walkFlingEnabled = false, false, false
        legacyState.crosshairEnabled, legacyState.fpsEnabled, positionEnabled = false, false, false
        if crosshair then crosshair.Visible = false end
        if fpsLabel then fpsLabel.Visible = false end
        if positionLabel then positionLabel.Visible = false end
        legacyState.fullbrightEnabled = false
        for prop, value in pairs(originalLighting) do pcall(function() Lighting[prop] = value end) end
        table.clear(originalLighting)
        legacyState.hideParticlesEnabled = false
        for obj, old in pairs(particleStates) do
            if obj and obj.Parent then pcall(function() obj.Enabled = old end) end
            particleStates[obj] = nil
        end
        legacyState.playerEspEnabled = false
        clearPlayerHighlights()
        legacyState.nearbyHighlightEnabled = false
        for _, h in pairs(highlights) do pcall(function() h:Destroy() end) end
        table.clear(highlights)
        workspace.Gravity = originalGravity
        local _, humanoid = getCharacterParts()
        if humanoid then
            local old = originalHumanoidSettings[humanoid]
            if old then
                pcall(function()
                    humanoid.WalkSpeed = old.WalkSpeed
                    humanoid.JumpPower = old.JumpPower
                    humanoid.JumpHeight = old.JumpHeight
                    humanoid.UseJumpPower = old.UseJumpPower
                    humanoid.PlatformStand = old.PlatformStand
                end)
            else
                pcall(function() humanoid.PlatformStand = false end)
            end
        end
        legacyState.customWalkSpeed, legacyState.customJumpPower = nil, nil
        if legacyState.speedSlider then legacyState.speedSlider.Set(16, true) end
        if legacyState.jumpPowerSlider then legacyState.jumpPowerSlider.Set(50, true) end
        if legacyState.jumpPad then legacyState.jumpPad.Visible = false end
        for _, control in ipairs(toggleControls) do
            pcall(function() control.Set(false, true) end)
        end
        if Camera then
            Camera.FieldOfView = originalFOV
            Camera.CameraType = originalCameraType or Enum.CameraType.Custom
            Camera.CameraSubject = originalCameraSubject or humanoid
        end
        notify("Emergency stop complete; local effects and saved states restored.")
    end)

end
buildCommandTab()

crosshair = make("TextLabel", {
    AnchorPoint = Vector2.new(0.5, 0.5),
    Position = UDim2.fromScale(0.5, 0.5),
    Size = UDim2.fromOffset(34, 34),
    BackgroundTransparency = 1,
    Text = "✛",
    TextColor3 = Color3.fromRGB(255, 65, 75),
    TextStrokeTransparency = 0.2,
    TextSize = 28,
    Font = Enum.Font.GothamBlack,
    Visible = false,
}, gui)
fpsLabel = make("TextLabel", {
    Position = UDim2.fromOffset(12, 12),
    Size = UDim2.fromOffset(110, 24),
    BackgroundColor3 = CONFIG.BG,
    BackgroundTransparency = 0.2,
    Text = "FPS: --",
    TextColor3 = CONFIG.TEXT,
    TextSize = 12,
    Font = Enum.Font.GothamBold,
    Visible = false,
}, gui)
corner(fpsLabel, 7)
positionLabel = make("TextLabel", {
    Position = UDim2.new(0, 12, 0, 40),
    Size = UDim2.fromOffset(220, 24),
    BackgroundColor3 = CONFIG.BG,
    BackgroundTransparency = 0.2,
    Text = "Position: --",
    TextColor3 = CONFIG.TEXT,
    TextSize = 11,
    Font = Enum.Font.Gotham,
    Visible = false,
}, gui)
corner(positionLabel, 7)
legacyState.jumpButtonSize = math.min((Camera and Camera.ViewportSize or Vector2.new(820, 360)).X,
    (Camera and Camera.ViewportSize or Vector2.new(820, 360)).Y) <= 500 and 70 or 120
legacyState.jumpButtonPosition = legacyState.jumpButtonSize == 70
    and UDim2.new(1, -(legacyState.jumpButtonSize * 1.5 - 10), 1, -legacyState.jumpButtonSize - 20)
    or UDim2.new(1, -(legacyState.jumpButtonSize * 1.5 - 10), 1, -legacyState.jumpButtonSize * 1.75)
legacyState.jumpPad = make("ImageButton", {
    Name = "FireHazardJumpPad",
    Position = legacyState.jumpButtonPosition,
    Size = UDim2.fromOffset(legacyState.jumpButtonSize, legacyState.jumpButtonSize),
    BackgroundTransparency = 1,
    Image = "rbxasset://textures/ui/Input/TouchControlsSheetV2.png",
    ImageRectOffset = Vector2.new(1, 146),
    ImageRectSize = Vector2.new(144, 144),
    Visible = false,
    AutoButtonColor = false,
    Active = true,
    ZIndex = 26,
}, gui)
legacyState.registerDraggable(legacyState.jumpPad)
-- Keep jump-pad activation independent from the native PlayerModule jump control.
-- Do not gate new presses on a previously tracked touch: some mobile runtimes can
-- miss a TouchEnded event when another GUI control owns a simultaneous touch.
legacyState.requestJumpPad = function()
    if playerMovementLocked or not mobilePlacementLocked then return end
    legacyState.jumpRequested = true
    legacyState.jumpHeld = true
    if legacyState.jumpPad then
        legacyState.jumpPad.ImageRectOffset = Vector2.new(146, 146)
    end
end
track(legacyState.jumpPad.InputBegan:Connect(function(input)
    if input.UserInputState ~= Enum.UserInputState.Begin then return end
    if input.UserInputType == Enum.UserInputType.Touch
        or input.UserInputType == Enum.UserInputType.MouseButton1 then
        legacyState.activeJumpTouch = input
        legacyState.activeJumpTouchId = input.TouchId
        legacyState.jumpHeld = true
        if legacyState.jumpPad then
            legacyState.jumpPad.ImageRectOffset = Vector2.new(146, 146)
        end
    end
end))
-- Activated is the single jump trigger; it works for touch and mouse buttons
-- even when the native PlayerModule jump control has been disabled.
track(legacyState.jumpPad.Activated:Connect(function()
    legacyState.requestJumpPad()
end))
track(UserInputService.TouchEnded:Connect(function(input)
    local activeId = legacyState.activeJumpTouchId
    if legacyState.activeJumpTouch and
        (input == legacyState.activeJumpTouch or (activeId ~= nil and input.TouchId == activeId)) then
        legacyState.activeJumpTouch = nil
        legacyState.activeJumpTouchId = nil
        legacyState.jumpHeld = false
        if legacyState.jumpPad then legacyState.jumpPad.ImageRectOffset = Vector2.new(1, 146) end
    end
end))
track(UserInputService.InputEnded:Connect(function(input)
    if input.UserInputType == Enum.UserInputType.MouseButton1 then
        legacyState.jumpHeld = false
        if legacyState.jumpPad then legacyState.jumpPad.ImageRectOffset = Vector2.new(1, 146) end
    end
end))
track(game:GetService("GuiService").MenuOpened:Connect(function()
    if legacyState.resetCustomJoystick then legacyState.resetCustomJoystick() end
    legacyState.cameraFreestyleTouchInput = nil
    freestyleLastTouch = nil
    legacyState.activeJumpTouch = nil
    legacyState.activeJumpTouchId = nil
    legacyState.jumpHeld = false
    legacyState.jumpRequested = false
    local _, humanoid = getCharacterParts()
    if humanoid then humanoid.Jump = false end
    if legacyState.jumpPad then legacyState.jumpPad.ImageRectOffset = Vector2.new(1, 146) end
end))

-- Stringray: client-local telekinesis for loose parts only.
-- No server helper, RemoteEvent, hidden property, or network-ownership override is used.
local tkHeldObjects = {}
local tkHeldOrder = {}
local tkFrozenParts = {}
local tkPanelMoveEnabled = false
local tkDragInput, tkDragStart, tkPanelStart = nil, nil, nil
local tkPanel, tkMoveButton, tkStatusLabel
local tkCleanup = function() end

local function tkIsCharacterPart(part)
    local node = part and part.Parent
    while node and node ~= workspace do
        if node:IsA("Model") and node:FindFirstChildOfClass("Humanoid") then
            return true
        end
        node = node.Parent
    end
    return false
end

local function tkGetLookPart()
    local cameraNow = workspace.CurrentCamera
    if not cameraNow then return nil end
    local viewport = cameraNow.ViewportSize
    local ray = cameraNow:ViewportPointToRay(viewport.X * 0.5, viewport.Y * 0.5)
    local params = RaycastParams.new()
    params.FilterType = Enum.RaycastFilterType.Exclude
    params.FilterDescendantsInstances = {LocalPlayer.Character}
    params.IgnoreWater = true
    local result = workspace:Raycast(ray.Origin, ray.Direction * 250, params)
    local part = result and result.Instance
    if not part or not part:IsA("BasePart") or not part:IsDescendantOf(workspace) then return nil end
    if tkIsCharacterPart(part) then return nil end
    return part
end

local function tkSetStatus(message)
    if tkStatusLabel and tkStatusLabel.Parent then
        tkStatusLabel.Text = tostring(message)
    end
end

local function tkReleasePart(part)
    local record = tkHeldObjects[part]
    if not record then return end
    tkHeldObjects[part] = nil
    for i = #tkHeldOrder, 1, -1 do
        if tkHeldOrder[i] == part then table.remove(tkHeldOrder, i) end
    end
    pcall(function() record.align:Destroy() end)
    pcall(function() record.partAttachment:Destroy() end)
    pcall(function() record.targetAttachment:Destroy() end)
    pcall(function() record.target:Destroy() end)
end

local function tkDropAll()
    local parts = {}
    for part in pairs(tkHeldObjects) do table.insert(parts, part) end
    for _, part in ipairs(parts) do tkReleasePart(part) end
    tkSetStatus("Released all held parts")
end

local function tkGrabLook()
    local part = tkGetLookPart()
    if not part then tkSetStatus("Aim at a loose part first"); return end
    if part.Anchored then tkSetStatus("That part is anchored"); return end
    if tkHeldObjects[part] then tkSetStatus("That part is already held"); return end
    if #tkHeldOrder >= 4 then tkSetStatus("Hold limit: 4 parts"); return end
    local mass = part.AssemblyMass
    if not mass or mass <= 0 or mass == math.huge then
        tkSetStatus("This assembly cannot be moved safely")
        return
    end
    local cameraNow = workspace.CurrentCamera
    if not cameraNow then return end
    local distance = math.clamp((part.Position - cameraNow.CFrame.Position).Magnitude, 6, 40)
    local target = Instance.new("Part")
    target.Name = "Stringray_TK_LocalTarget"
    target.Size = Vector3.new(0.2, 0.2, 0.2)
    target.Transparency = 1
    target.Anchored = true
    target.CanCollide = false
    target.CanTouch = false
    target.CanQuery = false
    target.CastShadow = false
    target.Parent = workspace
    local partAttachment = Instance.new("Attachment")
    partAttachment.Name = "Stringray_TK_PartAttachment"
    partAttachment.Parent = part
    local targetAttachment = Instance.new("Attachment")
    targetAttachment.Name = "Stringray_TK_TargetAttachment"
    targetAttachment.Parent = target
    local align = Instance.new("AlignPosition")
    align.Name = "Stringray_TK_AlignPosition"
    align.Mode = Enum.PositionAlignmentMode.TwoAttachment
    align.Attachment0 = partAttachment
    align.Attachment1 = targetAttachment
    align.ApplyAtCenterOfMass = true
    align.MaxForce = math.clamp(mass * 5000, 2500, 50000)
    align.MaxVelocity = 70
    align.Responsiveness = 18
    align.RigidityEnabled = false
    align.Parent = part
    table.insert(tkHeldOrder, part)
    tkHeldObjects[part] = {
        target = target,
        partAttachment = partAttachment,
        targetAttachment = targetAttachment,
        align = align,
        distance = distance,
        slot = #tkHeldOrder,
    }
    tkSetStatus("Holding " .. part.Name .. " (local physics only)")
end

local function tkFreezeLook()
    local part = tkGetLookPart()
    if not part then tkSetStatus("Aim at a loose part first"); return end
    if part.Anchored then tkSetStatus("That part is already anchored"); return end
    if tkFrozenParts[part] ~= nil then tkSetStatus("That part is already frozen"); return end
    if tkHeldObjects[part] then tkReleasePart(part) end
    tkFrozenParts[part] = part.Anchored
    local ok = pcall(function() part.Anchored = true end)
    if not ok then tkFrozenParts[part] = nil; tkSetStatus("Freeze was rejected"); return end
    tkSetStatus("Frozen locally: " .. part.Name)
end

local function tkUnfreezeLook()
    local part = tkGetLookPart()
    if not part then tkSetStatus("Aim at a frozen part first"); return end
    local oldAnchored = tkFrozenParts[part]
    if oldAnchored == nil then tkSetStatus("That part was not frozen by Stringray"); return end
    local ok = pcall(function() part.Anchored = oldAnchored end)
    if ok then
        tkFrozenParts[part] = nil
        tkSetStatus("Unfroze locally: " .. part.Name)
    else
        tkSetStatus("Unfreeze was rejected")
    end
end

local function tkDeleteLook()
    local part = tkGetLookPart()
    if not part then tkSetStatus("Aim at a loose part first"); return end
    if part.Anchored and tkFrozenParts[part] == nil then
        tkSetStatus("Only loose parts can be deleted")
        return
    end
    if tkHeldObjects[part] then tkReleasePart(part) end
    tkFrozenParts[part] = nil
    local name = part.Name
    local ok = pcall(function() part:Destroy() end)
    tkSetStatus(ok and ("Deleted locally: " .. name) or "Delete was rejected")
end

local function tkMakeButton(parent, label, iconName, callback, height)
    local button = make("TextButton", {
        Size = UDim2.new(1, 0, 0, height or 36),
        BackgroundColor3 = CONFIG.PANEL2,
        Text = "",
        AutoButtonColor = false,
        BorderSizePixel = 0,
        ZIndex = 31,
    }, parent)
    corner(button, 8)
    local badge = make("Frame", {
        Position = UDim2.fromOffset(5, 4),
        Size = UDim2.fromOffset(28, 28),
        BackgroundColor3 = Color3.fromRGB(83, 34, 44),
        BorderSizePixel = 0,
        ZIndex = 32,
    }, button)
    corner(badge, 14)
    drawGraphicIcon(badge, iconName, Color3.fromRGB(255, 190, 194), 20)
    make("TextLabel", {
        Position = UDim2.fromOffset(40, 0),
        Size = UDim2.new(1, -46, 1, 0),
        BackgroundTransparency = 1,
        Text = label,
        TextColor3 = CONFIG.TEXT,
        TextSize = 11,
        TextXAlignment = Enum.TextXAlignment.Left,
        Font = Enum.Font.GothamMedium,
        ZIndex = 32,
    }, button)
    track(button.Activated:Connect(function()
        legacyState.fhSoundEvent("Button")
        callback()
    end))
    return button
end

-- Telekinesis is opened by a compact launcher beside the mobile jump pad.
-- The launcher follows jump-pad visibility; the action panel floats over the game.
tkPanel = make("Frame", {
    Name = "StringrayTelekinesisPanel",
    Position = UDim2.new(1, -252, 0.5, -173),
    Size = UDim2.fromOffset(240, 346),
    BackgroundColor3 = CONFIG.PANEL,
    BorderSizePixel = 0,
    Visible = false,
    ZIndex = 30,
}, gui)
corner(tkPanel, 12)
local tkLauncher = make("TextButton", {
    Name = "StringrayTelekinesisToggle",
    Position = UDim2.new(1,
        legacyState.jumpButtonPosition.X.Offset - 56,
        legacyState.jumpButtonPosition.Y.Scale,
        legacyState.jumpButtonPosition.Y.Offset + (legacyState.jumpButtonSize - 48) / 2),
    Size = UDim2.fromOffset(48, 48),
    BackgroundColor3 = CONFIG.PANEL,
    BackgroundTransparency = 0.05,
    BorderSizePixel = 0,
    Text = "TK",
    TextColor3 = CONFIG.TEXT,
    TextSize = 15,
    Font = Enum.Font.GothamBold,
    AutoButtonColor = true,
    Visible = legacyState.jumpPad.Visible,
    ZIndex = 40,
}, gui)
corner(tkLauncher, 12)
track(tkLauncher.Activated:Connect(function()
    tkPanel.Visible = not tkPanel.Visible
    tkLauncher.Text = tkPanel.Visible and "×" or "TK"
    legacyState.fhSoundEvent("Button")
end))
track(legacyState.jumpPad:GetPropertyChangedSignal("Visible"):Connect(function()
    tkLauncher.Visible = legacyState.jumpPad.Visible
    if not tkLauncher.Visible then
        tkPanel.Visible = false
        tkLauncher.Text = "TK"
    end
end))
make("UIPadding", {
    PaddingTop = UDim.new(0, 7),
    PaddingBottom = UDim.new(0, 7),
    PaddingLeft = UDim.new(0, 7),
    PaddingRight = UDim.new(0, 7),
}, tkPanel)
local tkLayout = make("UIListLayout", {
    SortOrder = Enum.SortOrder.LayoutOrder,
    Padding = UDim.new(0, 4),
}, tkPanel)
local tkHeader = make("TextLabel", {
    Size = UDim2.new(1, 0, 0, 22),
    BackgroundTransparency = 1,
    Text = "TELEKINESIS • LOCAL ONLY",
    TextColor3 = CONFIG.TEXT,
    TextSize = 11,
    TextXAlignment = Enum.TextXAlignment.Left,
    Font = Enum.Font.GothamBold,
    ZIndex = 31,
    Active = true,
    LayoutOrder = 1,
}, tkPanel)
tkMoveButton = tkMakeButton(tkPanel, "MOVE: OFF", "move", function()
    tkPanelMoveEnabled = not tkPanelMoveEnabled
    tkMoveButton:FindFirstChildWhichIsA("TextLabel").Text = tkPanelMoveEnabled and "MOVE: ON" or "MOVE: OFF"
    tkSetStatus(tkPanelMoveEnabled and "Drag the panel by its title" or "Panel movement locked")
end, 32)
tkMoveButton.LayoutOrder = 2

tkMakeButton(tkPanel, "Grab Look", "crosshair", tkGrabLook).LayoutOrder = 3
tkMakeButton(tkPanel, "Drop", "stop", function()
    local part = tkHeldOrder[1]
    if part then tkReleasePart(part); tkSetStatus("Dropped " .. part.Name) else tkSetStatus("Nothing is held") end
end).LayoutOrder = 4
tkMakeButton(tkPanel, "Drop All", "clear", tkDropAll).LayoutOrder = 5
tkMakeButton(tkPanel, "Freeze Look", "shield", tkFreezeLook).LayoutOrder = 6
tkMakeButton(tkPanel, "Unfreeze Look", "reset", tkUnfreezeLook).LayoutOrder = 7
tkMakeButton(tkPanel, "Delete Look", "close", tkDeleteLook).LayoutOrder = 8

tkStatusLabel = make("TextLabel", {
    Size = UDim2.new(1, 0, 0, 28),
    BackgroundTransparency = 1,
    Text = "Aim at a loose part, then choose an action.",
    TextColor3 = CONFIG.MUTED,
    TextSize = 10,
    TextWrapped = true,
    TextXAlignment = Enum.TextXAlignment.Left,
    Font = Enum.Font.Gotham,
    ZIndex = 31,
    LayoutOrder = 9,
}, tkPanel)


track(tkHeader.InputBegan:Connect(function(input)
    if not tkPanelMoveEnabled then return end
    if input.UserInputType == Enum.UserInputType.Touch or input.UserInputType == Enum.UserInputType.MouseButton1 then
        tkDragInput = input
        tkDragStart = input.Position
        tkPanelStart = tkPanel.Position
    end
end))
track(UserInputService.InputChanged:Connect(function(input)
    if not tkDragInput then return end
    local matchingMouse = tkDragInput.UserInputType == Enum.UserInputType.MouseButton1 and input.UserInputType == Enum.UserInputType.MouseMovement
    if input == tkDragInput or matchingMouse then
        local delta = input.Position - tkDragStart
        tkPanel.Position = UDim2.new(tkPanelStart.X.Scale, tkPanelStart.X.Offset + delta.X,
            tkPanelStart.Y.Scale, tkPanelStart.Y.Offset + delta.Y)
    end
end))
track(UserInputService.InputEnded:Connect(function(input)
    local matchingMouse = tkDragInput and tkDragInput.UserInputType == Enum.UserInputType.MouseButton1 and input.UserInputType == Enum.UserInputType.MouseButton1
    if tkDragInput and (input == tkDragInput or matchingMouse) then
        tkDragInput, tkDragStart, tkPanelStart = nil, nil, nil
    end
end))

track(RunService.RenderStepped:Connect(function()
    if next(tkHeldObjects) == nil then return end
    local cameraNow = workspace.CurrentCamera
    if not cameraNow then tkDropAll(); return end
    local heldParts = {}
    for part in pairs(tkHeldObjects) do table.insert(heldParts, part) end
    for _, part in ipairs(heldParts) do
        local record = tkHeldObjects[part]
        if not record or not part.Parent or part.Anchored then
            tkReleasePart(part)
        else
            local sideOffset = (record.slot - (#tkHeldOrder + 1) / 2) * 2.2
            local targetPosition = cameraNow.CFrame.Position
                + cameraNow.CFrame.LookVector * record.distance
                + cameraNow.CFrame.RightVector * sideOffset
            record.target.Position = targetPosition
        end
    end
end))

track(LocalPlayer.CharacterAdded:Connect(function()
    tkDropAll()
end))

tkCleanup = function()
    tkDropAll()
    for part, oldAnchored in pairs(tkFrozenParts) do
        if part and part.Parent then pcall(function() part.Anchored = oldAnchored end) end
        tkFrozenParts[part] = nil
    end
    if tkPanel then tkPanel:Destroy(); tkPanel = nil end
    if tkLauncher then tkLauncher:Destroy(); tkLauncher = nil end
end

-- FireHazard Candidate 10.14: Uni-inspired mobile Build Mode.
-- All edits are client-side. No network-ownership or server-authority bypasses.
local buildModeOpen = false
local buildPanelMove = false
local buildDragEnabled = false
local buildSnapEnabled = false
local buildAxis = "X"
local buildTransform = "Move"
local buildSelectedPart = nil
local buildSelectionBox = nil
local buildUndoStack, buildRedoStack = {}, {}
local buildMaxHistory = 40
local buildLastTouch = nil
local buildFastCamera = false
local buildPanel, buildScroll, buildStatus, buildModeButton, buildMoveButton
local buildGuiConnections = {}

local function buildRemember(part)
    if not part or not part:IsA("BasePart") then return end
    table.insert(buildUndoStack, {
        part = part,
        parent = part.Parent,
        cframe = part.CFrame,
        size = part.Size,
        color = part.Color,
        material = part.Material,
        transparency = part.LocalTransparencyModifier,
        anchored = part.Anchored,
    })
    while #buildUndoStack > buildMaxHistory do table.remove(buildUndoStack, 1) end
    table.clear(buildRedoStack)
end

local function buildApplySnapshot(snapshot)
    local part = snapshot and snapshot.part
    if not part then return end
    pcall(function()
        if part.Parent ~= snapshot.parent then part.Parent = snapshot.parent end
        part.CFrame = snapshot.cframe
        part.Size = snapshot.size
        part.Color = snapshot.color
        part.Material = snapshot.material
        part.LocalTransparencyModifier = snapshot.transparency
        part.Anchored = snapshot.anchored
    end)
end

local function buildSetStatus(message)
    if buildStatus then buildStatus.Text = message end
end

local function buildSelect(part)
    if buildSelectionBox then pcall(function() buildSelectionBox:Destroy() end) end
    buildSelectionBox = nil
    buildSelectedPart = part
    if part and part.Parent and part:IsA("BasePart") then
        buildSelectionBox = Instance.new("SelectionBox")
        buildSelectionBox.Name = "FireHazardBuildSelection"
        buildSelectionBox.Adornee = part
        buildSelectionBox.Color3 = CONFIG.THEME
        buildSelectionBox.LineThickness = 0.045
        buildSelectionBox.SurfaceTransparency = 1
        buildSelectionBox.Parent = workspace
        buildSetStatus("Selected: " .. part.Name)
    else
        buildSetStatus("No part selected")
    end
end

local function buildIsCharacterPart(part)
    local model = part and part:FindFirstAncestorOfClass("Model")
    return model ~= nil and model:FindFirstChildOfClass("Humanoid") ~= nil
end

local function buildRaycast(screenPosition, ignorePart)
    local camera = workspace.CurrentCamera
    if not camera then return nil end
    local ray = camera:ScreenPointToRay(screenPosition.X, screenPosition.Y)
    local params = RaycastParams.new()
    params.FilterType = Enum.RaycastFilterType.Exclude
    local excluded = {}
    local character = LocalPlayer.Character
    if character then table.insert(excluded, character) end
    if ignorePart then table.insert(excluded, ignorePart) end
    params.FilterDescendantsInstances = excluded
    params.IgnoreWater = true
    return workspace:Raycast(ray.Origin, ray.Direction * 1200, params)
end

local function buildUiAtPosition(x, y)
    local ok, objects = pcall(function()
        return game:GetService("GuiService"):GetGuiObjectsAtPosition(x, y)
    end)
    if not ok then return false end
    for _, object in ipairs(objects) do
        if object.Visible and object:IsDescendantOf(gui) then return true end
    end
    return false
end

local function buildFocus()
    local part = buildSelectedPart
    local camera = workspace.CurrentCamera
    if not part or not part.Parent or not camera then
        buildSetStatus("Select a part first")
        return
    end
    local distance = math.max(8, part.Size.Magnitude * 1.8)
    camera.CFrame = CFrame.lookAt(part.Position + Vector3.new(distance, distance * 0.55, distance), part.Position)
end

local function buildUndo()
    local snapshot = table.remove(buildUndoStack)
    if not snapshot then buildSetStatus("Nothing to undo"); return end
    local part = snapshot.part
    if part then
        table.insert(buildRedoStack, {
            part = part, parent = part.Parent, cframe = part.CFrame, size = part.Size,
            color = part.Color, material = part.Material,
            transparency = part.LocalTransparencyModifier, anchored = part.Anchored,
        })
    end
    buildApplySnapshot(snapshot)
    buildSetStatus("Undo")
end

local function buildRedo()
    local snapshot = table.remove(buildRedoStack)
    if not snapshot then buildSetStatus("Nothing to redo"); return end
    local part = snapshot.part
    if part then
        table.insert(buildUndoStack, {
            part = part, parent = part.Parent, cframe = part.CFrame, size = part.Size,
            color = part.Color, material = part.Material,
            transparency = part.LocalTransparencyModifier, anchored = part.Anchored,
        })
    end
    buildApplySnapshot(snapshot)
    buildSetStatus("Redo")
end

local function buildNudge(direction)
    local part = buildSelectedPart
    if not part or not part.Parent then buildSetStatus("Select a part first"); return end
    buildRemember(part)
    local step = buildSnapEnabled and 1 or 0.25
    local vector = Vector3.zero
    if buildAxis == "X" then vector = Vector3.new(step * direction, 0, 0)
    elseif buildAxis == "Y" then vector = Vector3.new(0, step * direction, 0)
    else vector = Vector3.new(0, 0, step * direction) end
    if buildTransform == "Move" then
        part.CFrame = CFrame.new(part.Position + vector) * (part.CFrame - part.Position)
    elseif buildTransform == "Rotate" then
        local angle = math.rad(buildSnapEnabled and 15 or 5) * direction
        local rotation = buildAxis == "X" and CFrame.Angles(angle, 0, 0)
            or buildAxis == "Y" and CFrame.Angles(0, angle, 0)
            or CFrame.Angles(0, 0, angle)
        part.CFrame = CFrame.new(part.Position) * rotation * (part.CFrame - part.Position)
    else
        local delta = (buildSnapEnabled and 0.25 or 0.1) * direction
        local size = part.Size
        if buildAxis == "X" then size = Vector3.new(math.max(0.2, size.X + delta), size.Y, size.Z)
        elseif buildAxis == "Y" then size = Vector3.new(size.X, math.max(0.2, size.Y + delta), size.Z)
        else size = Vector3.new(size.X, size.Y, math.max(0.2, size.Z + delta)) end
        part.Size = size
    end
    buildSetStatus(buildTransform .. " " .. buildAxis .. (direction > 0 and " +" or " -"))
end

local function buildCopy()
    local part = buildSelectedPart
    if not part or not part.Parent then buildSetStatus("Select a part first"); return end
    local ok, clone = pcall(function() return part:Clone() end)
    if not ok or not clone or not clone:IsA("BasePart") then buildSetStatus("This part cannot be copied"); return end
    for _, child in ipairs(clone:GetChildren()) do
        child:Destroy()
    end
    clone.Name = part.Name .. "_LocalCopy"
    clone.CFrame = part.CFrame * CFrame.new(2, 0, 0)
    clone.Parent = workspace
    buildSelect(clone)
    buildSetStatus("Local copy created")
end

local function buildDelete()
    local part = buildSelectedPart
    if not part or not part.Parent then buildSetStatus("Select a part first"); return end
    buildRemember(part)
    buildSelect(nil)
    pcall(function() part.Parent = nil end)
    buildSetStatus("Deleted locally (server may restore it)")
end

local function buildLock()
    local part = buildSelectedPart
    if not part or not part.Parent then buildSetStatus("Select a part first"); return end
    buildRemember(part)
    part.Anchored = not part.Anchored
    buildSetStatus(part.Anchored and "Locked locally" or "Unlocked locally")
end

local function buildHide()
    local part = buildSelectedPart
    if not part or not part.Parent then buildSetStatus("Select a part first"); return end
    buildRemember(part)
    part.LocalTransparencyModifier = part.LocalTransparencyModifier > 0.5 and 0 or 1
    buildSetStatus(part.LocalTransparencyModifier > 0.5 and "Hidden locally" or "Visible locally")
end

local function buildPaint()
    local part = buildSelectedPart
    if not part or not part.Parent then buildSetStatus("Select a part first"); return end
    buildRemember(part)
    local palette = {
        Color3.fromRGB(235, 48, 58), Color3.fromRGB(45, 145, 255),
        Color3.fromRGB(65, 205, 125), Color3.fromRGB(255, 195, 55),
        Color3.fromRGB(175, 100, 235), Color3.fromRGB(235, 235, 240),
    }
    local index = (part:GetAttribute("FireHazardPaletteIndex") or 0) % #palette + 1
    part:SetAttribute("FireHazardPaletteIndex", index)
    part.Color = palette[index]
    buildSetStatus("Color changed locally")
end

local function buildMaterial()
    local part = buildSelectedPart
    if not part or not part.Parent then buildSetStatus("Select a part first"); return end
    buildRemember(part)
    local palette = {Enum.Material.SmoothPlastic, Enum.Material.Neon, Enum.Material.Metal, Enum.Material.Wood, Enum.Material.Glass}
    local index = (part:GetAttribute("FireHazardMaterialIndex") or 0) % #palette + 1
    part:SetAttribute("FireHazardMaterialIndex", index)
    part.Material = palette[index]
    buildSetStatus("Material: " .. part.Material.Name)
end

local function buildSpawn(shape)
    local part
    if shape == "Sphere" then
        part = Instance.new("Part")
        part.Shape = Enum.PartType.Ball
    elseif shape == "Cylinder" then
        part = Instance.new("Part")
        part.Shape = Enum.PartType.Cylinder
    elseif shape == "Wedge" then
        part = Instance.new("WedgePart")
    else
        part = Instance.new("Part")
    end
    part.Name = "FireHazard_Local_" .. shape
    part.Size = Vector3.new(3, 3, 3)
    part.Anchored = true
    part.Material = Enum.Material.SmoothPlastic
    part.Color = CONFIG.THEME
    local camera = workspace.CurrentCamera
    local origin = camera and camera.CFrame.Position or Vector3.zero
    local look = camera and camera.CFrame.LookVector or Vector3.new(0, 0, -1)
    part.CFrame = CFrame.new(origin + look * 12)
    part.Parent = workspace
    buildSelect(part)
    buildSetStatus(shape .. " spawned locally")
end

local function buildButton(parent, label, callback, color)
    local button = make("TextButton", {
        Size = UDim2.new(1, -8, 0, 34),
        BackgroundColor3 = color or CONFIG.PANEL2,
        Text = label,
        TextColor3 = CONFIG.TEXT,
        TextSize = 12,
        Font = Enum.Font.GothamSemibold,
        BorderSizePixel = 0,
        AutoButtonColor = true,
    }, parent)
    corner(button, 8)
    track(button.Activated:Connect(callback))
    return button
end

local buildToggleButton = make("TextButton", {
    Name = "FireHazardBuildToggle",
    AnchorPoint = Vector2.new(1, 1),
    Position = UDim2.new(1, -(legacyState.jumpButtonSize * 2 + 28), 1, -22),
    Size = UDim2.fromOffset(58, 42),
    BackgroundColor3 = CONFIG.PANEL,
    Text = "BUILD",
    TextColor3 = CONFIG.TEXT,
    TextSize = 11,
    Font = Enum.Font.GothamBold,
    BorderSizePixel = 0,
    ZIndex = 28,
    AutoButtonColor = true,
}, gui)
corner(buildToggleButton, 10)
stroke(buildToggleButton, CONFIG.THEME, 1.5, 0.1)

buildPanel = make("Frame", {
    Name = "FireHazardBuildPanel",
    AnchorPoint = Vector2.new(1, 1),
    Position = UDim2.new(1, -12, 1, -76),
    Size = UDim2.fromOffset(232, 340),
    BackgroundColor3 = CONFIG.BG,
    BorderSizePixel = 0,
    Visible = false,
    ZIndex = 30,
}, gui)
corner(buildPanel, 12)
stroke(buildPanel, CONFIG.THEME, 1.5, 0.12)

local buildHeader = make("Frame", {
    Size = UDim2.new(1, 0, 0, 38),
    BackgroundColor3 = CONFIG.PANEL,
    BorderSizePixel = 0,
    ZIndex = 31,
}, buildPanel)
corner(buildHeader, 10)
make("TextLabel", {
    Position = UDim2.fromOffset(10, 0),
    Size = UDim2.new(1, -124, 1, 0),
    BackgroundTransparency = 1,
    Text = "BUILD MODE",
    TextColor3 = CONFIG.TEXT,
    TextSize = 13,
    TextXAlignment = Enum.TextXAlignment.Left,
    Font = Enum.Font.GothamBold,
    ZIndex = 32,
}, buildHeader)
buildMoveButton = make("TextButton", {
    Position = UDim2.new(1, -112, 0, 5),
    Size = UDim2.fromOffset(62, 28),
    BackgroundColor3 = CONFIG.PANEL2,
    Text = "MOVE: OFF",
    TextColor3 = CONFIG.TEXT,
    TextSize = 9,
    Font = Enum.Font.GothamBold,
    BorderSizePixel = 0,
    ZIndex = 33,
}, buildHeader)
corner(buildMoveButton, 7)
local buildCloseButton = make("TextButton", {
    Position = UDim2.new(1, -42, 0, 5),
    Size = UDim2.fromOffset(34, 28),
    BackgroundColor3 = Color3.fromRGB(95, 35, 42),
    Text = "X",
    TextColor3 = CONFIG.TEXT,
    TextSize = 12,
    Font = Enum.Font.GothamBold,
    BorderSizePixel = 0,
    ZIndex = 33,
}, buildHeader)
corner(buildCloseButton, 7)

buildScroll = make("ScrollingFrame", {
    Position = UDim2.fromOffset(6, 44),
    Size = UDim2.new(1, -12, 1, -82),
    BackgroundTransparency = 1,
    BorderSizePixel = 0,
    ScrollBarThickness = 4,
    CanvasSize = UDim2.new(0, 0, 0, 0),
    AutomaticCanvasSize = Enum.AutomaticSize.Y,
    ZIndex = 31,
}, buildPanel)
local buildLayout = Instance.new("UIListLayout")
buildLayout.Padding = UDim.new(0, 5)
buildLayout.SortOrder = Enum.SortOrder.LayoutOrder
buildLayout.Parent = buildScroll
buildStatus = make("TextLabel", {
    Position = UDim2.new(0, 8, 1, -32),
    Size = UDim2.new(1, -16, 0, 24),
    BackgroundColor3 = CONFIG.PANEL,
    Text = "Tap a loose part to select it",
    TextColor3 = CONFIG.MUTED,
    TextSize = 10,
    Font = Enum.Font.Gotham,
    TextTruncate = Enum.TextTruncate.AtEnd,
    BorderSizePixel = 0,
    ZIndex = 32,
}, buildPanel)
corner(buildStatus, 7)

buildButton(buildScroll, "FREE CAM  •  Toggle", function()
    if legacyState.cameraFreestyleToggle then
        legacyState.cameraFreestyleToggle.Set(not legacyState.cameraFreestyle, false)
    else
        buildSetStatus("Free Cam control unavailable")
    end
end)
buildButton(buildScroll, "DRAG MODE  •  Toggle", function()
    buildDragEnabled = not buildDragEnabled
    buildSetStatus(buildDragEnabled and "Drag mode on; select and drag" or "Tap parts to select")
end)
buildButton(buildScroll, "TRANSFORM: MOVE  •  Tap to cycle", function()
    local modes = {"Move", "Rotate", "Scale"}
    local index = table.find(modes, buildTransform) or 1
    buildTransform = modes[index % #modes + 1]
    buildSetStatus("Transform: " .. buildTransform)
end)
buildButton(buildScroll, "AXIS: X  •  Tap to cycle", function()
    buildAxis = buildAxis == "X" and "Y" or (buildAxis == "Y" and "Z" or "X")
    buildSetStatus("Axis: " .. buildAxis)
end)
buildButton(buildScroll, "−  APPLY TRANSFORM", function() buildNudge(-1) end)
buildButton(buildScroll, "+  APPLY TRANSFORM", function() buildNudge(1) end)
buildButton(buildScroll, "SNAP: Toggle Free / Grid", function()
    buildSnapEnabled = not buildSnapEnabled
    buildSetStatus(buildSnapEnabled and "Grid snap on" or "Free snap on")
end)
buildButton(buildScroll, "FOCUS SELECTED", buildFocus)
buildButton(buildScroll, "COPY SELECTED  •  Local", buildCopy)
buildButton(buildScroll, "DELETE SELECTED  •  Local", buildDelete, Color3.fromRGB(100, 35, 43))
buildButton(buildScroll, "LOCK / UNLOCK SELECTED", buildLock)
buildButton(buildScroll, "HIDE / SHOW SELECTED", buildHide)
buildButton(buildScroll, "CHANGE COLOR", buildPaint)
buildButton(buildScroll, "CHANGE MATERIAL", buildMaterial)
buildButton(buildScroll, "INSPECT PROPERTIES", function()
    local part = buildSelectedPart
    if not part or not part.Parent then buildSetStatus("Select a part first"); return end
    buildSetStatus(string.format("%s | %.1f × %.1f × %.1f | %s",
        part.Name, part.Size.X, part.Size.Y, part.Size.Z, part.Anchored and "Anchored" or "Unanchored"))
end)
buildButton(buildScroll, "COLLISION: Toggle", function()
    local part = buildSelectedPart
    if not part or not part.Parent then buildSetStatus("Select a part first"); return end
    buildRemember(part)
    part.CanCollide = not part.CanCollide
    buildSetStatus(part.CanCollide and "Collision on locally" or "Collision off locally")
end)
buildButton(buildScroll, "ALIGN TO GRID", function()
    local part = buildSelectedPart
    if not part or not part.Parent then buildSetStatus("Select a part first"); return end
    buildRemember(part)
    local pos = part.Position
    local step = buildSnapEnabled and 1 or 0.25
    local aligned = Vector3.new(
        math.floor(pos.X / step + 0.5) * step,
        math.floor(pos.Y / step + 0.5) * step,
        math.floor(pos.Z / step + 0.5) * step
    )
    part.CFrame = CFrame.new(aligned) * (part.CFrame - pos)
    buildSetStatus("Aligned to grid locally")
end)
buildButton(buildScroll, "SPAWN CUBE", function() buildSpawn("Cube") end)
buildButton(buildScroll, "SPAWN SPHERE", function() buildSpawn("Sphere") end)
buildButton(buildScroll, "SPAWN WEDGE", function() buildSpawn("Wedge") end)
buildButton(buildScroll, "SPAWN CYLINDER", function() buildSpawn("Cylinder") end)
buildButton(buildScroll, "UNDO", buildUndo)
buildButton(buildScroll, "REDO", buildRedo)
buildButton(buildScroll, "FAST CAMERA: Toggle", function()
    buildFastCamera = not buildFastCamera
    flySpeed = buildFastCamera and 110 or 60
    buildSetStatus(buildFastCamera and "Fast camera speed on" or "Camera speed normal")
end)

track(buildToggleButton.Activated:Connect(function()
    buildModeOpen = not buildModeOpen
    buildPanel.Visible = buildModeOpen
    buildToggleButton.BackgroundColor3 = buildModeOpen and CONFIG.THEME or CONFIG.PANEL
    buildSetStatus(buildModeOpen and "Tap a world part to select" or "Build panel closed")
end))
track(buildCloseButton.Activated:Connect(function()
    buildModeOpen = false
    buildPanel.Visible = false
    buildToggleButton.BackgroundColor3 = CONFIG.PANEL
end))
track(buildMoveButton.Activated:Connect(function()
    buildPanelMove = not buildPanelMove
    buildMoveButton.Text = buildPanelMove and "MOVE: ON" or "MOVE: OFF"
    buildMoveButton.BackgroundColor3 = buildPanelMove and CONFIG.THEME or CONFIG.PANEL2
    buildSetStatus(buildPanelMove and "Drag the BUILD MODE header" or "Panel position locked")
end))

local buildPanelDragInput, buildPanelDragStart, buildPanelStartPos
track(buildHeader.InputBegan:Connect(function(input)
    if not buildPanelMove then return end
    if input.UserInputType == Enum.UserInputType.Touch or input.UserInputType == Enum.UserInputType.MouseButton1 then
        buildPanelDragInput = input
        buildPanelDragStart = input.Position
        buildPanelStartPos = buildPanel.Position
    end
end))
track(UserInputService.InputChanged:Connect(function(input)
    local isMouseMove = buildPanelDragInput and buildPanelDragInput.UserInputType == Enum.UserInputType.MouseButton1
        and input.UserInputType == Enum.UserInputType.MouseMovement
    if buildPanelDragInput and (input == buildPanelDragInput or isMouseMove) then
        local delta = input.Position - buildPanelDragStart
        buildPanel.Position = UDim2.new(
            buildPanelStartPos.X.Scale, buildPanelStartPos.X.Offset + delta.X,
            buildPanelStartPos.Y.Scale, buildPanelStartPos.Y.Offset + delta.Y
        )
    end
    if buildLastTouch and buildDragEnabled and buildSelectedPart and input == buildLastTouch then
        local hit = buildRaycast(input.Position, buildSelectedPart)
        if hit then
            buildSelectedPart.CFrame = CFrame.new(hit.Position + hit.Normal * (buildSelectedPart.Size.Y * 0.5))
        end
    end
end))
track(UserInputService.InputEnded:Connect(function(input)
    if buildPanelDragInput and (input == buildPanelDragInput
        or (buildPanelDragInput.UserInputType == Enum.UserInputType.MouseButton1 and input.UserInputType == Enum.UserInputType.MouseButton1)) then
        buildPanelDragInput = nil
    end
    if buildLastTouch and (input == buildLastTouch
        or (buildLastTouch.UserInputType == Enum.UserInputType.MouseButton1 and input.UserInputType == Enum.UserInputType.MouseButton1)) then
        buildLastTouch = nil
    end
end))
track(UserInputService.InputBegan:Connect(function(input, gameProcessed)
    if not buildModeOpen or gameProcessed then return end
    if input.UserInputType ~= Enum.UserInputType.Touch and input.UserInputType ~= Enum.UserInputType.MouseButton1 then return end
    if buildUiAtPosition(input.Position.X, input.Position.Y) then return end
    local result = buildRaycast(input.Position, nil)
    local part = result and result.Instance
    if part and part:IsA("BasePart") and not buildIsCharacterPart(part) then
        buildSelect(part)
        if buildDragEnabled then
            buildRemember(part)
            buildLastTouch = input
        end
    elseif not buildDragEnabled then
        buildSelect(nil)
    end
end))

-- Close the editor selection overlay safely when the panel is hidden.
track(buildCloseButton.Activated:Connect(function()
    buildDragEnabled = false
    buildLastTouch = nil
end))

legacyState.miniHolder = make("Frame", {
    Name = "FireHazardMinimizedBadge",
    AnchorPoint = Vector2.new(0, 0.5),
    Position = UDim2.new(0, 16, 0.5, 0),
    Size = UDim2.fromOffset(76, 76),
    BackgroundTransparency = 1,
    Visible = false,
    ZIndex = 20,
}, gui)

legacyState.flamePixels = {
    {x=31,y=0,w=12,h=10,c=Color3.fromRGB(255,75,25)},
    {x=18,y=7,w=11,h=10,c=Color3.fromRGB(255,125,20)},
    {x=45,y=8,w=11,h=10,c=Color3.fromRGB(255,105,18)},
    {x=8,y=20,w=12,h=11,c=Color3.fromRGB(255,155,25)},
    {x=56,y=21,w=11,h=11,c=Color3.fromRGB(255,125,18)},
    {x=3,y=35,w=12,h=11,c=Color3.fromRGB(255,85,20)},
    {x=61,y=37,w=12,h=11,c=Color3.fromRGB(255,75,20)},
    {x=15,y=55,w=11,h=10,c=Color3.fromRGB(255,145,20)},
    {x=49,y=56,w=11,h=10,c=Color3.fromRGB(255,130,20)},
}
for _, pixel in ipairs(legacyState.flamePixels) do
    make("Frame", {
        Position = UDim2.fromOffset(pixel.x, pixel.y),
        Size = UDim2.fromOffset(pixel.w, pixel.h),
        BackgroundColor3 = pixel.c,
        BorderSizePixel = 0,
        ZIndex = 20,
    }, legacyState.miniHolder)
end

legacyState.miniDisc = make("Frame", {
    Position = UDim2.fromOffset(11, 11),
    Size = UDim2.fromOffset(54, 54),
    BackgroundColor3 = Color3.new(1, 1, 1),
    BorderSizePixel = 0,
    ZIndex = 21,
}, legacyState.miniHolder)
corner(legacyState.miniDisc, 27)
stroke(legacyState.miniDisc, Color3.fromRGB(220, 220, 225), 1, 0.05)

legacyState.fireIcon = make("TextLabel", {
    Position = UDim2.fromOffset(3, 2),
    Size = UDim2.fromOffset(48, 50),
    BackgroundTransparency = 1,
    Text = "🔥",
    TextScaled = true,
    Font = Enum.Font.GothamBold,
    ZIndex = 22,
}, legacyState.miniDisc)

legacyState.mini = make("TextButton", {
    Name = "FireHazardRestore",
    Position = UDim2.fromScale(0, 0),
    Size = UDim2.fromScale(1, 1),
    BackgroundTransparency = 1,
    Text = "",
    AutoButtonColor = false,
    BorderSizePixel = 0,
    ZIndex = 23,
}, legacyState.miniHolder)

legacyState.draggingMain, legacyState.dragStart, legacyState.mainDragStartPos = nil, nil, nil
track(top.InputBegan:Connect(function(input)
    if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
        legacyState.draggingMain = true
        legacyState.dragStart = input.Position
        legacyState.mainDragStartPos = main.Position
    end
end))
track(UserInputService.InputChanged:Connect(function(input)
    if legacyState.draggingMain and (input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch) then
        local delta = input.Position - legacyState.dragStart
        main.Position = UDim2.new(legacyState.mainDragStartPos.X.Scale, legacyState.mainDragStartPos.X.Offset + delta.X, legacyState.mainDragStartPos.Y.Scale, legacyState.mainDragStartPos.Y.Offset + delta.Y)
    end
end))
track(UserInputService.InputEnded:Connect(function(input)
    if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
        legacyState.draggingMain = false
        fitMainToScreen()
    end
end))
legacyState.setMinimized = function(value)
    legacyState.minimized = value
    main.Visible = not value
    legacyState.miniHolder.Visible = value
end
track(minimizeButton.MouseButton1Click:Connect(function() legacyState.setMinimized(true) end))
track(legacyState.mini.MouseButton1Click:Connect(function() legacyState.setMinimized(false) end))
track(RunService.Stepped:Connect(function()
    if destroyed then return end
    local character, humanoid, root = getCharacterParts()
    if not character or not humanoid then return end
    if noclipEnabled then applySavedPartProperty(true, "CanCollide", savedCollide) end
    rememberHumanoid(humanoid)
    if not flyEnabled then
        if legacyState.customWalkSpeed ~= nil and humanoid.WalkSpeed ~= legacyState.customWalkSpeed then
            humanoid.WalkSpeed = legacyState.customWalkSpeed
        end
        if legacyState.customJumpPower ~= nil then
            if humanoid.UseJumpPower ~= true then humanoid.UseJumpPower = true end
            if humanoid.JumpPower ~= legacyState.customJumpPower then humanoid.JumpPower = legacyState.customJumpPower end
        end
    end
end))

track(RunService.Heartbeat:Connect(function(dt)
    if destroyed then return end
    local character, humanoid, root = getCharacterParts()
    if not root then return end

    if selectiveFilterEnabled and os.clock() >= nextCollisionFilterScan then
        nextCollisionFilterScan = os.clock() + 1
        scanSelectiveCollision()
    end

    if loopTeleportEnabled then
        local targetRoot = getTargetRoot()
        if targetRoot then
            local destination = targetRoot.CFrame * CFrame.new(0, 0, 3)
            root.CFrame = destination
            root.AssemblyLinearVelocity = Vector3.zero
        end
    end

    local now = os.clock()

    if partMode ~= "Off" then
        if now >= nextPartScan then
            nextPartScan = now + 1
            local previous = cachedPhysicsParts
            cachedPhysicsParts = scanAutomaticParts(character, root)
            local stillTracked = {}
            for _, part in ipairs(cachedPhysicsParts) do
                stillTracked[part] = true
                if legacyState.partOriginalCollision[part] == nil then
                    local filterOriginal = collisionFilterOriginals[part]
                    if filterOriginal ~= nil then
                        legacyState.partOriginalCollision[part] = filterOriginal
                    else
                        legacyState.partOriginalCollision[part] = part.CanCollide
                    end
                end
            end
            for _, part in ipairs(previous) do
                if not part or not part.Parent or not stillTracked[part] then
                    destroyPartController(part)
                    if part and part.Parent and legacyState.partOriginalCollision[part] ~= nil then
                        pcall(function()
                            part.CanCollide = legacyState.partOriginalCollision[part]
                            part.AssemblyLinearVelocity = Vector3.zero
                            part.AssemblyAngularVelocity = Vector3.zero
                        end)
                    end
                    legacyState.partOriginalCollision[part] = nil
                end
            end
        end
        local anchor = root.Position + Vector3.new(0, partHeightOffset, 0)
        if transferPartsToTarget and partsTarget and partsTarget.Character then
            local targetRoot = partsTarget.Character:FindFirstChild("HumanoidRootPart")
            if targetRoot then anchor = targetRoot.Position end
        end
        partAngle += dt * partSpinSpeed
        local count = #cachedPhysicsParts
        for i, part in ipairs(cachedPhysicsParts) do
            if part and part.Parent then
                local ratio = count > 1 and ((i - 1) / (count - 1)) or 0
                local theta = ((i - 1) / math.max(count, 1) * math.pi * 2) + partAngle
                local offset = Vector3.zero
                if partMode == "Ring" then
                    offset = Vector3.new(math.cos(theta) * partRadius, 1, math.sin(theta) * partRadius)
                elseif partMode == "Sphere" then
                    local phi = math.acos(1 - 2 * ((i - 0.5) / math.max(count, 1)))
                    offset = Vector3.new(math.sin(phi)*math.cos(theta)*partRadius, math.cos(phi)*partRadius+2, math.sin(phi)*math.sin(theta)*partRadius)
                elseif partMode == "Tornado" then
                    local h, r = ratio * partRadius * 1.6, partRadius * (0.25 + ratio)
                    offset = Vector3.new(math.cos(theta*3)*r, h, math.sin(theta*3)*r)
                elseif partMode == "Wave" then
                    offset = Vector3.new((ratio-0.5)*partRadius*2, math.sin(ratio*math.pi*4+partAngle*2)*partRadius*0.4+3, partRadius*0.6)
                elseif partMode == "Float" then
                    local a = i * 1.7
                    offset = Vector3.new(math.cos(a+partAngle*0.2)*partRadius*0.9, 4+math.sin(partAngle*0.8+a)*3, math.sin(a*1.3+partAngle*0.2)*partRadius*0.9)
                elseif partMode == "DNA" then
                    local pair = math.floor((i-1)/2)
                    local pairRatio = pair / math.max(math.ceil(count/2)-1, 1)
                    local strand = (i%2==0) and math.pi or 0
                    local twist = pairRatio*math.pi*3 + partAngle + strand
                    offset = Vector3.new(math.cos(twist)*partRadius*0.55, (pairRatio-0.5)*partRadius*1.8+4, math.sin(twist)*partRadius*0.55)
                elseif partMode == "Crown" then
                    offset = Vector3.new(math.cos(theta)*partRadius*0.6, 7+math.abs(math.sin(theta*5))*partRadius*0.4, math.sin(theta)*partRadius*0.6)
                elseif partMode == "Blackhole" then
                    local swirl = ratio*math.pi*6 + partAngle*2.5
                    local dist = (1-ratio)*partRadius + 2
                    offset = Vector3.new(math.cos(swirl)*dist, math.sin(swirl*2)*0.8+1, math.sin(swirl)*dist)
                end
                local destination = anchor + offset
                part.CanCollide = false
                createPartController(part)
                local controller = partControllers[part]
                if controller and controller.target and controller.target.Parent then
                    controller.align.Responsiveness = math.clamp(8 + partAttraction * 0.35, 8, 36)
                    controller.align.MaxForce = math.max(50000, part.AssemblyMass * workspace.Gravity * 40)
                    controller.target.CFrame = CFrame.new(destination)
                end
                part.AssemblyAngularVelocity = Vector3.zero
            end
        end
    else
        table.clear(cachedPhysicsParts)
    end
end))

track(UserInputService.InputBegan:Connect(function(input, processed)
    if not legacyState.cameraFreestyle or cameraInputLocked or processed then return end
    if input.UserInputType == Enum.UserInputType.Touch then
        legacyState.cameraFreestyleTouchInput = input
        freestyleLastTouch = input.Position
    end
end))
track(UserInputService.InputChanged:Connect(function(input, processed)
    if not legacyState.cameraFreestyle or cameraInputLocked then return end
    if input.UserInputType == Enum.UserInputType.Touch and input == legacyState.cameraFreestyleTouchInput then
        if processed then
            freestyleLastTouch = input.Position
            return
        end
        if freestyleLastTouch then
            local delta = input.Position - freestyleLastTouch
            freestyleYaw -= delta.X * legacyState.freestyleTouchSensitivity
            freestylePitch = math.clamp(freestylePitch - delta.Y * legacyState.freestyleTouchSensitivity, math.rad(-85), math.rad(85))
        end
        freestyleLastTouch = input.Position
    elseif not processed and input.UserInputType == Enum.UserInputType.MouseMovement and UserInputService:IsMouseButtonPressed(Enum.UserInputType.MouseButton2) then
        freestyleYaw -= input.Delta.X * legacyState.freestyleMouseSensitivity
        freestylePitch = math.clamp(freestylePitch - input.Delta.Y * legacyState.freestyleMouseSensitivity, math.rad(-85), math.rad(85))
    end
end))
track(UserInputService.InputEnded:Connect(function(input)
    if input == legacyState.cameraFreestyleTouchInput then
        legacyState.cameraFreestyleTouchInput = nil
        freestyleLastTouch = nil
    end
end))

track(RunService.RenderStepped:Connect(function(dt)
    if destroyed then return end
    local now = os.clock()
    local elapsed = math.max(now - lastFrame, 1/240)
    fps = math.floor(1 / elapsed + 0.5)
    lastFrame = now
    if legacyState.fpsEnabled then fpsLabel.Text = "FPS: " .. tostring(fps) end

    local character, humanoid, root = getCharacterParts()
    if humanoid and playerMovementLocked then
        humanoid:Move(Vector3.zero, true)
    elseif humanoid and legacyState.customControlsEnabled then
        humanoid:Move(legacyState.customMoveVector, true)
    end
    if legacyState.jumpRequested and humanoid then
        if playerMovementLocked then
            legacyState.jumpRequested = false
        else
            humanoid.Jump = true
            if humanoid.UseJumpPower and humanoid.JumpPower <= 0 and root then
                root.AssemblyLinearVelocity = Vector3.new(root.AssemblyLinearVelocity.X, 50, root.AssemblyLinearVelocity.Z)
            end
            legacyState.jumpRequested = false
        end
    end
    if legacyState.positionEnabled and root then
        local p = root.Position
        positionLabel.Text = string.format("XYZ: %.0f, %.0f, %.0f", p.X, p.Y, p.Z)
    end

    Camera = workspace.CurrentCamera or Camera
    if Camera then
        local baseCFrame = Camera.CFrame
        if legacyState.cameraFreestyle and freestylePosition then
            -- Touch-drag look input; movement follows the on-screen Roblox thumbstick.
            local moveVec = cameraInputLocked and Vector3.zero or cameraPadMove
            if not cameraInputLocked and moveVec.Magnitude == 0 and controlModule then
                local ok, value = pcall(function() return controlModule:GetMoveVector() end)
                if ok and typeof(value) == "Vector3" then moveVec = value end
            end
            local yawCF = CFrame.Angles(0, freestyleYaw, 0)
            local forward = yawCF.LookVector
            local right = yawCF.RightVector
            local vertical = cameraInputLocked and 0 or cameraPadVertical
            if not cameraInputLocked and UserInputService:IsKeyDown(Enum.KeyCode.Space) then vertical += 1 end
            if not cameraInputLocked and UserInputService:IsKeyDown(Enum.KeyCode.LeftControl) then vertical -= 1 end
            local direction = (forward * -moveVec.Z) + (right * moveVec.X) + Vector3.new(0, vertical, 0)
            local previousFreestylePosition = freestylePosition
            local movementDelta = Vector3.zero
            if direction.Magnitude > 0 then
                movementDelta = direction.Unit * math.min(90, math.max(8, flySpeed)) * dt
                freestylePosition += movementDelta
            end
            local followRoot = cameraFollowTarget and selectedTarget and selectedTarget.Character and selectedTarget.Character:FindFirstChild("HumanoidRootPart")
            if followRoot then
                cameraFollowOffset += movementDelta
                freestylePosition = followRoot.Position + cameraFollowOffset
            end
            if not legacyState.cameraPhaseThrough and previousFreestylePosition then
                local travel = freestylePosition - previousFreestylePosition
                if travel.Magnitude > 0.001 then
                    local filter = {}
                    if character then table.insert(filter, character) end
                    if followRoot and followRoot.Parent then table.insert(filter, followRoot.Parent) end
                    local params = legacyState.cameraRaycastParams
                    params.FilterType = Enum.RaycastFilterType.Exclude
                    params.FilterDescendantsInstances = filter
                    local rayOk, hit = pcall(function()
                        return workspace:Raycast(previousFreestylePosition, travel, params)
                    end)
                    if rayOk and hit then
                        freestylePosition = hit.Position + hit.Normal * 0.35
                        if followRoot then cameraFollowOffset = freestylePosition - followRoot.Position end
                    end
                end
            end
            local lookCF
            if followRoot then
                lookCF = CFrame.lookAt(freestylePosition, followRoot.Position + Vector3.new(0, 2, 0))
            else
                lookCF = CFrame.new(freestylePosition) * CFrame.Angles(0, freestyleYaw, 0) * CFrame.Angles(freestylePitch, 0, 0)
            end
            baseCFrame = lookCF
        elseif legacyState.cameraOrbit and root then
            orbitAngle += dt * 0.7
            local focus = root.Position + Vector3.new(0, 2, 0)
            local offset = Vector3.new(math.cos(orbitAngle) * 9, 3.5, math.sin(orbitAngle) * 9)
            baseCFrame = CFrame.lookAt(focus + offset, focus)
        end
        if legacyState.screenShake then
            shakeTime += dt
            baseCFrame = baseCFrame * CFrame.new(math.sin(shakeTime * 28) * 0.08, math.cos(shakeTime * 24) * 0.08, 0)
        end
        if legacyState.randomRoll then
            baseCFrame = baseCFrame * CFrame.Angles(0, 0, math.sin(now * 2.2) * math.rad(2))
        end
        if legacyState.cameraFreestyle or legacyState.cameraOrbit or legacyState.screenShake or legacyState.randomRoll then
            if legacyState.cameraAntiJitter then
                smoothedCameraCFrame = smoothedCameraCFrame or Camera.CFrame
                smoothedCameraCFrame = smoothedCameraCFrame:Lerp(baseCFrame, math.clamp(dt * 12, 0.08, 1))
                Camera.CFrame = smoothedCameraCFrame
            else
                Camera.CFrame = baseCFrame
                smoothedCameraCFrame = baseCFrame
            end
        elseif legacyState.cameraAntiJitter and not legacyState.cameraFreestyle then
            -- Stabilize small frame-to-frame camera changes without taking camera ownership.
            smoothedCameraCFrame = Camera.CFrame
        end
        if legacyState.fovPulse and not legacyState.cameraOrbit then
            Camera.FieldOfView = originalFOV + math.sin(now * 1.4) * 2
        elseif not legacyState.cameraOrbit and not legacyState.fovPulse then
            Camera.FieldOfView = Camera.FieldOfView + (originalFOV - Camera.FieldOfView) * math.min(dt * 5, 1)
        end
    end

    if flyEnabled and flyVelocity and flyAlign and root then
        local cam = Camera
        if cam then
            flyAlign.CFrame = cam.CFrame
            local moveVec = Vector3.zero
            if not playerMovementLocked then
                if legacyState.customControlsEnabled then
                    moveVec = legacyState.customMoveVector
                elseif controlModule then
                    local ok, value = pcall(function() return controlModule:GetMoveVector() end)
                    if ok and typeof(value) == "Vector3" then moveVec = value end
                end
            end
            local worldDir = (cam.CFrame.LookVector * -moveVec.Z) + (cam.CFrame.RightVector * moveVec.X)
            local vertical = 0
            if not playerMovementLocked then
                if UserInputService:IsKeyDown(Enum.KeyCode.Space) then vertical += 1 end
                if UserInputService:IsKeyDown(Enum.KeyCode.LeftControl) or flyDownHeld then vertical -= 1 end
                if flyUpHeld then vertical += 1 end
            end
            worldDir += Vector3.new(0, vertical, 0)
            flyVelocity.VectorVelocity = (worldDir.Magnitude > 0 and worldDir.Unit or Vector3.zero) * flySpeed
        end
    end

    if legacyState.tiltEnabled and root and (not flyEnabled or legacyState.tiltOverrideEnabled) then
        updateTilt()
    elseif legacyState.tiltJoint then
        restoreTiltJoint()
    end

    if legacyState.emoteOverrideEnabled and legacyState.activeEmoteId and os.clock() >= (legacyState.emoteRetryAt or 0) then
        local trackNow = legacyState.activeEmoteTrack
        local playing = false
        if trackNow then pcall(function() playing = trackNow.IsPlaying end) end
        if not playing then
            local retryId = legacyState.activeEmoteId
            legacyState.emoteRetryAt = os.clock() + 0.65
            if not playRobloxEmote(retryId, true) then
                legacyState.emoteOverrideEnabled = false
                if legacyState.emoteOverrideToggle then legacyState.emoteOverrideToggle.Set(false, true) end
                notify("Emote Override stopped: this emote could not be restarted")
            end
        end
    end

    if legacyState.nearbyHighlightEnabled and root then
        for _, obj in ipairs(workspace:GetPartBoundsInRadius(root.Position, 55)) do
            if obj:IsA("BasePart") and not obj:IsDescendantOf(character) and not highlights[obj] then
                local h = Instance.new("Highlight")
                h.Name = "FireHazardLocalHighlight"
                h.Adornee = obj
                h.FillColor = CONFIG.THEME
                h.OutlineColor = Color3.fromRGB(255, 210, 210)
                h.FillTransparency = 0.85
                h.OutlineTransparency = 0.1
                h.DepthMode = Enum.HighlightDepthMode.Occluded
                h.Parent = workspace
                highlights[obj] = h
            end
        end
        for part, h in pairs(highlights) do
            if not part.Parent or (part.Position - root.Position).Magnitude > 65 then
                if h and h.Parent then h:Destroy() end
                highlights[part] = nil
            end
        end
    end
    if legacyState.formationEnabled then updatePreview(root) elseif legacyState.previewFolder then clearPreview() end
end))

track(UserInputService.InputBegan:Connect(function(input, processed)
    if processed then return end
    if input.KeyCode == Enum.KeyCode.RightShift then
        if legacyState.minimized then legacyState.setMinimized(false) else main.Visible = not main.Visible end
    end
end))
track(UserInputService.TouchStarted:Connect(function(touch)
    legacyState.activeTouches[touch] = true
    local count = 0
    for _ in pairs(legacyState.activeTouches) do count += 1 end
    if count >= 3 and not destroyed then
        main.Visible = true
        legacyState.setMinimized(false)
    end
end))
track(UserInputService.TouchEnded:Connect(function(touch)
    legacyState.activeTouches[touch] = nil
end))
legacyState.cleanup = function()
    if destroyed then return end
    destroyed = true
    pcall(tkCleanup)
    flyEnabled = false
    flyUpHeld, flyDownHeld = false, false
    legacyState.flyUpInput, legacyState.flyDownInput = nil, nil
    playerMovementLocked = false
    legacyState.customControlsEnabled = false
    legacyState.destroyCustomMobileControls()
    if playerModuleControls then pcall(function() playerModuleControls:Enable() end) end
    if legacyState.restoreNativeTouchGui then pcall(function() legacyState.restoreNativeTouchGui() end) end
    legacyState.resetCameraSettings(true)
    spinAutoFlyOwned = false
    loopTeleportEnabled, spinFlingEnabled, walkFlingEnabled = false, false, false
    stopPartsPhysics()
    cleanupFly()
    stopActiveEmote()
    for joint, base in pairs(legacyState.poseOriginalC0 or {}) do
        if joint and joint.Parent then pcall(function() joint.C0 = base end) end
    end
    if legacyState.poseOriginalC0 then table.clear(legacyState.poseOriginalC0) end
    setNoclip(false)
    setSelectiveFilter(false)
    wallPickMode = false
    table.clear(manualWallParts)
    clearPlayerHighlights()
    clearPreview()
    for _, conn in ipairs(emoteConnections) do pcall(function() conn:Disconnect() end) end
    table.clear(emoteConnections)
    if characterControlRestoreConnection then pcall(function() characterControlRestoreConnection:Disconnect() end); characterControlRestoreConnection=nil end
    if legacyState.characterDiedConnection then
        pcall(function() legacyState.characterDiedConnection:Disconnect() end)
        legacyState.characterDiedConnection = nil
    end
    for _, conn in ipairs(connections) do pcall(function() conn:Disconnect() end) end
    table.clear(toggleControls)
    for _, h in pairs(highlights) do pcall(function() h:Destroy() end) end
    table.clear(highlights)
    workspace.Gravity = originalGravity
    local _, humanoid = getCharacterParts()
    if humanoid then
        local old = originalHumanoidSettings[humanoid]
        if old then
            humanoid.WalkSpeed = old.WalkSpeed
            humanoid.JumpPower = old.JumpPower
            humanoid.JumpHeight = old.JumpHeight
            humanoid.UseJumpPower = old.UseJumpPower
            humanoid.PlatformStand = old.PlatformStand
            humanoid.BreakJointsOnDeath = old.BreakJointsOnDeath
        end
        pcall(function() humanoid:SetStateEnabled(Enum.HumanoidStateType.FallingDown, old and old.FallingDownEnabled ~= false) end)
        pcall(function() humanoid:SetStateEnabled(Enum.HumanoidStateType.Ragdoll, old and old.RagdollEnabled ~= false) end)
    end
    for prop, value in pairs(originalLighting) do pcall(function() Lighting[prop] = value end) end
    for obj, old in pairs(particleStates) do
        if obj and obj.Parent then pcall(function() obj.Enabled = old end) end
        particleStates[obj] = nil
    end
    if gui then gui:Destroy() end
end
track(closeButton.MouseButton1Click:Connect(legacyState.cleanup))
track(gui.Destroying:Connect(legacyState.cleanup))
track(Players.PlayerAdded:Connect(function(other)
    track(other.CharacterAdded:Connect(function()
        task.defer(refreshPlayerHighlights)
    end))
    task.defer(refreshPlayerHighlights)
end))
track(Players.PlayerRemoving:Connect(function(other)
    local h = playerHighlights[other]
    if h then h:Destroy() end
    playerHighlights[other] = nil
end))
for _, other in ipairs(Players:GetPlayers()) do
    if other ~= LocalPlayer then
        track(other.CharacterAdded:Connect(function() task.defer(refreshPlayerHighlights) end))
    end
end
track(LocalPlayer.CharacterAdded:Connect(function(character)
    task.wait(0.5)
    stopPartsPhysics()
    restoreTiltJoint()
    for joint, base in pairs(legacyState.poseOriginalC0) do
        if joint and joint.Parent then pcall(function() joint.C0 = base end) end
    end
    table.clear(legacyState.poseOriginalC0)
    legacyState.poseSelectedJoint = nil
    legacyState.posePosition, poseRotation = Vector3.zero, Vector3.zero
    for _, control in pairs(legacyState.posePositionSliders) do control.Set(0, true) end
    for _, control in pairs(legacyState.poseRotationSliders) do control.Set(0, true) end
    if legacyState.poseSelectedLabel then legacyState.poseSelectedLabel.Text = "Selected: none" end
    legacyState.resetCameraSettings(true)
    Camera = workspace.CurrentCamera or Camera
    local humanoid = character:FindFirstChildOfClass("Humanoid")
    if humanoid then
        rememberHumanoid(humanoid)
        if legacyState.characterDiedConnection then
            pcall(function() legacyState.characterDiedConnection:Disconnect() end)
        end
        legacyState.characterDiedConnection = humanoid.Died:Connect(function()
            stopPartsPhysics()
            legacyState.resetCameraSettings(true)
            Camera = workspace.CurrentCamera or Camera
            if Camera then Camera.CameraType = Enum.CameraType.Custom end
        end)
        if Camera then
            originalCameraType = Enum.CameraType.Custom
            originalCameraSubject = humanoid
            Camera.CameraType = Enum.CameraType.Custom
            Camera.CameraSubject = humanoid
        end
        if legacyState.customWalkSpeed ~= nil then humanoid.WalkSpeed = legacyState.customWalkSpeed end
        if legacyState.customJumpPower ~= nil then
            humanoid.UseJumpPower = true
            humanoid.JumpPower = legacyState.customJumpPower
        end
    end
    table.clear(savedCollide)
    if noclipEnabled then setNoclip(true) end
    if flyEnabled then setFly(true) end
    if legacyState.playerEspEnabled then refreshPlayerHighlights() end
end))


-- FireHazard Assets: session-only browser, metadata lookup and sound assignment.
do
    local page=tabPages.Assets
    local state={id=nil, kind=nil, favorites={}, recent={}, assignments={}, connections={}, preview=nil}
    local events={"Button","Toggle","Tab","Slider","Dropdown","Notification","Error"}
    local storage="FireHazard_Assets.json"
    if type(readfile)=="function" then
        local ok,data=pcall(function() return HttpService:JSONDecode(readfile(storage)) end)
        if ok and type(data)=="table" then
            state.favorites=type(data.favorites)=="table" and data.favorites or {}
            state.assignments=type(data.assignments)=="table" and data.assignments or {}
        end
    end
    local function save()
        if type(writefile)=="function" then pcall(function() writefile(storage,HttpService:JSONEncode({favorites=state.favorites,assignments=state.assignments})) end) end
    end
    track(gui.Destroying:Connect(function() if state.preview then state.preview:Destroy(); state.preview=nil end end))
    local function field(hint)
        return make("TextBox",{Size=UDim2.new(1,-4,0,38),BackgroundColor3=CONFIG.PANEL2,TextColor3=CONFIG.TEXT,PlaceholderColor3=CONFIG.MUTED,PlaceholderText=hint,Text="",ClearTextOnFocus=false,Font=Enum.Font.Gotham,TextSize=12},page)
    end
    local function line(text)
        return make("TextLabel",{Size=UDim2.new(1,-4,0,42),BackgroundTransparency=1,Text=text,TextWrapped=true,TextColor3=CONFIG.MUTED,TextXAlignment=Enum.TextXAlignment.Left,TextSize=11,Font=Enum.Font.Gotham},page)
    end
    local function play(id)
        if state.preview then state.preview:Destroy(); state.preview=nil end
        if not id then return end
        local sound=Instance.new("Sound"); sound.SoundId="rbxassetid://"..id; sound.Volume=.45; sound.Parent=gui; state.preview=sound
        pcall(function() sound:Play() end)
    end
    local info=line("Paste a Roblox asset ID. Metadata may be restricted.")
    local idBox=field("Asset ID (sound, decal, animation, gear...)")
    local eventBox=field("Sound event: Button, Toggle, Tab, Slider...")
    local function refresh()
        if not state.id then info.Text="No asset selected"; return end
        local types={[1]="Image",[3]="Audio",[11]="Shirt",[12]="Pants",[13]="Decal",[19]="Gear",[24]="Animation",[10]="Model",[2]="T-Shirt"}
        info.Text="ID "..state.id.." | "..(types[state.kind] or "Unknown").." | Favorites: "..(state.favorites[tostring(state.id)] and "Yes" or "No")
    end
    local function selectId(id,kind)
        state.id=id; state.kind=kind
        for i=#state.recent,1,-1 do if state.recent[i]==id then table.remove(state.recent,i) end end
        table.insert(state.recent,1,id); if #state.recent>15 then table.remove(state.recent) end
        refresh()
    end
    section(page,"ASSET BROWSER • ID LOOKUP")
    actionButton(page,"Look up ID","highlight",function()
        local id=tonumber(idBox.Text:match("%d+")); if not id or id<=0 then notify("Enter an asset ID"); return end
        selectId(id,nil)
        local ok,result=pcall(function() return game:GetService("MarketplaceService"):GetProductInfoAsync(id,Enum.InfoType.Asset) end)
        if ok and result then state.kind=result.AssetTypeId; refresh(); info.Text=info.Text.." | "..tostring(result.Name or "") else info.Text=info.Text.." | Metadata unavailable" end
    end)
    actionButton(page,"Favorite / unfavorite selected","star",function() if state.id then state.favorites[tostring(state.id)]=not state.favorites[tostring(state.id)]; save(); refresh() end end)
    actionButton(page,"Preview selected audio","emote",function() if state.id and (state.kind==3 or state.kind==nil) then play(state.id) else notify("Selected asset is not audio") end end)
    actionButton(page,"Stop preview","stop",function() play(nil) end)
    actionButton(page,"Use as GUI sound","spark",function()
        if not state.id or (state.kind and state.kind~=3) then notify("Select audio first"); return end
        local event=eventBox.Text:lower():gsub("^%s+",""):gsub("%s+$","")
        for _,v in ipairs(events) do if v:lower()==event then state.assignments[v]=state.id; save(); notify(v.." sound assigned"); return end end
        notify("Event: Button, Toggle, Tab, Slider, Dropdown, Notification, Error")
    end)
    legacyState.fhSoundEvent=function(event) local id=state.assignments[event]; if id then play(id) end end
    actionButton(page,"Use selected animation in Emotes","emote",function() if state.id and (state.kind==24 or not state.kind) then playRobloxEmote(state.id) else notify("Select an animation") end end)
    actionButton(page,"Show favorites","star",function() local a={}; for id,v in pairs(state.favorites) do if v then table.insert(a,tostring(id)) end end; table.sort(a); info.Text="Favorites: "..table.concat(a,", ") end)
    actionButton(page,"Show recently used","recent",function() local a={}; for _,id in ipairs(state.recent) do table.insert(a,tostring(id)) end; info.Text="Recent: "..table.concat(a,", ") end)
    section(page,"BROWSE BY KNOWN ID • METADATA PERMISSIONS APPLY")
    line("Sounds • Decals • Gears • Animations • Clothing • Models\nPaste a known ID to inspect. This build does not search the live catalog.")
    line("Gear classes: 1 authorized server gear; 2 partial physics; 3 local only; 4 unavailable. This build does not execute gear effects.")
    section(page,"GEAR INSPECTOR")
    local gearInfo=line("Look up a gear ID to inspect it. No gear effects are executed.")
    actionButton(page,"Inspect selected gear","highlight",function()
        if not state.id then notify("Select an asset first"); return end
        if state.kind~=19 then gearInfo.Text="This asset is not confirmed as Gear. Type: "..tostring(state.kind or "unknown"); return end
        gearInfo.Text="Gear ID "..state.id.." | Compatibility must be tested in the intended experience. Class 1: authorized server tool; 2: partial physics; 3: local only; 4: unavailable."
    end)
    section(page,"SOUND EVENTS")
    line("Button, Toggle, Tab and Slider are wired. Favorites and assignments persist when file APIs work. Dropdown, Notification and Error remain reserved.")
end
-- Local respawn return: exact position first, then bounded overlap nudges.
do
    local enabled=false; local saved=nil; local generation=0
    local function clear() generation+=1; saved=nil end
    toggle(movePage,"Start Where You Left Off","position",false,function(v) enabled=v; if not v then clear() end end)
    local function bind(character)
        generation+=1; local token=generation
        local h=character:WaitForChild("Humanoid",10); local root=character:WaitForChild("HumanoidRootPart",10)
        if not h or not root or token~=generation then return end
        if enabled and saved then
            local target=saved; saved=nil
            task.defer(function()
                if not enabled or token~=generation or not root.Parent then return end
                local params=OverlapParams.new(); params.FilterType=Enum.RaycastFilterType.Exclude; params.FilterDescendantsInstances={character}
                local cf=target
                for _=1,16 do
                    local hit=false
                    for _,part in ipairs(workspace:GetPartBoundsInBox(cf,Vector3.new(2,5,2),params)) do if part.CanCollide then hit=true; break end end
                    if not hit then break end
                    cf=cf+Vector3.new(0,0.5,0)
                end
                pcall(function() character:PivotTo(cf) end)
            end)
        end
        track(h.Died:Connect(function() if enabled and root.Parent then saved=root.CFrame end end))
    end
    track(LocalPlayer.CharacterAdded:Connect(bind))
    if LocalPlayer.Character then task.spawn(bind,LocalPlayer.Character) end
end

task.defer(fitMainToScreen)
task.delay(0.25, fitMainToScreen)
notify("Stringray loaded")
