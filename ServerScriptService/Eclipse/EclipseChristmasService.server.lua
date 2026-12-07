--!strict
-- ECLIPSE | Christmas season, three-hour boss festival, daily calendar, currency shop and event-only NPCs.
local Players=game:GetService("Players")
local ReplicatedStorage=game:GetService("ReplicatedStorage")
local Workspace=game:GetService("Workspace")
local Lighting=game:GetService("Lighting")
local TweenService=game:GetService("TweenService")
local DataStoreService=game:GetService("DataStoreService")
local CollectionService=game:GetService("CollectionService")
local ServerStorage=game:GetService("ServerStorage")
local Catalog=require(ReplicatedStorage:WaitForChild("Shared"):WaitForChild("EclipseCatalog"))
local Dynasty=require(ReplicatedStorage:WaitForChild("Shared"):WaitForChild("EclipseDynastyCatalog"))
local Christmas=require(ReplicatedStorage:WaitForChild("Shared"):WaitForChild("EclipseChristmasCatalog"))
local rng=Random.new()
local function bossDamagePlayer(attacker:Model,target:Player,amount:number)
    local character=target.Character
    local hum=character and character:FindFirstChildOfClass("Humanoid")
    local playerRoot=character and character:FindFirstChild("HumanoidRootPart") :: BasePart?
    local attackerRoot=attacker:FindFirstChild("HumanoidRootPart") :: BasePart?
    if not character or not hum or not playerRoot or hum.Health<=0 or character:GetAttribute("EclipseInvulnerable")==true then return end
    local parryUntil=character:GetAttribute("EclipseParryUntil") or 0
    local toward=attackerRoot and (attackerRoot.Position-playerRoot.Position)
    if parryUntil>os.clock() and toward and toward.Magnitude>0 and playerRoot.CFrame.LookVector:Dot(toward.Unit)>0.05 then
        character:SetAttribute("EclipseParryUntil",0)
        attacker:SetAttribute("EclipseStunnedUntil",os.clock()+1.25)
        local bossHum=attacker:FindFirstChildOfClass("Humanoid")
        if bossHum then bossHum:TakeDamage(amount*1.35);attacker:SetAttribute("LastDamagerUserId",target.UserId) end
        local classCombat=ReplicatedStorage:FindFirstChild("EclipseClassCombat")
        local classFeedback=classCombat and classCombat:FindFirstChild("Feedback")
        if classFeedback and classFeedback:IsA("RemoteEvent") then classFeedback:FireClient(target,"ParrySuccess") end
        return
    end
    if character:GetAttribute("EclipseBlocking")==true then amount*=character:GetAttribute("EclipseShieldRaised")==true and 0.12 or 0.32 end
    amount*=math.clamp(target:GetAttribute("EclipseClassDefenseMultiplier") or 1,0.35,1.5)
    amount*=1-math.clamp((character:GetAttribute("EclipseDefense") or 0)/85,0,0.48)
    hum:TakeDamage(amount)
end
local profileStore=DataStoreService:GetDataStore("EclipseChristmasDaily_v1")
local folder=ReplicatedStorage:FindFirstChild("EclipseChristmas") or Instance.new("Folder")
folder.Name="EclipseChristmas";folder.Parent=ReplicatedStorage
local function getRemote(name:string,className:string)
    local value=folder:FindFirstChild(name) or Instance.new(className)
    value.Name=name;value.Parent=folder;return value
end
local GetStatus=getRemote("GetStatus","RemoteFunction") :: RemoteFunction
local Action=getRemote("Action","RemoteEvent") :: RemoteEvent
local OpenMenu=getRemote("OpenMenu","RemoteEvent") :: RemoteEvent
local Notice=getRemote("Notice","RemoteEvent") :: RemoteEvent
local State=getRemote("State","RemoteEvent") :: RemoteEvent
local signalFolder=ServerStorage:FindFirstChild("EclipseSignals") or Instance.new("Folder")
signalFolder.Name="EclipseSignals";signalFolder.Parent=ServerStorage
local EventControl=signalFolder:FindFirstChild("EventControl") or Instance.new("BindableEvent")
EventControl.Name="EventControl";EventControl.Parent=signalFolder
local loaded:{[number]:boolean}={}
local profiles:{[number]:any}={}
local eventFolder:Folder?
local eventToken=0
local expiresAt=0
local active=false
local santaSpawnCount=0
local santaNextSpawnAt=0
local santaAlive:Model?=nil
local santaArenaPosition:Vector3?=nil
local forceSeasonUntil=0
local seasonFolder:Folder?
local originalLighting:any=nil
local winterAtmosphere:Atmosphere?
local winterBloom:BloomEffect?
local winterGrade:ColorCorrectionEffect?
local function localDate(timestamp:number?)
    return os.date("!*t",(timestamp or os.time())+Christmas.LocalUtcOffsetHours*3600)
end
local function seasonIsActive()
    if os.time()<forceSeasonUntil then return true end
    local date=localDate()
    return date.month==Christmas.SeasonMonth and date.day>=Christmas.SeasonStartDay and date.day<=Christmas.SeasonEndDay
end
local function calendarDay()
    local date=localDate()
    if date.month~=Christmas.SeasonMonth then return 0 end
    return math.clamp(date.day,0,25)
end
local function dayKey()
    return os.date("!%Y-%m-%d",os.time()+Christmas.LocalUtcOffsetHours*3600)
end
local function getInventory(player:Player)
    return _G.EclipseProfileService
end
local function getProfile(player:Player)
    local started=os.clock()
    while player.Parent and not loaded[player.UserId] and os.clock()-started<15 do task.wait(0.1) end
    return profiles[player.UserId]
end
local function saveProfile(player:Player)
    local p=profiles[player.UserId]
    if not p then return end
    local ok,err=pcall(function() profileStore:SetAsync("u_"..player.UserId,p) end)
    if not ok then warn("[ECLIPSE CHRISTMAS] Calendar save failed: "..tostring(err)) end
end
local function grantReward(player:Player,reward:any)
    local api=getInventory(player)
    if not api then return false end
    if typeof(reward.Item)=="string" and api.AddItem then
        if not api.AddItem(player,reward.Item,math.max(1,math.floor(reward.Amount or 1))) then return false end
    end
    if reward.BonusItem and api.AddItem then api.AddItem(player,reward.BonusItem,math.max(1,math.floor(reward.BonusAmount or 1))) end
    if reward.ExtraItem and api.AddItem then api.AddItem(player,reward.ExtraItem,math.max(1,math.floor(reward.ExtraAmount or 1))) end
    return true
end
local function settlePending(player:Player)
    local p=getProfile(player)
    if not p or typeof(p.Pending)~="table" or p.Pending.Granted==true then return end
    local day=tonumber(p.Pending.Day)
    local reward=day and Christmas.Calendar[day]
    if reward and grantReward(player,reward) then
        p.Pending.Granted=true
        task.spawn(saveProfile,player)
        Notice:FireClient(player,"Presente diário recuperado: "..reward.Title.."!")
    end
end
local function loadProfile(player:Player)
    local ok,raw=pcall(function() return profileStore:GetAsync("u_"..player.UserId) end)
    local profile={Version=1,LastClaimDate="",ClaimedDay=0,Pending=nil}
    if ok and typeof(raw)=="table" then
        profile.LastClaimDate=typeof(raw.LastClaimDate)=="string" and raw.LastClaimDate or ""
        profile.ClaimedDay=math.clamp(math.floor(tonumber(raw.ClaimedDay) or 0),0,25)
        profile.Pending=typeof(raw.Pending)=="table" and raw.Pending or nil
    elseif not ok then warn("[ECLIPSE CHRISTMAS] Calendar data could not load for "..player.Name) end
    profiles[player.UserId]=profile;loaded[player.UserId]=true
    task.defer(settlePending,player)
end
local function countItem(player:Player,id:string)
    local api=getInventory(player)
    return api and api.GetItemAmount and api.GetItemAmount(player,id) or 0
