--!strict
-- ECLIPSE | Mounts and gliders. Ownership and glide eligibility are checked server-side.
local Players=game:GetService("Players")
local ReplicatedStorage=game:GetService("ReplicatedStorage")
local Workspace=game:GetService("Workspace")
local RunService=game:GetService("RunService")
local CollectionService=game:GetService("CollectionService")
local Catalog=require(ReplicatedStorage:WaitForChild("Shared"):WaitForChild("EclipseCatalog"))
local DynastyCatalog=require(ReplicatedStorage:WaitForChild("Shared"):WaitForChild("EclipseDynastyCatalog"))
local adventureFolder=ReplicatedStorage:WaitForChild("EclipseAdventure")
local MountAction=adventureFolder:FindFirstChild("MountAction") or Instance.new("RemoteEvent")
MountAction.Name="MountAction";MountAction.Parent=adventureFolder
local TraversalState=adventureFolder:WaitForChild("TraversalState") :: RemoteEvent
local MountNotice=adventureFolder:FindFirstChild("MountNotice") or Instance.new("RemoteEvent")
MountNotice.Name="MountNotice";MountNotice.Parent=adventureFolder
local activeMounts:{[number]:Model}={}
local gliding:{[number]:boolean}={}

local function makePart(parent:Instance,name:string,size:Vector3,cf:CFrame,color:Color3,material:Enum.Material)
    local p=Instance.new("Part");p.Name=name;p.Size=size;p.CFrame=cf;p.Color=color;p.Material=material
    p.CanCollide=false;p.CanTouch=false;p.Massless=true;p.Parent=parent;return p
end
local function weld(a:BasePart,b:BasePart)
    local w=Instance.new("WeldConstraint");w.Part0=a;w.Part1=b;w.Parent=b;return w
end
local function getMountDefinition(player:Player,mountId:string)
    if mountId==DynastyCatalog.OwnerMount.Id then
        if player.Name:lower()~=DynastyCatalog.Owner.Username:lower() then return nil end
        return DynastyCatalog.OwnerMount
    end
    for _,tier in pairs(DynastyCatalog.Mounts) do
        for _,entry in ipairs(tier) do if entry.Id==mountId then return entry end end
    end
    if DynastyCatalog.EventMounts and DynastyCatalog.EventMounts[mountId] then return DynastyCatalog.EventMounts[mountId] end
    return Catalog.Mounts[mountId]
end
local function ownsMount(player:Player,mountId:string)
    local adventure=_G.EclipseAdventureService
    local data=adventure and adventure.GetData(player)
    if data and data.OwnedMounts and data.OwnedMounts[mountId] then return true end
    local dynasty=_G.EclipseDynastyService
    return dynasty and dynasty.GetMount and dynasty.GetMount(player,mountId)==true
