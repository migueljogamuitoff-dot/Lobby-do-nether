--!strict
-- ECLIPSE | Rare bloodline visuals: giant creator yin-yang wings, two-tone Aurelia,
-- icy Elyon feathers and dark DreadSeraph wings. Feather particles match each wing's color.
local Debris=game:GetService("Debris")
local TweenService=game:GetService("TweenService")
local Workspace=game:GetService("Workspace")
local V={}
local function part(parent:Instance,name:string,size:Vector3,cf:CFrame,color:Color3,material:Enum.Material)
    local p=Instance.new("Part");p.Name=name;p.Size=size;p.CFrame=cf;p.Color=color;p.Material=material
    p.CanCollide=false;p.CanTouch=false;p.CanQuery=false;p.Massless=true;p.CastShadow=false;p.Parent=parent
    return p
end
local function attach(base:BasePart,p:BasePart)
    local w=Instance.new("WeldConstraint");w.Part0=base;w.Part1=p;w.Parent=p
end
local function featherColor(style:string,side:number,color:Color3,accent:Color3)
    if style=="FirstCreator" or style=="Aurelia" then
        return side<0 and Color3.fromRGB(18,19,26) or Color3.fromRGB(255,252,239),
            side<0 and Color3.fromRGB(75,78,91) or Color3.fromRGB(255,255,255)
    end
    return color,accent
end
local function emitFeathers(model:Model,wingRoot:BasePart,side:number,style:string,color:Color3,accent:Color3,width:number)
    local main=featherColor(style,side,color,accent)
    task.spawn(function()
        while model.Parent and wingRoot.Parent do
            task.wait(style=="FirstCreator" and 0.55 or 0.82)
            if not model.Parent or not wingRoot.Parent then break end
            local feather=Instance.new("WedgePart")
            feather.Name="Falling_"..style.."_Feather"
            feather.Size=Vector3.new(style=="FirstCreator" and 0.24 or 0.17,style=="FirstCreator" and 0.95 or 0.68,0.07)
            feather.Color=main;feather.Material=Enum.Material.SmoothPlastic
            feather.Anchored=true;feather.CanCollide=false;feather.CanTouch=false;feather.CanQuery=false
            local localOffset=Vector3.new(side*width*0.34,0,-0.28)
            local start=wingRoot.CFrame*CFrame.new(localOffset)
            feather.CFrame=start*CFrame.Angles(math.rad(math.random(-25,25)),math.rad(math.random(0,360)),math.rad(math.random(-35,35)))
            feather.Parent=Workspace
            local drift=Vector3.new(math.random(-26,26)/10,-math.random(38,65)/10,math.random(-20,20)/10)
            local target=feather.CFrame*CFrame.new(drift)*CFrame.Angles(math.rad(math.random(-90,90)),math.rad(math.random(-120,120)),math.rad(math.random(-80,80)))
            local tween=TweenService:Create(feather,TweenInfo.new(2.6,Enum.EasingStyle.Quad,Enum.EasingDirection.Out),{
                CFrame=target,Transparency=1,
            })
            tween:Play();Debris:AddItem(feather,2.8)
        end
    end)
