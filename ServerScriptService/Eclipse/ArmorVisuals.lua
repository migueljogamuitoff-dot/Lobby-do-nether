--!strict
-- ECLIPSE | Procedural armor appearance layer for R15 characters.
local ArmorVisuals={}
local colors={
    Traveler=Color3.fromRGB(82,65,58),
    Ranger=Color3.fromRGB(66,91,65),
    Moonweave=Color3.fromRGB(83,83,145),
    Knight=Color3.fromRGB(105,111,126),
    Abyssal=Color3.fromRGB(49,34,77),
    DeathKnightArmor=Color3.fromRGB(38,35,43),
    SantaArmor=Color3.fromRGB(171,39,53),
    FrostguardArmor=Color3.fromRGB(131,193,220),
    ToymakerArmor=Color3.fromRGB(150,48,55),
    NorthStarMantle=Color3.fromRGB(76,116,166),
    DraconicHeartplate=Color3.fromRGB(91,37,43),
    DeathKnightRegalia=Color3.fromRGB(37,29,40),
    OathboundMantle=Color3.fromRGB(105,157,190),
    AshenCoreArmor=Color3.fromRGB(72,67,67),
}
local function part(parent:Instance,name:string,size:Vector3,color:Color3,material:Enum.Material,shape:Enum.PartType?)
    local p=Instance.new("Part");p.Name=name;p.Size=size;p.Color=color;p.Material=material
    p.CanCollide=false;p.CanTouch=false;p.CanQuery=false;p.Massless=true;p.CastShadow=false
    if shape then p.Shape=shape end
    p.Parent=parent;return p
end
local function attach(parent:Model,base:BasePart,name:string,size:Vector3,offset:CFrame,color:Color3,material:Enum.Material,shape:Enum.PartType?)
    local p=part(parent,name,size,color,material,shape);p.CFrame=base.CFrame*offset
    local weld=Instance.new("WeldConstraint");weld.Part0=base;weld.Part1=p;weld.Parent=p
    return p
