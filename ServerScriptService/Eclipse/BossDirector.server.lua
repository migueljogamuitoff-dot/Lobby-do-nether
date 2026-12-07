--!strict
-- ECLIPSE | Phase-based bosses, telegraphed attacks, optional minion summons and rewards.
local CollectionService=game:GetService("CollectionService")
local Players=game:GetService("Players")
local ReplicatedStorage=game:GetService("ReplicatedStorage")
local ServerStorage=game:GetService("ServerStorage")
local Catalog=require(ReplicatedStorage:WaitForChild("Shared"):WaitForChild("EclipseCatalog"))
local Cinematic=require(script.Parent:WaitForChild("CinematicService"))
local profiles=Catalog.Bosses
local tracked={}
local rng=Random.new()

local function phaseFor(profile:any,ratio:number)
    local selected=profile.Phases[1]
    for _,phase in ipairs(profile.Phases) do if ratio<=phase.At then selected=phase end end
    return selected
end
local function nearbyPlayers(position:Vector3,radius:number)
    local result={}
    for _,player in ipairs(Players:GetPlayers()) do
        local char=player.Character;local root=char and char:FindFirstChild("HumanoidRootPart") :: BasePart?
        if root and (root.Position-position).Magnitude<=radius then table.insert(result,player) end
    end
    return result
end
local function telegraph(model:Model,root:BasePart,radius:number,damage:number)
    model:SetAttribute("BossTelegraph",true)
    local ring=Instance.new("Part");ring.Name="BossWarning";ring.Shape=Enum.PartType.Cylinder
    ring.Size=Vector3.new(0.25,2,2);ring.CFrame=CFrame.new(root.Position-Vector3.new(0,2.7,0))*CFrame.Angles(0,0,math.rad(90))
    ring.Anchored=true;ring.CanCollide=false;ring.CanTouch=false;ring.Material=Enum.Material.Neon
    ring.Color=Color3.fromRGB(235,64,93);ring.Transparency=0.4;ring.Parent=workspace
    local TweenService=game:GetService("TweenService")
    TweenService:Create(ring,TweenInfo.new(1.25,Enum.EasingStyle.Quart),{Size=Vector3.new(0.25,radius*2,radius*2),Transparency=0.78}):Play()
    task.wait(1.25)
    if model.Parent then
        for _,player in ipairs(nearbyPlayers(root.Position,radius)) do
            local char=player.Character;local hum=char and char:FindFirstChildOfClass("Humanoid")
            if hum and char:GetAttribute("EclipseInvulnerable")~=true then
                local finalDamage=char:GetAttribute("EclipseBlocking")==true and damage*(char:GetAttribute("EclipseShieldRaised")==true and 0.12 or 0.32) or damage
                local parryUntil=char:GetAttribute("EclipseParryUntil") or 0
                local playerRoot=char:FindFirstChild("HumanoidRootPart") :: BasePart?
                local bossDirection=playerRoot and (root.Position-playerRoot.Position)
                if parryUntil>os.clock() and playerRoot and bossDirection and bossDirection.Magnitude>0 and playerRoot.CFrame.LookVector:Dot(bossDirection.Unit)>0.05 then
                    char:SetAttribute("EclipseParryUntil",0);finalDamage=0
                    model:SetAttribute("EclipseStunnedUntil",os.clock()+1.25)
                    local bossHum=model:FindFirstChildOfClass("Humanoid")
                    if bossHum then bossHum:TakeDamage(damage*1.35);model:SetAttribute("LastDamagerUserId",player.UserId) end
                    local classCombat=ReplicatedStorage:FindFirstChild("EclipseClassCombat")
                    local classFeedback=classCombat and classCombat:FindFirstChild("Feedback")
                    if classFeedback and classFeedback:IsA("RemoteEvent") then classFeedback:FireClient(player,"ParrySuccess") end
                end
                local defense=char:GetAttribute("EclipseDefense") or 0
                local passiveReduction=player:GetAttribute("EclipseDamageReduction") or 0
                finalDamage*=math.clamp(player:GetAttribute("EclipseClassDefenseMultiplier") or 1,0.35,1.5)
                finalDamage*=1-math.clamp(defense/85+passiveReduction,0,0.68)
                if finalDamage>=hum.Health and player:GetAttribute("EclipseLastStand")==true and char:GetAttribute("EclipseLastStandUsed")~=true then
                    char:SetAttribute("EclipseLastStandUsed",true)
                    hum.Health=1
                else
                    hum:TakeDamage(finalDamage)
                end
            end
        end
        model:SetAttribute("BossTelegraph",false)
    end
    ring:Destroy()
