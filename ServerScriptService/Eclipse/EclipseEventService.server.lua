--!strict
-- ECLIPSE | Live world events controlled by the owner panel.
local Players=game:GetService("Players")
local ReplicatedStorage=game:GetService("ReplicatedStorage")
local ServerStorage=game:GetService("ServerStorage")
local Workspace=game:GetService("Workspace")
local CollectionService=game:GetService("CollectionService")
local Debris=game:GetService("Debris")
local DataStoreService=game:GetService("DataStoreService")
local HttpService=game:GetService("HttpService")
local TeleportService=game:GetService("TeleportService")
local Lighting=game:GetService("Lighting")
local Catalog=require(ReplicatedStorage:WaitForChild("Shared"):WaitForChild("EclipseCatalog"))
local dynasty=require(ReplicatedStorage:WaitForChild("Shared"):WaitForChild("EclipseDynastyCatalog"))
local folder=ReplicatedStorage:FindFirstChild("EclipseEvents") or Instance.new("Folder")
folder.Name="EclipseEvents";folder.Parent=ReplicatedStorage
local notice=folder:FindFirstChild("Notice") or Instance.new("RemoteEvent");notice.Name="Notice";notice.Parent=folder
local stateRemote=folder:FindFirstChild("State") or Instance.new("RemoteEvent");stateRemote.Name="State";stateRemote.Parent=folder
local signals=ServerStorage:FindFirstChild("EclipseSignals") or Instance.new("Folder");signals.Name="EclipseSignals";signals.Parent=ServerStorage
local control=signals:FindFirstChild("EventControl") or Instance.new("BindableEvent");control.Name="EventControl";control.Parent=signals
local rng=Random.new()
local globalClaimStore=DataStoreService:GetDataStore("EclipseGlobalEventClaims_v1")
local function claimGlobalEventReward(kind:string,player:Player)
    local token=HttpService:GenerateGUID(false)
    local key=kind.."_"..tostring(math.floor(os.time()/3600))
    local ok,result=pcall(function()
        return globalClaimStore:UpdateAsync(key,function(previous)
            if previous~=nil then return previous end
            return {Token=token,UserId=player.UserId,PlayerName=player.Name,ClaimedAt=os.time()}
        end)
    end)
    if not ok then
        warn("[ECLIPSE] Global reward claim failed: "..tostring(result))
        return false
    end
    return typeof(result)=="table" and result.Token==token
end
local activeId:string?=nil
local expiresAt=0
local eventToken=0
local liveFolder:Folder?
local originalTreeColors:{[BasePart]:Color3}={}
local unicornSpawned=false
local unicornClaimed=false
local unicornRollPassed=false
local dragonInvaded=false
local bloodSwordRollPassed=false
local bloodSwordSpawned=false
local meteorBabyRollPassed=false
local meteorBabySpawned=false
local activeHeadlessRider:Model?=nil

local eventNames={
    NightOfDead="A Noite dos Mortos",
    CherryFestival="Festival Cherry",
    BloodMoon="Lua de Sangue",
    MeteorShower="Chuva de Meteoros",
    GoldRush="Corrida do Ouro",
    DoubleXP="Experiência em Dobro",
    DragonInvasion="Invasão Dracônica",
    ChristmasFestival="Festival de Natal",
}
local function broadcast(message:string)
    notice:FireAllClients(message)
end
local function currentPlayers()
    local out={}
    for _,p in ipairs(Players:GetPlayers()) do if p.Character and p.Character:FindFirstChild("HumanoidRootPart") then table.insert(out,p) end end
    return out