end
local function featherWing(model:Model,torso:BasePart,folder:Folder,color:Color3,accent:Color3,style:string)
    local creator=style=="FirstCreator"
    local aurelia=style=="Aurelia"
    local width=creator and 14.2 or aurelia and 7.1 or style=="Elyon" and 6.6 or 6.0
    local count=creator and 16 or aurelia and 10 or style=="Elyon" and 9 or 8
    for side=-1,1,2 do
        local main,accentColor=featherColor(style,side,color,accent)
        local root=part(folder,creator and "CreatorWingRoot" or "WingRoot",
            Vector3.new(width,0.55,0.65),
            torso.CFrame*CFrame.new(side*width*0.48,0.88,0.24)*CFrame.Angles(0,0,math.rad(side*(creator and 8 or 5))),
            main,Enum.Material.SmoothPlastic)
        attach(torso,root)
        for layer=1,(creator and 2 or 1) do
            for i=1,count do
                local t=(i-1)/(count-1)
                local length
                if creator then length=5.3+t*5.6+(layer==2 and 0.8 or 0)
                elseif aurelia then length=3.4+t*3.2
                elseif style=="Elyon" then length=3.0+t*2.9
                else length=2.8+t*2.8 end
                local x=side*(1.15+t*(width*0.84))
                local y=0.62-t*(creator and 2.7 or 1.1)+(layer==2 and 0.45 or 0)
                local z=-0.82-t*(creator and 2.8 or 1.8)+(layer==2 and 0.34 or 0)
                local feather=part(folder,creator and "CreatorFeather" or "WingFeather",
                    Vector3.new(creator and 0.42 or 0.32,length,creator and 0.85 or 0.7),
                    torso.CFrame*CFrame.new(x,y,z)*CFrame.Angles(math.rad(-18-t*(creator and 25 or 18)),0,math.rad(side*(13+t*(creator and 18 or 12)))),
                    (i+layer)%4==0 and accentColor or main,Enum.Material.SmoothPlastic)
                feather.Shape=Enum.PartType.Wedge;attach(torso,feather)
            end
        end
        -- Long outer pinions make the silhouette readable even from a distance.
        for i=1,(creator and 5 or 3) do
            local t=i/(creator and 5 or 3)
            local pinion=part(folder,"OuterFlightPinion",Vector3.new(0.38,creator and 10.5 or 6.0,0.65),
                torso.CFrame*CFrame.new(side*(width*0.70+t*1.5),0.05-t*0.65,-2.0-t*0.65)
                    *CFrame.Angles(math.rad(-30-t*12),0,math.rad(side*(20+t*13))),
                main,Enum.Material.SmoothPlastic)
            pinion.Shape=Enum.PartType.Wedge;attach(torso,pinion)
        end
        emitFeathers(model,root,side,style,color,accent,width)
    end
end
local function halo(head:BasePart,folder:Folder,color:Color3,style:string)
    local ring=part(folder,"DivineHalo",Vector3.new(0.18,0.18,2.25),head.CFrame*CFrame.new(0,1.45,0)*CFrame.Angles(math.rad(90),0,0),color,Enum.Material.Neon)
    ring.Shape=Enum.PartType.Cylinder;attach(head,ring)
    if style=="Elyon" then
        local arc=part(folder,"SecondHaloArc",Vector3.new(0.12,0.12,2.85),head.CFrame*CFrame.new(0,1.72,0)*CFrame.Angles(math.rad(90),0,math.rad(24)),Color3.fromRGB(130,215,255),Enum.Material.Neon)
        arc.Shape=Enum.PartType.Cylinder;attach(head,arc)
    elseif style=="FirstCreator" then
        local outer=part(folder,"CreatorHalo",Vector3.new(0.2,0.2,3.9),head.CFrame*CFrame.new(0,1.9,0)*CFrame.Angles(math.rad(90),0,math.rad(-18)),Color3.fromRGB(234,237,247),Enum.Material.Neon)
        outer.Shape=Enum.PartType.Cylinder;attach(head,outer)
    end
