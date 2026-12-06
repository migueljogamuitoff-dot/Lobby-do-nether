--!strict
-- ECLIPSE | Cinematic camera, boss/weapon reveals and optional chest skip.
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local TweenService = game:GetService("TweenService")
local Lighting = game:GetService("Lighting")
local Workspace = game:GetService("Workspace")

local player = Players.LocalPlayer
local remote = ReplicatedStorage:WaitForChild("EclipseRemotes"):WaitForChild("Cinematic") :: RemoteEvent
local settingsRemote = ReplicatedStorage:WaitForChild("EclipseRemotes"):WaitForChild("GetSettings") :: RemoteFunction
local settingsUpdate = ReplicatedStorage:WaitForChild("EclipseRemotes"):WaitForChild("UpdateSettings") :: RemoteEvent
local settings = {SkipChestCutscene = false}
pcall(function() settings = settingsRemote:InvokeServer() end)
settingsUpdate.OnClientEvent:Connect(function(updated)
    if typeof(updated) == "table" then settings = updated end
end)

local gui = Instance.new("ScreenGui")
gui.Name = "EclipseCinematics"
gui.IgnoreGuiInset = true
gui.ResetOnSpawn = false
gui.DisplayOrder = 80
gui.Parent = player:WaitForChild("PlayerGui")

local function bar(name: string, position: UDim2)
    local frame = Instance.new("Frame")
    frame.Name = name
    frame.Size = UDim2.new(1, 0, 0, 0)
    frame.Position = position
    frame.BackgroundColor3 = Color3.new(0, 0, 0)
    frame.BorderSizePixel = 0
    frame.Parent = gui
    return frame
end
local topBar = bar("TopLetterbox", UDim2.new(0, 0, 0, 0))
local bottomBar = bar("BottomLetterbox", UDim2.new(0, 0, 1, 0))

local title = Instance.new("TextLabel")
title.Size = UDim2.new(0.9, 0, 0, 54)
title.Position = UDim2.new(0.05, 0, 0.72, 0)
title.BackgroundTransparency = 1
title.TextColor3 = Color3.fromRGB(255, 238, 211)
title.TextStrokeTransparency = 0.55
title.Font = Enum.Font.GothamBlack
title.TextScaled = true
title.TextTransparency = 1
title.Parent = gui

local subtitle = Instance.new("TextLabel")
subtitle.Size = UDim2.new(0.9, 0, 0, 28)
subtitle.Position = UDim2.new(0.05, 0, 0.79, 0)
subtitle.BackgroundTransparency = 1
subtitle.TextColor3 = Color3.fromRGB(193, 174, 231)
subtitle.Font = Enum.Font.GothamMedium
subtitle.TextSize = 13
subtitle.TextTransparency = 1
subtitle.Parent = gui

local skip = Instance.new("TextButton")
skip.Size = UDim2.fromOffset(104, 36)
skip.Position = UDim2.new(1, -120, 0, 38)
skip.BackgroundColor3 = Color3.fromRGB(25, 22, 35)
skip.BackgroundTransparency = 0.15
skip.Text = "PULAR  »"
skip.TextColor3 = Color3.new(1, 1, 1)
skip.TextSize = 12
skip.Font = Enum.Font.GothamBold
skip.Visible = false
skip.Parent = gui
Instance.new("UICorner", skip).CornerRadius = UDim.new(0, 10)

local blur = Lighting:FindFirstChild("EclipseCinematicBlur") :: BlurEffect?
if not blur then
    blur = Instance.new("BlurEffect")
    blur.Name = "EclipseCinematicBlur"
    blur.Size = 0
    blur.Parent = Lighting
end

local running = false
local skipRequested = false
skip.Activated:Connect(function() skipRequested = true end)

local function tween(instance: Instance, duration: number, props: {[string]: any})
    local t = TweenService:Create(instance, TweenInfo.new(duration, Enum.EasingStyle.Quint, Enum.EasingDirection.Out), props)
    t:Play()
    return t
end

local function play(payload: {[string]: any})
    if running then return end
    if payload.kind == "Chest" and settings.SkipChestCutscene == true then return end
    running = true
    skipRequested = false
    local camera = Workspace.CurrentCamera
    if not camera then running = false return end
    local oldType, oldSubject, oldFov = camera.CameraType, camera.CameraSubject, camera.FieldOfView
    local character = player.Character
    local root = character and character:FindFirstChild("HumanoidRootPart") :: BasePart?
    local target = payload.position
    if typeof(target) ~= "Vector3" then target = root and root.Position or camera.CFrame.Position + camera.CFrame.LookVector * 12 end

    camera.CameraType = Enum.CameraType.Scriptable
    local lookAt = target + Vector3.new(0, 3, 0)
    local start = CFrame.lookAt(target + Vector3.new(13, 8, 18), lookAt)
    local finish = CFrame.lookAt(target + Vector3.new(8, 4, 12), lookAt)
    camera.CFrame = start
    camera.FieldOfView = payload.kind == "Boss" and 48 or 58
    skip.Visible = payload.kind ~= "Chest"
    title.Text = string.upper(tostring(payload.title or "ECLIPSE"))
    subtitle.Text = tostring(payload.subtitle or "")
    topBar:TweenSize(UDim2.new(1, 0, 0, 42), Enum.EasingDirection.Out, Enum.EasingStyle.Quint, 0.35, true)
    bottomBar:TweenSize(UDim2.new(1, 0, 0, 42), Enum.EasingDirection.Out, Enum.EasingStyle.Quint, 0.35, true)
    tween(blur, 0.35, {Size = payload.kind == "Boss" and 12 or 6})
    tween(title, 0.45, {TextTransparency = 0})
    tween(subtitle, 0.55, {TextTransparency = 0})
    tween(camera, 3.2, {CFrame = finish, FieldOfView = payload.kind == "Boss" and 42 or 52})

    local duration = math.clamp(tonumber(payload.duration) or 4, 1, 8)
    local started = os.clock()
    while os.clock() - started < duration do
        if skipRequested then break end
        task.wait(0.05)
    end

    tween(title, 0.2, {TextTransparency = 1})
    tween(subtitle, 0.2, {TextTransparency = 1})
    tween(blur, 0.25, {Size = 0})
    topBar:TweenSize(UDim2.new(1, 0, 0, 0), Enum.EasingDirection.In, Enum.EasingStyle.Quint, 0.25, true)
    bottomBar:TweenSize(UDim2.new(1, 0, 0, 0), Enum.EasingDirection.In, Enum.EasingStyle.Quint, 0.25, true)
    skip.Visible = false
    camera.CameraType = oldType
    camera.CameraSubject = oldSubject
    camera.FieldOfView = oldFov
    running = false
end

remote.OnClientEvent:Connect(play)
