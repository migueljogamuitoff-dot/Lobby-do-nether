--!strict
-- ECLIPSE | Mobile graphics menu + adaptive visual detail
-- Place as a LocalScript in StarterPlayer/StarterPlayerScripts.
-- Roblox Luau cannot force the engine's internal 3D render resolution.
-- This controller adjusts real local visual costs and detail density instead.

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Lighting = game:GetService("Lighting")
local RunService = game:GetService("RunService")
local Workspace = game:GetService("Workspace")

local player = Players.LocalPlayer
local Config = require(ReplicatedStorage:WaitForChild("Shared"):WaitForChild("EclipseConfig"))
local presets = Config.Presets

local currentPreset = "Medio"
local detailScale = Config.Visual.DefaultDetailScale
local autoAdjust = Config.Visual.AutoAdjust
local fpsSamples = 0
local fpsFrameCount = 0
local fpsElapsed = 0
local fpsAverage = 60
local lastAutoChange = 0

local gui = Instance.new("ScreenGui")
gui.Name = "EclipseGraphicsMenu"
gui.ResetOnSpawn = false
gui.IgnoreGuiInset = false
gui.DisplayOrder = 40
gui.Parent = player:WaitForChild("PlayerGui")

local openButton = Instance.new("TextButton")
openButton.Name = "OpenGraphics"
openButton.Size = UDim2.fromOffset(48, 48)
openButton.Position = UDim2.new(1, -62, 0, 16)
openButton.BackgroundColor3 = Color3.fromRGB(30, 27, 43)
openButton.Text = "⚙"
openButton.TextColor3 = Color3.fromRGB(240, 235, 255)
openButton.TextSize = 25
openButton.Font = Enum.Font.GothamBold
openButton.Parent = gui
Instance.new("UICorner", openButton).CornerRadius = UDim.new(0, 14)

local panel = Instance.new("Frame")
panel.Name = "GraphicsPanel"
panel.Size = UDim2.new(0.88, 0, 0, 390)
panel.Position = UDim2.new(0.06, 0, 0.5, -195)
panel.BackgroundColor3 = Color3.fromRGB(17, 16, 27)
panel.BackgroundTransparency = 0.04
panel.Visible = false
panel.Parent = gui
Instance.new("UICorner", panel).CornerRadius = UDim.new(0, 18)

local sizeConstraint = Instance.new("UISizeConstraint")
sizeConstraint.MaxSize = Vector2.new(430, 430)
sizeConstraint.MinSize = Vector2.new(280, 350)
sizeConstraint.Parent = panel

local stroke = Instance.new("UIStroke")
stroke.Color = Color3.fromRGB(105, 88, 160)
stroke.Transparency = 0.25
stroke.Thickness = 1.5
stroke.Parent = panel

local padding = Instance.new("UIPadding")
padding.PaddingTop = UDim.new(0, 14)
padding.PaddingBottom = UDim.new(0, 12)
padding.PaddingLeft = UDim.new(0, 14)
padding.PaddingRight = UDim.new(0, 14)
padding.Parent = panel

local layout = Instance.new("UIListLayout")
layout.Padding = UDim.new(0, 8)
layout.SortOrder = Enum.SortOrder.LayoutOrder
layout.Parent = panel

local function label(text: string, height: number, order: number, size: number?)
    local item = Instance.new("TextLabel")
    item.Size = UDim2.new(1, 0, 0, height)
    item.BackgroundTransparency = 1
    item.Text = text
    item.TextColor3 = Color3.fromRGB(235, 231, 247)
    item.TextSize = size or 14
    item.Font = Enum.Font.Gotham
    item.TextXAlignment = Enum.TextXAlignment.Left
    item.LayoutOrder = order
    item.Parent = panel
    return item
end

label("ECLIPSE  /  GRÁFICOS", 28, 1, 19).Font = Enum.Font.GothamBold
local status = label("Perfil: Médio  •  FPS: --", 20, 2, 12)
status.TextColor3 = Color3.fromRGB(177, 169, 204)
label("QUALIDADE", 18, 3, 11).TextColor3 = Color3.fromRGB(157, 143, 199)