end
local function summon(model:Model,root:BasePart)
    local assets=ServerStorage:FindFirstChild("EclipseAssets")
    local monsters=assets and assets:FindFirstChild("Monsters")
    local template=monsters and monsters:FindFirstChild("AshWolf")
    if not template or not template:IsA("Model") then
        model:SetAttribute("BossSummonRequested",true)
        task.delay(1,function() if model.Parent then model:SetAttribute("BossSummonRequested",false) end end)
        return
    end
    for i=1,2 do
        local minion=template:Clone()
        minion:SetAttribute("MonsterId","AshWolf")
        minion:PivotTo(root.CFrame*CFrame.new(i==1 and -12 or 12,0,-18))
        minion.Parent=workspace
        CollectionService:AddTag(minion,"EclipseMonster")
    end
end
local function awardBoss(player:Player,profile:any)
    local service=_G.EclipseProfileService
    if not service then return end
    service.AddXP(player,profile.XP)
    for _,drop in ipairs(profile.Drops or {}) do
        local luck=math.clamp(player:GetAttribute("EclipseLuckDropBonus") or 0,0,0.4)
        local chance=math.min(1,(drop.Chance or 1)*(1+luck))
        if rng:NextNumber()<=chance then
            local amount=rng:NextInteger(drop.Min or 1,drop.Max or drop.Min or 1)
            service.AddItem(player,drop.Item,amount)
            local weapon=Catalog.Weapons[drop.Item]
            if weapon and (weapon.Rarity=="Legendary" or weapon.Rarity=="Mythic" or weapon.Rarity=="Divine") then
                Cinematic.PlayLegendaryWeapon(player,weapon.Name,weapon.Rarity)
            end
        end
    end
