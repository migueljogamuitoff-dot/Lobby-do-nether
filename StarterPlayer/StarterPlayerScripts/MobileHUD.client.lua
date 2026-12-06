--!strict
-- ECLIPSE | Mobile-first HUD and player options (FOV, sensitivity, HUD scale, chest skip).
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Workspace = game:GetService("Workspace")
local UserInputService = game:GetService("UserInputService")

local player = Players.LocalPlayer
local remotes = ReplicatedStorage:WaitForChild("EclipseRemotes")
local getSettings = remotes:WaitForChild("GetSettings") :: RemoteFunction
local updateSettings = remotes:WaitForChild("UpdateSettings") :: RemoteEvent
local settings = {SkipChestCutscene = false, CameraFOV = 75, AimSensitivity = 1, CameraSensitivity = 1, MobileHUDScale = 1}
pcall(function() settings = getSettings:InvokeServer() end)

local gui = Instance.new("ScreenGui")
gui.Name = "EclipseMobileHUD"
gui.ResetOnSpawn = false
gui.DisplayOrder = 30
gui.Parent = player:WaitForChild("PlayerGui")

local function corner(obj: Instance, radius: number)
    local c = Instance.new("UICorner")
    c.CornerRadius = UDim.new(0, radius)
    c.Parent = obj
end
local function makeLabel(parent: Instance, text: string, size: UDim2, position: UDim2, fontSize: number)
    local l = Instance.new("TextLabel")
    l.Size, l.Position = size, position
    l.BackgroundTransparency = 1
    l.Text = text
    l.TextColor3 = Color3.fromRGB(245, 240, 255)
    l.TextSize = fontSize
    l.Font = Enum.Font.GothamBold
    l.TextXAlignment = Enum.TextXAlignment.Left
    l.Parent = parent
    return l
end

local hud = Instance.new("Frame")
hud.Name = "Status"
hud.Size = UDim2.fromOffset(218, 58)
hud.Position = UDim2.new(0, 14, 0, 14)
hud.BackgroundColor3 = Color3.fromRGB(19, 17, 29)
hud.BackgroundTransparency = 0.18
hud.Parent = gui
corner(hud, 13)
local level = makeLabel(hud, "NÍVEL  1  •  AVENTUREIRO", UDim2.new(1, -18, 0, 20), UDim2.fromOffset(10, 7), 12)
local hpBack = Instance.new("Frame")
hpBack.Size = UDim2.new(1, -20, 0, 9)
hpBack.Position = UDim2.fromOffset(10, 34)
hpBack.BackgroundColor3 = Color3.fromRGB(61, 42, 52)
hpBack.Parent = hud
corner(hpBack, 5)
local hpFill = Instance.new("Frame")
hpFill.Size = UDim2.fromScale(1, 1)
hpFill.BackgroundColor3 = Color3.fromRGB(185, 58, 74)
hpFill.Parent = hpBack
corner(hpFill, 5)

local settingsButton = Instance.new("TextButton")
settingsButton.Size = UDim2.fromOffset(46, 46)
settingsButton.Position = UDim2.new(1, -60, 0, 14)
settingsButton.BackgroundColor3 = Color3.fromRGB(24, 21, 36)
settingsButton.Text = "⚙"
settingsButton.TextSize = 23
settingsButton.TextColor3 = Color3.new(1, 1, 1)
settingsButton.Parent = gui
corner(settingsButton, 13)

local panel = Instance.new("ScrollingFrame")
panel.Name = "PlayerOptions"
panel.Size = UDim2.new(0.88, 0, 0.72, 0)
panel.Position = UDim2.new(0.06, 0, 0.14, 0)
panel.BackgroundColor3 = Color3.fromRGB(17, 15, 27)
panel.BackgroundTransparency = 0.02
panel.ScrollBarThickness = 4
panel.CanvasSize = UDim2.fromOffset(0, 490)
panel.Visible = false
panel.Parent = gui
corner(panel, 16)
local constraint = Instance.new("UISizeConstraint")
constraint.MaxSize = Vector2.new(440, 620)
constraint.Parent = panel
local pad = Instance.new("UIPadding")
pad.PaddingTop = UDim.new(0, 14)
pad.PaddingLeft = UDim.new(0, 14)
pad.PaddingRight = UDim.new(0, 14)
pad.Parent = panel
local list = Instance.new("UIListLayout")
list.Padding = UDim.new(0, 10)
list.Parent = panel

