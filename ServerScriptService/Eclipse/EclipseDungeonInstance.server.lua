--!strict
-- ECLIPSE | Private expedition room builder for matchmaking teleport data.
local Players=game:GetService("Players")
local TeleportService=game:GetService("TeleportService")
local ReplicatedStorage=game:GetService("ReplicatedStorage")
local Workspace=game:GetService("Workspace")
local DUNGEON_OFFSET=Vector3.new(12000,0,0)
local CollectionService=game:GetService("CollectionService")
local defs={
    AshenCrypt={Name="Cripta das Cinzas",Level=10,Waves=3,BossHealth=18000,BossDamage=85,Color=Color3.fromRGB(94,83,78)},
    SunkenCathedral={Name="Catedral Submersa",Level=45,Waves=4,BossHealth=65000,BossDamage=165,Color=Color3.fromRGB(61,110,132)},
    AbyssGate={Name="Portão do Abismo",Level=120,Waves=5,BossHealth=240000,BossDamage=310,Color=Color3.fromRGB(83,43,112)},
    DragonSanctum={Name="Santuário do Dragão",Level=350,Waves=6,BossHealth=950000,BossDamage=650,Color=Color3.fromRGB(135,60,43)},
}
local dungeonId
for _,player in ipairs(Players:GetPlayers()) do
    local data=player:GetJoinData().TeleportData
    if typeof(data)=="table" and typeof(data.EclipseDungeon)=="string" then dungeonId=data.EclipseDungeon;break end
end
if not dungeonId then
    local connection
    connection=Players.PlayerAdded:Connect(function(player)
        local data=player:GetJoinData().TeleportData
        if typeof(data)=="table" and typeof(data.EclipseDungeon)=="string" then dungeonId=data.EclipseDungeon;if connection then connection:Disconnect() end end
    end)
    local start=os.clock()
    while not dungeonId and os.clock()-start<12 do task.wait(0.2) end
    if connection then connection:Disconnect() end
end
local def=dungeonId and defs[dungeonId]
if not def then return end
Workspace:SetAttribute("EclipsePrivateInstance",true)
if Workspace:FindFirstChild("EclipseDungeonInstance") then return end
local arena=Instance.new("Folder");arena.Name="EclipseDungeonInstance";arena.Parent=Workspace
arena:SetAttribute("DungeonId",dungeonId);arena:SetAttribute("DungeonReady",false)
local function part(name:string,size:Vector3,cf:CFrame,color:Color3,material:Enum.Material)
    local p=Instance.new("Part");p.Name=name;p.Size=size;p.CFrame=cf+DUNGEON_OFFSET;p.Color=color;p.Material=material
    p.Anchored=true;p.TopSurface=Enum.SurfaceType.Smooth;p.BottomSurface=Enum.SurfaceType.Smooth;p.Parent=arena
    return p
end
part("DungeonFloor",Vector3.new(250,8,250),CFrame.new(0,-4,0),Color3.fromRGB(35,33,43),Enum.Material.Slate)
for x=-1,1,2 do
    part("DungeonWall",Vector3.new(8,70,250),CFrame.new(x*129,31,0),def.Color,Enum.Material.Rock)
    part("DungeonWall",Vector3.new(250,70,8),CFrame.new(0,31,x*129),def.Color,Enum.Material.Rock)
end
for room=1,3 do
    local z=-75+(room-1)*75
    part("RitualPlatform",Vector3.new(70,2,55),CFrame.new(0,1,z),def.Color:Lerp(Color3.fromRGB(30,25,40),0.45),Enum.Material.Basalt)
    local ring=part("RitualRing",Vector3.new(48,0.4,48),CFrame.new(0,2.2,z),Color3.fromRGB(159,100,204),Enum.Material.Neon)
    ring.Shape=Enum.PartType.Cylinder;ring.Transparency=0.6
    for i=1,4 do
        local angle=i*math.pi/2
        part("Obelisk",Vector3.new(4,16,4),CFrame.new(math.cos(angle)*42,8,z+math.sin(angle)*28),def.Color,Enum.Material.Slate)
    end
end
local spawn=part("DungeonSpawn",Vector3.new(12,1,12),CFrame.new(0,2,-105),Color3.fromRGB(90,180,130),Enum.Material.Neon)
spawn.Transparency=1;spawn.CanCollide=false
local exit=part("DungeonExit",Vector3.new(12,1,12),CFrame.new(0,2,112),Color3.fromRGB(110,180,255),Enum.Material.Neon)
local prompt=Instance.new("ProximityPrompt");prompt.ActionText="Sair da masmorra";prompt.ObjectText="Portal de Retorno";prompt.MaxActivationDistance=14;prompt.Parent=exit
prompt.Triggered:Connect(function(player)
    local ok,err=pcall(function() TeleportService:TeleportAsync(game.PlaceId,{player}) end)
    if not ok then warn("[ECLIPSE] Return teleport failed: "..tostring(err)) end
end)
local function spawnEnemy(index:number,boss:boolean)
    local description=Instance.new("HumanoidDescription")
    description.HeadColor=Color3.fromRGB(55,48,67);description.TorsoColor=def.Color
    description.LeftArmColor=def.Color;description.RightArmColor=def.Color
    description.LeftLegColor=Color3.fromRGB(37,32,47);description.RightLegColor=Color3.fromRGB(37,32,47)
    local ok,model=pcall(function() return Players:CreateHumanoidModelFromDescriptionAsync(description,Enum.HumanoidRigType.R15) end)
    if not ok or not model or not model:IsA("Model") then return end
    model.Name=boss and (def.Name.." • Guardião Final") or ("Sentinela da Masmorra "..index)
    model.Parent=Workspace
    model:SetAttribute("MonsterId","RuinKnight")
    model:SetAttribute("MaxHealth",boss and def.BossHealth or 9000+(index*1800))
    model:SetAttribute("Damage",boss and def.BossDamage or 55+(index*8))
    model:SetAttribute("Speed",boss and 18 or 14)
    model:SetAttribute("XPReward",boss and def.Level*160 or def.Level*8)
    model:SetAttribute("DungeonMob",true)
    local root=model:FindFirstChild("HumanoidRootPart") :: BasePart?
    local hum=model:FindFirstChildOfClass("Humanoid")
    if not root or not hum then model:Destroy();return end
    root.CFrame=CFrame.new((index%2==0 and 32 or -32),5,boss and 75 or (-70+index*27))+DUNGEON_OFFSET
    hum.DisplayName=boss and "GUARDIÃO DA MASMORRA" or "SENTINELA"
    CollectionService:AddTag(model,"EclipseMonster")
    if boss then CollectionService:AddTag(model,"EclipseBoss") end
end
for i=1,def.Waves*2 do spawnEnemy(i,false) end
spawnEnemy(99,true)
for _,player in ipairs(Players:GetPlayers()) do
    local data=player:GetJoinData().TeleportData
    if typeof(data)=="table" and data.EclipseDungeon==dungeonId then
        player.CharacterAdded:Connect(function(character)
            task.wait(1);character:PivotTo(CFrame.new(0,6,-110)+DUNGEON_OFFSET)
        end)
        if player.Character then task.defer(function() player.Character:PivotTo(CFrame.new(0,6,-110)) end) end
    end
end
arena:SetAttribute("DungeonReady",true)
print("[ECLIPSE] Private dungeon instance constructed: "..dungeonId)