end
local function register(instance:Instance)
    if not instance:IsA("Model") or tracked[instance] then return end
    local hum=instance:FindFirstChildOfClass("Humanoid")
    local root=instance:FindFirstChild("HumanoidRootPart")
    if not hum or not root or not root:IsA("BasePart") then return end
    local id=instance:GetAttribute("BossId") or "AshenWarden"
    local profile=profiles[id]
    if not profile then warn("[ECLIPSE] Unknown BossId: "..tostring(id));return end
    hum.MaxHealth=profile.Health;hum.Health=profile.Health
    instance:SetAttribute("IsBoss",true)
    local state={CurrentPhase=nil,Busy=false,LastAction=0,Participants={}}
    tracked[instance]=state
    for _,player in ipairs(nearbyPlayers(root.Position,220)) do Cinematic.PlayBossIntro(player,profile.Name,root.Position) end
    hum.HealthChanged:Connect(function()
        local userId=instance:GetAttribute("LastDamagerUserId")
        if typeof(userId)=="number" then state.Participants[userId]=os.clock() end
    end)
    task.spawn(function()
        while instance.Parent and hum.Health>0 do
            local ratio=hum.Health/hum.MaxHealth
            local phase=phaseFor(profile,ratio)
            if state.CurrentPhase~=phase then
                state.CurrentPhase=phase;hum.WalkSpeed=phase.Speed
                instance:SetAttribute("BossPhase",phase.Name)
                instance:SetAttribute("BossPhaseAt",phase.At)
                for _,player in ipairs(nearbyPlayers(root.Position,180)) do
                    local remote=ReplicatedStorage:FindFirstChild("EclipseRemotes")
                    local event=remote and remote:FindFirstChild("Cinematic")
                    if event and event:IsA("RemoteEvent") then
                        event:FireClient(player,{kind="Boss",title=phase.Name,subtitle=profile.Name,duration=2.5,position=root.Position})
                    end
                end
            end
            local nearest,distance=nil,math.huge
            for _,player in ipairs(nearbyPlayers(root.Position,150)) do
                local char=player.Character
                local targetRoot=char and char:FindFirstChild("HumanoidRootPart") :: BasePart?
                if targetRoot then
                    local d=(targetRoot.Position-root.Position).Magnitude
                    if d<distance then nearest=player;distance=d end
                end
            end
            local stunned=(instance:GetAttribute("EclipseStunnedUntil") or 0)>os.clock()
            if stunned then
                hum:MoveTo(root.Position)
            else
                if nearest and distance>11 then
                    local targetRoot=nearest.Character and nearest.Character:FindFirstChild("HumanoidRootPart")
                    if targetRoot then hum:MoveTo(targetRoot.Position) end
                end
                if not state.Busy and os.clock()-state.LastAction>=phase.AttackDelay then
                    state.Busy=true;state.LastAction=os.clock()
                    local attackRadius=phase.Shockwave and phase.Radius or 12
                    local attackDamage=phase.Damage or profile.Damage
                    instance:SetAttribute("LastAttackAt",os.clock())
                    telegraph(instance,root,attackRadius,attackDamage)
                    if phase.Summon then summon(instance,root) end
                    state.Busy=false
                end
            end
            task.wait(0.2)
        end
        if instance.Parent then
            instance:SetAttribute("BossPhase","Defeated")
            for userId,lastHit in pairs(state.Participants) do
                local player=Players:GetPlayerByUserId(userId)
                if player and os.clock()-lastHit<180 then
                    awardBoss(player,profile)
                    local inventory=_G.EclipseProfileService
                    if inventory and inventory.AddItem and rng:NextNumber()<0.06*(1+(player:GetAttribute("EclipseLuckDropBonus") or 0)) then
                        local bossCosmetics={"CosCrown5","CosHalo5","CosAntlers5","CosHorns5","CosMask5"}
                        local cosmeticId=bossCosmetics[rng:NextInteger(1,#bossCosmetics)]
                        inventory.AddItem(player,cosmeticId,1)
                    end
                    local bossId=tostring(instance:GetAttribute("BossId") or "AshenWarden")
                    local pet=Catalog.Pets and Catalog.Pets[bossId.."Pet"]
                    if inventory and pet and rng:NextNumber()<=pet.Chance*(1+(player:GetAttribute("EclipseLuckDropBonus") or 0)) then inventory.AddItem(player,pet.Id,1) end
                    local necromancy=_G.EclipseNecromancyService
                    if necromancy and necromancy.OnMonsterDefeated then necromancy.OnMonsterDefeated(player,instance,profile,true) end
                    local adventure=_G.EclipseAdventureService
                    if adventure then adventure.AdvanceQuest(player,"Boss",instance:GetAttribute("BossId") or "AshenWarden",1) end
                end
            end
            for _,player in ipairs(nearbyPlayers(root.Position,260)) do
                local remote=ReplicatedStorage:FindFirstChild("EclipseRemotes")
                local event=remote and remote:FindFirstChild("Cinematic")
                if event and event:IsA("RemoteEvent") then
                    event:FireClient(player,{kind="Boss",title=profile.Name.." DERROTADA",subtitle="A TERRA SILENCIA",position=root.Position,duration=4})
                end
            end
        end
        tracked[instance]=nil
    end)
end
for _,boss in ipairs(CollectionService:GetTagged("EclipseBoss")) do register(boss) end
CollectionService:GetInstanceAddedSignal("EclipseBoss"):Connect(register)