end
local function createMount(player:Player,mountId:string)
    local def=getMountDefinition(player,mountId);if not def or not ownsMount(player,mountId) then return end
    local char=player.Character;local root=char and char:FindFirstChild("HumanoidRootPart") :: BasePart?
    local hum=char and char:FindFirstChildOfClass("Humanoid")
    if not root or not hum or hum.Health<=0 then return end
    if activeMounts[player.UserId] then activeMounts[player.UserId]:Destroy();activeMounts[player.UserId]=nil;return end

    local model=Instance.new("Model");model.Name=mountId;model:SetAttribute("OwnerUserId",player.UserId);model:SetAttribute("EclipseMountSpeed",def.Speed or 34)
    local growthService=_G.EclipseMountGrowthService
    local growth=growthService and growthService.GetGrowth and growthService.GetGrowth(player,mountId) or nil
    local growthStage=growth and growth.Stage or "Baby"
    local growthScale=growth and growth.Scale or 0.48
    model:SetAttribute("MountGrowthStage",growthStage)
    model:SetAttribute("MountGrowthPercent",growth and math.floor(growth.Progress*100) or 100)
    model:SetAttribute("MountGrowthRarity",growth and growth.Rarity or "Owner")
    local bodyColor=mountId=="MoonStag" and Color3.fromRGB(180,190,210)
        or (def.Kind=="Celestial" and Color3.fromRGB(236,227,198))
        or (def.Kind=="Drake" and Color3.fromRGB(72,50,104))
        or mountId=="RiftDrake" and Color3.fromRGB(72,50,104)
        or Color3.fromRGB(87,61,54)
    local trimColor=mountId=="MoonStag" and Color3.fromRGB(104,145,178)
        or (def.Kind=="Celestial" and Color3.fromRGB(255,211,111))
        or (def.Kind=="Drake" and Color3.fromRGB(173,92,255))
        or mountId=="RiftDrake" and Color3.fromRGB(173,92,255)
        or Color3.fromRGB(104,72,61)
    local mountRoot=Instance.new("Part");mountRoot.Name="MountRoot";mountRoot.Size=Vector3.new(3,1.4,4.4)
    mountRoot.CFrame=root.CFrame*CFrame.new(0,0,-8);mountRoot.Transparency=1;mountRoot.Anchored=false
    mountRoot.CanCollide=true;mountRoot.Parent=model;model.PrimaryPart=mountRoot
    local body=makePart(model,"Body",Vector3.new(2.3,2.6,4),mountRoot.CFrame*CFrame.new(0,1.5,0),bodyColor,def.Kind=="Meteor" and Enum.Material.Slate or Enum.Material.SmoothPlastic)
    if def.Kind=="Meteor" then body.Shape=Enum.PartType.Ball;body.Size=Vector3.new(3.8,3.5,4.2) end
    weld(mountRoot,body)
    local neck=makePart(model,"Neck",Vector3.new(1.25,2.2,1.5),mountRoot.CFrame*CFrame.new(0,2.8,-1.45)*CFrame.Angles(math.rad(-20),0,0),trimColor,Enum.Material.SmoothPlastic);weld(body,neck)
    local head=makePart(model,"Head",Vector3.new(1.35,1.35,1.55),mountRoot.CFrame*CFrame.new(0,3.55,-2.2),bodyColor:Lerp(Color3.new(1,1,1),0.12),Enum.Material.SmoothPlastic);weld(neck,head)
    local muzzle=makePart(model,"Muzzle",Vector3.new(0.85,0.6,0.75),head.CFrame*CFrame.new(0,-0.3,-0.8),Color3.fromRGB(50,42,45),Enum.Material.SmoothPlastic);weld(head,muzzle)
    for side=-1,1,2 do
        local ear=makePart(model,"Ear",Vector3.new(0.35,0.95,0.3),head.CFrame*CFrame.new(side*0.42,0.9,0),Color3.fromRGB(68,49,48),Enum.Material.SmoothPlastic);weld(head,ear)
        local eye=makePart(model,"Eye",Vector3.new(0.12,0.12,0.08),head.CFrame*CFrame.new(side*0.57,0.16,-0.62),Color3.fromRGB(255,171,91),Enum.Material.Neon);weld(head,eye)
    end
    local saddle=makePart(model,"Saddle",Vector3.new(2,0.42,2.1),body.CFrame*CFrame.new(0,1.45,0.25),Color3.fromRGB(45,31,36),Enum.Material.Fabric);weld(body,saddle)
    local seat=Instance.new("VehicleSeat");seat.Name="RiderSeat";seat.Size=Vector3.new(1.5,0.5,1.5)
    seat.CFrame=body.CFrame*CFrame.new(0,1.75,0.25);seat.Transparency=1;seat.CanCollide=false;seat.MaxSpeed=def.Speed or 34
    seat.Torque=12000;seat.TurnSpeed=2;seat.Parent=model;weld(body,seat)
    local legs={}
    for x=-1,1,2 do for z=-1,1,2 do
        local leg=makePart(model,"Leg",Vector3.new(0.55,2.1,0.65),mountRoot.CFrame*CFrame.new(x*0.72,0.15,z*1.3),Color3.fromRGB(55,43,43),Enum.Material.SmoothPlastic)
        leg.Massless=true
        local joint=Instance.new("Motor6D");joint.Name="LegJoint";joint.Part0=mountRoot;joint.Part1=leg
        joint.C0=CFrame.new(x*0.72,-0.2,z*1.3);joint.C1=CFrame.new(0,0.8,0);joint.Parent=mountRoot
        table.insert(legs,joint)
    end end
    local tail=makePart(model,"Tail",Vector3.new(0.4,2.3,0.45),body.CFrame*CFrame.new(0,0.3,2.15)*CFrame.Angles(math.rad(-25),0,0),trimColor,Enum.Material.SmoothPlastic);weld(body,tail)
    if def.Kind=="Sleigh" then
        -- A proper flying sleigh replaces the generic horse silhouette.
        for _,partName in ipairs({"Body","Neck","Head","Muzzle","Saddle","Tail","Ear","Eye"}) do
            local oldPart=model:FindFirstChild(partName)
            if oldPart and oldPart:IsA("BasePart") then oldPart.Transparency=1 end
        end
        for _,oldPart in ipairs(model:GetChildren()) do
            if oldPart:IsA("BasePart") and oldPart.Name=="Leg" then oldPart.Transparency=1 end
        end
        local sledBase=makePart(model,"SleighBody",Vector3.new(4.7,1.15,6.1),mountRoot.CFrame*CFrame.new(0,1.65,0.75),Color3.fromRGB(139,35,52),Enum.Material.WoodPlanks);weld(mountRoot,sledBase)
        local seatBack=makePart(model,"SleighBack",Vector3.new(4.5,2.6,0.45),sledBase.CFrame*CFrame.new(0,1.45,2.6),Color3.fromRGB(170,43,57),Enum.Material.Wood);weld(mountRoot,seatBack)
        local cushion=makePart(model,"SleighCushion",Vector3.new(3.6,0.35,2.2),sledBase.CFrame*CFrame.new(0,0.78,0.65),Color3.fromRGB(242,220,182),Enum.Material.Fabric);weld(mountRoot,cushion)
        for side=-1,1,2 do
            local runner=makePart(model,"GoldenSleighRunner",Vector3.new(0.25,0.3,7.6),sledBase.CFrame*CFrame.new(side*2.3,-0.8,0.3),Color3.fromRGB(244,192,82),Enum.Material.Metal);weld(mountRoot,runner)
            local runnerCurl=makePart(model,"SleighRunnerCurl",Vector3.new(0.25,1.5,0.3),runner.CFrame*CFrame.new(0,0.6,-3.55)*CFrame.Angles(math.rad(28),0,0),runner.Color,Enum.Material.Metal);weld(mountRoot,runnerCurl)
            local bell=makePart(model,"SleighBell",Vector3.new(0.45,0.45,0.45),sledBase.CFrame*CFrame.new(side*1.9,0.9,-2.6),Color3.fromRGB(255,220,90),Enum.Material.Neon);bell.Shape=Enum.PartType.Ball;weld(mountRoot,bell)
            local rein=makePart(model,"GoldenRein",Vector3.new(0.12,0.12,4.5),sledBase.CFrame*CFrame.new(side*1.55,1.05,-4.25)*CFrame.Angles(math.rad(5),0,0),Color3.fromRGB(241,183,73),Enum.Material.Neon);weld(mountRoot,rein)
        end
        local sack=makePart(model,"GiftSack",Vector3.new(2.1,2.4,2.1),sledBase.CFrame*CFrame.new(0,1.55,1.2),Color3.fromRGB(76,135,79),Enum.Material.Fabric);sack.Shape=Enum.PartType.Ball;weld(mountRoot,sack)
        local star=makePart(model,"SleighNorthStar",Vector3.new(0.35,1.4,0.35),sledBase.CFrame*CFrame.new(0,2.6,-2.1),Color3.fromRGB(255,225,111),Enum.Material.Neon);weld(mountRoot,star)
        local starLight=Instance.new("PointLight");starLight.Color=Color3.fromRGB(255,220,120);starLight.Range=26;starLight.Brightness=2.1;starLight.Parent=star
        for side=-1,1,2 do
            local deerRoot=makePart(model,"ReindeerRoot",Vector3.new(1.2,1.0,1.8),mountRoot.CFrame*CFrame.new(side*1.25,0.9,-6.2),Color3.fromRGB(126,78,48),Enum.Material.SmoothPlastic);weld(mountRoot,deerRoot)
            local deerNeck=makePart(model,"ReindeerNeck",Vector3.new(0.75,1.5,0.8),deerRoot.CFrame*CFrame.new(0,0.9,-0.55),Color3.fromRGB(145,91,53),Enum.Material.SmoothPlastic);weld(mountRoot,deerNeck)
            local deerHead=makePart(model,"ReindeerHead",Vector3.new(0.85,0.95,1.0),deerNeck.CFrame*CFrame.new(0,0.65,-0.55),Color3.fromRGB(159,105,64),Enum.Material.SmoothPlastic);weld(mountRoot,deerHead)
            local nose=makePart(model,"ReindeerNose",Vector3.new(0.36,0.36,0.28),deerHead.CFrame*CFrame.new(0,-0.08,-0.55),side==1 and Color3.fromRGB(255,65,75) or Color3.fromRGB(225,220,207),Enum.Material.Neon);nose.Shape=Enum.PartType.Ball;weld(mountRoot,nose)
            if side==1 then
                local noseGlow=Instance.new("PointLight");noseGlow.Color=Color3.fromRGB(255,69,73);noseGlow.Range=10;noseGlow.Brightness=1.2;noseGlow.Parent=nose
            end
            for antlerSide=-1,1,2 do
                local antler=makePart(model,"ReindeerAntler",Vector3.new(0.16,1.8,0.16),deerHead.CFrame*CFrame.new(antlerSide*0.34,0.85,0.05)*CFrame.Angles(0,0,math.rad(antlerSide*16)),Color3.fromRGB(236,216,175),Enum.Material.SmoothPlastic);weld(mountRoot,antler)
                for tine=1,2 do
                    local branch=makePart(model,"AntlerBranch",Vector3.new(0.12,0.78,0.12),antler.CFrame*CFrame.new(antlerSide*0.22,0.35+tine*0.25,0),antler.Color,Enum.Material.SmoothPlastic);weld(mountRoot,branch)
                end
            end
            for legSide=-1,1,2 do for front=-1,1,2 do
                local leg=makePart(model,"ReindeerLeg",Vector3.new(0.2,1.4,0.24),deerRoot.CFrame*CFrame.new(legSide*0.36,-0.95,front*0.55),Color3.fromRGB(75,49,38),Enum.Material.SmoothPlastic)
                local gait=Instance.new("Motor6D");gait.Name="LegJoint";gait.Part0=mountRoot;gait.Part1=leg
                gait.C0=CFrame.new(side*1.25+legSide*0.36,0.65,-6.2+front*0.55)
                gait.C1=CFrame.new(0,0.7,0);gait.Parent=mountRoot
            end end
        end
        local magic=Instance.new("ParticleEmitter");magic.Name="SleighStardust"
        magic.Texture="rbxasset://textures/particles/sparkles_main.dds";magic.Rate=18;magic.Lifetime=NumberRange.new(0.6,1.4)
        magic.Speed=NumberRange.new(2,5);magic.SpreadAngle=Vector2.new(180,180);magic.LightEmission=0.9
        magic.Color=ColorSequence.new(Color3.fromRGB(255,225,138),Color3.fromRGB(171,223,255))
        magic.Parent=mountRoot
    end

    local mountWings=Instance.new("Folder");mountWings.Name="MountWings";mountWings.Parent=model
    local canFly=def.Flying==true or mountId=="RiftDrake"
    model:SetAttribute("EclipseFlyingMount",canFly)
    model:SetAttribute("EclipseMountWingsActive",mountId~=DynastyCatalog.OwnerMount.Id and canFly)
    if canFly and def.Kind~="Sleigh" then
        local wingColor=def.Kind=="Celestial" and Color3.fromRGB(255,244,217) or Color3.fromRGB(131,99,169)
        for side=-1,1,2 do
            local wing=makePart(mountWings,"FlightWing",Vector3.new(0.35,0.5,6.5),body.CFrame*CFrame.new(side*1.55,1.2,0)*CFrame.Angles(0,0,math.rad(side*16)),wingColor,Enum.Material.Fabric)
            wing.Massless=true;wing.Transparency=mountId==DynastyCatalog.OwnerMount.Id and 1 or 0;weld(body,wing)
            local feather=makePart(mountWings,"FlightFeather",Vector3.new(0.22,3.4,0.6),body.CFrame*CFrame.new(side*2.0,1.0,-2)*CFrame.Angles(math.rad(-30),0,math.rad(side*18)),wingColor,Enum.Material.SmoothPlastic)
            feather.Massless=true;feather.Transparency=mountId==DynastyCatalog.OwnerMount.Id and 1 or 0;weld(body,feather)
        end
        if mountId==DynastyCatalog.OwnerMount.Id then
            local halo=makePart(model,"SovereignCrown",Vector3.new(0.18,0.18,2.3),head.CFrame*CFrame.new(0,1.5,0)*CFrame.Angles(math.rad(90),0,0),Color3.fromRGB(255,220,115),Enum.Material.Neon)
            halo.Shape=Enum.PartType.Cylinder;weld(head,halo)
        end
    end
    if def.Kind=="Meteor" then
        local meteorGlow=Instance.new("Fire");meteorGlow.Name="MeteorAura";meteorGlow.Color=Color3.fromRGB(255,106,52)
        meteorGlow.SecondaryColor=Color3.fromRGB(255,205,104);meteorGlow.Size=growthStage=="Baby" and 2 or 4;meteorGlow.Heat=5;meteorGlow.Parent=body
        local light=Instance.new("PointLight");light.Name="MeteorCoreLight";light.Color=Color3.fromRGB(255,122,67);light.Range=18;light.Brightness=1.6;light.Parent=body
        for i=1,5 do
            local shard=makePart(model,"OrbitingMeteorShard",Vector3.new(0.45,1.0,0.45),body.CFrame*CFrame.new(math.cos(i*math.pi*0.4)*2.3,math.sin(i*math.pi*0.4)*1.5,0),Color3.fromRGB(255,133,70),Enum.Material.Neon)
            shard.Shape=Enum.PartType.Ball;weld(body,shard)
        end
    end
    if def.Kind=="HeadlessHorse" then
        head.Transparency=1
        local neckFlame=Instance.new("Fire");neckFlame.Name="HeadlessManeFlame"
        neckFlame.Color=Color3.fromRGB(255,76,38);neckFlame.SecondaryColor=Color3.fromRGB(155,25,54)
        neckFlame.Size=5;neckFlame.Heat=7;neckFlame.Parent=neck
        local redEyes=Instance.new("PointLight");redEyes.Name="NightmareEyeGlow";redEyes.Color=Color3.fromRGB(255,47,45)
        redEyes.Range=12;redEyes.Brightness=1.5;redEyes.Parent=head
        local collar=makePart(model,"HeadlessIronCollar",Vector3.new(1.6,0.55,1.4),neck.CFrame*CFrame.new(0,-0.8,0),Color3.fromRGB(66,39,52),Enum.Material.Metal);weld(neck,collar)
    end

    -- Species-specific silhouettes make the stable feel like a real bestiary.
    if def.Kind=="Boar" then
        local snout=makePart(model,"BoarSnout",Vector3.new(1.15,0.9,1.2),head.CFrame*CFrame.new(0,-0.28,-0.9),Color3.fromRGB(91,59,48),Enum.Material.SmoothPlastic);weld(head,snout)
        for side=-1,1,2 do
            local tusk=makePart(model,"BoarTusk",Vector3.new(0.22,0.8,0.22),head.CFrame*CFrame.new(side*0.55,-0.45,-0.72)*CFrame.Angles(math.rad(-20),0,math.rad(side*22)),Color3.fromRGB(239,221,181),Enum.Material.SmoothPlastic);weld(head,tusk)
        end
        local mane=makePart(model,"BoarMane",Vector3.new(2.5,1.05,2.7),body.CFrame*CFrame.new(0,1.15,0.4),Color3.fromRGB(52,38,35),Enum.Material.Fabric);weld(body,mane)
    elseif def.Kind=="Wolf" then
        local muzzlePart=makePart(model,"WolfMuzzle",Vector3.new(0.72,0.6,1.55),head.CFrame*CFrame.new(0,-0.24,-1.0),Color3.fromRGB(73,68,77),Enum.Material.SmoothPlastic);weld(head,muzzlePart)
        for side=-1,1,2 do
            local earPart=makePart(model,"WolfEar",Vector3.new(0.28,1.0,0.3),head.CFrame*CFrame.new(side*0.48,1.0,0.1)*CFrame.Angles(0,0,math.rad(side*12)),trimColor,Enum.Material.SmoothPlastic);weld(head,earPart)
        end
        local tailPart=makePart(model,"WolfTail",Vector3.new(0.55,0.7,2.6),body.CFrame*CFrame.new(0,0.25,2.5)*CFrame.Angles(math.rad(-30),0,0),trimColor,Enum.Material.SmoothPlastic);weld(body,tailPart)
    elseif def.Kind=="Turtle" then
        local shell=makePart(model,"TurtleShell",Vector3.new(3.8,2.0,4.0),body.CFrame*CFrame.new(0,1.25,0.2),Color3.fromRGB(47,88,78),Enum.Material.Slate);shell.Shape=Enum.PartType.Ball;weld(body,shell)
        local shellPlate=makePart(model,"ShellPlate",Vector3.new(3.1,0.22,3.2),shell.CFrame*CFrame.new(0,0.65,0),Color3.fromRGB(115,145,99),Enum.Material.Slate);weld(shell,shellPlate)
        for side=-1,1,2 do for front=-1,1,2 do
            local foot=makePart(model,"TurtleFoot",Vector3.new(0.8,0.8,1.05),body.CFrame*CFrame.new(side*1.2,-0.7,front*1.35),Color3.fromRGB(92,120,93),Enum.Material.SmoothPlastic);weld(body,foot)
        end end
    elseif def.Kind=="Goat" then
        for side=-1,1,2 do
            local horn=makePart(model,"GoatHorn",Vector3.new(0.28,1.55,0.28),head.CFrame*CFrame.new(side*0.5,0.9,0.25)*CFrame.Angles(0,0,math.rad(side*26)),Color3.fromRGB(225,210,179),Enum.Material.Slate);weld(head,horn)
        end
        local beard=makePart(model,"GoatBeard",Vector3.new(0.25,0.85,0.25),head.CFrame*CFrame.new(0,-0.8,-0.45),trimColor,Enum.Material.Fabric);weld(head,beard)
    elseif def.Kind=="Stag" or def.Kind=="Unicorn" then
        if def.Kind=="Unicorn" then
            local horn=makePart(model,"UnicornHorn",Vector3.new(0.22,2.4,0.22),head.CFrame*CFrame.new(0,1.1,-0.3)*CFrame.Angles(math.rad(-15),0,0),Color3.fromRGB(255,218,138),Enum.Material.Neon);weld(head,horn)
            local manePart=makePart(model,"UnicornMane",Vector3.new(0.45,2.8,0.45),neck.CFrame*CFrame.new(0,0.3,0.65),Color3.fromRGB(247,160,213),Enum.Material.Neon);weld(neck,manePart)
        end
        for side=-1,1,2 do
            local antler=makePart(model,"AntlerMain",Vector3.new(0.18,2.8,0.18),head.CFrame*CFrame.new(side*0.5,1.1,0.1)*CFrame.Angles(0,0,math.rad(side*16)),def.Kind=="Unicorn" and Color3.fromRGB(255,216,132) or Color3.fromRGB(177,209,229),Enum.Material.Metal);weld(head,antler)
            for tine=1,2 do
                local branch=makePart(model,"AntlerTine",Vector3.new(0.13,1.0,0.13),antler.CFrame*CFrame.new(side*0.35,0.45+tine*0.35,0),antler.Color,Enum.Material.Metal);weld(antler,branch)
            end
        end
    elseif def.Kind=="Ray" then
        for side=-1,1,2 do
            local fin=makePart(model,"RayFin",Vector3.new(0.3,0.45,6.8),body.CFrame*CFrame.new(side*2.0,0.4,0.15)*CFrame.Angles(0,0,math.rad(side*20)),trimColor,Enum.Material.Fabric);weld(body,fin)
            local finTip=makePart(model,"RayFinTip",Vector3.new(0.22,2.1,0.35),body.CFrame*CFrame.new(side*4.7,0.1,-1.5)*CFrame.Angles(0,0,math.rad(side*35)),bodyColor,Enum.Material.SmoothPlastic);weld(body,finTip)
        end
    elseif def.Kind=="Griffin" or def.Kind=="Bird" or def.Kind=="Pegasus" then
        local beak=makePart(model,"Beak",Vector3.new(0.55,0.55,0.95),head.CFrame*CFrame.new(0,-0.18,-0.85),Color3.fromRGB(226,183,89),Enum.Material.SmoothPlastic);weld(head,beak)
        for side=-1,1,2 do
            local plume=makePart(model,"CrestFeather",Vector3.new(0.18,1.5,0.25),head.CFrame*CFrame.new(side*0.28,1.0,0.3)*CFrame.Angles(0,0,math.rad(side*18)),trimColor,Enum.Material.Neon);weld(head,plume)
            local wing=makePart(model,"FeatherWing",Vector3.new(0.28,2.4,4.2),body.CFrame*CFrame.new(side*1.8,1.25,0.3)*CFrame.Angles(0,0,math.rad(side*18)),bodyColor,Enum.Material.SmoothPlastic);weld(body,wing)
        end
    elseif def.Kind=="Serpent" then
        for segment=1,4 do
            local scale=1-(segment*0.12)
            local coil=makePart(model,"SerpentCoil",Vector3.new(1.7*scale,1.55*scale,2.15),body.CFrame*CFrame.new(0,0.35,segment*1.35),bodyColor,Enum.Material.SmoothPlastic);coil.Shape=Enum.PartType.Ball;weld(body,coil)
        end
        local crest=makePart(model,"SerpentCrest",Vector3.new(0.4,1.2,1.1),head.CFrame*CFrame.new(0,0.9,0.35),trimColor,Enum.Material.Neon);weld(head,crest)
    end
    if def.Kind=="HeadlessHorse" then
        local nightmareFire=Instance.new("Fire");nightmareFire.Name="HeadlessSteedFlame"
        nightmareFire.Color=Color3.fromRGB(255,72,48);nightmareFire.SecondaryColor=Color3.fromRGB(159,31,55)
        nightmareFire.Size=6;nightmareFire.Heat=8;nightmareFire.Parent=body
        local eyes=Instance.new("PointLight");eyes.Color=Color3.fromRGB(255,52,46);eyes.Range=18;eyes.Brightness=1.5;eyes.Parent=head
    end

    if mountId=="MoonStag" then
        for side=-1,1,2 do
            local antler=makePart(model,"MoonAntler",Vector3.new(0.18,1.75,0.18),head.CFrame*CFrame.new(side*0.46,1.0,0.05)*CFrame.Angles(0,0,math.rad(side*18)),Color3.fromRGB(155,193,220),Enum.Material.Metal)
            weld(head,antler)
            local tine=makePart(model,"AntlerTine",Vector3.new(0.13,0.9,0.13),antler.CFrame*CFrame.new(side*0.36,0.35,0),Color3.fromRGB(172,209,233),Enum.Material.Metal)
            weld(antler,tine)
        end
    elseif mountId=="RiftDrake" or def.Kind=="Drake" then
        for side=-1,1,2 do
            local wing=makePart(model,"DrakeWing",Vector3.new(0.25,3.4,4.8),body.CFrame*CFrame.new(side*1.65,1.15,0.15)*CFrame.Angles(math.rad(side*8),0,math.rad(side*20)),Color3.fromRGB(83,48,129),Enum.Material.Fabric)
            weld(body,wing)
            local spine=makePart(model,"VoidSpine",Vector3.new(0.22,1.0,0.22),body.CFrame*CFrame.new(side*0.65,1.6,-0.4),Color3.fromRGB(173,92,255),Enum.Material.Neon)
            weld(body,spine)
        end
    end
    model.Parent=Workspace
    pcall(function() model:ScaleTo(growthScale) end)
    local babyTag=Instance.new("BillboardGui");babyTag.Name="MountGrowthTag";babyTag.Size=UDim2.fromOffset(220,34)
    babyTag.StudsOffset=Vector3.new(0,4.8,0);babyTag.AlwaysOnTop=true;babyTag.MaxDistance=80;babyTag.Parent=head
    local babyLabel=Instance.new("TextLabel");babyLabel.Name="GrowthText";babyLabel.Size=UDim2.fromScale(1,1)
    babyLabel.BackgroundTransparency=1;babyLabel.Text=growthStage=="Adult" and def.Name or ("✦ "..growthStage.." • "..def.Name)
    babyLabel.TextColor3=growthStage=="Baby" and Color3.fromRGB(255,218,166) or Color3.fromRGB(235,225,255)
    babyLabel.TextStrokeTransparency=0.25;babyLabel.Font=Enum.Font.GothamBold;babyLabel.TextSize=12;babyLabel.Parent=babyTag
    CollectionService:AddTag(model,"EclipseMount")
    local light=Instance.new("PointLight");light.Color=Color3.fromRGB(181,127,255);light.Range=8;light.Brightness=0.4;light.Parent=head
    activeMounts[player.UserId]=model
    task.defer(function()
        seat:Sit(hum)
        pcall(function() mountRoot:SetNetworkOwner(player) end)
    end)
    local emptySince:number?
    local growthCheck=0
    local appliedScale=growthScale
    local flightAttachment=Instance.new("Attachment");flightAttachment.Name="MountFlightAttachment";flightAttachment.Parent=mountRoot
    local flightForce=Instance.new("VectorForce");flightForce.Name="MountFlightForce";flightForce.Attachment0=flightAttachment;flightForce.RelativeTo=Enum.ActuatorRelativeTo.World;flightForce.ApplyAtCenterOfMass=true;flightForce.Parent=mountRoot
    local connection
    connection=RunService.Heartbeat:Connect(function(dt)
        if not model.Parent or not seat.Parent then connection:Disconnect();return end
        if seat.Occupant~=hum then
            emptySince=emptySince or os.clock()
            if os.clock()-emptySince>2.5 then
                if activeMounts[player.UserId]==model then model:Destroy();activeMounts[player.UserId]=nil end
                connection:Disconnect()
            end
            return
        end
        emptySince=nil
        if os.clock()-growthCheck>=15 then
            growthCheck=os.clock()
            local growthAPI=_G.EclipseMountGrowthService
            local latest=growthAPI and growthAPI.GetGrowth and growthAPI.GetGrowth(player,mountId)
            if latest then
                model:SetAttribute("MountGrowthStage",latest.Stage)
                model:SetAttribute("MountGrowthPercent",math.floor(latest.Progress*100))
                if babyLabel and babyLabel.Parent then babyLabel.Text=latest.Stage=="Adult" and def.Name or ("✦ "..latest.Stage.." • "..def.Name) end
                if seat.Occupant==nil and math.abs((latest.Scale or 1)-appliedScale)>0.02 then
                    appliedScale=latest.Scale or 1
                    pcall(function() model:ScaleTo(appliedScale) end)
                end
            end
        end
        local throttle=seat.ThrottleFloat
        local steer=seat.SteerFloat
        local velocity=mountRoot.AssemblyLinearVelocity
        local baseSpeed=def.Speed or 34
        local stage=model:GetAttribute("MountGrowthStage")
        local growthFactor=stage=="Baby" and 0.66 or stage=="Juvenile" and 0.8 or stage=="Adolescent" and 0.93 or 1
        local speed=baseSpeed*growthFactor
        local flying=canFly and model:GetAttribute("EclipseMountWingsActive")==true
        local vertical=model:GetAttribute("EclipseMountVertical") or 0
        if flying then
            flightForce.Force=Vector3.new(0,mountRoot.AssemblyMass*Workspace.Gravity*0.92,0)
            local climb=vertical*speed*0.55
            mountRoot.AssemblyLinearVelocity=Vector3.new(mountRoot.CFrame.LookVector.X*throttle*speed,climb,mountRoot.CFrame.LookVector.Z*throttle*speed)
        else
            flightForce.Force=Vector3.zero
            mountRoot.AssemblyLinearVelocity=Vector3.new(mountRoot.CFrame.LookVector.X*throttle*speed,velocity.Y,mountRoot.CFrame.LookVector.Z*throttle*speed)
        end
        mountRoot.AssemblyAngularVelocity=Vector3.new(0,-steer*(def.Speed or 34)*0.055,0)
        local gait=os.clock()*math.max(3,math.abs(throttle)*11)
        for i,joint in ipairs(legs) do
            joint.Transform=CFrame.Angles(math.sin(gait+(i%2)*math.pi)*math.rad(22)*math.abs(throttle),0,0)
        end
    end)
