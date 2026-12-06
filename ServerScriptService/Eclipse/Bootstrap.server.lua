--!strict
-- ECLIPSE | World atmosphere bootstrap
-- Place as a Script in ServerScriptService/Eclipse.

local Lighting = game:GetService("Lighting")

Lighting.ClockTime = 17.35
Lighting.Brightness = 2
Lighting.ExposureCompensation = -0.12
Lighting.Ambient = Color3.fromRGB(72, 67, 91)
Lighting.OutdoorAmbient = Color3.fromRGB(105, 104, 133)
Lighting.EnvironmentDiffuseScale = 0.35
Lighting.EnvironmentSpecularScale = 0.25
Lighting.GlobalShadows = true
Lighting.ShadowSoftness = 0.35

local atmosphere = Lighting:FindFirstChild("EclipseAtmosphere") :: Atmosphere?
if not atmosphere then
    atmosphere = Instance.new("Atmosphere")
    atmosphere.Name = "EclipseAtmosphere"
    atmosphere.Parent = Lighting
end
atmosphere.Color = Color3.fromRGB(171, 157, 202)
atmosphere.Decay = Color3.fromRGB(74, 65, 112)
atmosphere.Density = 0.28
atmosphere.Glare = 0.12
atmosphere.Haze = 1.4
atmosphere.Offset = 0.08

local color = Lighting:FindFirstChild("EclipseColorGrade") :: ColorCorrectionEffect?
if not color then
    color = Instance.new("ColorCorrectionEffect")
    color.Name = "EclipseColorGrade"
    color.Parent = Lighting
end
color.Brightness = -0.025
color.Contrast = 0.12
color.Saturation = -0.08
color.TintColor = Color3.fromRGB(222, 214, 255)

print("[ECLIPSE] Dark-fantasy lighting initialized.")