local presetRow = Instance.new("Frame")
presetRow.Size = UDim2.new(1, 0, 0, 38)
presetRow.BackgroundTransparency = 1
presetRow.LayoutOrder = 4
presetRow.Parent = panel
local presetLayout = Instance.new("UIListLayout")
presetLayout.FillDirection = Enum.FillDirection.Horizontal
presetLayout.Padding = UDim.new(0, 5)
presetLayout.SortOrder = Enum.SortOrder.LayoutOrder
presetLayout.Parent = presetRow

local presetButtons = {}
local autoButton: TextButton? = nil
local presetNames = {"Economico", "Baixo", "Medio", "Alto", "Ultra"}

local function setEffects(particlesEnabled: boolean, atmosphereEnabled: boolean)
    for _, object in ipairs(Lighting:GetChildren()) do
        if object:IsA("BloomEffect") or object:IsA("BlurEffect") or object:IsA("SunRaysEffect") or object:IsA("ColorCorrectionEffect") or object:IsA("DepthOfFieldEffect") then
            object.Enabled = particlesEnabled
        elseif object:IsA("Atmosphere") then
            object.Density = atmosphereEnabled and 0.28 or 0
            object.Haze = atmosphereEnabled and 1.2 or 0
        end
    end
    for _, object in ipairs(Workspace:GetDescendants()) do
        if object:IsA("ParticleEmitter") or object:IsA("Trail") or object:IsA("Beam") then
            object.Enabled = particlesEnabled
        end
    end
end

local function applyDetailScale()
    local index = 0
    for _, object in ipairs(Workspace:GetDescendants()) do
        if object:IsA("BasePart") and object:GetAttribute("EclipseDetail") == true then
            index += 1
            local keep = (index % 100) <= math.floor(detailScale * 100)
            object.LocalTransparencyModifier = keep and 0 or 1
        end
    end
end

local function applyPreset(name: string)
    local preset = presets[name]
    if not preset then return end
    currentPreset = name
    detailScale = preset.detail
    Lighting.GlobalShadows = preset.shadows
    setEffects(preset.particles, preset.atmosphere)
    applyDetailScale()
    for buttonName, button in pairs(presetButtons) do
        button.BackgroundColor3 = (buttonName == name) and Color3.fromRGB(105, 76, 170) or Color3.fromRGB(43, 39, 59)
    end
    status.Text = string.format("Perfil: %s  •  FPS: %d", name, math.floor(fpsAverage + 0.5))
end

for i, name in ipairs(presetNames) do
    local button = Instance.new("TextButton")
    button.Name = name
    button.Size = UDim2.new(0.2, -4, 1, 0)
    button.BackgroundColor3 = Color3.fromRGB(43, 39, 59)
    button.Text = name
    button.TextColor3 = Color3.fromRGB(245, 242, 255)
    button.TextSize = 10
    button.Font = Enum.Font.GothamSemibold
    button.LayoutOrder = i
    button.Parent = presetRow
    Instance.new("UICorner", button).CornerRadius = UDim.new(0, 8)
    presetButtons[name] = button
    button.Activated:Connect(function()
        autoAdjust = false
        autoButton.Text = "AUTO: DESLIGADO"
        applyPreset(name)
    end)
end

label("DENSIDADE DE DETALHES  (não altera a resolução nativa)", 18, 5, 10).TextColor3 = Color3.fromRGB(157, 143, 199)
local detailRow = Instance.new("Frame")
detailRow.Size = UDim2.new(1, 0, 0, 42)
detailRow.BackgroundTransparency = 1
detailRow.LayoutOrder = 6
detailRow.Parent = panel

local detailValue = Instance.new("TextLabel")
detailValue.Size = UDim2.new(0.34, 0, 1, 0)
detailValue.BackgroundTransparency = 1
detailValue.TextColor3 = Color3.fromRGB(236, 230, 255)
detailValue.TextSize = 14
detailValue.Font = Enum.Font.GothamBold
detailValue.Parent = detailRow

