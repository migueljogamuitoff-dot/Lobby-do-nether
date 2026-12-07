--!strict
-- ECLIPSE | Meteoric high-fall VFX and landing shockwave.
local Players=game:GetService("Players")
local RunService=game:GetService("RunService")
local TweenService=game:GetService("TweenService")
local Debris=game:GetService("Debris")
local player=Players.LocalPlayer
local character:Model?
local humanoid:Humanoid?
local root:BasePart?
local front:Part?
local fire:Fire?
local smoke:Smoke?
local light:PointLight?
local sparkles:Sparkles?
local active=false
local fallOriginY=0
local maxDistance=0
local lastUpdate=0
local connection:RBXScriptConnection?
local diedConnection:RBXScriptConnection?
local function cleanup()
    active=false
    if character and character.Parent then character:SetAttribute("EclipseMeteorFalling",false) end
    if connection then connection:Disconnect();connection=nil end
    if diedConnection then diedConnection:Disconnect();diedConnection=nil end
    if front then front:Destroy();front=nil end
    fire=nil;smoke=nil;light=nil;sparkles=nil
end
local function createMeteorAura()
    if not character or not root or front then return end
    front=Instance.new("Part");front.Name="EclipseMeteorFrontAura"
    front.Size=Vector3.new(4.2,5.2,1.5);front.Transparency=0.35
    front.Color=Color3.fromRGB(255,117,54);front.Material=Enum.Material.Neon
    front.CanCollide=false;front.CanTouch=false;front.CanQuery=false;front.Massless=true
    front.CFrame=root.CFrame*CFrame.new(0,0,-2.15);front.Parent=character
    local weld=Instance.new("WeldConstraint");weld.Part0=root;weld.Part1=front;weld.Parent=front
    fire=Instance.new("Fire");fire.Name="AtmosphericEntryFlames";fire.Color=Color3.fromRGB(255,119,52)
    fire.SecondaryColor=Color3.fromRGB(255,214,123);fire.Size=8;fire.Heat=9;fire.Parent=front
    smoke=Instance.new("Smoke");smoke.Name="MeteorTrailSmoke";smoke.Color=Color3.fromRGB(66,57,69)
    smoke.Opacity=0.28;smoke.Size=7;smoke.RiseVelocity=5;smoke.Parent=front
    light=Instance.new("PointLight");light.Name="MeteorEntryLight";light.Color=Color3.fromRGB(255,135,69)
    light.Range=18;light.Brightness=2;light.Parent=front
    sparkles=Instance.new("Sparkles");sparkles.Name="MeteorSparks";sparkles.SparkleColor=Color3.fromRGB(255,226,151);sparkles.Parent=front
end
local function impact(position:Vector3,power:number)
    local ring=Instance.new("Part");ring.Name="EclipseMeteorLandingShockwave"
    ring.Shape=Enum.PartType.Cylinder;ring.Size=Vector3.new(0.5,3,3)
    ring.CFrame=CFrame.new(position+Vector3.new(0,0.45,0))*CFrame.Angles(0,0,math.rad(90))
    ring.Anchored=true;ring.CanCollide=false;ring.CanTouch=false;ring.CanQuery=false
    ring.Material=Enum.Material.Neon;ring.Color=Color3.fromRGB(255,137,72);ring.Transparency=0.18
    ring.Parent=workspace
    local tween=TweenService:Create(ring,TweenInfo.new(0.72,Enum.EasingStyle.Quart,Enum.EasingDirection.Out),{
        Size=Vector3.new(0.5,math.clamp(power*2.2,22,130),math.clamp(power*2.2,22,130)),
        Transparency=1,
    })
    tween:Play();Debris:AddItem(ring,0.9)
    local burst=Instance.new("Part");burst.Name="MeteorLandingFlash";burst.Shape=Enum.PartType.Ball
    burst.Size=Vector3.new(2,2,2);burst.CFrame=CFrame.new(position+Vector3.new(0,2,0))
    burst.Anchored=true;burst.CanCollide=false;burst.CanTouch=false;burst.Material=Enum.Material.Neon
    burst.Color=Color3.fromRGB(255,174,92);burst.Transparency=0.25;burst.Parent=workspace
    TweenService:Create(burst,TweenInfo.new(0.35,Enum.EasingStyle.Quad,Enum.EasingDirection.Out),{
        Size=Vector3.new(power*1.1,power*1.1,power*1.1),Transparency=1,
    }):Play()
    Debris:AddItem(burst,0.5)
end
local function bind(model:Model)
    cleanup()
    character=model
    humanoid=model:WaitForChild("Humanoid") :: Humanoid
    root=model:WaitForChild("HumanoidRootPart") :: BasePart
    local groundedY=root.Position.Y
    local fallingNow=false
    connection=RunService.Heartbeat:Connect(function(dt)
        if character~=model or not model.Parent or not humanoid or not root or humanoid.Health<=0 then return end
        local grounded=humanoid.FloorMaterial~=Enum.Material.Air
        local vertical=root.AssemblyLinearVelocity.Y
        if grounded then
            if fallingNow then
                impact(root.Position,maxDistance)
                cleanup()
                fallingNow=false;maxDistance=0
            end
            groundedY=root.Position.Y
                return
        end
        local distance=math.max(0,groundedY-root.Position.Y)
        if vertical < -52 and distance>38 then
            if not fallingNow then
                fallingNow=true;fallOriginY=groundedY;maxDistance=distance
                active=true;model:SetAttribute("EclipseMeteorFalling",true);createMeteorAura()
            else
                maxDistance=math.max(maxDistance,distance)
            end
            if front and os.clock()-lastUpdate>0.08 then
                lastUpdate=os.clock()
                local scale=math.clamp(maxDistance/100,0.7,3.5)
                front.Size=Vector3.new(4.2*scale,5.2*scale,1.5*scale)
                front.Transparency=math.clamp(0.4-(scale*0.07),0.12,0.4)
                if fire then fire.Size=8*scale;fire.Heat=8+scale*5 end
                if smoke then smoke.Size=7*scale;smoke.Opacity=math.clamp(0.18+scale*0.07,0.2,0.65) end
                if light then light.Range=18*scale;light.Brightness=1.5+scale end
            end
        elseif fallingNow and vertical>-15 then
            cleanup();fallingNow=false;maxDistance=0;groundedY=root.Position.Y
        end
    end)
    diedConnection=humanoid.Died:Connect(cleanup)
end
if player.Character then task.spawn(bind,player.Character) end
player.CharacterAdded:Connect(bind)