end
function ArmorVisuals.Apply(character:Model,armorId:string)
    local old=character:FindFirstChild("EclipseArmorVisuals")
    if old then old:Destroy() end
    local baseColor=colors[armorId] or colors.Traveler
    local model=Instance.new("Model");model.Name="EclipseArmorVisuals";model.Parent=character
    local torso=character:FindFirstChild("UpperTorso") :: BasePart?
    local head=character:FindFirstChild("Head") :: BasePart?
    local lower=character:FindFirstChild("LowerTorso") :: BasePart?
    local leftArm=character:FindFirstChild("LeftUpperArm") :: BasePart?
    local rightArm=character:FindFirstChild("RightUpperArm") :: BasePart?
    if not torso or not lower then model:Destroy();return end
    if armorId=="Traveler" then
        attach(model,torso,"LeatherVest",Vector3.new(2.15,1.7,0.28),CFrame.new(0,0,-0.58),baseColor,Enum.Material.Fabric)
        attach(model,lower,"TravelBelt",Vector3.new(2.05,0.32,0.3),CFrame.new(0,-0.12,-0.52),Color3.fromRGB(54,39,31),Enum.Material.Fabric)
    elseif armorId=="Ranger" then
        attach(model,torso,"RangerChest",Vector3.new(2.3,1.8,0.34),CFrame.new(0,0,-0.58),baseColor,Enum.Material.Fabric)
        attach(model,torso,"RangerShoulderL",Vector3.new(0.85,0.55,0.8),CFrame.new(-0.92,0.72,0),Color3.fromRGB(104,125,76),Enum.Material.Fabric,Enum.PartType.Ball)
        attach(model,torso,"RangerShoulderR",Vector3.new(0.85,0.55,0.8),CFrame.new(0.92,0.72,0),Color3.fromRGB(104,125,76),Enum.Material.Fabric,Enum.PartType.Ball)
        attach(model,lower,"RangerBelt",Vector3.new(2.1,0.38,0.35),CFrame.new(0,-0.1,-0.55),Color3.fromRGB(42,55,39),Enum.Material.Fabric)
    elseif armorId=="Moonweave" then
        attach(model,torso,"MoonweaveRobe",Vector3.new(2.25,2.3,0.4),CFrame.new(0,-0.15,-0.55),baseColor,Enum.Material.Fabric)
        attach(model,torso,"MoonBrooch",Vector3.new(0.45,0.45,0.14),CFrame.new(0,0.45,-0.79),Color3.fromRGB(153,174,255),Enum.Material.Neon,Enum.PartType.Ball)
        attach(model,lower,"MoonSkirt",Vector3.new(2.35,1.25,0.55),CFrame.new(0,-0.32,-0.12),Color3.fromRGB(48,43,90),Enum.Material.Fabric)
    elseif armorId=="Knight" then
        attach(model,torso,"KnightBreastplate",Vector3.new(2.5,2.0,0.48),CFrame.new(0,0,-0.55),baseColor,Enum.Material.Metal)
        for side=-1,1,2 do
            attach(model,torso,"KnightPauldron",Vector3.new(1.1,0.72,0.95),CFrame.new(side*1.02,0.75,0),Color3.fromRGB(144,151,169),Enum.Material.Metal,Enum.PartType.Ball)
        end
        attach(model,lower,"KnightFauld",Vector3.new(2.4,0.65,0.42),CFrame.new(0,-0.42,-0.42),Color3.fromRGB(77,83,101),Enum.Material.Metal)
    elseif armorId=="SantaArmor" then
        attach(model,torso,"SantaRedCoat",Vector3.new(2.45,2.1,0.46),CFrame.new(0,0,-0.6),Color3.fromRGB(173,38,53),Enum.Material.Fabric)
        attach(model,torso,"SantaWhiteFurCollar",Vector3.new(2.5,0.38,0.56),CFrame.new(0,0.82,-0.7),Color3.fromRGB(244,239,224),Enum.Material.Fabric)
        attach(model,lower,"SantaBlackBelt",Vector3.new(2.2,0.32,0.38),CFrame.new(0,0.2,-0.58),Color3.fromRGB(40,34,35),Enum.Material.Leather)
        attach(model,lower,"SantaGoldBuckle",Vector3.new(0.55,0.55,0.15),CFrame.new(0,0.2,-0.8),Color3.fromRGB(255,211,95),Enum.Material.Neon,Enum.PartType.Ball)
        attach(model,torso,"SantaBackCape",Vector3.new(2.55,2.5,0.22),CFrame.new(0,-0.05,0.43),Color3.fromRGB(116,25,40),Enum.Material.Fabric)
        if head then
            attach(model,head,"SantaHat",Vector3.new(1.35,0.75,1.3),CFrame.new(0,0.78,0),Color3.fromRGB(180,38,52),Enum.Material.Fabric,Enum.PartType.Ball)
            attach(model,head,"SantaHatFur",Vector3.new(1.45,0.18,1.4),CFrame.new(0,0.56,0),Color3.fromRGB(244,239,224),Enum.Material.Fabric)
            attach(model,head,"SantaHatPom",Vector3.new(0.42,0.42,0.42),CFrame.new(0,1.25,-0.05),Color3.fromRGB(255,248,233),Enum.Material.Fabric,Enum.PartType.Ball)
        end
    elseif armorId=="FrostguardArmor" then
        attach(model,torso,"FrostguardChest",Vector3.new(2.45,2.0,0.5),CFrame.new(0,0,-0.6),Color3.fromRGB(150,207,232),Enum.Material.Ice)
        attach(model,torso,"FrostguardCore",Vector3.new(0.62,0.7,0.16),CFrame.new(0,0.08,-0.88),Color3.fromRGB(166,238,255),Enum.Material.Neon,Enum.PartType.Ball)
        for side=-1,1,2 do
            attach(model,torso,"FrostCrystalPauldron",Vector3.new(0.9,1.0,0.85),CFrame.new(side*1.02,0.72,0)*CFrame.Angles(0,0,math.rad(side*18)),Color3.fromRGB(201,239,250),Enum.Material.Ice,Enum.PartType.Ball)
            attach(model,torso,"FrostCrystalSpike",Vector3.new(0.24,1.25,0.24),CFrame.new(side*1.17,1.35,0)*CFrame.Angles(0,0,math.rad(side*14)),Color3.fromRGB(155,224,248),Enum.Material.Neon)
        end
        attach(model,lower,"FrostguardWaist",Vector3.new(2.35,0.55,0.45),CFrame.new(0,-0.48,-0.45),Color3.fromRGB(105,156,190),Enum.Material.Ice)
    elseif armorId=="ToymakerArmor" then
        attach(model,torso,"ToymakerRedJacket",Vector3.new(2.4,2.0,0.44),CFrame.new(0,0,-0.6),Color3.fromRGB(154,43,50),Enum.Material.Fabric)
        attach(model,torso,"ToymakerGoldTrim",Vector3.new(2.45,0.18,0.5),CFrame.new(0,0.65,-0.84),Color3.fromRGB(246,197,90),Enum.Material.Metal)
        attach(model,lower,"ToymakerBelt",Vector3.new(2.15,0.34,0.38),CFrame.new(0,0.12,-0.56),Color3.fromRGB(57,43,34),Enum.Material.Leather)
        for i=1,3 do
            local gear=attach(model,torso,"ToymakerGear",Vector3.new(0.38,0.38,0.12),CFrame.new(-0.55+(i-1)*0.55,0.05,-0.86),Color3.fromRGB(255,207,92),Enum.Material.Metal,Enum.PartType.Cylinder)
            gear.CFrame*=CFrame.Angles(0,0,math.rad(90))
        end
        attach(model,torso,"ToymakerBackpack",Vector3.new(1.65,1.7,0.55),CFrame.new(0,0.05,0.57),Color3.fromRGB(62,82,69),Enum.Material.Metal)
    elseif armorId=="NorthStarMantle" then
        attach(model,torso,"NorthStarBlueMantle",Vector3.new(2.35,2.25,0.34),CFrame.new(0,-0.1,0.24),Color3.fromRGB(66,99,155),Enum.Material.Fabric)
        attach(model,torso,"NorthStarChest",Vector3.new(2.1,1.4,0.25),CFrame.new(0,0.15,-0.6),Color3.fromRGB(180,213,238),Enum.Material.Fabric)
        attach(model,torso,"NorthStarEmblem",Vector3.new(0.72,0.72,0.16),CFrame.new(0,0.25,-0.78),Color3.fromRGB(255,229,139),Enum.Material.Neon,Enum.PartType.Ball)
        attach(model,lower,"NorthStarCloak",Vector3.new(2.4,1.25,0.2),CFrame.new(0,-0.55,0.3),Color3.fromRGB(87,127,179),Enum.Material.Fabric)
    elseif armorId=="DraconicHeartplate" then
        attach(model,torso,"DraconicChestplate",Vector3.new(2.5,2.15,0.5),CFrame.new(0,0,-0.62),Color3.fromRGB(86,36,43),Enum.Material.Slate)
        for side=-1,1,2 do
            attach(model,torso,"DragonScaleShoulder",Vector3.new(1.0,0.8,0.85),CFrame.new(side*1.0,0.7,0),Color3.fromRGB(119,55,47),Enum.Material.Metal,Enum.PartType.Ball)
            attach(model,torso,"DragonSpine",Vector3.new(0.22,1.25,0.22),CFrame.new(side*0.82,1.2,0.15)*CFrame.Angles(0,0,math.rad(side*20)),Color3.fromRGB(194,79,53),Enum.Material.Metal)
        end
        attach(model,torso,"DragonHeartCore",Vector3.new(0.72,0.8,0.18),CFrame.new(0,0,-0.91),Color3.fromRGB(255,98,58),Enum.Material.Neon,Enum.PartType.Ball)
    elseif armorId=="DeathKnightArmor" or armorId=="DeathKnightRegalia" then
        attach(model,torso,"DeathKnightBlackPlate",Vector3.new(2.55,2.15,0.52),CFrame.new(0,0,-0.6),Color3.fromRGB(39,34,43),Enum.Material.Metal)
        attach(model,torso,"DeathKnightRedSigil",Vector3.new(0.6,0.75,0.18),CFrame.new(0,0.05,-0.9),Color3.fromRGB(194,51,71),Enum.Material.Neon,Enum.PartType.Ball)
        for side=-1,1,2 do
            attach(model,torso,"DeathKnightPauldron",Vector3.new(1.0,0.85,0.9),CFrame.new(side*1.08,0.76,0),Color3.fromRGB(76,63,77),Enum.Material.Metal,Enum.PartType.Ball)
            attach(model,torso,"DeathKnightSpike",Vector3.new(0.22,1.2,0.22),CFrame.new(side*1.14,1.28,0)*CFrame.Angles(0,0,math.rad(side*16)),Color3.fromRGB(180,46,69),Enum.Material.Neon)
        end
        attach(model,lower,"DeathKnightFauld",Vector3.new(2.35,0.68,0.46),CFrame.new(0,-0.48,-0.45),Color3.fromRGB(50,42,53),Enum.Material.Metal)
    elseif armorId=="OathboundMantle" then
        attach(model,torso,"OathboundSilverChest",Vector3.new(2.35,1.85,0.38),CFrame.new(0,0,-0.6),Color3.fromRGB(140,184,209),Enum.Material.Metal)
        attach(model,torso,"OathboundBlueCape",Vector3.new(2.55,2.7,0.22),CFrame.new(0,0.05,0.42),Color3.fromRGB(72,117,154),Enum.Material.Fabric)
        attach(model,torso,"OathboundMedallion",Vector3.new(0.55,0.55,0.15),CFrame.new(0,0.35,-0.85),Color3.fromRGB(202,229,245),Enum.Material.Neon,Enum.PartType.Ball)
        attach(model,lower,"OathboundSash",Vector3.new(2.15,0.35,0.35),CFrame.new(0,-0.3,-0.57),Color3.fromRGB(116,159,193),Enum.Material.Fabric)
    elseif armorId=="AshenCoreArmor" then
        attach(model,torso,"AshenCorePlate",Vector3.new(2.5,2.1,0.48),CFrame.new(0,0,-0.6),Color3.fromRGB(76,71,72),Enum.Material.Slate)
        attach(model,torso,"AshenCoreGlow",Vector3.new(0.6,0.6,0.16),CFrame.new(0,0.05,-0.86),Color3.fromRGB(255,126,61),Enum.Material.Neon,Enum.PartType.Ball)
        for side=-1,1,2 do
            attach(model,torso,"AshenShoulder",Vector3.new(0.95,0.72,0.8),CFrame.new(side*1.02,0.72,0),Color3.fromRGB(95,84,81),Enum.Material.Slate,Enum.PartType.Ball)
        end
    elseif armorId=="Abyssal" then
        attach(model,torso,"AbyssalCarapace",Vector3.new(2.55,2.1,0.5),CFrame.new(0,0,-0.58),baseColor,Enum.Material.Slate)
        for side=-1,1,2 do
            local spike=attach(model,torso,"VoidPauldron",Vector3.new(0.9,1.4,0.85),CFrame.new(side*1.02,0.85,0)*CFrame.Angles(0,0,math.rad(side*18)),Color3.fromRGB(87,54,129),Enum.Material.Metal,Enum.PartType.Block)
            spike.Material=Enum.Material.Neon;spike.Transparency=0.18
        end
        attach(model,torso,"AbyssCore",Vector3.new(0.5,0.65,0.18),CFrame.new(0,0.1,-0.86),Color3.fromRGB(188,91,255),Enum.Material.Neon,Enum.PartType.Ball)
    end
    if leftArm then attach(model,leftArm,"ArmorBracerL",Vector3.new(0.45,0.9,0.48),CFrame.new(0,-0.2,-0.05),baseColor,Enum.Material.Metal) end
    if rightArm then attach(model,rightArm,"ArmorBracerR",Vector3.new(0.45,0.9,0.48),CFrame.new(0,-0.2,-0.05),baseColor,Enum.Material.Metal) end
end
return ArmorVisuals
