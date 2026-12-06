--!strict
-- ECLIPSE | Procedural armor appearance layer for R15 characters.
local ArmorVisuals={}
local colors={
    Traveler=Color3.fromRGB(82,65,58),
    Ranger=Color3.fromRGB(66,91,65),
    Moonweave=Color3.fromRGB(83,83,145),
    Knight=Color3.fromRGB(105,111,126),
    Abyssal=Color3.fromRGB(49,34,77),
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
    local lower=character:FindFirstChild("LowerTorso") :: BasePart?
    local leftArm=character:FindFirstChild("LeftUpperArm") :: BasePart?
    local rightArm=character:FindFirstChild("RightUpperArm") :: BasePart?
    if not torso or not lower then model:Destroy();return end
    if armorId=="Traveler" then
        attach(model,torso,"LeatherVest",Vector3.new(2.15,1.7,0.28),CFrame.new(0,0,-0.58),baseColor,Enum.Material.Leather)
        attach(model,lower,"TravelBelt",Vector3.new(2.05,0.32,0.3),CFrame.new(0,-0.12,-0.52),Color3.fromRGB(54,39,31),Enum.Material.Leather)
    elseif armorId=="Ranger" then
        attach(model,torso,"RangerChest",Vector3.new(2.3,1.8,0.34),CFrame.new(0,0,-0.58),baseColor,Enum.Material.Leather)
        attach(model,torso,"RangerShoulderL",Vector3.new(0.85,0.55,0.8),CFrame.new(-0.92,0.72,0),Color3.fromRGB(104,125,76),Enum.Material.Leather,Enum.PartType.Ball)
        attach(model,torso,"RangerShoulderR",Vector3.new(0.85,0.55,0.8),CFrame.new(0.92,0.72,0),Color3.fromRGB(104,125,76),Enum.Material.Leather,Enum.PartType.Ball)
        attach(model,lower,"RangerBelt",Vector3.new(2.1,0.38,0.35),CFrame.new(0,-0.1,-0.55),Color3.fromRGB(42,55,39),Enum.Material.Leather)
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
    elseif armorId=="Abyssal" then
        attach(model,torso,"AbyssalCarapace",Vector3.new(2.55,2.1,0.5),CFrame.new(0,0,-0.58),baseColor,Enum.Material.Slate)
        for side=-1,1,2 do
            local spike=attach(model,torso,"VoidPauldron",Vector3.new(0.9,1.4,0.85),CFrame.new(side*1.02,0.85,0)*CFrame.Angles(0,0,math.rad(side*18)),Color3.fromRGB(87,54,129),Enum.Material.Metal,Enum.PartType.Wedge)
            spike.Material=Enum.Material.Neon;spike.Transparency=0.18
        end
        attach(model,torso,"AbyssCore",Vector3.new(0.5,0.65,0.18),CFrame.new(0,0.1,-0.86),Color3.fromRGB(188,91,255),Enum.Material.Neon,Enum.PartType.Ball)
    end
    if leftArm then attach(model,leftArm,"ArmorBracerL",Vector3.new(0.45,0.9,0.48),CFrame.new(0,-0.2,-0.05),baseColor,Enum.Material.Metal) end
    if rightArm then attach(model,rightArm,"ArmorBracerR",Vector3.new(0.45,0.9,0.48),CFrame.new(0,-0.2,-0.05),baseColor,Enum.Material.Metal) end
end
return ArmorVisuals
