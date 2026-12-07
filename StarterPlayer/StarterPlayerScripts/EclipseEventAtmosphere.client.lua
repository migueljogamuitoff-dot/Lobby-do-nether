--!strict
-- ECLIPSE | Adaptive event atmosphere, camera grade and local character accents.
local Players=game:GetService("Players")
local ReplicatedStorage=game:GetService("ReplicatedStorage")
local Lighting=game:GetService("Lighting")
local TweenService=game:GetService("TweenService")
local player=Players.LocalPlayer
local events=ReplicatedStorage:WaitForChild("EclipseEvents")
local state=events:WaitForChild("State") :: RemoteEvent
local grade=Lighting:FindFirstChild("EclipseEventGrade") or Instance.new("ColorCorrectionEffect")
grade.Name="EclipseEventGrade";grade.Enabled=true;grade.Parent=Lighting
local bloom=Lighting:FindFirstChild("EclipseEventBloom") or Instance.new("BloomEffect")
bloom.Name="EclipseEventBloom";bloom.Enabled=true;bloom.Parent=Lighting
local blur=Lighting:FindFirstChild("EclipseEventBlur") or Instance.new("BlurEffect")
blur.Name="EclipseEventBlur";blur.Size=0;blur.Parent=Lighting
local atmosphere=Lighting:FindFirstChild("EclipseEventAtmosphere") or Instance.new("Atmosphere")
atmosphere.Name="EclipseEventAtmosphere";atmosphere.Parent=Lighting
local currentAccent:Instance?
local activeId:string?
local function clearAccent()
    if currentAccent then currentAccent:Destroy();currentAccent=nil end
end
local function setGrade(tint:Color3,contrast:number,saturation:number,brightness:number,intensity:number,size:number,density:number,haze:number,color:Color3)
    TweenService:Create(grade,TweenInfo.new(2,Enum.EasingStyle.Sine,Enum.EasingDirection.InOut),{
        TintColor=tint,Contrast=contrast,Saturation=saturation,Brightness=brightness
    }):Play()
    TweenService:Create(bloom,TweenInfo.new(2),{Intensity=intensity,Size=size}):Play()
    TweenService:Create(atmosphere,TweenInfo.new(3),{Density=density,Haze=haze,Color=color}):Play()
end
local function characterAccent(id:string)
    clearAccent()
    local char=player.Character;if not char then return end
    if id=="CherryFestival" then
        local highlight=Instance.new("Highlight");highlight.Name="CherryFestivalAura";highlight.FillColor=Color3.fromRGB(255,166,205)
        highlight.OutlineColor=Color3.fromRGB(255,231,243);highlight.FillTransparency=0.78;highlight.OutlineTransparency=0.3
        highlight.Adornee=char;highlight.Parent=char;currentAccent=highlight
    elseif id=="BloodMoon" or id=="NightOfDead" then
        local highlight=Instance.new("Highlight");highlight.Name="OmenAura"
        highlight.FillColor=id=="BloodMoon" and Color3.fromRGB(177,29,58) or Color3.fromRGB(88,71,99)
        highlight.OutlineColor=Color3.fromRGB(255,95,111);highlight.FillTransparency=0.92
        highlight.OutlineTransparency=0.25;highlight.Adornee=char;highlight.Parent=char;currentAccent=highlight
    elseif id=="MeteorShower" then
        local light=Instance.new("PointLight");light.Name="MeteorDust";light.Color=Color3.fromRGB(255,139,77)
        light.Range=12;light.Brightness=0.45
        local root=char:FindFirstChild("HumanoidRootPart")
        if root then light.Parent=root;currentAccent=light end
    end
end
local function apply(id:string?)
    activeId=id
    if not id then
        clearAccent()
        setGrade(Color3.new(1,1,1),0,0,0,0.2,18,0.28,1.2,Color3.fromRGB(204,211,226))
        blur.Size=0
        return
    end
    if id=="NightOfDead" then
        setGrade(Color3.fromRGB(190,142,162),0.36,-0.62,-0.1,1.35,44,0.52,4,Color3.fromRGB(91,51,72))
        blur.Size=2
    elseif id=="CherryFestival" then
        setGrade(Color3.fromRGB(255,222,239),-0.04,0.32,0.07,1.25,36,0.18,0.8,Color3.fromRGB(242,189,214))
        blur.Size=0
    elseif id=="BloodMoon" then
        setGrade(Color3.fromRGB(255,132,157),0.42,-0.35,-0.13,1.65,46,0.48,3.5,Color3.fromRGB(118,38,63))
        blur.Size=1
    elseif id=="MeteorShower" then
        setGrade(Color3.fromRGB(255,208,164),0.12,0.1,-0.02,1.25,42,0.25,1.8,Color3.fromRGB(127,101,103))
        blur.Size=0
    elseif id=="GoldRush" then
        setGrade(Color3.fromRGB(255,224,151),0.08,0.16,0.04,1.4,38,0.2,1.1,Color3.fromRGB(224,184,119))
    elseif id=="DoubleXP" then
        setGrade(Color3.fromRGB(213,226,255),0.08,0.18,0.04,1.15,32,0.2,1.0,Color3.fromRGB(174,190,230))
    elseif id=="DragonInvasion" then
        setGrade(Color3.fromRGB(255,154,115),0.38,-0.45,-0.12,1.55,44,0.42,3.1,Color3.fromRGB(120,52,49))
    end
    characterAccent(id)
end
state.OnClientEvent:Connect(function(id:string?,name:string?,expiresAt:number?)
    apply(typeof(id)=="string" and id or nil)
end)
player.CharacterAdded:Connect(function()
    task.wait(1)
    if activeId then characterAccent(activeId) end
end)
