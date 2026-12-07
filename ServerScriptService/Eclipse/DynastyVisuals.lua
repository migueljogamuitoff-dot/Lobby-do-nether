--!strict
-- ECLIPSE | High-rarity bloodline visuals. All parts are server-created and replicated.
local V={}
local function part(parent:Instance,name:string,size:Vector3,cf:CFrame,color:Color3,material:Enum.Material)
    local p=Instance.new("Part");p.Name=name;p.Size=size;p.CFrame=cf;p.Color=color;p.Material=material
    p.CanCollide=false;p.CanTouch=false;p.CanQuery=false;p.Massless=true;p.CastShadow=false;p.Parent=parent
    return p
end
local function attach(base:BasePart,p:BasePart)
    local w=Instance.new("WeldConstraint");w.Part0=base;w.Part1=p;w.Parent=p
end
local function featherWing(model:Model,torso:BasePart,folder:Folder,color:Color3,accent:Color3,style:string)
    for side=-1,1,2 do
        local width=style=="Elyon" and 5.8 or style=="DreadSeraph" and 4.8 or 5.2
        local root=part(folder,"WingRoot",Vector3.new(0.34,0.45,width),torso.CFrame*CFrame.new(side*1.15,0.85,0.18)*CFrame.Angles(0,0,math.rad(side*(style=="DreadSeraph" and 18 or 8))),color,Enum.Material.SmoothPlastic)
        attach(torso,root)
        local count=style=="Elyon" and 7 or 6
        for i=1,count do
            local t=(i-1)/(count-1)
            local length=style=="DreadSeraph" and (2.2+t*2.2) or (2.0+t*2.7)
            local x=side*(1.1+t*0.48)
            local y=0.65-t*0.92
            local z=-1.0-t*0.52
            local feather=part(folder,"WingFeather",Vector3.new(0.28,length,0.7),
                torso.CFrame*CFrame.new(x,y,z)*CFrame.Angles(math.rad(-18-t*16),0,math.rad(side*(13+t*11))),i%2==0 and accent or color,Enum.Material.SmoothPlastic)
            attach(torso,feather)
        end
        if style=="Aurelia" then
            local outer=part(folder,"WingHaloFeather",Vector3.new(0.25,3.8,0.55),torso.CFrame*CFrame.new(side*2.0,1.3,-2.5)*CFrame.Angles(math.rad(-35),0,math.rad(side*26)),accent,Enum.Material.Neon)
            attach(torso,outer)
        elseif style=="DreadSeraph" then
            local barb=part(folder,"WingBone",Vector3.new(0.3,4.7,0.42),torso.CFrame*CFrame.new(side*2.0,0.8,-1.9)*CFrame.Angles(math.rad(-35),0,math.rad(side*30)),accent,Enum.Material.Neon)
            attach(torso,barb)
        end
    end
end
local function halo(head:BasePart,folder:Folder,color:Color3,style:string)
    local ring=part(folder,"DivineHalo",Vector3.new(0.18,0.18,2.25),head.CFrame*CFrame.new(0,1.45,0)*CFrame.Angles(math.rad(90),0,0),color,Enum.Material.Neon)
    ring.Shape=Enum.PartType.Cylinder
    attach(head,ring)
    if style=="Elyon" then
        local arc=part(folder,"SecondHaloArc",Vector3.new(0.12,0.12,2.85),head.CFrame*CFrame.new(0,1.72,0)*CFrame.Angles(math.rad(90),0,math.rad(24)),Color3.fromRGB(130,215,255),Enum.Material.Neon)
        arc.Shape=Enum.PartType.Cylinder;attach(head,arc)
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
    end
end
local function archangel(model:Model,head:BasePart,torso:BasePart,folder:Folder,id:string)
    if id=="Aurelia" then
        featherWing(model,torso,folder,Color3.fromRGB(255,247,217),Color3.fromRGB(255,218,115),"Aurelia")
        halo(head,folder,Color3.fromRGB(255,223,125),"Aurelia")
        local light=Instance.new("PointLight");light.Name="AureliaRadiance";light.Color=Color3.fromRGB(255,225,149);light.Range=18;light.Brightness=1.7;light.Parent=head
    else
        featherWing(model,torso,folder,Color3.fromRGB(218,238,255),Color3.fromRGB(125,206,255),"Elyon")
        halo(head,folder,Color3.fromRGB(166,224,255),"Elyon")
        local light=Instance.new("PointLight");light.Name="ElyonRadiance";light.Color=Color3.fromRGB(140,209,255);light.Range=22;light.Brightness=2;light.Parent=head
    end
end
function V.Apply(character:Model,category:string,id:string)
    local old=character:FindFirstChild("EclipseDynastyVisuals");if old then old:Destroy() end
    local head=character:FindFirstChild("Head") :: BasePart?
    local torso=(character:FindFirstChild("UpperTorso") or character:FindFirstChild("Torso")) :: BasePart?
    if not head or not torso then return end
    local folder=Instance.new("Folder");folder.Name="EclipseDynastyVisuals";folder.Parent=character
    if category=="Races" and (id=="Aurelia" or id=="Elyon") then archangel(character,head,torso,folder,id)
    elseif category=="Races" and hornPatterns[id] then demon(character,head,torso,folder,id)
    elseif category=="Owner" then
        featherWing(character,torso,folder,Color3.fromRGB(255,248,223),Color3.fromRGB(255,197,69),"Aurelia")
        halo(head,folder,Color3.fromRGB(255,215,97),"Aurelia")
        local crown=part(folder,"CreatorCrown",Vector3.new(1.2,0.35,1.15),head.CFrame*CFrame.new(0,0.8,0),Color3.fromRGB(255,210,88),Enum.Material.Neon)
        crown.Shape=Enum.PartType.Ball;attach(head,crown)
    end
end
return V