local function detailButton(text: string, x: number, callback: () -> ())
    local button = Instance.new("TextButton")
    button.Size = UDim2.new(0, 42, 0, 36)
    button.Position = UDim2.new(0, x, 0, 3)
    button.BackgroundColor3 = Color3.fromRGB(43, 39, 59)
    button.Text = text
    button.TextColor3 = Color3.new(1, 1, 1)
    button.TextSize = 20
    button.Font = Enum.Font.GothamBold
    button.Parent = detailRow
    Instance.new("UICorner", button).CornerRadius = UDim.new(0, 9)
    button.Activated:Connect(callback)
end

local function refreshDetail()
    detailValue.Text = string.format("%d%%", math.floor(detailScale * 100 + 0.5))
    applyDetailScale()
end

detailButton("−", 0, function()
    autoAdjust = false
    autoButton.Text = "AUTO: DESLIGADO"
    detailScale = math.max(Config.Visual.MinDetailScale, detailScale - 0.1)
    refreshDetail()
end)
detailButton("+", 50, function()
    autoAdjust = false
    autoButton.Text = "AUTO: DESLIGADO"
    detailScale = math.min(Config.Visual.MaxDetailScale, detailScale + 0.1)
    refreshDetail()
end)

autoButton = Instance.new("TextButton")
autoButton.Size = UDim2.new(0.48, 0, 0, 36)
autoButton.BackgroundColor3 = Color3.fromRGB(43, 39, 59)
autoButton.TextColor3 = Color3.fromRGB(245, 242, 255)
autoButton.TextSize = 12
autoButton.Font = Enum.Font.GothamSemibold
autoButton.Text = "AUTO: LIGADO"
autoButton.LayoutOrder = 7
autoButton.Parent = panel
Instance.new("UICorner", autoButton).CornerRadius = UDim.new(0, 9)
autoButton.Activated:Connect(function()
    autoAdjust = not autoAdjust
    autoButton.Text = autoAdjust and "AUTO: LIGADO" or "AUTO: DESLIGADO"
end)

label("As opções reduzem sombras, efeitos e detalhes distantes para aliviar o aparelho.", 38, 8, 11).TextColor3 = Color3.fromRGB(174, 168, 193)
local closeButton = Instance.new("TextButton")
closeButton.Size = UDim2.new(1, 0, 0, 36)
closeButton.BackgroundColor3 = Color3.fromRGB(85, 59, 133)
closeButton.Text = "FECHAR"
closeButton.TextColor3 = Color3.new(1, 1, 1)
closeButton.TextSize = 13
closeButton.Font = Enum.Font.GothamBold
closeButton.LayoutOrder = 9
closeButton.Parent = panel
Instance.new("UICorner", closeButton).CornerRadius = UDim.new(0, 9)

openButton.Activated:Connect(function() panel.Visible = not panel.Visible end)
closeButton.Activated:Connect(function() panel.Visible = false end)

RunService.RenderStepped:Connect(function(deltaTime)
    if deltaTime > 0 then
        fpsSamples += 1 / deltaTime
        fpsFrameCount += 1
        fpsElapsed += deltaTime
    end
    if fpsElapsed >= 3 then
        fpsAverage = fpsSamples / math.max(1, fpsFrameCount)
        -- Smooth estimate; avoid reacting to one short frame spike.
        fpsAverage = math.clamp(fpsAverage, 5, 240)
        fpsSamples = 0
        fpsFrameCount = 0
        fpsElapsed = 0
        status.Text = string.format("Perfil: %s  •  FPS aprox.: %d", currentPreset, math.floor(fpsAverage + 0.5))

        if autoAdjust and Config.Visual.AutoAdjust and os.clock() - lastAutoChange > 12 then
            if fpsAverage < Config.Visual.LowFpsThreshold then
                local nextName = (currentPreset == "Ultra" and "Alto") or (currentPreset == "Alto" and "Medio") or (currentPreset == "Medio" and "Baixo") or "Economico"
                applyPreset(nextName)
                lastAutoChange = os.clock()
            elseif fpsAverage > Config.Visual.RecoveryFpsThreshold and currentPreset ~= "Ultra" then
                local nextName = (currentPreset == "Economico" and "Baixo") or (currentPreset == "Baixo" and "Medio") or (currentPreset == "Medio" and "Alto") or "Ultra"
                applyPreset(nextName)
                lastAutoChange = os.clock()
            end
        end
    end
end)

applyPreset("Medio")
refreshDetail()