local function heading(text: string)
    local l = makeLabel(panel, text, UDim2.new(1, 0, 0, 24), UDim2.new(), 17)
    l.LayoutOrder = #panel:GetChildren()
end
local function actionButton(text: string, callback: () -> ())
    local b = Instance.new("TextButton")
    b.Size = UDim2.new(1, 0, 0, 40)
    b.BackgroundColor3 = Color3.fromRGB(47, 39, 66)
    b.Text = text
    b.TextColor3 = Color3.fromRGB(247, 243, 255)
    b.TextSize = 13
    b.Font = Enum.Font.GothamSemibold
    b.Parent = panel
    corner(b, 9)
    b.Activated:Connect(callback)
    return b
end
local function makeSlider(labelText: string, min: number, max: number, value: number, suffix: string, callback: (number) -> ())
    local wrap = Instance.new("Frame")
    wrap.Size = UDim2.new(1, 0, 0, 54)
    wrap.BackgroundTransparency = 1
    wrap.Parent = panel
    local txt = makeLabel(wrap, labelText .. ": " .. tostring(value) .. suffix, UDim2.new(1, 0, 0, 20), UDim2.new(), 12)
    local slider = Instance.new("TextButton")
    slider.Size = UDim2.new(1, 0, 0, 24)
    slider.Position = UDim2.fromOffset(0, 25)
    slider.BackgroundColor3 = Color3.fromRGB(59, 49, 78)
    slider.Text = "−                       +"
    slider.TextColor3 = Color3.new(1, 1, 1)
    slider.TextSize = 15
    slider.Parent = wrap
    corner(slider, 7)
    local current = value
    slider.Activated:Connect(function()
        current += (max - min) / 10
        if current > max then current = min end
        current = math.floor(current * 100 + 0.5) / 100
        txt.Text = labelText .. ": " .. tostring(current) .. suffix
        callback(current)
    end)
end

heading("ECLIPSE  •  CONFIGURAÇÕES")
local chestSkipButton = actionButton("Pular animação de abertura de baús: " .. (settings.SkipChestCutscene and "SIM" or "NÃO"), function()
    settings.SkipChestCutscene = not settings.SkipChestCutscene
    chestSkipButton.Text = "Pular animação de abertura de baús: " .. (settings.SkipChestCutscene and "SIM" or "NÃO")
    updateSettings:FireServer(settings)
end)
chestSkipButton.Name = "ChestSkipToggle"
makeSlider("Campo de visão (FOV)", 60, 100, settings.CameraFOV, "°", function(v)
    settings.CameraFOV = v
    local camera = Workspace.CurrentCamera
    if camera then camera.FieldOfView = v end
    updateSettings:FireServer(settings)
end)
makeSlider("Sensibilidade da câmera", 0.5, 2, settings.CameraSensitivity, "x", function(v)
    settings.CameraSensitivity = v
    updateSettings:FireServer(settings)
end)
makeSlider("Sensibilidade de mira", 0.35, 2.5, settings.AimSensitivity, "x", function(v)
    settings.AimSensitivity = v
    updateSettings:FireServer(settings)
end)
makeSlider("Tamanho da HUD", 0.8, 1.25, settings.MobileHUDScale, "x", function(v)
    settings.MobileHUDScale = v
    hud.Size = UDim2.fromOffset(218 * v, 58 * v)
    updateSettings:FireServer(settings)
end)
actionButton("FECHAR CONFIGURAÇÕES", function() panel.Visible = false end)

settingsButton.Activated:Connect(function() panel.Visible = not panel.Visible end)

local function bindCharacter(character: Model)
    local humanoid = character:WaitForChild("Humanoid", 10) :: Humanoid?
    if not humanoid then return end
    local function updateHealth()
        local ratio = math.clamp(humanoid.Health / math.max(1, humanoid.MaxHealth), 0, 1)
        hpFill.Size = UDim2.fromScale(ratio, 1)
    end
    humanoid.HealthChanged:Connect(updateHealth)
    updateHealth()
end
if player.Character then task.spawn(bindCharacter, player.Character) end
player.CharacterAdded:Connect(bindCharacter)

local camera = Workspace.CurrentCamera
if camera then camera.FieldOfView = settings.CameraFOV end
hud.Size = UDim2.fromOffset(218 * settings.MobileHUDScale, 58 * settings.MobileHUDScale)
if not UserInputService.TouchEnabled then
    -- Keep the same HUD on desktop, but leave more room around the screen edges.
    hud.Position = UDim2.fromOffset(20, 20)
end
