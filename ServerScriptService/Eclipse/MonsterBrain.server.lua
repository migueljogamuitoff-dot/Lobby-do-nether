--!strict
-- ECLIPSE | Tag any R15/Rig humanoid with CollectionService tag "EclipseMonster".
-- Attributes supported: MonsterId, AggroRange, AttackRange, IsBoss.
local Players=game:GetService("Players")
local CollectionService=game:GetService("CollectionService")
local PathfindingService=game:GetService("PathfindingService")
local RunService=game:GetService("RunService")
local ReplicatedStorage=game:GetService("ReplicatedStorage")
local Catalog=require(ReplicatedStorage:WaitForChild("Shared"):WaitForChild("EclipseCatalog"))
local random=Random.new()

local brains={}
local function nearestTarget(root:BasePart,range:number)
    local best,bestDistance=nil,range
    for _,player in ipairs(Players:GetPlayers()) do
        local char=player.Character;local hum=char and char:FindFirstChildOfClass("Humanoid")
        local targetRoot=char and char:FindFirstChild("HumanoidRootPart") :: BasePart?
        if hum and hum.Health>0 and targetRoot then
            local distance=(targetRoot.Position-root.Position).Magnitude
            local stealth=math.clamp((player:GetAttribute("EclipseStealth") or 0)/100,0,0.65)
            if (player.Character:GetAttribute("EclipseStealthActiveUntil") or 0)>os.clock() then stealth=math.max(stealth,0.85) end
            local stealthActive=(player:GetAttribute("EclipseStealthActiveUntil") or 0)>os.clock() or (player:GetAttribute("EclipseClass")=="Assassin" and player:GetAttribute("EclipseSprinting")~=true and char:GetAttribute("EclipseAttackWindup")~=true)
            local effectiveRange=range*(stealthActive and (1-stealth*0.68) or 1)
            if distance<effectiveRange and distance<bestDistance then best=player;bestDistance=distance end
        end
    end
    return best,bestDistance
end
local function canSee(model:Model,from:Vector3,to:Vector3)
    local params=RaycastParams.new();params.FilterType=Enum.RaycastFilterType.Exclude;params.FilterDescendantsInstances={model}
    local hit=workspace:Raycast(from,to-from,params)
    return not hit or (hit.Position-to).Magnitude<3
end
local function pathTo(brain:any,destination:Vector3)
    if os.clock()-brain.LastPath<1.1 then return end
    brain.LastPath=os.clock()
    local path=PathfindingService:CreatePath({AgentRadius=2.5,AgentHeight=5,AgentCanJump=true,WaypointSpacing=7})
    local ok=pcall(function() path:ComputeAsync(brain.Root.Position,destination) end)
    if ok and path.Status==Enum.PathStatus.Success then
        brain.Waypoints=path:GetWaypoints();brain.WaypointIndex=2
    else brain.Waypoints=nil end
end
local function moveBrain(brain:any,position:Vector3)
    if brain.Waypoints and brain.WaypointIndex<=#brain.Waypoints then
        local waypoint=brain.Waypoints[brain.WaypointIndex]
        if (brain.Root.Position-waypoint.Position).Magnitude<5 then brain.WaypointIndex+=1;waypoint=brain.Waypoints[brain.WaypointIndex] end
        if waypoint then
            if waypoint.Action==Enum.PathWaypointAction.Jump then brain.Humanoid.Jump=true end
            brain.Humanoid:MoveTo(waypoint.Position);return
        end
    end
    brain.Humanoid:MoveTo(position)