end
local hornPatterns={
    DemonKingBlood={Color3.fromRGB(80,30,35),{Vector3.new(-0.52,0.65,0),Vector3.new(0.52,0.65,0)},{-32,32},2.3},
    Hellflame={Color3.fromRGB(230,80,34),{Vector3.new(-0.55,0.55,0),Vector3.new(0.55,0.55,0)},{-18,18},1.65},
    AbyssDevourer={Color3.fromRGB(44,39,63),{Vector3.new(-0.62,0.45,0),Vector3.new(0.62,0.45,0)},{-68,68},2.0},
    NightmareBorn={Color3.fromRGB(22,22,35),{Vector3.new(-0.42,0.62,0),Vector3.new(0.42,0.62,0)},{-8,8},2.8},
    DreadSeraph={Color3.fromRGB(91,42,100),{Vector3.new(-0.57,0.55,0),Vector3.new(0.57,0.55,0)},{-42,42},2.1},
}
local function demon(model:Model,head:BasePart,torso:BasePart,folder:Folder,id:string)
    local pattern=hornPatterns[id] or hornPatterns.DemonKingBlood
    local color,offsets,angles,length=pattern[1],pattern[2],pattern[3],pattern[4]
    for i=1,2 do
        local base=part(folder,"DemonHornBase",Vector3.new(0.42,0.5,0.45),head.CFrame*CFrame.new(offsets[i]),color,Enum.Material.Slate)
        base.Shape=Enum.PartType.Ball;attach(head,base)
        local horn=part(folder,"DemonHorn",Vector3.new(0.32,length,0.34),head.CFrame*CFrame.new(offsets[i]+Vector3.new(0,0.5,0))*CFrame.Angles(0,0,math.rad(angles[i])),color,Enum.Material.Slate)
        horn.Shape=Enum.PartType.Cylinder;attach(head,horn)
        local tip=part(folder,"HornTip",Vector3.new(0.14,0.55,0.14),horn.CFrame*CFrame.new(0,length*0.52,0),Color3.fromRGB(245,112,91),Enum.Material.Neon)
        tip.Shape=Enum.PartType.Ball;attach(horn,tip)
    end
    local eye=part(folder,"DemonEyeGlow",Vector3.new(0.95,0.12,0.08),head.CFrame*CFrame.new(0,-0.05,-0.53),Color3.fromRGB(255,45,40),Enum.Material.Neon)
    attach(head,eye)
    if id=="DreadSeraph" then
        featherWing(model,torso,folder,Color3.fromRGB(31,22,44),Color3.fromRGB(155,57,84),"DreadSeraph")
        local aura=Instance.new("Smoke");aura.Name="DreadSeraphAura";aura.Color=Color3.fromRGB(63,28,77)
        aura.Opacity=0.18;aura.Size=5;aura.RiseVelocity=1.2;aura.Parent=torso
    end
end
local function archangel(model:Model,head:BasePart,torso:BasePart,folder:Folder,id:string)
    if id=="Aurelia" then
        -- The white and black wings are separate: each one sheds feathers in its own color.
        featherWing(model,torso,folder,Color3.fromRGB(255,247,217),Color3.fromRGB(255,218,115),"Aurelia")
        halo(head,folder,Color3.fromRGB(255,223,125),"Aurelia")
        local light=Instance.new("PointLight");light.Name="AureliaRadiance";light.Color=Color3.fromRGB(255,225,149);light.Range=24;light.Brightness=2.2;light.Parent=head
        local white=Instance.new("Sparkles");white.Name="AureliaWhiteFeatherSpark";white.SparkleColor=Color3.fromRGB(255,255,244);white.Parent=torso
    else
        featherWing(model,torso,folder,Color3.fromRGB(218,238,255),Color3.fromRGB(125,206,255),"Elyon")
        halo(head,folder,Color3.fromRGB(166,224,255),"Elyon")
        local light=Instance.new("PointLight");light.Name="ElyonRadiance";light.Color=Color3.fromRGB(140,209,255);light.Range=26;light.Brightness=2.4;light.Parent=head
    end
end
local function creator(model:Model,head:BasePart,torso:BasePart,folder:Folder)
    local white=Color3.fromRGB(255,255,248)
    local black=Color3.fromRGB(12,13,20)
    featherWing(model,torso,folder,white,Color3.fromRGB(222,229,242),"FirstCreator")
    halo(head,folder,Color3.fromRGB(247,249,255),"FirstCreator")
    local light=Instance.new("PointLight");light.Name="FirstCreatorDualRadiance";light.Color=Color3.fromRGB(225,235,255)
    light.Range=38;light.Brightness=3.5;light.Parent=torso
    local smoke=Instance.new("Smoke");smoke.Name="YinShadowAura";smoke.Color=black
    smoke.Opacity=0.13;smoke.Size=9;smoke.RiseVelocity=1.8;smoke.Parent=torso
    local sparkles=Instance.new("Sparkles");sparkles.Name="YangLightAura"
    sparkles.SparkleColor=white;sparkles.Parent=torso
    -- The paired orbs and halo form a readable yin-yang motif behind the avatar.
    for side=-1,1,2 do
        local orbColor=side<0 and black or white
        local orb=part(folder,side<0 and "YinShadowOrb" or "YangLightOrb",Vector3.new(1.45,1.45,1.45),
            torso.CFrame*CFrame.new(side*1.45,0.45,0.95),orbColor,Enum.Material.Neon)
        orb.Shape=Enum.PartType.Ball;attach(torso,orb)
        local core=part(folder,"DualAuraCore",Vector3.new(0.36,0.36,0.36),
            orb.CFrame*CFrame.new(0,side<0 and 0.55 or -0.55,0),side<0 and white or black,Enum.Material.Neon)
        core.Shape=Enum.PartType.Ball;attach(orb,core)
    end
    local crown=part(folder,"CreatorCrown",Vector3.new(1.8,0.45,1.65),
        head.CFrame*CFrame.new(0,0.86,0),Color3.fromRGB(240,241,249),Enum.Material.Neon)
    crown.Shape=Enum.PartType.Ball;attach(head,crown)