end
local function currentStatus(player:Player)
    local p=getProfile(player) or {LastClaimDate="",ClaimedDay=0}
    local day=calendarDay()
    local now=os.time()
    local nextEvent=(math.floor(now/Christmas.EventInterval)+1)*Christmas.EventInterval
    local date=localDate()
    return {
        Active=seasonIsActive(),EventActive=active,Day=day,SeasonEndDay=Christmas.SeasonEndDay,
        ClaimedToday=(p.LastClaimDate==dayKey() and p.Pending and p.Pending.Granted==true) or false,
        ClaimedDay=p.ClaimedDay or 0,NextEventAt=nextEvent,EventDuration=Christmas.EventDuration,
        EventInterval=Christmas.EventInterval,Month=date.month,Year=date.year,
        Gingerbread=countItem(player,"Gingerbread"),SnowflakeCoin=countItem(player,"SnowflakeCoin"),
        CandyCane=countItem(player,"CandyCane"),Rewards=Christmas.Calendar,
        Shop=Christmas.Shop,Recipes=Christmas.Recipes,
    }
end
local function claimDaily(player:Player)
    if not seasonIsActive() then Notice:FireClient(player,"O Diário de Natal está fechado fora da temporada.");return end
    local p=getProfile(player);if not p then return end
    local day=calendarDay()
    if day<1 or day>#Christmas.Calendar then return end
    settlePending(player)
    p=getProfile(player);if not p then return end
    local today=dayKey()
    if p.LastClaimDate==today and p.Pending and p.Pending.Granted==true then
        Notice:FireClient(player,"Você já pegou o presente de hoje. Volte amanhã!");return
    end
    if p.LastClaimDate==today and p.Pending and p.Pending.Granted~=true then
        settlePending(player);return
    end
    local reward=Christmas.Calendar[day]
    if not reward then return end
    local token=game:GetService("HttpService"):GenerateGUID(false)
    local ok,result=pcall(function()
        return profileStore:UpdateAsync("u_"..player.UserId,function(old)
            local data=typeof(old)=="table" and old or {Version=1,LastClaimDate="",ClaimedDay=0}
            if data.LastClaimDate==today and typeof(data.Pending)=="table" then return data end
            data.LastClaimDate=today
            data.ClaimedDay=day
            data.Pending={Token=token,Day=day,Granted=false,CreatedAt=os.time()}
            return data
        end)
    end)
    if not ok or typeof(result)~="table" or not result.Pending or result.Pending.Token~=token then
        if ok and typeof(result)=="table" and result.LastClaimDate==today then
            Notice:FireClient(player,"Seu presente diário já foi resgatado em outro servidor.")
        else
            Notice:FireClient(player,"Não foi possível confirmar o presente. Tente novamente.")
        end
        return
    end
    p.Pending=result.Pending;p.LastClaimDate=today;p.ClaimedDay=day
    if grantReward(player,reward) then
        p.Pending.Granted=true;task.spawn(saveProfile,player)
        Notice:FireClient(player,"🎁 Presente do dia "..day..": "..reward.Title.."!")
    else
        Notice:FireClient(player,"O inventário não conseguiu receber o presente. Fale com o Papai Noel novamente.")
    end
    State:FireClient(player,currentStatus(player))
end
local function charge(player:Player,costs:any)
    local api=getInventory(player)
    if not api or not api.GetItemAmount or not api.RemoveItem then return false end
    for item,amount in pairs(costs) do
        if api.GetItemAmount(player,item)<amount then
            Notice:FireClient(player,"Faltam "..amount.."x "..item.." para essa troca.")
            return false
        end
    end
    local removed={}
    for item,amount in pairs(costs) do
        if not api.RemoveItem(player,item,amount) then
            for priorId,priorAmount in pairs(removed) do api.AddItem(player,priorId,priorAmount) end
            return false
        end
        removed[item]=amount
    end
    return true
end
local function grantEquipment(player:Player,grant:string,output:string,amount:number?)
    if grant=="Armor" then
        local adventure=_G.EclipseAdventureService
        if adventure and adventure.OwnArmor then return adventure.OwnArmor(player,output) end
        return false
    elseif grant=="Weapon" then
        local api=getInventory(player)
        return api and api.AddItem and api.AddItem(player,output,1) or false
    elseif grant=="Mount" then
        local dynasty=_G.EclipseDynastyService
        return dynasty and dynasty.OwnMount and dynasty.OwnMount(player,output) or false
    end
    local api=getInventory(player)
    return api and api.AddItem and api.AddItem(player,output,math.max(1,math.floor(amount or 1))) or false
end
local function buy(player:Player,id:string)
    if not seasonIsActive() or not active then Notice:FireClient(player,"A loja abre somente durante a aparição dos chefes de Natal.");return end
    local item=Christmas.Shop[id]
    if not item then return end
    if item.Grant=="Armor" then
        local adventure=_G.EclipseAdventureService
        local data=adventure and adventure.GetData(player)
        if data and data.OwnedArmors and data.OwnedArmors[item.Output] then
            Notice:FireClient(player,"Você já possui esse equipamento.");return
        end
    end
    if not charge(player,item.Costs) then return end
    if not grantEquipment(player,item.Grant,item.Output,item.Amount) then
        local api=getInventory(player)
        if api and api.AddItem then for currency,amount in pairs(item.Costs) do api.AddItem(player,currency,amount) end end
        Notice:FireClient(player,"A troca falhou; suas moedas foram devolvidas.");return
    end
    Notice:FireClient(player,"Compra realizada: "..item.Name.."!")
    State:FireClient(player,currentStatus(player))
end
local function craft(player:Player,id:string)
    if not seasonIsActive() or not active then Notice:FireClient(player,"Mestre Elo só trabalha enquanto o Festival de Natal está ativo.");return end
    local recipe=Christmas.Recipes[id]
    if not recipe then return end
    if recipe.Grant=="Armor" then
        local adventure=_G.EclipseAdventureService
        local data=adventure and adventure.GetData(player)
        if data and data.OwnedArmors and data.OwnedArmors[recipe.Output] then
            Notice:FireClient(player,"Você já criou esse equipamento.");return
        end
    end
    local api=getInventory(player)
    if not charge(player,recipe.Costs) then return end
    if not grantEquipment(player,recipe.Grant,recipe.Output) then
        if api and api.AddItem then for currency,amount in pairs(recipe.Costs) do api.AddItem(player,currency,amount) end end
        Notice:FireClient(player,"A forja falhou. Seus materiais foram devolvidos.");return
    end
    Notice:FireClient(player,"Criação concluída: "..recipe.Name.."!")
    State:FireClient(player,currentStatus(player))
end
GetStatus.OnServerInvoke=function(player)
    return currentStatus(player)
end
Action.OnServerEvent:Connect(function(player,action,id)
    if action=="ClaimDaily" then claimDaily(player)
    elseif action=="Buy" and typeof(id)=="string" then buy(player,id)
    elseif action=="Craft" and typeof(id)=="string" then craft(player,id) end
end)

local function ground(position:Vector3)
    local hit=Workspace:Raycast(position+Vector3.new(0,180,0),Vector3.new(0,-420,0))
    return hit and hit.Position or position
end
local function capitalPosition()
    local def=Dynasty.Kingdoms.Noelheim
    local p=def and def.Position or Vector3.new(0,8,-1050)
    return ground(p)
end
local function makePart(parent:Instance,name:string,size:Vector3,cf:CFrame,color:Color3,material:Enum.Material)
    local part=Instance.new("Part");part.Name=name;part.Size=size;part.CFrame=cf;part.Color=color
    part.Material=material;part.Anchored=false;part.CanCollide=false;part.CanTouch=false;part.Massless=true
    part.Parent=parent;return part
end
local function weld(root:BasePart,part:BasePart)
    local w=Instance.new("WeldConstraint");w.Part0=root;w.Part1=part;w.Parent=part