end
local function worldPositionNearPlayer(radius:number)
    local list=currentPlayers()
    if #list==0 then return Vector3.new(0,20,0) end
    local chosen=list[rng:NextInteger(1,#list)]
    local root=chosen.Character and chosen.Character:FindFirstChild("HumanoidRootPart") :: BasePart?
    if not root then return Vector3.new(0,20,0) end
    local angle=rng:NextNumber(0,math.pi*2)
    local distance=rng:NextNumber(radius*0.55,radius)
    return root.Position+Vector3.new(math.cos(angle)*distance,0,math.sin(angle)*distance)
end
local function terrainPosition(x:number,z:number)
    local params=RaycastParams.new()
    params.FilterType=Enum.RaycastFilterType.Include
    params.FilterDescendantsInstances={Workspace.Terrain}
    local hit=Workspace:Raycast(Vector3.new(x,650,z),Vector3.new(0,-1300,0),params)
    return hit and hit.Position or Vector3.new(x,10,z)
end
local function randomMapPosition()
    for _=1,24 do
        local x=rng:NextNumber(-820,820)
        local z=rng:NextNumber(-820,820)
        local point=terrainPosition(x,z)
        if point.Y<340 then return point end
    end
    return terrainPosition(0,0)
end
local specialSettlements={
    Greywatch=Vector3.new(0,0,165),
    Oakgrove=Vector3.new(-280,0,300),
    Lakefall=Vector3.new(280,0,300),
    Ashport=Vector3.new(0,0,-350),
}
local function headlessSpawnPosition(location:string?,admin:Player?)
    if location=="Front" then
        local root=admin and admin.Character and admin.Character:FindFirstChild("HumanoidRootPart") :: BasePart?
        if root then
            local target=root.Position+root.CFrame.LookVector*72
            return terrainPosition(target.X,target.Z)
        end
    elseif location=="Random" or location==nil or location=="" then
        return randomMapPosition()
    end
    local realm=dynasty.Kingdoms[location]
    if realm and typeof(realm.Position)=="Vector3" then
        return terrainPosition(realm.Position.X,realm.Position.Z)
    end
    local settlement=specialSettlements[location]
    if settlement then return terrainPosition(settlement.X,settlement.Z) end
    return randomMapPosition()
end

local function makeHumanoidModel(name:string,color:Color3,position:Vector3)
    local desc=Instance.new("HumanoidDescription")
    desc.HeadColor=Color3.fromRGB(87,73,77);desc.TorsoColor=color
    desc.LeftArmColor=color;desc.RightArmColor=color
    desc.LeftLegColor=Color3.fromRGB(42,35,42);desc.RightLegColor=Color3.fromRGB(42,35,42)
    desc.BodyTypeScale=0.3;desc.ProportionScale=0.2
    local ok,model=pcall(function() return Players:CreateHumanoidModelFromDescriptionAsync(desc,Enum.HumanoidRigType.R15) end)
    if not ok or not model or not model:IsA("Model") then return nil end
    model.Name=name;model.Parent=liveFolder or Workspace;model:PivotTo(CFrame.new(position+Vector3.new(0,4,0)))
    local hum=model:FindFirstChildOfClass("Humanoid")
    local root=model:FindFirstChild("HumanoidRootPart") :: BasePart?
    if not hum or not root then model:Destroy();return nil end
    return model,hum,root
end
local function spawnUndead(index:number)
    local model,hum,root=makeHumanoidModel("Morto-Vivo "..index,Color3.fromRGB(91,91,78),worldPositionNearPlayer(85))
    if not model or not hum or not root then return end
    model:SetAttribute("MonsterId","RuinKnight");model:SetAttribute("MaxHealth",12500)
    model:SetAttribute("Damage",115);model:SetAttribute("Speed",17);model:SetAttribute("XPReward",260)
    model:SetAttribute("AttackDelay",1.8);model:SetAttribute("EclipseUndead",true)
    hum.DisplayName="MORTO-VIVO";CollectionService:AddTag(model,"EclipseUndead");CollectionService:AddTag(model,"EclipseMonster")
    local head=model:FindFirstChild("Head") :: BasePart?
    if head then
        local eyes=Instance.new("PointLight");eyes.Color=Color3.fromRGB(124,255,91);eyes.Brightness=1.4;eyes.Range=7;eyes.Parent=head
    end
    if liveFolder then
        local ref=Instance.new("ObjectValue");ref.Name="EventSpawn";ref.Value=model;ref.Parent=liveFolder
    end
end
local function addWeld(parent:Model,root:BasePart,name:string,size:Vector3,offset:CFrame,color:Color3,material:Enum.Material,shape:Enum.PartType?)
    local p=Instance.new("Part");p.Name=name;p.Size=size;p.CFrame=root.CFrame*offset;p.Color=color;p.Material=material
    p.CanCollide=false;p.CanTouch=false;p.Massless=true;p.Parent=parent
    if shape then p.Shape=shape end
    local w=Instance.new("WeldConstraint");w.Part0=root;w.Part1=p;w.Parent=p
    return p
end
local function spawnHeadlessRider(position:Vector3?)
    if activeHeadlessRider and activeHeadlessRider.Parent then
        local activeHumanoid=activeHeadlessRider:FindFirstChildOfClass("Humanoid")
        if activeHumanoid and activeHumanoid.Health>0 then return activeHeadlessRider end
        activeHeadlessRider=nil
    end
    local spawnAt=position or randomMapPosition()
    local model,hum,root=makeHumanoidModel("CAVALEIRO SEM CABEÇA • NÍVEL 2000",Color3.fromRGB(24,22,30),spawnAt)
    if not model or not hum or not root then return nil end
    activeHeadlessRider=model
    model:SetAttribute("EclipseHeadlessKnight",true);model:SetAttribute("BossId","DeathKnight");model:SetAttribute("EclipseBossMaterial","DeathKnightFragment")
    model:SetAttribute("MonsterId","RuinKnight");model:SetAttribute("MaxHealth",2500000)
    model:SetAttribute("Damage",2000);model:SetAttribute("Speed",26);model:SetAttribute("XPReward",30000)
    model:SetAttribute("AttackDelay",1.25);model:SetAttribute("EclipseBossLevel",2000);model:SetAttribute("EclipseUndeadBoss",true)
    hum.DisplayName="CAVALEIRO SEM CABEÇA • LV. 2000"
    local riderHead=model:FindFirstChild("Head") :: BasePart?
    if riderHead then
        riderHead.Transparency=1;riderHead.CanCollide=false
        for _,child in ipairs(riderHead:GetChildren()) do if child:IsA("Decal") or child:IsA("Accessory") then child:Destroy() end end
        local soulFire=Instance.new("Fire");soulFire.Name="HeadlessSoulFlame";soulFire.Color=Color3.fromRGB(255,85,45)
        soulFire.SecondaryColor=Color3.fromRGB(171,27,67);soulFire.Size=5;soulFire.Heat=7;soulFire.Parent=riderHead
    end
    local horse=addWeld(model,root,"HeadlessHorseBody",Vector3.new(4.4,2.3,6.3),CFrame.new(0,-2.6,0.2),Color3.fromRGB(20,17,24),Enum.Material.SmoothPlastic)
    addWeld(model,root,"HorseChest",Vector3.new(2.7,2.2,2.5),CFrame.new(0,-2.15,-2.75),Color3.fromRGB(27,21,29),Enum.Material.SmoothPlastic)
    addWeld(model,root,"NeckStump",Vector3.new(1.1,2.0,1.1),CFrame.new(0,-1.2,-3.25),Color3.fromRGB(39,25,31),Enum.Material.Slate)
    for x=-1,1,2 do for z=-1,1,2 do
        addWeld(model,root,"NightmareHorseLeg",Vector3.new(0.7,3.1,0.8),CFrame.new(x*1.35,-4.2,z*2.0),Color3.fromRGB(16,14,20),Enum.Material.SmoothPlastic)
    end end
    local fire=Instance.new("Fire");fire.Name="HellfireMane";fire.Color=Color3.fromRGB(255,76,31);fire.SecondaryColor=Color3.fromRGB(149,28,75)
    fire.Heat=9;fire.Size=8;fire.Parent=horse
    local glow=Instance.new("PointLight");glow.Color=Color3.fromRGB(255,61,32);glow.Range=24;glow.Brightness=2.4;glow.Parent=horse
    addWeld(model,root,"RiderCape",Vector3.new(3.3,4.5,0.25),CFrame.new(0,0.2,1.45)*CFrame.Angles(math.rad(-12),0,0),Color3.fromRGB(63,17,38),Enum.Material.Fabric)
    local scythe=addWeld(model,root,"RiderScythe",Vector3.new(0.25,6,0.25),CFrame.new(1.65,0,-1.15)*CFrame.Angles(0,0,math.rad(28)),Color3.fromRGB(70,67,79),Enum.Material.Metal)
    local blade=addWeld(model,root,"ScytheBlade",Vector3.new(2.4,0.28,0.35),CFrame.new(2.3,2.3,-1.2)*CFrame.Angles(0,0,math.rad(-15)),Color3.fromRGB(195,61,84),Enum.Material.Neon)
    local label=Instance.new("BillboardGui");label.Size=UDim2.fromOffset(320,55);label.StudsOffset=Vector3.new(0,6.5,0);label.AlwaysOnTop=true;label.Parent=root
    local text=Instance.new("TextLabel");text.Size=UDim2.fromScale(1,1);text.BackgroundTransparency=1
    text.Text="☠ CAVALEIRO SEM CABEÇA • NÍVEL 2000";text.TextColor3=Color3.fromRGB(255,72,82)
    text.TextStrokeTransparency=0.2;text.Font=Enum.Font.GothamBlack;text.TextSize=15;text.Parent=label
    CollectionService:AddTag(model,"EclipseUndead");CollectionService:AddTag(model,"EclipseMonster");CollectionService:AddTag(model,"EclipseBoss")
    hum.Died:Connect(function()
        if activeHeadlessRider==model then activeHeadlessRider=nil end
        local killerId=model:GetAttribute("LastDamagerUserId")
        local killer=typeof(killerId)=="number" and Players:GetPlayerByUserId(killerId)
        if not killer then Debris:AddItem(model,25);return end
        local dropRng=Random.new()
        local adventure=_G.EclipseAdventureService
        local dynastyAPI=_G.EclipseDynastyService
        local inventory=_G.EclipseProfileService
        local necromancy=_G.EclipseNecromancyService
        if necromancy and necromancy.OnMonsterDefeated then necromancy.OnMonsterDefeated(killer,model,{Health=2500000},true) end
        local deathPet=Catalog.Pets and Catalog.Pets.DeathKnightPet
        local luck=math.clamp(killer:GetAttribute("EclipseLuckDropBonus") or 0,0,0.4)
        if deathPet and inventory and inventory.AddItem and dropRng:NextNumber()<=deathPet.Chance*(1+luck) then
            inventory.AddItem(killer,deathPet.Id,1)
            notice:FireClient(killer,"☠ Você encontrou o mascote Mini Cavaleiro Sem Cabeça! (0,001%)")
        end
        if dropRng:NextInteger(1,100)<=5 and adventure and adventure.OwnArmor then
            adventure.OwnArmor(killer,"DeathKnightArmor")
            notice:FireClient(killer,"☠ A Armadura do Cavaleiro Sem Cabeça caiu! (5%)")
        end
        if dropRng:NextInteger(1,100)==1 and inventory and inventory.AddItem then
            inventory.AddItem(killer,"DeathKnightBlade",1)
            notice:FireClient(killer,"⚔ A Ceifadora do Cavaleiro foi sua! (1%)")
        end
        if dropRng:NextInteger(1,100000)==1 and dynastyAPI and dynastyAPI.OwnMount and claimGlobalEventReward("DeathKnightHorse",killer) then
            dynastyAPI.OwnMount(killer,"DeathKnightHorse")
            notice:FireAllClients("O Corcel do Cavaleiro Sem Cabeça foi domado por "..killer.Name.."! (0,001%)")
        end
        Debris:AddItem(model,25)
    end)
    return model
end
local function spawnDragonBoss()
    local model,hum,root=makeHumanoidModel("DRAGÃO INVASOR • NÍVEL 1200",Color3.fromRGB(95,41,34),worldPositionNearPlayer(145))
    if not model or not hum or not root then return nil end
    model:SetAttribute("MonsterId","RuinKnight");model:SetAttribute("MaxHealth",1800000)
    model:SetAttribute("Damage",950);model:SetAttribute("Speed",21);model:SetAttribute("XPReward",12000)
    model:SetAttribute("AttackDelay",1.4);model:SetAttribute("EclipseDragonBoss",true);model:SetAttribute("EclipseBossMaterial","DragonHeart");model:SetAttribute("EclipseBossBonusMaterial","DragonScale");model:SetAttribute("EclipseBossBonusChance",1);model:SetAttribute("EclipseBossBonusMin",2);model:SetAttribute("EclipseBossBonusMax",4)
    hum.DisplayName="DRAGÃO INVASOR • LV. 1200"
    local body=addWeld(model,root,"DragonChest",Vector3.new(3.8,3.2,7.2),CFrame.new(0,-0.3,0.4),Color3.fromRGB(71,32,38),Enum.Material.Slate)
    addWeld(model,root,"DragonNeck",Vector3.new(2.0,2.8,3.4),CFrame.new(0,0.9,-3.9)*CFrame.Angles(math.rad(-18),0,0),Color3.fromRGB(99,42,40),Enum.Material.Slate)
    local head=addWeld(model,root,"DragonHead",Vector3.new(2.6,2.0,2.9),CFrame.new(0,1.5,-5.8),Color3.fromRGB(109,43,39),Enum.Material.Slate)
    for side=-1,1,2 do
        addWeld(model,root,"DragonHorn",Vector3.new(0.4,2.1,0.4),CFrame.new(side*0.85,2.7,-5.3)*CFrame.Angles(0,0,math.rad(side*28)),Color3.fromRGB(42,31,37),Enum.Material.Slate)
        addWeld(model,root,"DragonEye",Vector3.new(0.18,0.18,0.18),CFrame.new(side*0.83,1.75,-7.12),Color3.fromRGB(255,155,54),Enum.Material.Neon,Enum.PartType.Ball)
        addWeld(model,root,"DragonWing",Vector3.new(0.35,4.2,8.5),CFrame.new(side*2.8,2.6,0.8)*CFrame.Angles(0,0,math.rad(side*16)),Color3.fromRGB(78,35,42),Enum.Material.Slate)
        addWeld(model,root,"DragonWingSpine",Vector3.new(0.22,5.0,0.25),CFrame.new(side*3.7,2.6,-0.3)*CFrame.Angles(0,0,math.rad(side*28)),Color3.fromRGB(255,110,50),Enum.Material.Neon)
    end
    addWeld(model,root,"DragonTail",Vector3.new(1.0,1.1,8.2),CFrame.new(0,-0.8,7.3)*CFrame.Angles(math.rad(8),0,0),Color3.fromRGB(57,27,37),Enum.Material.Slate)
    local fire=Instance.new("Fire");fire.Color=Color3.fromRGB(255,94,46);fire.SecondaryColor=Color3.fromRGB(135,29,32);fire.Size=12;fire.Heat=11;fire.Parent=head
    local glow=Instance.new("PointLight");glow.Color=Color3.fromRGB(255,86,41);glow.Range=30;glow.Brightness=2.6;glow.Parent=head
    CollectionService:AddTag(model,"EclipseMonster");CollectionService:AddTag(model,"EclipseBoss")
    return model
end
local function spawnBloodSword()
    if not liveFolder or bloodSwordSpawned then return end
    bloodSwordSpawned=true
    local base=worldPositionNearPlayer(620)
    local ground=Workspace:Raycast(base+Vector3.new(0,150,0),Vector3.new(0,-360,0))
    local pos=ground and ground.Position or base
    local altar=Instance.new("Model");altar.Name="AltarOfTheRedMoon";altar.Parent=liveFolder;CollectionService:AddTag(altar,"EclipseVFX")
    local plinth=Instance.new("Part");plinth.Name="BloodMoonAltar";plinth.Size=Vector3.new(8,3,8)
    plinth.Position=pos+Vector3.new(0,1.5,0);plinth.Anchored=true;plinth.Material=Enum.Material.Slate
    plinth.Color=Color3.fromRGB(49,28,39);plinth.Parent=altar
    local rune=Instance.new("Part");rune.Name="BloodRune";rune.Shape=Enum.PartType.Cylinder
    rune.Size=Vector3.new(0.25,9,9);rune.CFrame=plinth.CFrame*CFrame.new(0,1.7,0)*CFrame.Angles(0,0,math.rad(90))
    rune.Anchored=true;rune.CanCollide=false;rune.Material=Enum.Material.Neon;rune.Color=Color3.fromRGB(181,33,58);rune.Parent=altar
    local sword=Instance.new("Part");sword.Name="BloodMoonSwordDisplay";sword.Size=Vector3.new(0.32,5.5,0.5)
    sword.CFrame=plinth.CFrame*CFrame.new(0,5.3,0)*CFrame.Angles(0,0,math.rad(-12))
    sword.Anchored=true;sword.CanCollide=false;sword.Material=Enum.Material.Neon;sword.Color=Color3.fromRGB(184,35,61);sword.Parent=altar
    local aura=Instance.new("PointLight");aura.Color=Color3.fromRGB(255,43,67);aura.Range=34;aura.Brightness=2.4;aura.Parent=sword
    local sparks=Instance.new("Sparkles");sparks.SparkleColor=Color3.fromRGB(255,100,122);sparks.Parent=sword
    local prompt=Instance.new("ProximityPrompt");prompt.ActionText="Reivindicar lâmina";prompt.ObjectText="Lâmina da Lua Sangrenta"
    prompt.HoldDuration=3;prompt.MaxActivationDistance=12;prompt.RequiresLineOfSight=false;prompt.Parent=plinth
    local claimed=false
    local claiming=false
    prompt.Triggered:Connect(function(player)
        if claimed or claiming or not prompt.Enabled then return end
        claiming=true
        local profile=_G.EclipseProfileService
        if not profile or not profile.AddItem then claiming=false;return end
        if not claimGlobalEventReward("BloodMoonSword",player) then
            claiming=false
            notice:FireClient(player,"Outra pessoa já reivindicou a Lâmina da Lua Sangrenta neste dia do mundo.")
            return
        end
        if profile.AddItem(player,"BloodMoonEdge",1) then
            claimed=true;prompt.Enabled=false
            broadcast(player.Name.." encontrou a Lâmina da Lua Sangrenta!")
            altar:Destroy()
        else
            claiming=false
        end
    end)
    broadcast("Uma antiga lâmina vermelha foi vista em algum lugar do mundo. Procurem o altar!")
end
local function spawnBloodMoonGhost()
    if not liveFolder then return end
    local pos=worldPositionNearPlayer(520)
    local hit=Workspace:Raycast(pos+Vector3.new(0,120,0),Vector3.new(0,-280,0))
    if hit then pos=hit.Position end
    local ghost=Instance.new("Model");ghost.Name="Mira • Eco da Lua";ghost.Parent=liveFolder;CollectionService:AddTag(ghost,"EclipseVFX")
    local root=Instance.new("Part");root.Name="GhostRoot";root.Size=Vector3.new(2,3,1.3)
    root.Position=pos+Vector3.new(0,2,0);root.Anchored=true;root.CanCollide=false
    root.Transparency=0.38;root.Material=Enum.Material.Glass;root.Color=Color3.fromRGB(155,194,220);root.Parent=ghost;ghost.PrimaryPart=root
    local head=Instance.new("Part");head.Name="GhostFace";head.Shape=Enum.PartType.Ball;head.Size=Vector3.new(1.4,1.4,1.4)
    head.Position=root.Position+Vector3.new(0,2,0);head.Anchored=true;head.CanCollide=false
    head.Transparency=0.25;head.Material=Enum.Material.Glass;head.Color=Color3.fromRGB(198,224,242);head.Parent=ghost
    local cloth=Instance.new("Part");cloth.Name="SpectralVeil";cloth.Size=Vector3.new(3.4,2.7,0.3)
    cloth.CFrame=root.CFrame*CFrame.new(0,-0.4,0.7);cloth.Anchored=true;cloth.CanCollide=false
    cloth.Transparency=0.5;cloth.Material=Enum.Material.ForceField;cloth.Color=Color3.fromRGB(105,149,190);cloth.Parent=ghost
    local light=Instance.new("PointLight");light.Color=Color3.fromRGB(129,190,230);light.Range=24;light.Brightness=1.8;light.Parent=head
    local particles=Instance.new("Sparkles");particles.SparkleColor=Color3.fromRGB(176,218,255);particles.Parent=root
    local tag=Instance.new("BillboardGui");tag.Size=UDim2.fromOffset(300,58);tag.StudsOffset=Vector3.new(0,3.4,0);tag.AlwaysOnTop=true;tag.Parent=head
    local label=Instance.new("TextLabel");label.Size=UDim2.fromScale(1,1);label.BackgroundTransparency=1
    label.Text="MIRA • A ÚLTIMA TESTEMUNHA";label.TextColor3=Color3.fromRGB(189,222,255)
    label.TextStrokeTransparency=0.2;label.Font=Enum.Font.GothamBlack;label.TextSize=13;label.Parent=tag
    local prompt=Instance.new("ProximityPrompt");prompt.ActionText="Ouvir a lembrança";prompt.ObjectText="Mira, espírito errante"
    prompt.HoldDuration=1.8;prompt.MaxActivationDistance=13;prompt.RequiresLineOfSight=false;prompt.Parent=root
    local used:{[number]:boolean}={}
    prompt.Triggered:Connect(function(player)
        if used[player.UserId] then return end
        used[player.UserId]=true
        notice:FireClient(player,"Mira: “Meu irmão Kael era o guardião desta vila. Quando a praga chegou, ele me colocou a salvo e voltou para buscar os outros. A lua ficou vermelha... e ele nunca mais voltou.”")
        task.wait(4)
        notice:FireClient(player,"Mira: “Ele ainda está preso à promessa de proteger todos. Por favor... encontre-o e diga que eu esperei por ele.”")
        task.wait(3)
        local ok,err=pcall(function()
            local code=TeleportService:ReserveServerAsync(game.PlaceId)
            local options=Instance.new("TeleportOptions");options.ReservedServerAccessCode=code
            options:SetTeleportData({EclipseBloodMoonArena=true,Story="KaelTheLastPromise",ReturnPlaceId=game.PlaceId})
            TeleportService:TeleportAsync(game.PlaceId,{player},options)
        end)
        if not ok then
            used[player.UserId]=nil
            notice:FireClient(player,"A passagem espectral falhou. Tente falar com Mira novamente.")
            warn("[ECLIPSE] Blood Moon teleport failed: "..tostring(err))
        end
    end)
    broadcast("Um NPC fantasma apareceu em algum ponto do mundo. Procurem a alma que conhece a história da Lua Vermelha.")
end
local function spawnMeteorBaby()
    if not liveFolder or meteorBabySpawned then return end
    meteorBabySpawned=true
    local pos=worldPositionNearPlayer(680)
    local hit=Workspace:Raycast(pos+Vector3.new(0,160,0),Vector3.new(0,-360,0))
    if hit then pos=hit.Position end
    local model=Instance.new("Model");model.Name="Filhote Meteórico";model.Parent=liveFolder;CollectionService:AddTag(model,"EclipseVFX")
    local core=Instance.new("Part");core.Name="MeteorBabyCore";core.Shape=Enum.PartType.Ball
    core.Size=Vector3.new(3.1,2.7,3.1);core.Position=pos+Vector3.new(0,2,0)
    core.Anchored=true;core.CanCollide=true;core.Material=Enum.Material.Slate
    core.Color=Color3.fromRGB(60,53,70);core.Parent=model;model.PrimaryPart=core
    local function shard(name:string,size:Vector3,offset:Vector3,color:Color3,material:Enum.Material)
        local p=Instance.new("Part");p.Name=name;p.Size=size;p.Position=core.Position+offset
        p.Anchored=true;p.CanCollide=false;p.Material=material;p.Color=color;p.Parent=model;return p
    end
    local eyeL=shard("MeteorEyeL",Vector3.new(0.22,0.22,0.12),Vector3.new(-0.55,0.25,-1.42),Color3.fromRGB(255,188,98),Enum.Material.Neon)
    local eyeR=shard("MeteorEyeR",Vector3.new(0.22,0.22,0.12),Vector3.new(0.55,0.25,-1.42),Color3.fromRGB(255,188,98),Enum.Material.Neon)
    for i=1,4 do
        local crystal=shard("BabyMeteorCrystal",Vector3.new(0.55,1.0,0.55),Vector3.new(math.cos(i*math.pi/2)*1.7,1.0,math.sin(i*math.pi/2)*1.7),Color3.fromRGB(255,118,66),Enum.Material.Neon)
        crystal.CFrame=crystal.CFrame*CFrame.Angles(0,0,math.rad(i*18))
    end
    local fire=Instance.new("Fire");fire.Name="BabyMeteorAura";fire.Color=Color3.fromRGB(255,112,61);fire.SecondaryColor=Color3.fromRGB(255,206,112)
    fire.Size=4;fire.Heat=4;fire.Parent=core
    local light=Instance.new("PointLight");light.Color=Color3.fromRGB(255,130,79);light.Range=24;light.Brightness=2;light.Parent=core
    local sparkle=Instance.new("Sparkles");sparkle.SparkleColor=Color3.fromRGB(255,198,123);sparkle.Parent=core
    local requirements={}
    local options={"IronOre","Moonpetal","SilverCarp","VoidShard","HealingHerb","BeastCore","CherryPetal","RiverFish"}
    for i=1,3 do
        local id=options[rng:NextInteger(1,#options)]
        while requirements[id] do id=options[rng:NextInteger(1,#options)] end
        requirements[id]=rng:NextInteger(3,7)
    end
    local tag=Instance.new("BillboardGui");tag.Size=UDim2.fromOffset(320,72);tag.StudsOffset=Vector3.new(0,3.8,0);tag.AlwaysOnTop=true;tag.Parent=core
    local label=Instance.new("TextLabel");label.Size=UDim2.fromScale(1,1);label.BackgroundTransparency=1
    local lines={};for id,amount in pairs(requirements) do table.insert(lines,amount.."x "..id) end
    label.Text="✧ FILHOTE METEÓRICO ✧\nAlimente e conquiste: "..table.concat(lines," • ")
    label.TextColor3=Color3.fromRGB(255,220,176);label.TextStrokeTransparency=0.18
    label.Font=Enum.Font.GothamBlack;label.TextSize=12;label.TextWrapped=true;label.Parent=tag
    local prompt=Instance.new("ProximityPrompt");prompt.ActionText="Acalmar e domar";prompt.ObjectText="Filhote Meteórico"
    prompt.HoldDuration=5;prompt.MaxActivationDistance=12;prompt.RequiresLineOfSight=false;prompt.Parent=core
    local claimed=false
    local claiming=false
    prompt.Triggered:Connect(function(player)
        if claimed or claiming then return end
        claiming=true
        local inventory=_G.EclipseProfileService
        if not inventory or not inventory.GetItemAmount or not inventory.RemoveItem then claiming=false;return end
        for id,amount in pairs(requirements) do
            if inventory.GetItemAmount(player,id)<amount then
                claiming=false
                notice:FireClient(player,"O filhote ainda está assustado. Ele precisa de "..amount.."x "..id..".")
                return
            end
        end
        local removed={}
        for id,amount in pairs(requirements) do
            if not inventory.RemoveItem(player,id,amount) then
                for priorId,priorAmount in pairs(removed) do inventory.AddItem(player,priorId,priorAmount) end
                claiming=false;return
            end
            removed[id]=amount
        end
        if not claimGlobalEventReward("MeteorBaby",player) then
            for itemId,itemAmount in pairs(removed) do inventory.AddItem(player,itemId,itemAmount) end
            claiming=false
            notice:FireClient(player,"Outra pessoa já conquistou o Filhote Meteórico neste dia do mundo.")
            return
        end
        claimed=true;claiming=false
        local dynastyAPI=_G.EclipseDynastyService
        if dynastyAPI and dynastyAPI.OwnMount then dynastyAPI.OwnMount(player,"MeteorBaby") end
        notice:FireAllClients(player.Name.." encontrou e domou o raro Filhote Meteórico! Apenas uma pessoa poderia conquistá-lo.")
        model:Destroy()
    end)
    broadcast("☄ Uma pequena criatura caiu com um meteoro! O Filhote Meteórico apareceu em algum lugar do mapa.")
end

local function spawnMeteor()
    local pos=worldPositionNearPlayer(90)+Vector3.new(0,120,0)
    local meteor=Instance.new("Part");meteor.Name="EclipseMeteor";meteor.Shape=Enum.PartType.Ball
    meteor.Size=Vector3.new(7,7,7);meteor.Position=pos;meteor.Material=Enum.Material.Neon
    meteor.Color=Color3.fromRGB(255,111,53);meteor.CanCollide=false;meteor.Parent=liveFolder or Workspace;CollectionService:AddTag(meteor,"EclipseVFX")
    local fire=Instance.new("Fire");fire.Size=14;fire.Heat=16;fire.Parent=meteor
    local light=Instance.new("PointLight");light.Color=Color3.fromRGB(255,87,37);light.Range=32;light.Brightness=3;light.Parent=meteor
    local velocity=Instance.new("BodyVelocity");velocity.MaxForce=Vector3.new(1e7,1e7,1e7);velocity.Velocity=Vector3.new(rng:NextNumber(-8,8),-115,rng:NextNumber(-8,8));velocity.Parent=meteor
    local detonated=false
    meteor.Touched:Connect(function(hit)
        if detonated then return end
        if hit:IsDescendantOf(meteor) then return end
        detonated=true
        local center=meteor.Position
        for _,player in ipairs(Players:GetPlayers()) do
            local char=player.Character;local root=char and char:FindFirstChild("HumanoidRootPart") :: BasePart?
            local hum=char and char:FindFirstChildOfClass("Humanoid")
            if root and hum and (root.Position-center).Magnitude<22 then
                local damage=220
                if char:GetAttribute("EclipseBlocking")==true then damage*=char:GetAttribute("EclipseShieldRaised")==true and 0.12 or 0.32 end
                damage*=math.clamp(player:GetAttribute("EclipseClassDefenseMultiplier") or 1,0.35,1.5)
                damage*=1-math.clamp((char:GetAttribute("EclipseDefense") or 0)/85,0,0.48)
                hum:TakeDamage(damage)
            end
        end
        local blast=Instance.new("Explosion");blast.Position=center;blast.BlastRadius=0;blast.BlastPressure=0;blast.Parent=Workspace
        meteor:Destroy()
    end)
    Debris:AddItem(meteor,8)
end
local function spawnGoldChest()
    local pos=worldPositionNearPlayer(65)
    local chest=Instance.new("Part");chest.Name="EventGoldChest";chest.Size=Vector3.new(4,2.8,3)
    chest.Position=pos+Vector3.new(0,1.5,0);chest.Anchored=true;chest.Color=Color3.fromRGB(210,157,52)
    chest.Material=Enum.Material.Metal;chest.Parent=liveFolder or Workspace;CollectionService:AddTag(chest,"EclipseVFX")
    local glow=Instance.new("PointLight");glow.Color=Color3.fromRGB(255,213,105);glow.Range=14;glow.Brightness=1.5;glow.Parent=chest
    local prompt=Instance.new("ProximityPrompt");prompt.ActionText="Abrir";prompt.ObjectText="Baú da Corrida do Ouro"
    prompt.HoldDuration=1.3;prompt.MaxActivationDistance=12;prompt.Parent=chest
    prompt.Triggered:Connect(function(player)
        if not chest.Parent then return end
        local api=_G.EclipseProfileService
        if api and api.AddGold then api.AddGold(player,rng:NextInteger(800,4200)) end
        chest:Destroy()
    end)
    Debris:AddItem(chest,38)
end
local function setCherryTrees(enabled:boolean)
    for _,obj in ipairs(Workspace:GetDescendants()) do
        if obj:IsA("BasePart") and (obj.Name=="Crown" or obj.Name=="Canopy" or obj.Name=="TreeCanopy" or obj.Name=="OldTreeTrunk") then
            if enabled then
                if obj:GetAttribute("EclipseOriginalColor")==nil then obj:SetAttribute("EclipseOriginalColor",obj.Color) end
                if obj.Name=="OldTreeTrunk" then obj.Color=Color3.fromRGB(113,77,72)
                else
                    obj.Color=Color3.fromRGB(rng:NextInteger(239,255),rng:NextInteger(143,190),rng:NextInteger(182,219))
                    if not obj:FindFirstChild("CherryGlow") then
                        local light=Instance.new("PointLight");light.Name="CherryGlow";light.Color=Color3.fromRGB(255,164,202);light.Range=13;light.Brightness=0.75;light.Parent=obj
                    end
                end
            else
                local original=obj:GetAttribute("EclipseOriginalColor")
                if typeof(original)=="Color3" then obj.Color=original;obj:SetAttribute("EclipseOriginalColor",nil) end
                local light=obj:FindFirstChild("CherryGlow");if light then light:Destroy() end
            end
        end
    end
end
local function spawnCherryPetalNode(index:number)
    if not liveFolder then return end
    local pos=worldPositionNearPlayer(130)
    local hit=Workspace:Raycast(pos+Vector3.new(0,100,0),Vector3.new(0,-240,0))
    if hit then pos=hit.Position end
    local flower=Instance.new("Part");flower.Name="CherryPetalBloom_"..index
    flower.Shape=Enum.PartType.Ball;flower.Size=Vector3.new(2.4,1.1,2.4)
    flower.Position=pos+Vector3.new(0,0.8,0);flower.Anchored=true;flower.CanCollide=false
    flower.Color=Color3.fromRGB(255,160,205);flower.Material=Enum.Material.Neon;flower.Parent=liveFolder
    CollectionService:AddTag(flower,"EclipseVFX")
    local light=Instance.new("PointLight");light.Color=Color3.fromRGB(255,155,203);light.Range=12;light.Brightness=0.6;light.Parent=flower
    local prompt=Instance.new("ProximityPrompt");prompt.ActionText="Colher pétalas";prompt.ObjectText="Flor de Cerejeira"
    prompt.HoldDuration=0.5;prompt.MaxActivationDistance=10;prompt.RequiresLineOfSight=false;prompt.Parent=flower
    prompt.Triggered:Connect(function(player)
        if not flower.Parent or flower:GetAttribute("Picked")==true then return end
        local api=_G.EclipseProfileService
        if api and api.AddItem then
            flower:SetAttribute("Picked",true);prompt.Enabled=false
            api.AddItem(player,"CherryPetal",rng:NextInteger(2,4))
            notice:FireClient(player,"Você colheu pétalas de cerejeira para o Festival Cherry.")
            flower:Destroy()
        end
    end)
end

local function spawnCherryBunny(index:number)
    if not liveFolder then return end
    local pos=worldPositionNearPlayer(95)
    local model=Instance.new("Model");model.Name="Coelhinho Cherry "..index;model.Parent=liveFolder
    local root=Instance.new("Part");root.Name="BunnyRoot";root.Size=Vector3.new(1.5,1.2,2);root.Position=pos+Vector3.new(0,1.2,0)
    root.Anchored=true;root.CanCollide=false;root.Color=Color3.fromRGB(244,226,235);root.Parent=model;model.PrimaryPart=root
    local function bunnyPart(name:string,size:Vector3,offset:Vector3,color:Color3,shape:Enum.PartType?)
        local p=Instance.new("Part");p.Name=name;p.Size=size;p.Position=root.Position+offset;p.Color=color
        p.Anchored=true;p.CanCollide=false;p.Material=Enum.Material.SmoothPlastic;if shape then p.Shape=shape end;p.Parent=model;return p
    end
    bunnyPart("Head",Vector3.new(1.05,1,1),Vector3.new(0,0.45,-0.85),Color3.fromRGB(248,232,239),Enum.PartType.Ball)
    bunnyPart("EarL",Vector3.new(0.32,1.1,0.28),Vector3.new(-0.3,1.25,-0.9),Color3.fromRGB(245,195,215))
    bunnyPart("EarR",Vector3.new(0.32,1.1,0.28),Vector3.new(0.3,1.25,-0.9),Color3.fromRGB(245,195,215))
    bunnyPart("Tail",Vector3.new(0.55,0.55,0.55),Vector3.new(0,0.2,0.95),Color3.fromRGB(255,255,255),Enum.PartType.Ball)
    local prompt=Instance.new("ProximityPrompt");prompt.ActionText="Domar com 2 cenouras";prompt.ObjectText="Coelhinho Cherry"
    prompt.HoldDuration=1.4;prompt.MaxActivationDistance=10;prompt.Parent=root
    prompt.Triggered:Connect(function(player)
        if player:GetAttribute("EclipseCherryBunny")==true then notice:FireClient(player,"Você já tem um Coelhinho Cherry.");return end
        local api=_G.EclipseProfileService
        if not api or not api.GetItemAmount or api.GetItemAmount(player,"Carrot")<2 then
            notice:FireClient(player,"O coelhinho quer 2 cenouras fresquinhas.");return
        end
        if not api.RemoveItem(player,"Carrot",2) then return end
        player:SetAttribute("EclipseCherryBunny",true)
        local character=player.Character;local playerRoot=character and character:FindFirstChild("HumanoidRootPart") :: BasePart?
        if playerRoot then
            local pet=Instance.new("Model");pet.Name="Coelhinho Cherry • Companheiro";pet.Parent=character
            local petRoot=Instance.new("Part");petRoot.Name="PetRoot";petRoot.Size=Vector3.new(1,1,1);petRoot.Transparency=1
            petRoot.CanCollide=false;petRoot.Massless=true;petRoot.CFrame=playerRoot.CFrame*CFrame.new(2,-1.3,2);petRoot.Parent=pet;pet.PrimaryPart=petRoot
            local function petPart(name:string,size:Vector3,offset:Vector3,color:Color3,shape:Enum.PartType?)
                local p=Instance.new("Part");p.Name=name;p.Size=size;p.Color=color;p.CFrame=petRoot.CFrame*CFrame.new(offset)
                p.CanCollide=false;p.CanTouch=false;p.Massless=true;p.Parent=pet;if shape then p.Shape=shape end
                local w=Instance.new("WeldConstraint");w.Part0=petRoot;w.Part1=p;w.Parent=p
            end
            petPart("Body",Vector3.new(1.5,1.1,1.8),Vector3.new(0,0,0),Color3.fromRGB(244,226,235),Enum.PartType.Ball)
            petPart("Head",Vector3.new(0.9,0.9,0.9),Vector3.new(0,0.5,-0.65),Color3.fromRGB(248,232,239),Enum.PartType.Ball)
            petPart("LeftEar",Vector3.new(0.25,0.9,0.25),Vector3.new(-0.25,1.2,-0.65),Color3.fromRGB(245,195,215))
            petPart("RightEar",Vector3.new(0.25,0.9,0.25),Vector3.new(0.25,1.2,-0.65),Color3.fromRGB(245,195,215))
            local follow=Instance.new("WeldConstraint");follow.Part0=playerRoot;follow.Part1=petRoot;follow.Parent=petRoot
        end
        notice:FireClient(player,"Você domou um Coelhinho Cherry! Ele agora acompanha sua jornada.")
        model:Destroy()
    end)
end
local function spawnUnicorn()
    if not liveFolder or unicornSpawned then return end
    unicornSpawned=true;unicornClaimed=false
    local pos=worldPositionNearPlayer(180)
    local model=Instance.new("Model");model.Name="Unicórnio Ancestral";model.Parent=liveFolder;CollectionService:AddTag(model,"EclipseVFX")
    local root=Instance.new("Part");root.Name="UnicornRoot";root.Size=Vector3.new(2.5,2.8,4.4);root.Position=pos+Vector3.new(0,2,0)
    root.Anchored=true;root.CanCollide=true;root.Color=Color3.fromRGB(247,239,250);root.Material=Enum.Material.SmoothPlastic;root.Parent=model;model.PrimaryPart=root
    local function unicornPart(name:string,size:Vector3,offset:Vector3,color:Color3,material:Enum.Material,shape:Enum.PartType?)
        local p=Instance.new("Part");p.Name=name;p.Size=size;p.Position=root.Position+offset;p.Color=color;p.Material=material
        p.Anchored=true;p.CanCollide=false;if shape then p.Shape=shape end;p.Parent=model;return p
    end
    unicornPart("Neck",Vector3.new(1.1,2.2,1.2),Vector3.new(0,1.3,-1.5),Color3.fromRGB(248,241,253),Enum.Material.SmoothPlastic)
    unicornPart("Head",Vector3.new(1.2,1.2,1.3),Vector3.new(0,2.4,-2.0),Color3.fromRGB(255,249,255),Enum.Material.SmoothPlastic,Enum.PartType.Ball)
    unicornPart("Horn",Vector3.new(0.28,2,0.28),Vector3.new(0,3.4,-2.1),Color3.fromRGB(255,218,125),Enum.Material.Neon)
    unicornPart("Mane",Vector3.new(0.5,2.8,0.6),Vector3.new(0,2.3,-1.25),Color3.fromRGB(255,147,206),Enum.Material.Neon)
    for side=-1,1,2 do unicornPart("Eye",Vector3.new(0.12,0.12,0.08),Vector3.new(side*0.48,2.48,-2.53),Color3.fromRGB(128,82,177),Enum.Material.Neon) end
    local light=Instance.new("PointLight");light.Color=Color3.fromRGB(255,185,231);light.Range=28;light.Brightness=2;light.Parent=root
    local sparkle=Instance.new("Sparkles");sparkle.SparkleColor=Color3.fromRGB(255,225,246);sparkle.Parent=root
    local requirements={}
    local possible={"Carrot","Moonpetal","SilverCarp","VoidShard","HealingHerb","BeastCore","Leather"}
    for i=1,3 do
        local id=possible[rng:NextInteger(1,#possible)]
        while requirements[id] do id=possible[rng:NextInteger(1,#possible)] end
        requirements[id]=rng:NextInteger(2,6)
    end
    local billboard=Instance.new("BillboardGui");billboard.Size=UDim2.fromOffset(320,90);billboard.StudsOffset=Vector3.new(0,5,0);billboard.AlwaysOnTop=true;billboard.Parent=root
    local label=Instance.new("TextLabel");label.Size=UDim2.fromScale(1,1);label.BackgroundTransparency=1
    local parts={}
    for id,amount in pairs(requirements) do table.insert(parts,amount.."x "..id) end
    label.Text="✧ UNICÓRNIO ANCESTRAL ✧\nRequisitos: "..table.concat(parts," • ")
    label.TextColor3=Color3.fromRGB(255,232,251);label.TextStrokeTransparency=0.18;label.Font=Enum.Font.GothamBlack;label.TextSize=13;label.TextWrapped=true;label.Parent=billboard
    local prompt=Instance.new("ProximityPrompt");prompt.ActionText="Tentar domar";prompt.ObjectText="Unicórnio Ancestral"
    local claiming=false
    prompt.HoldDuration=5;prompt.MaxActivationDistance=12;prompt.RequiresLineOfSight=false;prompt.Parent=root
    prompt.Triggered:Connect(function(player)
        if unicornClaimed or claiming then return end
        claiming=true
        local api=_G.EclipseProfileService
        if not api or not api.GetItemAmount or not api.RemoveItem then claiming=false;return end
        for id,amount in pairs(requirements) do
            if api.GetItemAmount(player,id)<amount then
                claiming=false
                notice:FireClient(player,"O unicórnio exige: "..amount.."x "..id..". Os requisitos são únicos nesta aparição.");return
            end
        end
        local removed={}
        for id,amount in pairs(requirements) do
            if not api.RemoveItem(player,id,amount) then
                for priorId,priorAmount in pairs(removed) do api.AddItem(player,priorId,priorAmount) end
                claiming=false;return
            end
            removed[id]=amount
        end
        if not claimGlobalEventReward("CherryUnicorn",player) then
            for itemId,itemAmount in pairs(removed) do api.AddItem(player,itemId,itemAmount) end
            claiming=false
            notice:FireClient(player,"O unicórnio já foi conquistado por outra pessoa neste dia do mundo.")
            return
        end
        unicornClaimed=true;claiming=false
        local dynastyAPI=_G.EclipseDynastyService
        if dynastyAPI and dynastyAPI.OwnMount then dynastyAPI.OwnMount(player,"AncientUnicorn") end
        notice:FireAllClients(player.Name.." domou o Unicórnio Ancestral! Apenas uma pessoa poderia conquistá-lo.")
        model:Destroy()
    end)
    broadcast("O unicórnio spawnou. Encontre o e tente domar.")
end
local function startEvent(id:string,duration:number)
    if not eventNames[id] then return end
    eventToken+=1
    local token=eventToken
    local previousEvent=activeId
    if previousEvent=="CherryFestival" then setCherryTrees(false) end
    if previousEvent=="DoubleXP" then Workspace:SetAttribute("EclipseDoubleXP",false) end
    if previousEvent=="BloodMoon" then Workspace:SetAttribute("EclipseBloodMoon",false) end
    if liveFolder then liveFolder:Destroy() end
    liveFolder=Instance.new("Folder");liveFolder.Name="EclipseLiveEvent";liveFolder.Parent=Workspace
    activeId=id;expiresAt=os.time()+math.clamp(math.floor(duration),60,7200)
    Workspace:SetAttribute("EclipseDoubleXP",false);Workspace:SetAttribute("EclipseBloodMoon",false)
    unicornSpawned=false;unicornClaimed=false;dragonInvaded=false
    bloodSwordSpawned=false;meteorBabySpawned=false
    bloodSwordRollPassed=id=="BloodMoon" and rng:NextInteger(1,100)==1
    meteorBabyRollPassed=id=="MeteorShower" and rng:NextInteger(1,100)==1
    unicornRollPassed=id=="CherryFestival" and rng:NextInteger(1,1000000)==1
    stateRemote:FireAllClients(id,eventNames[id],expiresAt)
    broadcast("✦ EVENTO INICIADO: "..eventNames[id].."! Duração: "..math.floor(duration/60).." minutos.")
    if id=="CherryFestival" then
        setCherryTrees(true)
        for i=1,8 do spawnCherryBunny(i) end
        for i=1,12 do spawnCherryPetalNode(i) end
        broadcast("🌸 Festival Cherry: as árvores floresceram! Coelhinhos podem ser domados.")
    elseif id=="NightOfDead" then
        local knight=spawnHeadlessRider(randomMapPosition())
        if knight then broadcast("☠ O Cavaleiro Sem Cabeça foi avistado em uma região aleatória do mundo. Caçadores, encontrem-no!") end
    elseif id=="DoubleXP" then Workspace:SetAttribute("EclipseDoubleXP",true)
    elseif id=="BloodMoon" then
        Workspace:SetAttribute("EclipseBloodMoon",true)
        spawnBloodMoonGhost()
        if bloodSwordRollPassed then task.delay(12,spawnBloodSword) end
    end
    task.spawn(function()
        local lastSpawn=0
        while token==eventToken and os.time()<expiresAt do
            task.wait(7)
            if token~=eventToken then break end
            local now=os.clock()
            if id=="NightOfDead" and now-lastSpawn>11 then
                lastSpawn=now
                local alive=0
                for _,m in ipairs(CollectionService:GetTagged("EclipseUndead")) do
                    if m:IsA("Model") and m.Parent and m:GetAttribute("EclipseUndeadBoss")~=true then alive+=1 end
                end
                if alive<24 then for _=1,3 do spawnUndead(rng:NextInteger(1,999)) end end
            elseif id=="BloodMoon" and now-lastSpawn>16 then
                lastSpawn=now;for _=1,2 do spawnUndead(rng:NextInteger(1,999)) end
            elseif id=="MeteorShower" and now-lastSpawn>9 then
                lastSpawn=now;spawnMeteor()
                if meteorBabyRollPassed and not meteorBabySpawned then
                    meteorBabyRollPassed=false
                    task.delay(14,spawnMeteorBaby)
                end
            elseif id=="GoldRush" and now-lastSpawn>26 then
                lastSpawn=now;spawnGoldChest()
            elseif id=="CherryFestival" and unicornRollPassed and not unicornSpawned then
                unicornRollPassed=false;spawnUnicorn()
            elseif id=="DragonInvasion" and not dragonInvaded then
                dragonInvaded=true
                broadcast("🐉 UM DRAGÃO ANCESTRAL invadiu a região! Protejam as cidades!")
                spawnDragonBoss()
            end
        end
        if token==eventToken then
            if id=="CherryFestival" then setCherryTrees(false) end
            if id=="DoubleXP" then Workspace:SetAttribute("EclipseDoubleXP",false) end
            if id=="BloodMoon" then Workspace:SetAttribute("EclipseBloodMoon",false) end
            if liveFolder then liveFolder:Destroy();liveFolder=nil end
            activeId=nil;expiresAt=0;stateRemote:FireAllClients(nil,"",0)
            broadcast("O evento "..eventNames[id].." terminou. O mundo voltou ao normal.")
        end
    end)
end
control.Event:Connect(function(action:string,id:any,duration:any,admin:Player?)
    if action=="SpawnHeadlessRider" then
        local spawnId=typeof(id)=="string" and id or "Random"
        local position=headlessSpawnPosition(spawnId,admin)
        local knight=spawnHeadlessRider(position)
        if knight then
            local label=spawnId=="Front" and "à sua frente" or spawnId=="Random" and "em lugar aleatório" or "em "..spawnId
            broadcast("☠ O criador invocou o Cavaleiro Sem Cabeça "..label.."!")
        elseif admin then
            notice:FireClient(admin,"O Cavaleiro Sem Cabeça já está vivo no mapa.")
        end
    elseif action=="Start" then
        if id=="ChristmasFestival" then return end
        startEvent(id,math.clamp(tonumber(duration) or 900,60,7200))
    elseif action=="Stop" then
        eventToken+=1
        if activeId=="CherryFestival" then setCherryTrees(false) end
        Workspace:SetAttribute("EclipseDoubleXP",false);Workspace:SetAttribute("EclipseBloodMoon",false)
        if liveFolder then liveFolder:Destroy();liveFolder=nil end
        if activeId then broadcast("O evento "..eventNames[activeId].." foi encerrado pelo administrador.") end
        activeId=nil;expiresAt=0;stateRemote:FireAllClients(nil,"",0)
    end
end)
-- One game day lasts one real hour. Each new day performs one deterministic event roll.
local scheduledDay=-1
task.spawn(function()
    task.wait(25)
    while true do
        task.wait(2)
        local dayIndex=math.floor(os.time()/3600)
        if dayIndex~=scheduledDay then
            scheduledDay=dayIndex
            if not activeId and Workspace:GetAttribute("EclipsePrivateInstance")~=true and Workspace:GetAttribute("EclipseChristmasEvent")~=true then
                local daily=Random.new((dayIndex+game.PlaceId)%2147483646)
                local ticket=daily:NextInteger(1,1000000)
                local eventId=nil
                if ticket<=300000 then eventId="GoldRush"
                elseif ticket<=600000 then eventId="DoubleXP"
                elseif ticket<=700000 then eventId="MeteorShower"
                elseif ticket<=750000 then eventId="BloodMoon"
                elseif ticket<=760000 then eventId="CherryFestival"
                elseif ticket<=760010 then eventId="NightOfDead" end
                if eventId then
                    broadcast("O novo dia do mundo começou. Um evento foi atraído pelo destino...")
                    startEvent(eventId,900)
                else
                    broadcast("Um novo dia começou em ECLIPSE. Hoje o mundo está tranquilo... por enquanto.")
                end
            end
        end
    end
end)
Players.PlayerAdded:Connect(function(player)
    task.delay(4,function()
        if player.Parent and activeId then stateRemote:FireClient(player,activeId,eventNames[activeId],expiresAt) end
    end)
end)
print("[ECLIPSE] Live event director online.")
