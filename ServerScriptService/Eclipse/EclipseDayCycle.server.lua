--!strict
-- ECLIPSE | One complete in-game day passes every real-world hour.
local Lighting=game:GetService("Lighting")
local Workspace=game:GetService("Workspace")
local atmosphere=Lighting:FindFirstChild("EclipseWorldAtmosphere") or Instance.new("Atmosphere")
atmosphere.Name="EclipseWorldAtmosphere";atmosphere.Density=0.28;atmosphere.Offset=0.12
atmosphere.Glare=0.12;atmosphere.Haze=1.2;atmosphere.Color=Color3.fromRGB(204,211,226)
atmosphere.Decay=Color3.fromRGB(93,100,128);atmosphere.Parent=Lighting
local function update()
    if Workspace:GetAttribute("EclipsePrivateInstance")==true or Workspace:GetAttribute("EclipseChristmasSeasonActive")==true then return end
    local now=os.time()
    local fraction=(now%3600)/3600
    Lighting.ClockTime=fraction*24
    Workspace:SetAttribute("EclipseGameDay",math.floor(now/3600))
    Workspace:SetAttribute("EclipseDayProgress",fraction)
    if fraction<0.20 then
        Lighting.Brightness=1.1
        Lighting.Ambient=Color3.fromRGB(54,61,91)
        Lighting.OutdoorAmbient=Color3.fromRGB(42,48,73)
    elseif fraction<0.32 then
        Lighting.Brightness=1.7
        Lighting.Ambient=Color3.fromRGB(131,102,102)
        Lighting.OutdoorAmbient=Color3.fromRGB(108,85,84)
    elseif fraction<0.72 then
        Lighting.Brightness=2.5
        Lighting.Ambient=Color3.fromRGB(137,137,150)
        Lighting.OutdoorAmbient=Color3.fromRGB(120,123,136)
    elseif fraction<0.83 then
        Lighting.Brightness=1.8
        Lighting.Ambient=Color3.fromRGB(157,103,112)
        Lighting.OutdoorAmbient=Color3.fromRGB(124,79,91)
    else
        Lighting.Brightness=1.05
        Lighting.Ambient=Color3.fromRGB(50,54,82)
        Lighting.OutdoorAmbient=Color3.fromRGB(38,42,65)
    end
end
while true do
    update()
    task.wait(1)
end