end

local function setGlide(player:Player,on:boolean,gliderId:string?)
    local char=player.Character;local root=char and char:FindFirstChild("HumanoidRootPart") :: BasePart?
    local hum=char and char:FindFirstChildOfClass("Humanoid")
    if not char or not root or not hum then return end
    if not on then
        local old=root:FindFirstChild("EclipseGlideForce");if old then old:Destroy() end
        local attachment=root:FindFirstChild("EclipseGlideAttachment");if attachment then attachment:Destroy() end
        local wings=char:FindFirstChild("EclipseGlider");if wings then wings:Destroy() end
        player:SetAttribute("EclipseGliding",false)
        player:SetAttribute("EclipseActiveGlider",nil)
        gliding[player.UserId]=nil
        TraversalState:FireClient(player,"Glide",false)
        return
    end
    local adventure=_G.EclipseAdventureService
    local data=adventure and adventure.GetData(player)
    local id=gliderId or "WandererGlider"
    if not data or not data.OwnedGliders[id] or hum.FloorMaterial~=Enum.Material.Air then return end
    if gliding[player.UserId] then return end
    local attachment=Instance.new("Attachment");attachment.Name="EclipseGlideAttachment";attachment.Parent=root
    local force=Instance.new("VectorForce");force.Name="EclipseGlideForce";force.Attachment0=attachment
    force.RelativeTo=Enum.ActuatorRelativeTo.World;force.ApplyAtCenterOfMass=true
    local lift=id=="Moonwing" and 0.79 or id=="AbyssWings" and 0.75 or 0.72
    force.Force=Vector3.new(0,root.AssemblyMass*Workspace.Gravity*lift,0);force.Parent=root
    local torso=char:FindFirstChild("UpperTorso") :: BasePart?
    if torso then
        local wingModel=Instance.new("Model");wingModel.Name="EclipseGlider";wingModel.Parent=char
        local color=id=="Moonwing" and Color3.fromRGB(148,191,255) or id=="AbyssWings" and Color3.fromRGB(100,61,148) or Color3.fromRGB(151,120,92)
        for side=-1,1,2 do
            local wing=makePart(wingModel,"Wing",Vector3.new(0.3,0.22,5.5),torso.CFrame*CFrame.new(side*2,0.65,0)*CFrame.Angles(0,0,math.rad(side*12)),color,Enum.Material.Fabric)
            wing.Massless=true;weld(torso,wing)
        end
    end
    gliding[player.UserId]=true
    player:SetAttribute("EclipseGliding",true)
    player:SetAttribute("EclipseActiveGlider",id)
    TraversalState:FireClient(player,"Glide",true)