end
local function createNPC(parent:Instance,id:string,npcName:string,job:string,position:Vector3,actionName:string)
    local desc=Instance.new("HumanoidDescription")
    local coat=job=="Smith" and Color3.fromRGB(68,94,124) or job=="Shop" and Color3.fromRGB(71,121,82) or Color3.fromRGB(174,47,54)
    desc.HeadColor=Color3.fromRGB(220,175,143);desc.TorsoColor=coat
    desc.LeftArmColor=coat;desc.RightArmColor=coat
    desc.LeftLegColor=Color3.fromRGB(50,48,58);desc.RightLegColor=Color3.fromRGB(50,48,58)
    desc.HeightScale=0.92;desc.WidthScale=0.98;desc.DepthScale=0.98
    local ok,model=pcall(function() return Players:CreateHumanoidModelFromDescriptionAsync(desc,Enum.HumanoidRigType.R15) end)
    if not ok or not model or not model:IsA("Model") then return nil end
    model.Name=id;model.Parent=parent;model:PivotTo(CFrame.new(position+Vector3.new(0,3,0)))
    local humanoid=model:FindFirstChildOfClass("Humanoid")
    local root=model:FindFirstChild("HumanoidRootPart") :: BasePart?
    local head=model:FindFirstChild("Head") :: BasePart?
    if not humanoid or not root or not head then model:Destroy();return nil end
    humanoid.DisplayName=npcName;humanoid.DisplayDistanceType=Enum.HumanoidDisplayDistanceType.None
    for _,part in ipairs(model:GetDescendants()) do if part:IsA("BasePart") then part.CanCollide=false end end
    local hat=makePart(model,"SeasonHat",Vector3.new(1.6,0.5,1.4),head.CFrame*CFrame.new(0,0.9,0),Color3.fromRGB(174,37,49),Enum.Material.Fabric);weld(head,hat)
    local brim=makePart(model,"HatFur",Vector3.new(1.8,0.2,1.55),head.CFrame*CFrame.new(0,0.68,0),Color3.fromRGB(244,239,224),Enum.Material.Fabric);weld(head,brim)
    local tag=Instance.new("BillboardGui");tag.Name="ChristmasNPCName";tag.Size=UDim2.fromOffset(220,42)
    tag.StudsOffset=Vector3.new(0,3.8,0);tag.AlwaysOnTop=true;tag.MaxDistance=95;tag.Parent=head
    local label=Instance.new("TextLabel");label.Size=UDim2.fromScale(1,1);label.BackgroundTransparency=1
    label.Text="❄ "..npcName.." ❄";label.TextColor3=Color3.fromRGB(255,226,164)
    label.TextStrokeTransparency=0.22;label.Font=Enum.Font.GothamBlack;label.TextSize=12;label.Parent=tag
    local prompt=Instance.new("ProximityPrompt");prompt.ActionText=actionName;prompt.ObjectText=npcName
    prompt.HoldDuration=0.35;prompt.MaxActivationDistance=12;prompt.RequiresLineOfSight=false;prompt.Parent=root
    prompt.Triggered:Connect(function(player)
        OpenMenu:FireClient(player,job)
    end)
    CollectionService:AddTag(model,"EclipseVFX")
    return model