end
local function winterRace(head:BasePart,torso:BasePart,folder:Folder,id:string)
    local rare=id=="NorthStarBlood"
    local ice=Color3.fromRGB(154,221,246)
    local star=Color3.fromRGB(255,228,145)
    for side=-1,1,2 do
        local eye=part(folder,"FrostbornEye",Vector3.new(0.14,0.13,0.08),
            head.CFrame*CFrame.new(side*0.21,0.02,-0.5),
            rare and Color3.fromRGB(255,218,128) or Color3.fromRGB(155,235,255),Enum.Material.Neon)
        eye.Shape=Enum.PartType.Ball;attach(head,eye)
        local antler=part(folder,rare and "NorthStarCrystal" or "FrostAntler",
            Vector3.new(0.22,rare and 1.9 or 1.35,0.22),
            head.CFrame*CFrame.new(side*0.48,0.78,0.03)*CFrame.Angles(0,0,math.rad(side*18)),
            rare and star or ice,Enum.Material.Neon)
        attach(head,antler)
        for tine=1,2 do
            local branch=part(folder,"FrostAntlerBranch",Vector3.new(0.14,0.75,0.14),
                antler.CFrame*CFrame.new(side*0.22,0.3+tine*0.24,0),antler.Color,Enum.Material.Ice)
            attach(antler,branch)
        end
    end
    local core=part(folder,rare and "NorthStarHeart" or "FrostHeart",
        Vector3.new(0.62,0.72,0.16),torso.CFrame*CFrame.new(0,0.08,-0.78),
        rare and star or ice,Enum.Material.Neon)
    core.Shape=Enum.PartType.Ball;attach(torso,core)
    local light=Instance.new("PointLight");light.Color=rare and star or ice
    light.Range=rare and 18 or 12;light.Brightness=rare and 1.6 or 0.85;light.Parent=core
    if rare then
        local halo=part(folder,"NorthStarHalo",Vector3.new(0.16,0.16,2.1),
            head.CFrame*CFrame.new(0,1.58,0)*CFrame.Angles(math.rad(90),0,0),
            Color3.fromRGB(255,221,139),Enum.Material.Neon)
        halo.Shape=Enum.PartType.Cylinder;attach(head,halo)
        local mantle=part(folder,"AuroraMantle",Vector3.new(2.5,2.7,0.18),
            torso.CFrame*CFrame.new(0,0,0.4),Color3.fromRGB(80,151,190),Enum.Material.Fabric)
        attach(torso,mantle)
    else
        for side=-1,1,2 do
            local shoulder=part(folder,"FrostShoulderCrystal",Vector3.new(0.7,0.85,0.7),
                torso.CFrame*CFrame.new(side*1.0,0.55,0),Color3.fromRGB(184,230,247),Enum.Material.Ice)
            shoulder.Shape=Enum.PartType.Ball;attach(torso,shoulder)
        end
    end
end

function V.Apply(character:Model,category:string,id:string)
    local old=character:FindFirstChild("EclipseDynastyVisuals");if old then old:Destroy() end
    local head=character:FindFirstChild("Head") :: BasePart?
    local torso=(character:FindFirstChild("UpperTorso") or character:FindFirstChild("Torso")) :: BasePart?
    if not head or not torso then return end
    local folder=Instance.new("Folder");folder.Name="EclipseDynastyVisuals";folder.Parent=character
    if category=="Races" and id=="FirstCreator" then creator(character,head,torso,folder)
    elseif category=="Races" and (id=="Aurelia" or id=="Elyon") then archangel(character,head,torso,folder,id)
    elseif category=="Races" and hornPatterns[id] then demon(character,head,torso,folder,id)
    elseif category=="Races" and (id=="Frostborn" or id=="NorthStarBlood") then winterRace(head,torso,folder,id)
    end
end
return V