end
local function engage(brain:any,target:Player,distance:number)
    local char=target.Character;local targetHum=char and char:FindFirstChildOfClass("Humanoid")
    local targetRoot=char and char:FindFirstChild("HumanoidRootPart") :: BasePart?
    if not targetHum or not targetRoot then return end
    local now=os.clock();local direction=(targetRoot.Position-brain.Root.Position)
    if (brain.Model:GetAttribute("EclipseStunnedUntil") or 0)>now or (brain.Model:GetAttribute("EclipseFrozenUntil") or 0)>now then brain.State="Stunned";brain.Humanoid:MoveTo(brain.Root.Position);return end
    local flat=Vector3.new(direction.X,0,direction.Z)
    if flat.Magnitude>0 then brain.Root.CFrame=CFrame.lookAt(brain.Root.Position,brain.Root.Position+flat.Unit) end

    -- Read the player's combat intent and counter it.
    local targetAttacking=char:GetAttribute("EclipseAttackWindup")==true
    local targetBlocking=char:GetAttribute("EclipseBlocking")==true
    local lastCombatAction=char:GetAttribute("LastCombatAction")
    local repeatedHeavy=char:GetAttribute("EclipseHeavyPattern") or 0
    local recentDodge=lastCombatAction=="Dodge" and now-(char:GetAttribute("LastCombatActionAt") or 0)<2
    local targetInvulnerable=char:GetAttribute("EclipseInvulnerable")==true
    if targetInvulnerable then
        brain.State="Reposition"
        brain.Humanoid:MoveTo(targetRoot.Position+targetRoot.CFrame.RightVector*12)
        return
    end
    local dodgeChance=0.42+math.clamp(repeatedHeavy*0.12,0,0.36)
    if targetAttacking and distance<14 and now-brain.LastDodge>4 and random:NextNumber()<dodgeChance then
        brain.LastDodge=now
        local side=brain.Root.CFrame.RightVector*(random:NextInteger(0,1)==0 and -1 or 1)
        brain.Humanoid:MoveTo(brain.Root.Position+side*13)
        brain.State="Dodge";return
    end
    if brain.Profile.Behavior=="GuardFighter" and distance<18 and now-brain.LastGuard>5 and random:NextNumber()<0.42 then
        brain.LastGuard=now;brain.State="Guard";brain.Model:SetAttribute("IsGuarding",true)
        task.delay(1.1,function() if brain.Model.Parent then brain.Model:SetAttribute("IsGuarding",false) end end)
    end
    if targetBlocking and distance<18 then
        brain.State="Flank"
        local flank=targetRoot.Position+targetRoot.CFrame.RightVector*(brain.Profile.Behavior=="Ambusher" and 12 or -9)
        pathTo(brain,flank);moveBrain(brain,flank)
        return
    end
    if recentDodge and distance<28 then
        brain.State="PredictiveFlank"
        local flank=targetRoot.Position+targetRoot.CFrame.RightVector*(random:NextInteger(0,1)==0 and 13 or -13)
        pathTo(brain,flank);moveBrain(brain,flank)
        return
    end
    if distance>brain.AttackRange then
        if not canSee(brain.Model,brain.Root.Position+Vector3.new(0,2,0),targetRoot.Position+Vector3.new(0,2,0)) then
            brain.State="Investigate";pathTo(brain,targetRoot.Position);moveBrain(brain,targetRoot.Position)
        else
            brain.State="Chase"
            if brain.Profile.Behavior=="Ambusher" and distance<38 then
                local flank=targetRoot.Position+targetRoot.CFrame.RightVector*10
                pathTo(brain,flank);moveBrain(brain,flank)
            else brain.Humanoid:MoveTo(targetRoot.Position) end
        end
        return
    end
    brain.State="Attack"
    if now-brain.LastAttack>=brain.AttackDelay then
        brain.LastAttack=now
        local damage=brain.Profile.Damage
        if brain.Profile.Behavior=="PackHunter" and distance<8 then damage*=1.2 end
        if char:GetAttribute("EclipseInvulnerable")==true then return end
        local parryUntil=char:GetAttribute("EclipseParryUntil") or 0
        if parryUntil>now then
            local facing=targetRoot.CFrame.LookVector:Dot((brain.Root.Position-targetRoot.Position).Unit)
            if facing>0.05 then
                char:SetAttribute("EclipseParryUntil",0)
                brain.Model:SetAttribute("EclipseStunnedUntil",now+1.25)
                brain.Model:SetAttribute("LastDamagerUserId",player.UserId)
                brain.Humanoid:TakeDamage(math.max(12,damage*1.35))
                local classCombat=game:GetService("ReplicatedStorage"):FindFirstChild("EclipseClassCombat")
                local classFeedback=classCombat and classCombat:FindFirstChild("Feedback")
                if classFeedback and classFeedback:IsA("RemoteEvent") then classFeedback:FireClient(player,"ParrySuccess") end
                return
            end
        end
        if char:GetAttribute("EclipseBlocking")==true then
            damage*=char:GetAttribute("EclipseShieldRaised")==true and 0.12 or 0.32
        end
        local classDefense=player:GetAttribute("EclipseClassDefenseMultiplier") or 1
        damage*=math.clamp(classDefense,0.35,1.5)
        local defense=char:GetAttribute("EclipseDefense") or 0
        damage*=1-math.clamp(defense/85,0,0.48)
        damage*=1-math.clamp(player:GetAttribute("EclipseRarityElementalGuard") or 0,0,0.6)
        targetHum:TakeDamage(damage)
        brain.Model:SetAttribute("LastAttackAt",now)
        brain.Model:SetAttribute("AttackStyle",brain.Profile.Behavior)
    end
end