end
local function spawnBoss(parent:Instance,definition:any,position:Vector3)
    local desc=Instance.new("HumanoidDescription")
    desc.HeadColor=Color3.fromRGB(209,177,150);desc.TorsoColor=definition.Color
    desc.LeftArmColor=definition.Color;desc.RightArmColor=definition.Color
    desc.LeftLegColor=Color3.fromRGB(48,43,54);desc.RightLegColor=Color3.fromRGB(48,43,54)
    desc.BodyTypeScale=definition.Id=="Santa" and 0.5 or definition.Id=="Elf" and 0.35 or 0.35;desc.ProportionScale=0.25;desc.HeightScale=definition.Id=="Santa" and 1.45 or definition.Id=="Elf" and 1.12 or 1.15;desc.WidthScale=definition.Id=="Santa" and 1.35 or definition.Id=="Elf" and 1.25 or 1
    local ok,model=pcall(function() return Players:CreateHumanoidModelFromDescriptionAsync(desc,Enum.HumanoidRigType.R15) end)
    if not ok or not model or not model:IsA("Model") then return nil end
    model.Name=definition.Name;model.Parent=parent;model:PivotTo(CFrame.new(position+Vector3.new(0,4,0)))
    local humanoid=model:FindFirstChildOfClass("Humanoid")
    local root=model:FindFirstChild("HumanoidRootPart") :: BasePart?
    local head=model:FindFirstChild("Head") :: BasePart?
    local torso=model:FindFirstChild("UpperTorso") :: BasePart?
    if not humanoid or not root or not head or not torso then model:Destroy();return nil end
    humanoid.DisplayName=definition.Title
    humanoid.MaxHealth=definition.Health;humanoid.Health=definition.Health
    humanoid.WalkSpeed=definition.Speed
    model:SetAttribute("MonsterId","RuinKnight")
    model:SetAttribute("MaxHealth",definition.Health)
    model:SetAttribute("Damage",definition.Damage)
    model:SetAttribute("Speed",definition.Speed)
    model:SetAttribute("XPReward",definition.XP)
    model:SetAttribute("AttackDelay",definition.Id=="Santa" and 1.2 or 1.5)
    model:SetAttribute("EclipseBossLevel",definition.Id=="Santa" and 1600 or 850)
    model:SetAttribute("EclipseBossMaterial",definition.Material)
    model:SetAttribute("EclipseBossMaterialMin",definition.MaterialMin)
    model:SetAttribute("EclipseBossMaterialMax",definition.MaterialMax)
    model:SetAttribute("EclipseChristmasBoss",definition.Id~="Elf")
    model:SetAttribute("EclipseChristmasBossId",definition.Id)
    for _,part in ipairs(model:GetDescendants()) do
        if part:IsA("BasePart") then part.CanCollide=false end
    end
    local function attached(name:string,size:Vector3,offset:CFrame,color:Color3,material:Enum.Material)
        local part=makePart(model,name,size,root.CFrame*offset,color,material);weld(root,part);return part
    end
    if definition.Id=="Santa" then
        attached("SantaCoat",Vector3.new(3.2,3.5,1.0),CFrame.new(0,0.2,-0.65),Color3.fromRGB(177,35,49),Enum.Material.Fabric)
        attached("SantaBelt",Vector3.new(3.1,0.4,1.05),CFrame.new(0,-0.75,-0.7),Color3.fromRGB(39,34,32),Enum.Material.Leather)
        attached("GoldenBuckle",Vector3.new(0.65,0.55,0.2),CFrame.new(0,-0.75,-1.28),Color3.fromRGB(244,203,94),Enum.Material.Metal)
        attached("SantaCape",Vector3.new(3.7,3.6,0.25),CFrame.new(0,0.1,0.8),Color3.fromRGB(112,26,42),Enum.Material.Fabric)
        local beard=attached("SantaBeard",Vector3.new(1.65,1.4,0.55),CFrame.new(0,0.55,-1.2),Color3.fromRGB(243,237,222),Enum.Material.Fabric)
        beard.Shape=Enum.PartType.Ball
        local sack=attached("PresentSack",Vector3.new(2.1,2.2,1.6),CFrame.new(1.7,0.5,0.8),Color3.fromRGB(52,117,75),Enum.Material.Fabric)
        sack.Shape=Enum.PartType.Ball
        local hat=attached("SantaHat",Vector3.new(2.5,1.2,2.2),CFrame.new(0,2.05,-0.52),Color3.fromRGB(188,35,49),Enum.Material.Fabric);hat.Shape=Enum.PartType.Cylinder
        local hatTrim=attached("SantaHatFur",Vector3.new(2.65,0.35,2.3),CFrame.new(0,1.65,-0.52),Color3.fromRGB(245,239,226),Enum.Material.Fabric)
        for side=-1,1,2 do
            local arm=attached("SantaBiceps",Vector3.new(1.0,1.0,1.0),CFrame.new(side*1.75,0.65,-0.5),Color3.fromRGB(219,164,130),Enum.Material.SmoothPlastic);arm.Shape=Enum.PartType.Ball
        end
        for i=1,4 do
            local sparkle=attached("SantaSpiritStar",Vector3.new(0.22,0.22,0.22),CFrame.new(math.cos(i*math.pi/2)*2,1.8,math.sin(i*math.pi/2)*1.3),Color3.fromRGB(255,222,130),Enum.Material.Neon);sparkle.Shape=Enum.PartType.Ball
        end
    elseif definition.Id=="Elf" then
        local body=attached("ElfMuscleChest",Vector3.new(2.5,1.6,1.0),CFrame.new(0,0.2,-0.6),Color3.fromRGB(41,135,76),Enum.Material.Fabric)
        for side=-1,1,2 do
            local bicep=attached("ElfBiceps",Vector3.new(1.0,0.9,0.9),CFrame.new(side*1.55,0.55,-0.55),Color3.fromRGB(226,168,129),Enum.Material.SmoothPlastic);bicep.Shape=Enum.PartType.Ball
            local ear=attached("ElfPointyEar",Vector3.new(0.35,0.5,0.7),CFrame.new(side*1.0,1.1,-0.55),Color3.fromRGB(226,168,129),Enum.Material.SmoothPlastic);ear.Shape=Enum.PartType.Ball
        end
        attached("ElfBelt",Vector3.new(2.3,0.3,0.7),CFrame.new(0,-0.8,-0.6),Color3.fromRGB(172,35,43),Enum.Material.Fabric)
    elseif definition.Id=="SnowGolem" then
        for i=1,3 do
            local snow=attached("SnowOrb",Vector3.new(2.2+(i-1)*0.6,1.6+(i-1)*0.5,1.5+(i-1)*0.45),CFrame.new(0,-1.0+i*0.72,-0.75),Color3.fromRGB(222,242,250),Enum.Material.Ice)
            snow.Shape=Enum.PartType.Ball
        end
        attached("IceNose",Vector3.new(0.25,0.25,1.0),CFrame.new(0,0.85,-1.6),Color3.fromRGB(234,145,76),Enum.Material.SmoothPlastic)
    elseif definition.Id=="Krampus" then
        for side=-1,1,2 do
            local horn=attached("KrampusHorn",Vector3.new(0.3,2.0,0.3),CFrame.new(side*0.9,1.8,-0.7)*CFrame.Angles(0,0,math.rad(side*28)),Color3.fromRGB(224,190,142),Enum.Material.Slate)
            horn.Shape=Enum.PartType.Ball
        end
        local eyes=attached("KrampusEyes",Vector3.new(1.1,0.28,0.2),CFrame.new(0,1.0,-1.1),Color3.fromRGB(255,46,58),Enum.Material.Neon)
    elseif definition.Id=="Nutcracker" then
        attached("ToyHelmet",Vector3.new(3.0,1.2,1.4),CFrame.new(0,1.6,-0.5),Color3.fromRGB(191,43,53),Enum.Material.Metal)
        attached("ToyGoldTrim",Vector3.new(3.2,0.24,1.2),CFrame.new(0,1.0,-1.05),Color3.fromRGB(238,197,94),Enum.Material.Metal)
    end
    local halo=Instance.new("PointLight");halo.Name="ChristmasBossGlow";halo.Color=Color3.fromRGB(181,222,255)
    halo.Range=definition.Id=="Santa" and 44 or 28;halo.Brightness=definition.Id=="Santa" and 2.2 or 1.25;halo.Parent=head
    local tag=Instance.new("BillboardGui");tag.Name="ChristmasBossTitle";tag.Size=UDim2.fromOffset(340,58)
    tag.StudsOffset=Vector3.new(0,4.6,0);tag.AlwaysOnTop=true;tag.MaxDistance=150;tag.Parent=head
    local label=Instance.new("TextLabel");label.Size=UDim2.fromScale(1,1);label.BackgroundTransparency=1
    label.Text=definition.Name.."\n"..definition.Title;label.TextColor3=Color3.fromRGB(255,228,175)
    label.TextStrokeTransparency=0.18;label.Font=Enum.Font.GothamBlack;label.TextSize=13;label.Parent=tag
    CollectionService:AddTag(model,"EclipseMonster")
    if definition.Id~="Elf" then CollectionService:AddTag(model,"EclipseBoss") end
    CollectionService:AddTag(model,"EclipseVFX")
    humanoid.Died:Connect(function()
        if definition.Id=="Santa" and santaAlive==model then santaAlive=nil end
        local killerId=model:GetAttribute("LastDamagerUserId")
        local killer=typeof(killerId)=="number" and Players:GetPlayerByUserId(killerId)
        if not killer then return end
        local inventory=getInventory(killer)
        local luck=math.clamp(killer:GetAttribute("EclipseLuckDropBonus") or 0,0,0.4)
        if inventory and inventory.AddItem then
            inventory.AddItem(killer,"Gingerbread",rng:NextInteger(12,35))
            if rng:NextNumber()<0.55*(1+luck) then inventory.AddItem(killer,"SnowflakeCoin",1) end
            if rng:NextNumber()<0.035*(1+luck) then inventory.AddItem(killer,"CandyCane",1) end
        end
        local necromancy=_G.EclipseNecromancyService
        if necromancy and necromancy.OnMonsterDefeated then necromancy.OnMonsterDefeated(killer,model,definition,true) end
        local drops={}
        local christmasPetIds={Santa="SantaPet",SnowGolem="SnowGolemPet",Krampus="KrampusPet",Nutcracker="ToyGeneralPet"}
        local petId=christmasPetIds[definition.Id]
        local pet=petId and Catalog.Pets and Catalog.Pets[petId]
        if pet and rng:NextNumber()<=pet.Chance*(1+luck) and inventory and inventory.AddItem then inventory.AddItem(killer,petId,1);table.insert(drops,pet.Name) end
        if rng:NextNumber()<0.02*(1+luck) and inventory and inventory.AddItem then
            local seasonal={}
            for cosmeticId,cosmetic in pairs(Catalog.Cosmetics or {}) do if cosmetic.Seasonal then table.insert(seasonal,cosmeticId) end end
            if #seasonal>0 then local cosmeticId=seasonal[rng:NextInteger(1,#seasonal)];inventory.AddItem(killer,cosmeticId,1);table.insert(drops,Catalog.Items[cosmeticId].Name) end
        end
        if definition.Id=="Santa" then
            if rng:NextNumber()<Christmas.SantaDrops.ArmorChance/100 then
                local adventure=_G.EclipseAdventureService
                if adventure and adventure.OwnArmor then adventure.OwnArmor(killer,"SantaArmor");table.insert(drops,"Armadura do Papai Noel (25%)") end
            end
            if rng:NextNumber()<Christmas.SantaDrops.SwordChance/100 then
                if inventory and inventory.AddItem then inventory.AddItem(killer,"WinterstarBlade",1);table.insert(drops,"Espada Estrela do Inverno (5%)") end
            end
            if rng:NextNumber()<Christmas.SantaDrops.SleighChance/100 then
                local dynasty=_G.EclipseDynastyService
                if dynasty and dynasty.OwnMount then dynasty.OwnMount(killer,"ChristmasSleigh");table.insert(drops,"Trenó com duas renas (0,5%)") end
            end
            if rng:NextNumber()<0.00000001 and inventory and inventory.AddItem then
                inventory.AddItem(killer,"ChristmasSpiritTitle",1);table.insert(drops,"ESPÍRITO NATALINO (0,000001%)")
            end
            if rng:NextNumber()<0.00000001 and inventory and inventory.AddItem then
                inventory.AddItem(killer,"SantaSupremeTitle",1);table.insert(drops,"PAPAI NOEL (0,000001%)")
            end
        else
            local tag=Christmas.Tags[definition.Id=="SnowGolem" and "SnowGuardian" or definition.Id=="Krampus" and "KrampusHunter" or "Toymaster"]
            if tag and rng:NextNumber()<(tag.Chance or 0) and inventory and inventory.AddItem then
                inventory.AddItem(killer,tag.Item,1);table.insert(drops,tag.Name)
            end
        end
        if #drops>0 then Notice:FireClient(killer,"🎁 Você recebeu: "..table.concat(drops," • ")) end
        Notice:FireAllClients(killer.Name.." derrotou "..definition.Name.." e recebeu materiais natalinos!")
    end)
    return model
end
local function createDecorativeStall(parent:Instance,name:string,position:Vector3,color:Color3)
    local stall=Instance.new("Model");stall.Name=name;stall.Parent=parent
    local base=Instance.new("Part");base.Name="Counter";base.Size=Vector3.new(12,1,7);base.Position=position+Vector3.new(0,2,0)
    base.Anchored=true;base.Material=Enum.Material.WoodPlanks;base.Color=Color3.fromRGB(115,66,49);base.Parent=stall
    local roof=Instance.new("Part");roof.Name="Awning";roof.Size=Vector3.new(13,0.7,8);roof.Position=position+Vector3.new(0,5,0)
    roof.Anchored=true;roof.Material=Enum.Material.Fabric;roof.Color=color;roof.Parent=stall
    local lights=Instance.new("PointLight");lights.Color=Color3.fromRGB(255,217,146);lights.Range=16;lights.Brightness=1.1;lights.Parent=roof
    CollectionService:AddTag(stall,"EclipseVFX")
    return stall
