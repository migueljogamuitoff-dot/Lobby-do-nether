--!strict
-- ECLIPSE | First encounter population. Builds stylized R15 monster rigs at runtime.
-- Requires the Vale das Cinzas terrain and standard Roblox R15 avatar rig creation.
local Players=game:GetService("Players")
local CollectionService=game:GetService("CollectionService")
local ServerStorage=game:GetService("ServerStorage")
local Workspace=game:GetService("Workspace")
local rng=Random.new(8142)
local generatedWorld=Workspace:WaitForChild("EclipseGeneratedWorld",120)
if not generatedWorld then
    warn("[ECLIPSE] Monster spawner aborted: generated world folder was not created.")
    return
end
local waitStarted=os.clock()
while generatedWorld.Parent and generatedWorld:GetAttribute("WorldReady")~=true and os.clock()-waitStarted<120 do
    task.wait(0.2)
end
if generatedWorld:GetAttribute("WorldReady")~=true then
    warn("[ECLIPSE] Monster spawner aborted: world generation did not finish.")
    return
end

local assets=ServerStorage:FindFirstChild("EclipseAssets") or Instance.new("Folder")
assets.Name="EclipseAssets";assets.Parent=ServerStorage
local monsterAssets=assets:FindFirstChild("Monsters") or Instance.new("Folder")
monsterAssets.Name="Monsters";monsterAssets.Parent=assets
local liveFolder=Workspace:FindFirstChild("EclipseEncounters") or Instance.new("Folder")
liveFolder.Name="EclipseEncounters";liveFolder.Parent=Workspace

local function addWeldPart(parent:Model,base:BasePart,name:string,size:Vector3,offset:CFrame,color:Color3,material:Enum.Material,shape:Enum.PartType?)
    local part=Instance.new("Part");part.Name=name;part.Size=size;part.Color=color;part.Material=material
    part.CanCollide=false;part.CanTouch=false;part.Massless=true;part.CastShadow=true
    if shape then part.Shape=shape end
    part.CFrame=base.CFrame*offset;part.Parent=parent
    local weld=Instance.new("WeldConstraint");weld.Part0=base;weld.Part1=part;weld.Parent=part
    return part
end
local function makeDescription(kind:string)
    local d=Instance.new("HumanoidDescription")
    d.HeadColor=Color3.fromRGB(80,78,91)
    d.LeftArmColor=Color3.fromRGB(61,62,78);d.RightArmColor=d.LeftArmColor
    d.LeftLegColor=Color3.fromRGB(50,50,66);d.RightLegColor=d.LeftLegColor
    d.TorsoColor=Color3.fromRGB(63,61,76)
    d.BodyTypeScale=0.35;d.ProportionScale=0.25
    if kind=="AshWolf" then
        d.HeightScale=0.87;d.WidthScale=0.9;d.DepthScale=1.12;d.HeadScale=1.12
    elseif kind=="HollowStalker" then
        d.HeightScale=1.16;d.WidthScale=0.78;d.DepthScale=0.82;d.HeadScale=0.92
        d.HeadColor=Color3.fromRGB(43,38,65);d.TorsoColor=Color3.fromRGB(48,40,69)
    elseif kind=="RuinKnight" then
        d.HeightScale=1.35;d.WidthScale=1.28;d.DepthScale=1.18;d.HeadScale=1.08
        d.HeadColor=Color3.fromRGB(69,65,78);d.TorsoColor=Color3.fromRGB(58,62,78)
    else
        d.HeightScale=2.1;d.WidthScale=1.75;d.DepthScale=1.8;d.HeadScale=1.35
        d.BodyTypeScale=0.9;d.ProportionScale=0.2
        d.HeadColor=Color3.fromRGB(52,39,63);d.TorsoColor=Color3.fromRGB(55,39,67)
        d.LeftArmColor=d.TorsoColor;d.RightArmColor=d.TorsoColor
        d.LeftLegColor=Color3.fromRGB(36,32,47);d.RightLegColor=d.LeftLegColor
    end
    return d