end

MountAction.OnServerEvent:Connect(function(player,action,id)
    if action=="Mount" and typeof(id)=="string" then createMount(player,id)
    elseif action=="FeedMount" and typeof(id)=="string" then
        local model=activeMounts[player.UserId]
        if not model or not model.Parent then MountNotice:FireClient(player,"Equipe a montaria para cuidar dela.");return end
        local char=player.Character;local root=char and char:FindFirstChild("HumanoidRootPart") :: BasePart?
        local mountRoot=model.PrimaryPart
        if not root or not mountRoot or (root.Position-mountRoot.Position).Magnitude>24 then return end
        local growthAPI=_G.EclipseMountGrowthService
        if not growthAPI or not growthAPI.Feed then return end
        local ok,message=growthAPI.Feed(player,model.Name,id)
        MountNotice:FireClient(player,message)
    elseif action=="Glide" then setGlide(player,id~=false,typeof(id)=="string" and id or nil)
    elseif action=="StopGlide" then setGlide(player,false)
    elseif action=="MountWings" or action=="MountVertical" then
        local model=activeMounts[player.UserId]
        if not model or not model.Parent then return end
        local seat=model:FindFirstChild("RiderSeat") :: VehicleSeat?
        local humanoid=player.Character and player.Character:FindFirstChildOfClass("Humanoid")
        if not seat or not humanoid or seat.Occupant~=humanoid or model:GetAttribute("EclipseFlyingMount")~=true then return end
        if action=="MountWings" then
            local on=model:GetAttribute("EclipseMountWingsActive")~=true
            model:SetAttribute("EclipseMountWingsActive",on)
            local folder=model:FindFirstChild("MountWings")
            if folder then for _,wing in ipairs(folder:GetChildren()) do if wing:IsA("BasePart") then wing.Transparency=on and 0 or 1 end end end
            model:SetAttribute("EclipseMountVertical",0)
            MountNotice:FireClient(player,on and "Asas da montaria abertas." or "Asas da montaria recolhidas.")
        elseif typeof(id)=="number" then model:SetAttribute("EclipseMountVertical",math.clamp(id,-1,1)) end
    end
end)
Players.PlayerAdded:Connect(function(player)
    player:GetAttributeChangedSignal("EclipseGliding"):Connect(function()
        if player:GetAttribute("EclipseGliding")==false then
            player:SetAttribute("EclipseActiveGlider",nil)
            local char=player.Character
            local root=char and char:FindFirstChild("HumanoidRootPart")
            if root then
                local force=root:FindFirstChild("EclipseGlideForce");if force then force:Destroy() end
                local attachment=root:FindFirstChild("EclipseGlideAttachment");if attachment then attachment:Destroy() end
            end
            local wings=char and char:FindFirstChild("EclipseGlider");if wings then wings:Destroy() end
            gliding[player.UserId]=nil
        end
    end)
end)
Players.PlayerRemoving:Connect(function(player)
    local mount=activeMounts[player.UserId];if mount then mount:Destroy() end
    activeMounts[player.UserId]=nil;gliding[player.UserId]=nil
end)
print("[ECLIPSE] Mount and glider controller ready.")
