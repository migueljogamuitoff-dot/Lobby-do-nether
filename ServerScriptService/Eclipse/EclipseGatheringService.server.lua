--!strict
-- ECLIPSE | Server-authoritative world professions and gathering nodes.
local ReplicatedStorage=game:GetService("ReplicatedStorage")
local Workspace=game:GetService("Workspace")
local CollectionService=game:GetService("CollectionService")
local Catalog=require(ReplicatedStorage:WaitForChild("Shared"):WaitForChild("EclipseCatalog"))
local world=Workspace:WaitForChild("EclipseGeneratedWorld",120)
if not world then warn("[ECLIPSE] Gathering service: missing world.");return end
local started=os.clock()
while world.Parent and world:GetAttribute("WorldReady")~=true and os.clock()-started<120 do task.wait(0.2) end
if world:GetAttribute("WorldReady")~=true then return end
local root=Workspace:FindFirstChild("EclipseGatheringNodes") or Instance.new("Folder")
root.Name="EclipseGatheringNodes";root.Parent=Workspace
local remoteFolder=ReplicatedStorage:FindFirstChild("EclipseGathering") or Instance.new("Folder")
remoteFolder.Name="EclipseGathering";remoteFolder.Parent=ReplicatedStorage
local notice=remoteFolder:FindFirstChild("Notice") or Instance.new("RemoteEvent")
notice.Name="Notice";notice.Parent=remoteFolder
if root:GetAttribute("Built")==true then return end
local rng=Random.new()
local function ground(pos:Vector3)
    local hit=Workspace:Raycast(pos+Vector3.new(0,100,0),Vector3.new(0,-260,0))
    return hit and hit.Position or pos
end
local rewardTables={
    Tree={{"WoodLog",2,5,100}},
    Ore={{"CopperOre",1,3,45},{"IronOre",1,2,25},{"AshenOre",1,2,20},{"DungeonKey",1,1,10}},
    Herb={{"HealingHerb",1,2,50},{"Moonpetal",1,2,15},{"Carrot",1,3,35}},
    Fishing={{"RiverFish",1,3,65},{"SilverCarp",1,2,25},{"MoonEel",1,1,10}},
    Hunt={{"RawMeat",1,3,55},{"Leather",1,2,35},{"BeastCore",1,1,10}},
}
local function reward(kind:string)
    local ticket=rng:NextInteger(1,100);local sum=0
    for _,row in ipairs(rewardTables[kind]) do
        sum+=row[4]
        if ticket<=sum then return row[1],rng:NextInteger(row[2],row[3]) end
    end
    return rewardTables[kind][1][1],1