end
local function decorate(model:Model,kind:string)
    local head=model:FindFirstChild("Head") :: BasePart?
    local torso=model:FindFirstChild("UpperTorso") :: BasePart?
    if head then
        local eyeColor=kind=="AshWolf" and Color3.fromRGB(255,93,52) or Color3.fromRGB(178,90,255)
        for side=-1,1,2 do
            local eye=addWeldPart(model,head,"GlowingEye",Vector3.new(0.16,0.13,0.08),CFrame.new(side*0.2,0.02,-0.49),eyeColor,Enum.Material.Neon,Enum.PartType.Ball)
            eye.CastShadow=false
        end
        if kind~="HollowStalker" then
            for side=-1,1,2 do
                addWeldPart(model,head,"Horn",Vector3.new(0.22,0.85,0.22),CFrame.new(side*0.32,0.58,0.03)*CFrame.Angles(0,0,math.rad(side*16)),Color3.fromRGB(42,37,55),Enum.Material.Slate,Enum.PartType.Block)
            end
        else
            addWeldPart(model,head,"VoidCrown",Vector3.new(0.5,1.1,0.5),CFrame.new(0,0.7,0),Color3.fromRGB(116,68,181),Enum.Material.Neon,Enum.PartType.Ball)
        end
    end
    if torso then
        for i=1,(kind=="AshenWarden" and 7 or 3) do
            local side=(i%2==0) and 1 or -1
            addWeldPart(model,torso,"ArmorSpike",Vector3.new(0.28,0.85,0.32),CFrame.new(side*(0.65+i*0.06),0.45-i*0.12,0.1)*CFrame.Angles(0,0,math.rad(side*26)),Color3.fromRGB(79,61,91),Enum.Material.Metal,Enum.PartType.Block)
        end
    end
    local root=model:FindFirstChild("HumanoidRootPart") :: BasePart?
    if root then root.Transparency=1;root.CanCollide=false end
end
local function groundAt(x:number,z:number)
    local result=Workspace:Raycast(Vector3.new(x,420,z),Vector3.new(0,-650,0))
    return result and result.Position+Vector3.new(0,4,0) or Vector3.new(x,14,z)
end
local function createMonster(id:string,position:Vector3,isBoss:boolean?)
    local kind=id
    local ok,modelOrError=pcall(function()
        return Players:CreateHumanoidModelFromDescriptionAsync(makeDescription(kind),Enum.HumanoidRigType.R15)
    end)
    if not ok or not modelOrError or not modelOrError:IsA("Model") then
        warn("[ECLIPSE] Could not build "..id..": "..tostring(modelOrError));return nil
    end
    local model=modelOrError
    model.Name=isBoss and "AshenWarden" or (id=="AshWolf" and "Lobo das Cinzas" or id=="RuinKnight" and "Cavaleiro da Ruína" or "Perseguidor Oco")
    model:SetAttribute("MonsterId",isBoss and "AshWolf" or id)
    model:SetAttribute("BossId",isBoss and "AshenWarden" or nil)
    model:SetAttribute("IsBoss",isBoss==true)
    local hum=model:FindFirstChildOfClass("Humanoid")
    if hum then
        hum.DisplayName=model.Name;hum.DisplayDistanceType=Enum.HumanoidDisplayDistanceType.Viewer
        hum.BreakJointsOnDeath=false;hum.AutoRotate=true
    end
    decorate(model,kind)
    model.Parent=liveFolder
    model:PivotTo(CFrame.new(position))
    if isBoss then CollectionService:AddTag(model,"EclipseBoss") else CollectionService:AddTag(model,"EclipseMonster") end
    return model
end

local spawnPoints={
    {"AshWolf",Vector3.new(310,0,300)},{"AshWolf",Vector3.new(390,0,350)},
    {"AshWolf",Vector3.new(-320,0,390)},{"AshWolf",Vector3.new(-390,0,330)},
    {"HollowStalker",Vector3.new(450,0,-200)},{"HollowStalker",Vector3.new(-450,0,-310)},
    {"RuinKnight",Vector3.new(390,0,-320)},
}
for _,entry in ipairs(spawnPoints) do
    local p=groundAt(entry[2].X,entry[2].Z)
    local model=createMonster(entry[1],p,false)
    if model and entry[1]=="AshWolf" and not monsterAssets:FindFirstChild("AshWolf") then
        local template=model:Clone()
        CollectionService:RemoveTag(template,"EclipseMonster")
        template.Parent=monsterAssets
    end
end
local bossPosition=groundAt(680,-600)
createMonster("AshenWarden",bossPosition,true)
print("[ECLIPSE] Initial enemy population spawned. Boss: A Sentinela das Cinzas.")
