--!strict
-- ECLIPSE | Server authoritative melee, block, dodge and unlocked skill slots.
local Players=game:GetService("Players")
local ReplicatedStorage=game:GetService("ReplicatedStorage")
local CollectionService=game:GetService("CollectionService")
local Combat=require(ReplicatedStorage:WaitForChild("Shared"):WaitForChild("CombatConfig"))
local Catalog=require(ReplicatedStorage:WaitForChild("Shared"):WaitForChild("EclipseCatalog"))
local remotes=ReplicatedStorage:FindFirstChild("EclipseCombat") or Instance.new("Folder")
remotes.Name="EclipseCombat";remotes.Parent=ReplicatedStorage
local actionRemote=remotes:FindFirstChild("Action") or Instance.new("RemoteEvent")
actionRemote.Name="Action";actionRemote.Parent=remotes
local feedback=remotes:FindFirstChild("Feedback") or Instance.new("RemoteEvent")
feedback.Name="Feedback";feedback.Parent=remotes
local state:{[number]:any}={}
local function getState(player:Player)
    if not state[player.UserId] then state[player.UserId]={Energy=Combat.MaxEnergy,LastAttack=0,Combo=0,Cooldowns={}} end
    return state[player.UserId]
end
local function getWeapon(player:Player)
    local char=player.Character
    if char then
        for _,tool in ipairs(char:GetChildren()) do
            if tool:IsA("Tool") then
                local key=tool:GetAttribute("WeaponArchetype")
                if typeof(key)=="string" and Combat.Weapons[key] then return Combat.Weapons[key] end
            end
        end
    end
    return Combat.Weapons.Fists
end
local function isEnemy(model:Model)
    return CollectionService:HasTag(model,"EclipseMonster") or CollectionService:HasTag(model,"EclipseBoss")
end
local function damageInFront(player:Player,radius:number,damage:number)
    local char=player.Character;local root=char and char:FindFirstChild("HumanoidRootPart") :: BasePart?
    if not char or not root then return end
    local center=root.Position+root.CFrame.LookVector*(radius*0.42)
    local params=OverlapParams.new();params.FilterType=Enum.RaycastFilterType.Exclude;params.FilterDescendantsInstances={char}
    local hitModels={}
    for _,part in ipairs(workspace:GetPartBoundsInRadius(center,radius,params)) do
        local model=part:FindFirstAncestorOfClass("Model")
        if model and not hitModels[model] and isEnemy(model) then
            hitModels[model]=true
            local hum=model:FindFirstChildOfClass("Humanoid");local targetRoot=model:FindFirstChild("HumanoidRootPart") :: BasePart?
            if hum and targetRoot and hum.Health>0 then
                local offset=targetRoot.Position-root.Position
                local direction=offset.Magnitude>0 and offset.Unit or root.CFrame.LookVector
                if offset.Magnitude<=radius and root.CFrame.LookVector:Dot(direction)>0.05 then
                    local strength=player:GetAttribute("EclipseStrength") or 0
                    local dynastyDamage=player:GetAttribute("EclipseDynastyDamage") or 0
                    local finalDamage=damage*(1+math.clamp(strength,0,100)*0.006)+math.clamp(dynastyDamage*0.015,0,250000)
                    if model:GetAttribute("IsGuarding")==true then
                        local poise=player:GetAttribute("EclipsePoiseDamage") or 1
                        local guardFactor=0.42
                        if player.Character and player.Character:GetAttribute("LastCombatAction")=="Heavy" then guardFactor=math.min(0.78,guardFactor*poise) end
                        finalDamage*=guardFactor
                    end
                    model:SetAttribute("LastDamagerUserId",player.UserId)
                    if CollectionService:HasTag(model,"EclipseBoss") and hum.Health<=finalDamage then
                        local cinematicFolder=ReplicatedStorage:FindFirstChild("EclipseRemotes")
                        local cinematic=cinematicFolder and cinematicFolder:FindFirstChild("Cinematic")
                        if cinematic and cinematic:IsA("RemoteEvent") then
                            cinematic:FireClient(player,{kind="Boss",title="GOLPE FINAL",subtitle="O DESTINO DA SENTINELA FOI DECIDIDO",position=targetRoot.Position,duration=3.4})
                        end
                    end
                    hum:TakeDamage(finalDamage)
                    feedback:FireClient(player,"Hit",finalDamage,targetRoot.Position)
                end
            end
        end
    end
end
local function setBlocking(player:Player,on:boolean)
    local char=player.Character;if not char then return end
    char:SetAttribute("EclipseBlocking",on);feedback:FireClient(player,"Block",on)
