--!strict
-- ECLIPSE | Small race identity details, separate from armor visuals.
local RaceVisuals={}
local function attach(folder:Model,base:BasePart,name:string,size:Vector3,offset:CFrame,color:Color3,material:Enum.Material,shape:Enum.PartType?)
    local p=Instance.new("Part");p.Name=name;p.Size=size;p.CFrame=base.CFrame*offset;p.Color=color;p.Material=material
    p.CanCollide=false;p.CanTouch=false;p.CanQuery=false;p.Massless=true;p.CastShadow=false
    if shape then p.Shape=shape end
    p.Parent=folder
    local weld=Instance.new("WeldConstraint");weld.Part0=base;weld.Part1=p;weld.Parent=p
    return p
end
function RaceVisuals.Apply(character:Model,raceId:string)
    local old=character:FindFirstChild("EclipseRaceVisuals");if old then old:Destroy() end
    local folder=Instance.new("Model");folder.Name="EclipseRaceVisuals";folder.Parent=character
    local head=character:FindFirstChild("Head") :: BasePart?
    local torso=character:FindFirstChild("UpperTorso") :: BasePart?
    if not head or not torso then folder:Destroy();return end
    if raceId=="Vesper" then
        for side=-1,1,2 do
            attach(folder,head,"VesperEye",Vector3.new(0.13,0.12,0.08),CFrame.new(side*0.2,0.02,-0.49),Color3.fromRGB(181,101,255),Enum.Material.Neon,Enum.PartType.Ball)
        end
        for side=-1,1,2 do
            attach(folder,torso,"VesperWing",Vector3.new(0.18,2.4,2.2),CFrame.new(side*1.05,0.15,0.85)*CFrame.Angles(math.rad(side*16),0,math.rad(side*12)),Color3.fromRGB(49,36,76),Enum.Material.Fabric)
        end
    elseif raceId=="Drakon" then
        for side=-1,1,2 do
            attach(folder,head,"DrakonHorn",Vector3.new(0.32,1.05,0.32),CFrame.new(side*0.38,0.62,0.02)*CFrame.Angles(0,0,math.rad(side*18)),Color3.fromRGB(65,48,46),Enum.Material.Slate,Enum.PartType.Ball)
            attach(folder,torso,"DrakonScale",Vector3.new(0.22,0.45,0.16),CFrame.new(side*0.8,0.1,-0.65),Color3.fromRGB(148,76,55),Enum.Material.Metal,Enum.PartType.Ball)
        end
        attach(folder,torso,"DrakonCore",Vector3.new(0.42,0.62,0.18),CFrame.new(0,-0.1,-0.72),Color3.fromRGB(230,105,63),Enum.Material.Neon,Enum.PartType.Ball)
    elseif raceId=="Sylvan" then
        for side=-1,1,2 do
            attach(folder,head,"LeafCrown",Vector3.new(0.32,0.95,0.22),CFrame.new(side*0.5,0.55,-0.05)*CFrame.Angles(0,0,math.rad(side*30)),Color3.fromRGB(67,141,91),Enum.Material.Grass,Enum.PartType.Ball)
            attach(folder,torso,"VineMark",Vector3.new(0.14,1.6,0.12),CFrame.new(side*0.83,0.1,-0.63)*CFrame.Angles(0,0,math.rad(side*18)),Color3.fromRGB(75,161,105),Enum.Material.Neon)
        end
    end
end
return RaceVisuals