end
local function makeNode(kind:string,pos:Vector3,index:number)
    local base=ground(pos)
    local model=Instance.new("Model");model.Name=kind.."Node_"..index;model.Parent=root
    local part=Instance.new("Part");part.Name="Resource";part.Anchored=true;part.CanCollide=true
    part.Size=Vector3.new(3,3,3);part.Position=base+Vector3.new(0,1.5,0)
    if kind=="Tree" then
        part.Size=Vector3.new(2.2,12,2.2);part.Position=base+Vector3.new(0,6,0);part.Color=Color3.fromRGB(92,64,45);part.Material=Enum.Material.Wood
        local crown=Instance.new("Part");crown.Name="Canopy";crown.Shape=Enum.PartType.Ball;crown.Size=Vector3.new(10,9,10)
        crown.Position=base+Vector3.new(0,13,0);crown.Anchored=true;crown.CanCollide=false;crown.Color=Color3.fromRGB(51,111,67);crown.Material=Enum.Material.Grass;crown.Parent=model
        CollectionService:AddTag(crown,"EclipseTree")
    elseif kind=="Ore" then
        part.Size=Vector3.new(5,3.8,4.5);part.Shape=Enum.PartType.Ball;part.Color=Color3.fromRGB(105,112,133);part.Material=Enum.Material.Slate
        local crystal=Instance.new("Part");crystal.Name="OreCrystal";crystal.Size=Vector3.new(0.9,3.1,0.9)
        crystal.CFrame=part.CFrame*CFrame.new(0,2,0)*CFrame.Angles(0,0,math.rad(18));crystal.Anchored=true
        crystal.CanCollide=false;crystal.Color=Color3.fromRGB(112,197,221);crystal.Material=Enum.Material.Neon;crystal.Parent=model
    elseif kind=="Herb" then
        part.Size=Vector3.new(2.4,1.2,2.4);part.Shape=Enum.PartType.Ball;part.Position=base+Vector3.new(0,0.7,0)
        part.Color=Color3.fromRGB(100,183,109);part.Material=Enum.Material.Grass
        CollectionService:AddTag(part,"EclipseWindBush")
        part:SetAttribute("WindStrength",0.075)
    elseif kind=="Fishing" then
        part.Size=Vector3.new(3,0.5,3);part.Shape=Enum.PartType.Cylinder;part.Position=base+Vector3.new(0,0.35,0)
        part.Transparency=0.35;part.Color=Color3.fromRGB(81,164,219);part.Material=Enum.Material.Neon
    else
        part.Size=Vector3.new(2.5,1.4,2.2);part.Shape=Enum.PartType.Ball;part.Position=base+Vector3.new(0,0.8,0)
        part.Color=Color3.fromRGB(126,91,74);part.Material=Enum.Material.SmoothPlastic
    end
    part.Parent=model
    model:SetAttribute("GatherKind",kind)
    CollectionService:AddTag(model,"EclipseGatherNode")
    local prompt=Instance.new("ProximityPrompt");prompt.Name="GatherPrompt"
    prompt.ActionText=kind=="Tree" and "Cortar madeira" or kind=="Ore" and "Minerar" or kind=="Herb" and "Coletar ervas" or kind=="Fishing" and "Pescar" or "Rastrear caça"
    prompt.ObjectText=kind=="Tree" and "Árvore" or kind=="Ore" and "Veio mineral" or kind=="Herb" and "Ervas" or kind=="Fishing" and "Ponto de pesca" or "Rastros"
    prompt.HoldDuration=kind=="Fishing" and 1.4 or 0.8;prompt.MaxActivationDistance=12;prompt.RequiresLineOfSight=false;prompt.Parent=part
    local ready=true
    prompt.Triggered:Connect(function(player)
        if not ready then return end
        local character=player.Character
        if not character then return end
        local playerRoot=character:FindFirstChild("HumanoidRootPart") :: BasePart?
        if not playerRoot or (playerRoot.Position-part.Position).Magnitude>14 then return end
        local level=player:GetAttribute("EclipseLevel") or 1
        local minimum=kind=="Ore" and 3 or kind=="Fishing" and 2 or kind=="Hunt" and 4 or 1
        if level<minimum then notice:FireClient(player,"Requisito: nível "..minimum.." para esta atividade.");return end
        if kind=="Herb" then
            character:SetAttribute("EclipsePlanting",true)
            task.delay(1.45,function() if character.Parent then character:SetAttribute("EclipsePlanting",false) end end)
        end
        local api=_G.EclipseProfileService
        if not api or not api.AddItem then return end
        local item,amount=reward(kind)
        local professionBonus=player:GetAttribute("EclipseDynastyGathering") or 0
        if player:GetAttribute("EclipseClass")=="Miner" and kind=="Ore" then professionBonus+=35 end
        if player:GetAttribute("EclipseClass")=="BeastTamer" and kind=="Hunt" then professionBonus+=15 end
        local rarityBonus=math.clamp(player:GetAttribute("EclipseRarityGatherChance") or 0,0,1)
        if rng:NextNumber()<rarityBonus then amount+=1 end
        amount=math.clamp(amount+(professionBonus>=30 and 1 or 0),1,8)
        if not api.AddItem(player,item,amount) then notice:FireClient(player,"Seu inventário não reconheceu o recurso.");return end
        if api.AddXP then api.AddXP(player,kind=="Hunt" and 25 or kind=="Ore" and 20 or kind=="Fishing" and 16 or 12) end
        notice:FireClient(player,"+"..amount.." "..item.." • "..(kind=="Tree" and "Coleta de madeira" or kind=="Ore" and "Mineração" or kind=="Herb" and "Herbalismo" or kind=="Fishing" and "Pesca" or "Caça"))
        ready=false;prompt.Enabled=false
        task.delay(rng:NextNumber(35,80),function()
            if not model.Parent then return end
            ready=true;prompt.Enabled=true
        end)
    end)
end
local nodes={
    Tree={Vector3.new(-100,0,80),Vector3.new(-120,0,125),Vector3.new(110,0,90),Vector3.new(125,0,130),Vector3.new(-90,0,-105),Vector3.new(95,0,-115),
        Vector3.new(-240,0,35),Vector3.new(240,0,35),Vector3.new(-230,0,240),Vector3.new(230,0,240),Vector3.new(-225,0,-230),Vector3.new(225,0,-230)},
    Ore={Vector3.new(-155,0,145),Vector3.new(155,0,145),Vector3.new(-310,0,-90),Vector3.new(310,0,-90),Vector3.new(-355,0,210),Vector3.new(355,0,210)},
    Herb={Vector3.new(-70,0,210),Vector3.new(70,0,215),Vector3.new(-285,0,10),Vector3.new(285,0,10),Vector3.new(-330,0,-260),Vector3.new(330,0,-260)},
    Fishing={Vector3.new(-35,0,375),Vector3.new(20,0,390),Vector3.new(65,0,370),Vector3.new(-55,0,360)},
    Hunt={Vector3.new(-420,0,90),Vector3.new(420,0,90),Vector3.new(-410,0,-310),Vector3.new(410,0,-310)},
}
for kind,list in pairs(nodes) do for i,pos in ipairs(list) do makeNode(kind,pos,i) end end
root:SetAttribute("Built",true)
print("[ECLIPSE] Forestry, mining, fishing, herb gathering and hunting nodes generated.")