end
actionRemote.OnServerEvent:Connect(function(player,action,skillSlot)
    if typeof(action)~="string" then return end
    local char=player.Character;local hum=char and char:FindFirstChildOfClass("Humanoid")
    local root=char and char:FindFirstChild("HumanoidRootPart") :: BasePart?
    if not char or not hum or hum.Health<=0 or not root then return end
    local s=getState(player);local now=os.clock();local weapon=getWeapon(player)
    if action=="BlockStart" then
        char:SetAttribute("LastCombatAction","Block");char:SetAttribute("LastCombatActionAt",now)
        setBlocking(player,true);return
    end
    if action=="BlockEnd" then setBlocking(player,false);return end
    if action=="Light" or action=="Heavy" then
        if char:GetAttribute("EclipseBlocking")==true then return end
        local cooldown=(action=="Heavy" and 0.92 or 0.44)/weapon.AttackSpeed
        if now-s.LastAttack<cooldown then return end
        if now-s.LastAttack>Combat.ComboResetSeconds then s.Combo=0 end
        s.LastAttack=now;s.Combo=(s.Combo%4)+1
        char:SetAttribute("LastCombatAction",action);char:SetAttribute("LastCombatActionAt",now)
        local heavyCount=action=="Heavy" and ((char:GetAttribute("EclipseHeavyPattern") or 0)+1) or 0
        char:SetAttribute("EclipseHeavyPattern",heavyCount)
        char:SetAttribute("EclipseAttackWindup",true)
        task.delay(0.22,function() if char.Parent then char:SetAttribute("EclipseAttackWindup",false) end end)
        damageInFront(player,weapon.Reach,weapon.Damage*(action=="Heavy" and 1.8 or 1))
        feedback:FireClient(player,"Attack",action,s.Combo,weapon.Type)
        return
    end
    if action=="Dodge" then
        if now-(s.Cooldowns.Dodge or 0)<1.15 then return end
        s.Cooldowns.Dodge=now
        char:SetAttribute("EclipseLastDodgeAt",now)
        char:SetAttribute("LastCombatAction","Dodge");char:SetAttribute("LastCombatActionAt",now)
        local direction=hum.MoveDirection
        if direction.Magnitude<0.1 then direction=-root.CFrame.LookVector end
        char:SetAttribute("EclipseInvulnerable",true)
        root.AssemblyLinearVelocity=Vector3.new(direction.X*48,math.max(root.AssemblyLinearVelocity.Y,4),direction.Z*48)
        task.delay(0.28,function() if char.Parent then char:SetAttribute("EclipseInvulnerable",false) end end)
        feedback:FireClient(player,"Dodge");return
    end
    if action=="Skill" then
        if typeof(skillSlot)~="number" then return end
        skillSlot=math.clamp(math.floor(skillSlot),1,3)
        local service=_G.EclipseProfileService
        local profile=service and service.GetProfile(player)
        local skillId=profile and profile.EquippedSkills and profile.EquippedSkills[skillSlot]
        local skill=typeof(skillId)=="string" and Catalog.SkillDefinitions[skillId]
        if not skill then feedback:FireClient(player,"LockedSkill",skillSlot);return end
        local spirit=player:GetAttribute("EclipseSpirit") or 0
        local passiveMultiplier=player:GetAttribute("EclipseEnergyCostMultiplier") or 1
        local energyCost=math.max(8,skill.Energy*(1-math.clamp(spirit,0,100)*0.003)*passiveMultiplier)
        if now-(s.Cooldowns[skillId] or 0)<skill.Cooldown or s.Energy<energyCost then return end
        s.Energy-=energyCost;s.Cooldowns[skillId]=now+skill.Cooldown
        if skill.Kind=="Dash" then
            char:SetAttribute("EclipseInvulnerable",true)
            root.AssemblyLinearVelocity=root.CFrame.LookVector*72+Vector3.new(0,7,0)
            task.delay(0.32,function() if char.Parent then char:SetAttribute("EclipseInvulnerable",false) end end)
        elseif skill.Kind=="Guard" then
            setBlocking(player,true)
            task.delay(2.5,function() if char.Parent then setBlocking(player,false) end end)
        else
            char:SetAttribute("EclipseAttackWindup",true)
            task.delay(0.3,function() if char.Parent then char:SetAttribute("EclipseAttackWindup",false) end end)
            damageInFront(player,skill.Range,skill.Damage)
        end
        feedback:FireClient(player,"Skill",skillSlot,s.Energy,skill.Name,skill.Kind)
    end
end)
task.spawn(function()
    while true do
        task.wait(1)
        for _,player in ipairs(Players:GetPlayers()) do
            local s=getState(player)
            local spirit=player:GetAttribute("EclipseSpirit") or 0
            local maxEnergy=Combat.MaxEnergy+math.clamp(spirit,0,100)*0.5
            s.Energy=math.min(maxEnergy,s.Energy+Combat.EnergyRegenPerSecond+spirit*0.025)
            feedback:FireClient(player,"Energy",s.Energy,maxEnergy)
        end
    end
end)
Players.PlayerRemoving:Connect(function(player) state[player.UserId]=nil end)