end
local function spawnSeasonNPCs(parent:Folder,center:Vector3)
    local vendorPos=center+Vector3.new(-22,0,18)
    local forgePos=center+Vector3.new(22,0,18)
    local diaryPos=center+Vector3.new(0,0,28)
    createDecorativeStall(parent,"BarracaDaVilaNatal",vendorPos,Color3.fromRGB(65,145,91))
    createDecorativeStall(parent,"ForjaDoPoloNorte",forgePos,Color3.fromRGB(164,51,57))
    createNPC(parent,"ChristmasShopElf","Tília, Mercadora de Natal","Shop",vendorPos+Vector3.new(0,0,1),"Abrir loja")
    createNPC(parent,"ChristmasSmithElf","Mestre Elo, Ferreiro do Polo","Smith",forgePos+Vector3.new(0,0,1),"Criar equipamento")
    createNPC(parent,"ChristmasDiaryKeeper","Nina, Guardiã do Diário","Calendar",diaryPos,"Ver diário")
end
local function makeWinterTree(parent:Instance,position:Vector3,scale:number?)
    local s=scale or 1
    local model=Instance.new("Model");model.Name="ChristmasTree";model.Parent=parent
    local trunk=Instance.new("Part");trunk.Name="PineTrunk";trunk.Size=Vector3.new(2.2,6,2.2)*s
    trunk.Position=position+Vector3.new(0,3*s,0);trunk.Anchored=true;trunk.Material=Enum.Material.Wood
    trunk.Color=Color3.fromRGB(91,61,41);trunk.Parent=model
    for level=1,4 do
        local diameter=(14-level*2.05)*s
        local tierY=(5.8+level*2.7)*s
        local tierCF=CFrame.new(position+Vector3.new(0,tierY,0))*CFrame.Angles(0,0,math.rad(90))
        local crown=Instance.new("Part");crown.Name="SnowPineTier";crown.Shape=Enum.PartType.Cylinder
        crown.Size=Vector3.new(5.1*s,diameter,diameter);crown.CFrame=tierCF
        crown.Anchored=true;crown.Material=Enum.Material.Grass;crown.Color=Color3.fromRGB(29,99,65);crown.Parent=model
        local snow=Instance.new("Part");snow.Name="SnowOnPine";snow.Shape=Enum.PartType.Cylinder
        snow.Size=Vector3.new(0.38*s,diameter+0.45*s,diameter+0.45*s)
        snow.CFrame=tierCF*CFrame.new(2.35*s,0,0);snow.Anchored=true
        snow.Material=Enum.Material.Snow;snow.Color=Color3.fromRGB(221,239,249)
        snow.Transparency=0.22;snow.Parent=model
    end
    local star=Instance.new("Part");star.Name="TreeTopStar";star.Shape=Enum.PartType.Ball
    star.Size=Vector3.new(1.8,1.8,1.8)*s;star.Position=position+Vector3.new(0,18.9*s,0)
    star.Anchored=true;star.Material=Enum.Material.Neon;star.Color=Color3.fromRGB(255,222,116);star.Parent=model
    local light=Instance.new("PointLight");light.Color=star.Color;light.Range=32*s;light.Brightness=2;light.Parent=star
    local colors={Color3.fromRGB(222,55,65),Color3.fromRGB(255,211,92),Color3.fromRGB(73,174,123),Color3.fromRGB(120,185,255)}
    for i=1,20 do
        local angle=i*math.pi*(3-math.sqrt(5))
        local y=(i%4)*3.1+4
        local radius=(4.8-(y/23)*2.3)*s
        local orb=Instance.new("Part");orb.Name="HolidayOrnament";orb.Shape=Enum.PartType.Ball
        orb.Size=Vector3.new(0.65,0.65,0.65)*s
        orb.Position=position+Vector3.new(math.cos(angle)*radius,y*s,math.sin(angle)*radius)
        orb.Anchored=true;orb.CanCollide=false;orb.Material=Enum.Material.Neon;orb.Color=colors[(i-1)%#colors+1];orb.Parent=model
    end
    for i=1,7 do
        local gift=Instance.new("Part");gift.Name="WrappedGift";gift.Size=Vector3.new(1.7,1.7,1.7)*s
        gift.Position=position+Vector3.new(math.cos(i*math.pi/3.5)*5*s,0.9*s,math.sin(i*math.pi/3.5)*5*s)
        gift.Anchored=true;gift.Material=Enum.Material.Fabric;gift.Color=colors[(i-1)%#colors+1];gift.Parent=model
        local ribbon=Instance.new("Part");ribbon.Name="GiftRibbon";ribbon.Size=Vector3.new(0.25,1.8,1.8)*s
        ribbon.Position=gift.Position;ribbon.Anchored=true;ribbon.Material=Enum.Material.Neon
        ribbon.Color=Color3.fromRGB(255,220,140);ribbon.Parent=model
    end
    CollectionService:AddTag(model,"EclipseVFX")
    return model
end
local function applySeasonDecor()
    if seasonFolder and seasonFolder.Parent then return end
    local generatedReady=Workspace:WaitForChild("EclipseGeneratedWorld",120)
    if generatedReady then
        local started=os.clock()
        while generatedReady.Parent and generatedReady:GetAttribute("WorldReady")~=true and os.clock()-started<120 do task.wait(0.2) end
    end
    local citiesReady=Workspace:WaitForChild("EclipseCivilizations",120)
    if citiesReady then
        local started=os.clock()
        while citiesReady.Parent and citiesReady:GetAttribute("CivilizationsReady")~=true and os.clock()-started<120 do task.wait(0.2) end
    end
    seasonFolder=Instance.new("Folder");seasonFolder.Name="EclipseChristmasDecor";seasonFolder.Parent=Workspace
    local center=capitalPosition()
    makeWinterTree(seasonFolder,center+Vector3.new(0,0,4),1.5)
    local returnPortal=Instance.new("Part");returnPortal.Name="PortalDeVoltaAoLobby"
    returnPortal.Shape=Enum.PartType.Cylinder;returnPortal.Size=Vector3.new(0.7,9,9)
    returnPortal.CFrame=CFrame.new(center+Vector3.new(0,0.55,48))*CFrame.Angles(0,0,math.rad(90))
    returnPortal.Anchored=true;returnPortal.CanCollide=false;returnPortal.Material=Enum.Material.Neon
    returnPortal.Color=Color3.fromRGB(119,210,241);returnPortal.Transparency=0.2;returnPortal.Parent=seasonFolder
    local returnLight=Instance.new("PointLight");returnLight.Color=returnPortal.Color;returnLight.Range=28;returnLight.Brightness=1.7;returnLight.Parent=returnPortal
    local returnPrompt=Instance.new("ProximityPrompt");returnPrompt.ActionText="Voltar ao lobby"
    returnPrompt.ObjectText="Portal do Festival";returnPrompt.HoldDuration=1.2
    returnPrompt.MaxActivationDistance=13;returnPrompt.RequiresLineOfSight=false;returnPrompt.Parent=returnPortal
    returnPrompt.Triggered:Connect(function(player)
        local character=player.Character
        if character then
            local generatedWorld=Workspace:FindFirstChild("EclipseGeneratedWorld")
            local spawn=generatedWorld and generatedWorld:FindFirstChild("EclipseSpawn",true)
            local destination=spawn and spawn:IsA("BasePart") and spawn.Position or Vector3.new(0,9,520)
            character:PivotTo(CFrame.new(destination+Vector3.new(0,6,28)))
        end
    end)

    for _,realm in pairs(Dynasty.Kingdoms) do
        local pos=ground(realm.Position)
        makeWinterTree(seasonFolder,pos+Vector3.new(0,0,6),1.0)
        makeWinterTree(seasonFolder,ground(realm.Position+Vector3.new(-76,0,64))+Vector3.new(0,0,5),0.62)
        makeWinterTree(seasonFolder,ground(realm.Position+Vector3.new(76,0,64))+Vector3.new(0,0,5),0.62)
        local garland=Instance.new("Part");garland.Name="HolidayStreetGarland"
        garland.Size=Vector3.new(32,0.22,0.22);garland.CFrame=CFrame.new(pos+Vector3.new(0,13,34))
        garland.Anchored=true;garland.CanCollide=false;garland.Material=Enum.Material.Neon
        garland.Color=Color3.fromRGB(65,169,119);garland.Parent=seasonFolder
        for lightIndex=1,12 do
            local bulb=Instance.new("Part");bulb.Name="HolidayStreetBulb";bulb.Shape=Enum.PartType.Ball
            bulb.Size=Vector3.new(0.45,0.45,0.45);bulb.Position=garland.Position+Vector3.new(-15+(lightIndex-1)*2.7,-0.65,0)
            bulb.Anchored=true;bulb.CanCollide=false;bulb.Material=Enum.Material.Neon
            local colors={Color3.fromRGB(255,74,82),Color3.fromRGB(255,218,112),Color3.fromRGB(118,202,255),Color3.fromRGB(112,222,151)}
            bulb.Color=colors[(lightIndex-1)%#colors+1];bulb.Parent=seasonFolder
            if lightIndex%4==1 then
                local lamp=Instance.new("PointLight");lamp.Color=bulb.Color;lamp.Range=9;lamp.Brightness=0.35;lamp.Parent=bulb
            end
        end
        local snowman=Instance.new("Model");snowman.Name="Snowman";snowman.Parent=seasonFolder
        for i=1,3 do
            local ball=Instance.new("Part");ball.Name="Snowball";ball.Shape=Enum.PartType.Ball
            ball.Size=Vector3.new(2.4-i*0.35,2.4-i*0.35,2.4-i*0.35)
            ball.Position=pos+Vector3.new(14,((i-1)*1.45)+1.1,9);ball.Anchored=true
            ball.Material=Enum.Material.Snow;ball.Color=Color3.fromRGB(235,246,252);ball.Parent=snowman
        end
        local nose=Instance.new("Part");nose.Name="CarrotNose";nose.Size=Vector3.new(0.25,0.25,1.0)
        nose.Position=pos+Vector3.new(14,4.0,7.95);nose.Anchored=true;nose.Material=Enum.Material.Neon
        nose.Color=Color3.fromRGB(255,150,83);nose.Parent=snowman
        CollectionService:AddTag(snowman,"EclipseVFX")
    end
    local generated=Workspace:FindFirstChild("EclipseGeneratedWorld")
    if generated then
        local spawn=generated:FindFirstChild("EclipseSpawn",true)
        local spawnPosition=spawn and spawn:IsA("BasePart") and spawn.Position or Vector3.new(0,9,520)
        makeWinterTree(seasonFolder,spawnPosition+Vector3.new(0,0,-28),1.9)
        local arch=Instance.new("Part");arch.Name="ChristmasLobbyArch";arch.Size=Vector3.new(22,1.1,1.2)
        arch.Position=spawnPosition+Vector3.new(0,11,-10);arch.Anchored=true;arch.Material=Enum.Material.Neon
        arch.Color=Color3.fromRGB(185,47,58);arch.Parent=seasonFolder
        for side=-1,1,2 do
            local post=Instance.new("Part");post.Name="CandyCanePillar";post.Size=Vector3.new(1.1,12,1.1)
            post.Position=spawnPosition+Vector3.new(side*11,5,-10);post.Anchored=true;post.Material=Enum.Material.SmoothPlastic
            post.Color=side==1 and Color3.fromRGB(237,239,242) or Color3.fromRGB(206,55,67);post.Parent=seasonFolder
        end
        local sign=Instance.new("Part");sign.Name="NatalNoEclipse";sign.Size=Vector3.new(13,3.5,0.5)
        sign.Position=spawnPosition+Vector3.new(0,15,-10);sign.Anchored=true;sign.Material=Enum.Material.WoodPlanks
        sign.Color=Color3.fromRGB(38,98,66);sign.Parent=seasonFolder
        local signGui=Instance.new("SurfaceGui");signGui.Face=Enum.NormalId.Front;signGui.Parent=sign
        local text=Instance.new("TextLabel");text.Size=UDim2.fromScale(1,1);text.BackgroundTransparency=1
        text.Text="❄ FELIZ NATAL • ECLIPSE ❄";text.TextColor3=Color3.fromRGB(255,226,162)
        text.Font=Enum.Font.GothamBlack;text.TextScaled=true;text.Parent=signGui
        local gate=Instance.new("Part");gate.Name="PortalDeNoelheim";gate.Shape=Enum.PartType.Cylinder
        gate.Size=Vector3.new(0.7,10,10);gate.CFrame=CFrame.new(spawnPosition+Vector3.new(0,0.55,35))*CFrame.Angles(0,0,math.rad(90))
        gate.Anchored=true;gate.CanCollide=false;gate.Material=Enum.Material.Neon
        gate.Color=Color3.fromRGB(118,211,246);gate.Transparency=0.24;gate.Parent=seasonFolder
        local gateLight=Instance.new("PointLight");gateLight.Color=gate.Color;gateLight.Range=30;gateLight.Brightness=2;gateLight.Parent=gate
        local gatePrompt=Instance.new("ProximityPrompt");gatePrompt.ActionText="Viajar para Noelheim"
        gatePrompt.ObjectText="Portal da Estrela do Norte";gatePrompt.HoldDuration=1.3
        gatePrompt.MaxActivationDistance=13;gatePrompt.RequiresLineOfSight=false;gatePrompt.Parent=gate
        gatePrompt.Triggered:Connect(function(player)
            local character=player.Character
            if character then character:PivotTo(CFrame.new(center+Vector3.new(0,6,42))) end
        end)
        local gift=Instance.new("Part");gift.Name="LobbyGiftStack";gift.Size=Vector3.new(6,2,5)
        gift.Position=spawnPosition+Vector3.new(0,1,-38);gift.Anchored=true;gift.Material=Enum.Material.Fabric
        gift.Color=Color3.fromRGB(176,39,52);gift.Parent=seasonFolder
    end
    local cities=Workspace:FindFirstChild("EclipseCivilizations")
    local function decorateCityParts(source:Instance?)
        if not source then return end
        for _,descendant in ipairs(source:GetDescendants()) do
            if descendant:IsA("BasePart") and descendant.Name:find("Roof") then
                local cap=Instance.new("Part");cap.Name="ChristmasSnowCap";cap.Size=Vector3.new(descendant.Size.X+0.5,0.45,descendant.Size.Z+0.5)
                cap.CFrame=descendant.CFrame*CFrame.new(0,descendant.Size.Y/2+0.24,0)
                cap.Anchored=true;cap.CanCollide=false;cap.Material=Enum.Material.Snow
                cap.Color=Color3.fromRGB(228,241,249);cap.Transparency=0.22;cap.Parent=seasonFolder
            elseif descendant:IsA("BasePart") and (descendant.Name=="TreeCanopy" or descendant.Name=="Crown") then
                local position=descendant.Position
                for i=1,4 do
                    local ornament=Instance.new("Part");ornament.Name="TownTreeOrnament";ornament.Shape=Enum.PartType.Ball
                    ornament.Size=Vector3.new(0.7,0.7,0.7);ornament.Position=position+Vector3.new(math.cos(i*math.pi/2)*3,0,math.sin(i*math.pi/2)*3)
                    ornament.Anchored=true;ornament.CanCollide=false;ornament.Material=Enum.Material.Neon
                    ornament.Color=Color3.fromRGB(i%2==0 and 220 or 67,i%2==0 and 54 or 178,90);ornament.Parent=seasonFolder
                end
            end
        end
    end
    decorateCityParts(cities)
    decorateCityParts(generated)
    -- Three decorated pines mark the small villages between the capital cities.
    for i=1,3 do
        local position=ground(Vector3.new((i-2)*48,8,40))
        makeWinterTree(seasonFolder,position+Vector3.new(0,0,10),0.8)
    end
end
local function setChristmasAtmosphere(on:boolean)
    if on then
        if not originalLighting then
            originalLighting={ClockTime=Lighting.ClockTime,Brightness=Lighting.Brightness,Ambient=Lighting.Ambient,
                OutdoorAmbient=Lighting.OutdoorAmbient,FogColor=Lighting.FogColor,FogStart=Lighting.FogStart,FogEnd=Lighting.FogEnd}
        end
        Lighting.ClockTime=15.8;Lighting.Brightness=2.0
        Lighting.Ambient=Color3.fromRGB(137,163,189);Lighting.OutdoorAmbient=Color3.fromRGB(116,147,179)
        Lighting.FogColor=Color3.fromRGB(210,227,243);Lighting.FogStart=130;Lighting.FogEnd=1050
        if not winterAtmosphere then
            winterAtmosphere=Instance.new("Atmosphere");winterAtmosphere.Name="EclipseChristmasAtmosphere"
            winterAtmosphere.Density=0.32;winterAtmosphere.Offset=0.12;winterAtmosphere.Haze=2.2
            winterAtmosphere.Glare=0.2;winterAtmosphere.Color=Color3.fromRGB(207,228,246)
            winterAtmosphere.Decay=Color3.fromRGB(125,163,197);winterAtmosphere.Parent=Lighting
        end
        if not winterBloom then
            winterBloom=Instance.new("BloomEffect");winterBloom.Name="EclipseChristmasBloom"
            winterBloom.Intensity=0.42;winterBloom.Size=28;winterBloom.Threshold=0.92;winterBloom.Parent=Lighting
        end
        if not winterGrade then
            winterGrade=Instance.new("ColorCorrectionEffect");winterGrade.Name="EclipseChristmasGrade"
            winterGrade.TintColor=Color3.fromRGB(220,235,255);winterGrade.Contrast=0.08
            winterGrade.Saturation=-0.08;winterGrade.Brightness=0.015;winterGrade.Parent=Lighting
        end
        Workspace:SetAttribute("EclipseChristmasSeasonActive",true)
    else
        if originalLighting then
            for key,value in pairs(originalLighting) do (Lighting :: any)[key]=value end
            originalLighting=nil
        end
        if winterAtmosphere then winterAtmosphere:Destroy();winterAtmosphere=nil end
        if winterBloom then winterBloom:Destroy();winterBloom=nil end
        if winterGrade then winterGrade:Destroy();winterGrade=nil end
        Workspace:SetAttribute("EclipseChristmasSeasonActive",false)
    end
end
local function getRandomPosition(center:Vector3,radius:number)
    local angle=rng:NextNumber(0,math.pi*2)
    local distance=rng:NextNumber(radius*0.6,radius)
    local rough=center+Vector3.new(math.cos(angle)*distance,0,math.sin(angle)*distance)
    return ground(rough)
end
local function spawnChristmasAurora(parent:Instance,center:Vector3)
    local colors={Color3.fromRGB(92,205,203),Color3.fromRGB(132,171,255),Color3.fromRGB(177,129,231),Color3.fromRGB(130,224,183)}
    for i=1,4 do
        local ribbon=Instance.new("Part");ribbon.Name="NorthernLightsRibbon"
        ribbon.Size=Vector3.new(190,1.5+i*0.35,18+i*4)
        ribbon.CFrame=CFrame.new(center+Vector3.new(0,112+i*9,0))*CFrame.Angles(math.rad(i*6),math.rad(i*17),math.rad(i*3))
        ribbon.Anchored=true;ribbon.CanCollide=false;ribbon.CanTouch=false;ribbon.CanQuery=false
        ribbon.Material=Enum.Material.Neon;ribbon.Color=colors[i];ribbon.Transparency=0.66;ribbon.Parent=parent
        local glow=Instance.new("PointLight");glow.Color=colors[i];glow.Range=42;glow.Brightness=0.45;glow.Parent=ribbon
        local tween=TweenService:Create(ribbon,TweenInfo.new(7+i*1.5,Enum.EasingStyle.Sine,Enum.EasingDirection.InOut,-1,true),{
            Transparency=0.38,Color=colors[i%#colors+1],
        })
        tween:Play()
    end
end

local function playSantaArrival(parent:Instance)
    local sound=Instance.new("Sound");sound.Name="SantaArrivalBell";sound.SoundId=Christmas.SantaBellSoundId
    sound.Volume=1.8;sound.RollOffMaxDistance=1200;sound.Parent=Workspace;sound:Play()
    game:GetService("Debris"):AddItem(sound,18)
    local chime=Instance.new("Sound");chime.Name="SantaArrivalChime";chime.SoundId=Christmas.SantaBellSoundId
    chime.Volume=0.8;chime.PlaybackSpeed=0.72;chime.Parent=parent;chime:Play()
    game:GetService("Debris"):AddItem(chime,18)
end
local function createSantaArena(parent:Instance,center:Vector3)
    local arena=center+Vector3.new(0,0,-165)
    local floor=Instance.new("Part");floor.Name="SantaThroneArena";floor.Size=Vector3.new(92,2,92)
    floor.Position=arena+Vector3.new(0,0,0);floor.Anchored=true;floor.Material=Enum.Material.Ice
    floor.Color=Color3.fromRGB(118,177,202);floor.Parent=parent
    local ring=Instance.new("Part");ring.Name="SantaArenaRunicRing";ring.Shape=Enum.PartType.Cylinder
    ring.Size=Vector3.new(0.6,82,82);ring.CFrame=CFrame.new(arena+Vector3.new(0,1.5,0))*CFrame.Angles(0,0,math.rad(90))
    ring.Anchored=true;ring.CanCollide=false;ring.Material=Enum.Material.Neon
    ring.Color=Color3.fromRGB(255,218,128);ring.Transparency=0.25;ring.Parent=parent
    for i=1,8 do
        local a=i*math.pi/4
        local tree=Instance.new("Part");tree.Name="SantaArenaCandyPillar";tree.Size=Vector3.new(3,18,3)
        tree.Position=arena+Vector3.new(math.cos(a)*42,9,math.sin(a)*42);tree.Anchored=true
        tree.Material=Enum.Material.Neon;tree.Color=i%2==0 and Color3.fromRGB(187,39,55) or Color3.fromRGB(46,137,80);tree.Parent=parent
    end
    for side=-1,1,2 do
        local reindeer=Instance.new("Model");reindeer.Name="BombadoBipedeDaRena";reindeer.Parent=parent
        local function statuePart(name:string,size:Vector3,offset:Vector3,color:Color3,shape:Enum.PartType?)
            local part=Instance.new("Part");part.Name=name;part.Size=size;part.Position=arena+Vector3.new(side*29,0,side*7)+offset
            part.Anchored=true;part.CanCollide=false;part.Material=Enum.Material.SmoothPlastic;part.Color=color
            if shape then part.Shape=shape end;part.Parent=reindeer;return part
        end
        statuePart("HugeReindeerTorso",Vector3.new(4.2,5.4,2.5),Vector3.new(0,5,0),Color3.fromRGB(123,76,49),Enum.PartType.Block)
        statuePart("HugeReindeerHead",Vector3.new(2.8,2.8,2.6),Vector3.new(0,9,0),Color3.fromRGB(145,91,55),Enum.PartType.Ball)
        statuePart("ComicallyLargeNose",Vector3.new(0.9,0.9,0.9),Vector3.new(0,8.8,-1.35),Color3.fromRGB(205,46,51),Enum.PartType.Ball)
        for armSide=-1,1,2 do
            statuePart("MassiveReindeerBicep",Vector3.new(1.7,2.1,1.7),Vector3.new(armSide*2.4,6.1,-0.2),Color3.fromRGB(145,91,55),Enum.PartType.Ball)
            statuePart("BipedalReindeerLeg",Vector3.new(1.0,3.5,1.0),Vector3.new(armSide*0.9,1.7,0),Color3.fromRGB(85,55,40),Enum.PartType.Block)
            statuePart("ReindeerAntler",Vector3.new(0.45,3.2,0.45),Vector3.new(armSide*1.0,11.1,0.1),Color3.fromRGB(227,203,163),Enum.PartType.Block)
        end
    end
    return arena+Vector3.new(0,3,0)
end
local function spawnSantaWave(token:number)
    if not active or token~=eventToken or santaSpawnCount>=Christmas.SantaMaxSpawns or santaAlive then return end
    local santaDef
    for _,def in ipairs(Christmas.Bosses) do if def.Id=="Santa" then santaDef=def;break end end
    if not santaDef or not eventFolder or not santaArenaPosition then return end
    santaSpawnCount+=1
    playSantaArrival(eventFolder)
    Notice:FireAllClients("🔔🎅 HO HO HO! O Papai Noel chegou à Arena da Estrela! Ajudem os elfos ou preparem-se para enfrentá-lo!")
    local santa=spawnBoss(eventFolder,santaDef,santaArenaPosition)
    if not santa then Notice:FireAllClients("O sino tocou, mas o Papai Noel não conseguiu atravessar o portal. A equipe será avisada.");return end
    santaAlive=santa
    santa:SetAttribute("SantaWave",santaSpawnCount)
    local humanoid=santa:FindFirstChildOfClass("Humanoid")
    if humanoid then
        task.spawn(function()
            while active and santa.Parent and humanoid.Health>0 and token==eventToken do
                task.wait(38)
                if not active or not santa.Parent or humanoid.Health<=0 or token~=eventToken then break end
                local center=santa:GetPivot().Position
                -- Skill 1: the Christmas Guard summons three muscular elf champions.
                for n=1,3 do
                    local def={Id="Elf",Name="Elfo Bombado",Title="Guarda do Espírito Natalino",Health=72000,Damage=145,Speed=18,XP=1400,Color=Color3.fromRGB(40,137,75),Material="ClockworkGear",MaterialMin=1,MaterialMax=2}
                    local angle=n*math.pi*2/3
                    local elf=spawnBoss(eventFolder,def,center+Vector3.new(math.cos(angle)*15,0,math.sin(angle)*15))
                    if elf then elf:SetAttribute("EclipseChristmasAdd",true);elf:SetAttribute("EclipseBossLevel",500) end
                end
                -- Skill 2: a radiant spirit pulse punishes anyone standing too close.
                local burst=Instance.new("Part");burst.Name="SantaSpiritBurst";burst.Shape=Enum.PartType.Ball
                burst.Size=Vector3.new(2,2,2);burst.Position=center+Vector3.new(0,5,0);burst.Anchored=true
                burst.CanCollide=false;burst.Material=Enum.Material.Neon;burst.Color=Color3.fromRGB(255,224,139);burst.Parent=eventFolder
                TweenService:Create(burst,TweenInfo.new(1.2),{Size=Vector3.new(48,48,48),Transparency=1}):Play()
                game:GetService("Debris"):AddItem(burst,1.5)
                for _,target in ipairs(Players:GetPlayers()) do
                    local character=target.Character;local targetRoot=character and character:FindFirstChild("HumanoidRootPart")
                    local targetHum=character and character:FindFirstChildOfClass("Humanoid")
                    if targetRoot and targetHum and targetHum.Health>0 and (targetRoot.Position-center).Magnitude<22 then
                        bossDamagePlayer(santa,target,260)
                    end
                end
                -- Skill 3: falling star candies rain down on random adventurers.
                for n=1,5 do
                    local candidates=Players:GetPlayers()
                    if #candidates>0 then
                        local victim=candidates[rng:NextInteger(1,#candidates)]
                        local char=victim.Character;local victimRoot=char and char:FindFirstChild("HumanoidRootPart")
                        if victimRoot then
                            local meteor=Instance.new("Part");meteor.Name="FallingStarCandy";meteor.Shape=Enum.PartType.Ball
                            meteor.Size=Vector3.new(2.2,2.2,2.2);meteor.Position=victimRoot.Position+Vector3.new(rng:NextInteger(-7,7),38,rng:NextInteger(-7,7))
                            meteor.Anchored=false;meteor.CanCollide=false;meteor.Material=Enum.Material.Neon
                            meteor.Color=Color3.fromRGB(255,91,116);meteor.Parent=eventFolder
                            meteor.AssemblyLinearVelocity=Vector3.new(0,-95,0)
                            meteor.Touched:Connect(function(hit)
                                local model=hit:FindFirstAncestorOfClass("Model")
                                local h=model and model:FindFirstChildOfClass("Humanoid")
                                local victimPlayer=model and Players:GetPlayerFromCharacter(model)
                                if h and victimPlayer and model~=santa and h.Health>0 then bossDamagePlayer(santa,victimPlayer,180);meteor:Destroy() end
                            end)
                            game:GetService("Debris"):AddItem(meteor,4)
                        end
                    end
                end
            end
        end)
    end
end
local function startEvent(duration:number)
    if not seasonIsActive() and forceSeasonUntil<=os.time() then forceSeasonUntil=os.time()+duration end
    eventToken+=1
    local token=eventToken
    if eventFolder then eventFolder:Destroy() end
    eventFolder=Instance.new("Folder");eventFolder.Name="EclipseChristmasLiveEvent";eventFolder.Parent=Workspace
    active=true;expiresAt=os.time()+duration;santaSpawnCount=0;santaAlive=nil
    local center=capitalPosition()
    setChristmasAtmosphere(true);spawnChristmasAurora(eventFolder,center)
    Workspace:SetAttribute("EclipseChristmasEvent",true)
    spawnSeasonNPCs(eventFolder,center)
    santaArenaPosition=createSantaArena(eventFolder,center)
    for _,definition in ipairs(Christmas.Bosses) do
        if definition.Id~="Santa" then
            local at=getRandomPosition(center,260)
            spawnBoss(eventFolder,definition,at);task.wait(0.35)
        end
    end
    santaNextSpawnAt=os.time()
    local left=math.max(0,math.floor((expiresAt-os.time())/60))
    Notice:FireAllClients("🎄 FESTIVAL DE NATAL! Noelheim está coberta de neve. Os chefes da vila chegaram; Papai Noel surgirá na Arena da Estrela em ondas programadas. Duração: "..left.." minutos.")
    State:FireAllClients({Active=true,Name="Festival de Natal",ExpiresAt=expiresAt,NextEventAt=(math.floor(os.time()/Christmas.EventInterval)+1)*Christmas.EventInterval})
    task.spawn(function()
        while active and token==eventToken and os.time()<expiresAt do
            if santaSpawnCount<Christmas.SantaMaxSpawns and os.time()>=santaNextSpawnAt and not santaAlive then
                spawnSantaWave(token)
                santaNextSpawnAt+=Christmas.SantaSpawnInterval
            end
            task.wait(1)
        end
    end)
    task.delay(duration,function()
        if token~=eventToken then return end
        active=false;santaAlive=nil;santaArenaPosition=nil
        Workspace:SetAttribute("EclipseChristmasEvent",false)
        if eventFolder then eventFolder:Destroy();eventFolder=nil end
        State:FireAllClients({Active=false,Name="Festival de Natal",NextEventAt=(math.floor(os.time()/Christmas.EventInterval)+1)*Christmas.EventInterval})
        Notice:FireAllClients("O Festival de Natal terminou. Papai Noel partiu e os aparecimentos restantes foram cancelados.")
    end)
end
local function stopEvent()
    eventToken+=1;active=false;expiresAt=0;forceSeasonUntil=0;santaAlive=nil;santaArenaPosition=nil;santaSpawnCount=0
    Workspace:SetAttribute("EclipseChristmasEvent",false)
    if eventFolder then eventFolder:Destroy();eventFolder=nil end
    State:FireAllClients({Active=false,Name="Festival de Natal",NextEventAt=(math.floor(os.time()/Christmas.EventInterval)+1)*Christmas.EventInterval})
end
EventControl.Event:Connect(function(action:string,id:string,duration:number)
    if id~=Christmas.EventId then
        if action=="Stop" and (id=="" or id==nil) and active then stopEvent() end
        return
    end
    if action=="Start" then startEvent(math.clamp(tonumber(duration) or Christmas.EventDuration,60,10800))
    elseif action=="Stop" then stopEvent() end
end)
Players.PlayerAdded:Connect(function(player)
    task.spawn(loadProfile,player)
    task.delay(5,function()
        if player.Parent then
            State:FireClient(player,{Active=active,Name="Festival de Natal",ExpiresAt=expiresAt,
                NextEventAt=(math.floor(os.time()/Christmas.EventInterval)+1)*Christmas.EventInterval})
        end
    end)
end)
Players.PlayerRemoving:Connect(function(player) saveProfile(player);profiles[player.UserId]=nil;loaded[player.UserId]=nil end)
for _,player in ipairs(Players:GetPlayers()) do task.spawn(loadProfile,player) end
game:BindToClose(function() for _,player in ipairs(Players:GetPlayers()) do saveProfile(player) end end)
task.spawn(function()
    local currentSlot=math.floor(os.time()/Christmas.EventInterval)
    while true do
        task.wait(1)
        local enabled=seasonIsActive()
        if enabled then
            setChristmasAtmosphere(true)
            if not seasonFolder or not seasonFolder.Parent then applySeasonDecor() end
        else
            if seasonFolder then seasonFolder:Destroy();seasonFolder=nil end
            if not active then setChristmasAtmosphere(false) end
        end
        Workspace:SetAttribute("EclipseChristmasSeasonActive",enabled)
        if enabled and Workspace:GetAttribute("EclipsePrivateInstance")~=true then
            local slot=math.floor(os.time()/Christmas.EventInterval)
            if slot~=currentSlot then
                currentSlot=slot
                if not active then startEvent(Christmas.EventDuration) end
            end
        else
            currentSlot=math.floor(os.time()/Christmas.EventInterval)
        end
    end
end)
print("[ECLIPSE CHRISTMAS] Seasonal calendar, every-3-hour boss event, vendor, crafting and Noelheim lobby online.")