local function register(model:Instance)
    if not model:IsA("Model") or brains[model] then return end
    local hum=model:FindFirstChildOfClass("Humanoid");local root=model:FindFirstChild("HumanoidRootPart")
    if not hum or not root or not root:IsA("BasePart") then return end
    local id=model:GetAttribute("MonsterId") or "AshWolf"
    local profile=table.clone(Catalog.Monsters[id] or Catalog.Monsters.AshWolf)
    profile.Health=tonumber(model:GetAttribute("MaxHealth")) or profile.Health
    profile.Damage=tonumber(model:GetAttribute("Damage")) or profile.Damage
    profile.Speed=tonumber(model:GetAttribute("Speed")) or profile.Speed
    profile.XP=tonumber(model:GetAttribute("XPReward")) or profile.XP
    profile.AttackDelay=tonumber(model:GetAttribute("AttackDelay")) or profile.AttackDelay
    hum.MaxHealth=profile.Health
    hum.Health=hum.MaxHealth
    hum.WalkSpeed=profile.Speed
    brains[model]={Model=model,Humanoid=hum,Root=root,Profile=profile,State="Patrol",LastAttack=0,LastDodge=0,LastGuard=0,LastPath=0,AttackRange=profile.Behavior=="GuardFighter" and 9 or 6,AttackDelay=profile.AttackDelay or (profile.Behavior=="Ambusher" and 1.6 or 2.0)}
    hum.Died:Connect(function()
        model:SetAttribute("AIState","Dead")
        local service=_G.EclipseProfileService
        local killerId=model:GetAttribute("LastDamagerUserId")
        local killer=typeof(killerId)=="number" and Players:GetPlayerByUserId(killerId)
        if killer and service then
            service.AddXP(killer,profile.XP)
            local kingdomAPI=_G.EclipseKingdomAPI
            if kingdomAPI and kingdomAPI.AddWarScore then kingdomAPI.AddWarScore(killer,1) end
            local adventure=_G.EclipseAdventureService
            if adventure then adventure.AdvanceQuest(killer,"Kill",model:GetAttribute("MonsterId") or "AshWolf",1) end
            for _,dropId in ipairs(profile.DropTable or {}) do
                local luck=math.clamp(killer:GetAttribute("EclipseLuckDropBonus") or 0,0,0.4)
                if random:NextNumber()<=math.min(0.85,0.38*(1+luck)) then service.AddItem(killer,dropId,1) end
            end
            local necromancy=_G.EclipseNecromancyService
            if necromancy and necromancy.OnMonsterDefeated then necromancy.OnMonsterDefeated(killer,model,profile,CollectionService:HasTag(model,"EclipseBoss")) end
            local monsterId=tostring(model:GetAttribute("EclipseChristmasBossId") or model:GetAttribute("BossId") or model:GetAttribute("MonsterId") or "AshWolf")
            local petId=monsterId=="Nutcracker" and "ToyGeneralPet" or monsterId.."Pet"
            local pet=Catalog.Pets and Catalog.Pets[petId]
            if pet and random:NextNumber()<=math.min(0.25,pet.Chance*(1+(killer:GetAttribute("EclipseLuckDropBonus") or 0))) then service.AddItem(killer,pet.Id,1) end
            if Catalog.Cosmetics and random:NextNumber()<=0.0025*(1+(killer:GetAttribute("EclipseLuckDropBonus") or 0)) then
                local available={}
                for cosmeticId,cosmetic in pairs(Catalog.Cosmetics) do if not cosmetic.Seasonal then table.insert(available,cosmeticId) end end
                if #available>0 then service.AddItem(killer,available[random:NextInteger(1,#available)],1) end
            end
        end
        task.delay(5,function() if model.Parent then model:Destroy() end end)
    end)
end
for _,item in ipairs(CollectionService:GetTagged("EclipseMonster")) do register(item) end
CollectionService:GetInstanceAddedSignal("EclipseMonster"):Connect(register)

local accumulator=0
RunService.Heartbeat:Connect(function(dt)
    accumulator+=dt
    if accumulator<0.25 then return end
    accumulator=0
    for model,brain in pairs(brains) do
        if not model.Parent or brain.Humanoid.Health<=0 then brains[model]=nil;continue end
        local range=tonumber(model:GetAttribute("AggroRange")) or brain.Profile.Detection
        local target,distance=nearestTarget(brain.Root,range)
        if target then engage(brain,target,distance)
        else
            brain.State="Patrol"
            if not brain.PatrolAt or (brain.Root.Position-brain.PatrolAt).Magnitude<8 then
                brain.PatrolAt=brain.Root.Position+Vector3.new(random:NextNumber(-32,32),0,random:NextNumber(-32,32))
            end
            brain.Humanoid:MoveTo(brain.PatrolAt)
        end
        model:SetAttribute("AIState",brain.State)
    end
end)
