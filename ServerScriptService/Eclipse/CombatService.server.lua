--!strict
-- ECLIPSE | Server authoritative melee, block, dodge and unlocked skill slots.
local Players=game:GetService("Players")
local ReplicatedStorage=game:GetService("ReplicatedStorage")
local CollectionService=game:GetService("CollectionService")
local Combat=require(ReplicatedStorage:WaitForChild("Shared"):WaitForChild("CombatConfig"))
local Catalog=require(ReplicatedStorage:WaitForChild("Shared"):WaitForChild("EclipseCatalog"))
local DynastyCombat=require(ReplicatedStorage:WaitForChild("Shared"):WaitForChild("DynastyCombatConfig"))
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
local function getStyle(player:Player)
    local id=player:GetAttribute("EclipseCombatStyle")
    return typeof(id)=="string" and DynastyCombat.Get(id) or nil
end
local function applyHitEffect(player:Player,target:Model,targetHum:Humanoid,damage:number,effect:string?)
    if not effect then return end
    if effect=="Lifesteal" then
        local hum=player.Character and player.Character:FindFirstChildOfClass("Humanoid")
        if hum and hum.Health>0 then hum.Health=math.min(hum.MaxHealth,hum.Health+damage*0.12) end
    elseif effect=="Burn" or effect=="Rend" or effect=="SoulRend" then
        local attr=effect=="Burn" and "EclipseBurning" or effect=="Rend" and "EclipseRended" or "EclipseSoulRend"
        if target:GetAttribute(attr)~=true then
            target:SetAttribute(attr,true)
            if effect=="Rend" then target:SetAttribute("EclipseArmorBreakUntil",os.clock()+4) end
            task.spawn(function()
                for _=1,(effect=="Burn" and 4 or 3) do
                    task.wait(1)
                    if not target.Parent or targetHum.Health<=0 then break end
                    local tick=math.min(damage*(effect=="Burn" and 0.045 or 0.06),effect=="Burn" and 90 or 125)
                    target:SetAttribute("LastDamagerUserId",player.UserId)
                    targetHum:TakeDamage(tick)
                end
                if target.Parent then target:SetAttribute(attr,false) end
            end)
        end
    elseif effect=="Radiance" then
        target:SetAttribute("EclipseRadiantMarkUntil",os.clock()+5)
    elseif effect=="Prismatic" then
        target:SetAttribute("EclipsePrismaticSlowUntil",os.clock()+2.5)
    elseif effect=="Fear" then
        target:SetAttribute("EclipseFearedUntil",os.clock()+2)
    end
end
local function damageInFront(player:Player,radius:number,damage:number,effect:string?,comboMultiplier:number?)
    local char=player.Character;local root=char and char:FindFirstChild("HumanoidRootPart") :: BasePart?
    if not char or not root then return end
    local center=root.Position+root.CFrame.LookVector*(radius*0.42)
    local params=OverlapParams.new();params.FilterType=Enum.RaycastFilterType.Exclude;params.FilterDescendantsInstances={char}
    local hitModels={}
    for _,part in ipairs(workspace:GetPartBoundsInRadius(center,radius,params)) do
        local model=part:FindFirstAncestorOfClass("Model")
        local targetPlayer=model and Players:GetPlayerFromCharacter(model)
        local pvpAllowed=targetPlayer~=nil and targetPlayer~=player and player:GetAttribute("EclipsePvPEnabled")==true and targetPlayer:GetAttribute("EclipsePvPEnabled")==true
        if model and not hitModels[model] and (isEnemy(model) or pvpAllowed) then
            hitModels[model]=true
            local hum=model:FindFirstChildOfClass("Humanoid");local targetRoot=model:FindFirstChild("HumanoidRootPart") :: BasePart?
            if hum and targetRoot and hum.Health>0 then
                local offset=targetRoot.Position-root.Position
                local direction=offset.Magnitude>0 and offset.Unit or root.CFrame.LookVector
                if offset.Magnitude<=radius and root.CFrame.LookVector:Dot(direction)>0.05 then
                    local strength=player:GetAttribute("EclipseStrength") or 0
                    local dynastyDamage=player:GetAttribute("EclipseDynastyDamage") or 0
                    local finalDamage=damage*(1+math.clamp(strength,0,100)*0.006)+math.clamp(dynastyDamage*0.015,0,player:GetAttribute("EclipseOwner")==true and 1000000000 or 250000)
                    finalDamage*=comboMultiplier or 1
                    if (model:GetAttribute("EclipseArmorBreakUntil") or 0)>os.clock() then finalDamage*=1.22 end
                    if (model:GetAttribute("EclipseRadiantMarkUntil") or 0)>os.clock() and effect=="Radiance" then finalDamage*=1.35 end
                    local styleBoost=player:GetAttribute("EclipseStyleDamageBoost") or 1
                    finalDamage*=styleBoost
                    finalDamage*=player:GetAttribute("EclipseClassDamageMultiplier") or 1
                    local weaponClass=player:GetAttribute("EclipseClassWeaponBonus")
                    local equippedTool=player.Character and player.Character:FindFirstChildOfClass("Tool")
                    local weaponArchetype=equippedTool and equippedTool:GetAttribute("WeaponArchetype")
                    if weaponClass=="All" or (weaponClass=="Sword" and (weaponArchetype=="LightSword" or weaponArchetype=="HeavySword")) or (weaponClass=="Daggers" and weaponArchetype=="DualBlades") or ((weaponClass=="Staff" or weaponClass=="Grimoire") and weaponArchetype=="Staff") then finalDamage*=1.12 end
                    finalDamage*=player:GetAttribute("EclipseRarityDamageMultiplier") or 1
                    if targetPlayer then
                        local targetChar=targetPlayer.Character
                        if targetChar and targetChar:GetAttribute("EclipseBlocking")==true then finalDamage*=0.48 end
                        finalDamage*=math.clamp(targetPlayer:GetAttribute("EclipseClassDefenseMultiplier") or 1,0.35,1.5)
                        finalDamage*=1-math.clamp((targetChar and targetChar:GetAttribute("EclipseDefense") or 0)/120,0,0.55)
                        player:SetAttribute("EclipsePvPCombatUntil",os.clock()+12);targetPlayer:SetAttribute("EclipsePvPCombatUntil",os.clock()+12)
                    end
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
                    applyHitEffect(player,model,hum,finalDamage,effect)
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
    if action=="ClassSkill" then
        if player:GetAttribute("EclipseClass")~="Medic" then return end
        local readyAt=s.Cooldowns.MedicPulse or 0
        if now<readyAt then feedback:FireClient(player,"Cooldown","MedicPulse",readyAt-now);return end
        s.Cooldowns.MedicPulse=now+24
        char:SetAttribute("LastCombatAction","MedicPulse");char:SetAttribute("LastCombatActionAt",now)
        local healed=0
        for _,ally in ipairs(Players:GetPlayers()) do
            local model=ally.Character;local allyHum=model and model:FindFirstChildOfClass("Humanoid");local allyRoot=model and model:FindFirstChild("HumanoidRootPart")
            if allyHum and allyRoot and allyHum.Health>0 and (allyRoot.Position-root.Position).Magnitude<=28 then
                allyHum.Health=math.min(allyHum.MaxHealth,allyHum.Health+allyHum.MaxHealth*0.28)
                model:SetAttribute("EclipseSupportDamageBonus",12);model:SetAttribute("EclipseSupportDefenseBonus",12)
                task.delay(10,function() if model.Parent then model:SetAttribute("EclipseSupportDamageBonus",0);model:SetAttribute("EclipseSupportDefenseBonus",0) end end)
                healed+=1
            end
        end
        feedback:FireClient(player,"ClassSkill",healed,24)
        return
    end
    if action=="Dash" then
        local dashCooldown=1.35-math.clamp((player:GetAttribute("EclipseAgility") or 0)*0.004,0,0.35)
        if now-(s.Cooldowns.Dash or 0)<dashCooldown then feedback:FireClient(player,"Cooldown","Dash",dashCooldown-(now-(s.Cooldowns.Dash or 0)));return end
        if char:GetAttribute("EclipseBlocking")==true or char:GetAttribute("EclipseStatusOpen")==true then return end
        s.Cooldowns.Dash=now
        local direction=hum.MoveDirection
        if direction.Magnitude<0.1 then direction=root.CFrame.LookVector end
        char:SetAttribute("LastCombatAction","Dash");char:SetAttribute("LastCombatActionAt",now)
        char:SetAttribute("EclipseDashActive",true)
        root.AssemblyLinearVelocity=Vector3.new(direction.X*68,math.max(root.AssemblyLinearVelocity.Y,2),direction.Z*68)
        task.delay(0.32,function() if char.Parent then char:SetAttribute("EclipseDashActive",false) end end)
        feedback:FireClient(player,"Dash",dashCooldown)
        return
    end
    if action=="BlockStart" then
        char:SetAttribute("LastCombatAction","Block");char:SetAttribute("LastCombatActionAt",now)
        setBlocking(player,true);return
    end
    if action=="BlockEnd" then setBlocking(player,false);return end
    if action=="Light" or action=="Heavy" then
        if char:GetAttribute("EclipseBlocking")==true then return end
        local style=getStyle(player)
        local speedScale=style and style.AttackSpeed or 1
        local cooldown=(action=="Heavy" and 0.92 or 0.44)/math.max(0.5,weapon.AttackSpeed*speedScale)
        if now-s.LastAttack<math.max(0.12,cooldown) then
            feedback:FireClient(player,"Cooldown","Attack",math.max(0,cooldown-(now-s.LastAttack)))
            return
        end
        if now-s.LastAttack>Combat.ComboResetSeconds then s.Combo=0 end
        s.LastAttack=now;s.Combo=(s.Combo%4)+1
        char:SetAttribute("LastCombatAction",action);char:SetAttribute("LastCombatActionAt",now)
        local heavyCount=action=="Heavy" and ((char:GetAttribute("EclipseHeavyPattern") or 0)+1) or 0
        char:SetAttribute("EclipseHeavyPattern",heavyCount)
        char:SetAttribute("EclipseAttackWindup",true)
        task.delay(0.22,function() if char.Parent then char:SetAttribute("EclipseAttackWindup",false) end end)
        local comboScale=style and style.Combo and style.Combo[s.Combo] or 1
        local reach=style and style.Reach or weapon.Reach
        if player:GetAttribute("EclipseClass")=="Warrior" then reach*=1.08 end
        local baseDamage=style and style.Damage or 1
        local potionStrength=player:GetAttribute("EclipsePotionStrengthBonus") or 0
        local supportBuff=char:GetAttribute("EclipseSupportDamageBonus") or 0
        local attackDamage=weapon.Damage*(action=="Heavy" and 1.8 or 1)*baseDamage*(1+(potionStrength+supportBuff)/100)
        if action=="Heavy" then attackDamage*=1.15 end
        damageInFront(player,reach,attackDamage,style and style.HitEffect or nil,comboScale)
        feedback:FireClient(player,"Attack",action,s.Combo,weapon.Type,style and style.Id or "Common")
        return
    end
    if action=="Dodge" then
        local agility=player:GetAttribute("EclipseAgility") or 0
        local dodgeCooldown=math.max(0.72,1.15-math.clamp(agility,0,100)*0.003)
        local style=getStyle(player)
        if style and style.Id=="NightmareBorn" then dodgeCooldown=0.78 end
        if now-(s.Cooldowns.Dodge or 0)<dodgeCooldown then feedback:FireClient(player,"Cooldown","Dodge",dodgeCooldown-(now-(s.Cooldowns.Dodge or 0)));return end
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
    if action=="StyleSkill" then
        local style=getStyle(player)
        if not style or typeof(skillSlot)~="number" then return end
        local slot=math.clamp(math.floor(skillSlot),1,3)
        local skill=style.Skills[slot]
        if not skill then return end
        local readyAt=s.Cooldowns[skill.Id] or 0
        if now<readyAt then feedback:FireClient(player,"Cooldown",skill.Id,readyAt-now);return end
        if s.Energy<skill.Energy then feedback:FireClient(player,"NeedEnergy",skill.Energy-s.Energy);return end
        s.Energy-=skill.Energy
        s.Cooldowns[skill.Id]=now+skill.Cooldown
        char:SetAttribute("LastCombatAction","StyleSkill");char:SetAttribute("LastCombatActionAt",now)
        char:SetAttribute("EclipseStyleAction",skill.Id)
        if skill.Kind=="Dash" then
            char:SetAttribute("EclipseInvulnerable",true)
            root.AssemblyLinearVelocity=root.CFrame.LookVector*68+Vector3.new(0,8,0)
            task.delay(0.3,function() if char.Parent then char:SetAttribute("EclipseInvulnerable",false) end end)
            damageInFront(player,skill.Range,skill.Damage,skill.Effect)
        elseif skill.Kind=="Guard" then
            char:SetAttribute("EclipseStyleGuardUntil",now+(skill.Duration or 4))
            char:SetAttribute("EclipseStyleGuard",true)
            task.delay(skill.Duration or 4,function() if char.Parent then char:SetAttribute("EclipseStyleGuard",false) end end)
            setBlocking(player,true)
            task.delay(skill.Duration or 4,function() if char.Parent then setBlocking(player,false) end end)
        elseif skill.Kind=="Frenzy" then
            local current=player:GetAttribute("EclipseStyleDamageBoost") or 1
            player:SetAttribute("EclipseStyleDamageBoost",math.max(current,1.65))
            task.delay(skill.Duration or 5,function() if player.Parent then player:SetAttribute("EclipseStyleDamageBoost",1) end end)
        else
            damageInFront(player,skill.Range,skill.Damage,skill.Effect)
        end
        feedback:FireClient(player,"StyleSkill",slot,s.Energy,skill.Name,skill.Cooldown,skill.Id,style.Id)
        return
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
        local readyAt=s.Cooldowns[skillId] or 0
        if now<readyAt then feedback:FireClient(player,"Cooldown",skillId,readyAt-now);return end
        if s.Energy<energyCost then feedback:FireClient(player,"NeedEnergy",energyCost-s.Energy);return end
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
            damageInFront(player,skill.Range,skill.Damage,nil,1)
        end
        feedback:FireClient(player,"Skill",skillSlot,s.Energy,skill.Name,skill.Kind,skill.Cooldown,skillId)
    end
end)
task.spawn(function()
    while true do
        task.wait(1)
        for _,player in ipairs(Players:GetPlayers()) do
            local s=getState(player)
            local spirit=player:GetAttribute("EclipseSpirit") or 0
            local maxEnergy=Combat.MaxEnergy+math.clamp(spirit,0,100)*0.5+(player:GetAttribute("EclipseDynastyEnergy") or 0)
            s.Energy=math.min(maxEnergy,s.Energy+Combat.EnergyRegenPerSecond+spirit*0.025+(player:GetAttribute("EclipseRarityEnergyRegen") or 0))
            feedback:FireClient(player,"Energy",s.Energy,maxEnergy)
        end
    end
end)
Players.PlayerRemoving:Connect(function(player) state[player.UserId]=nil end)
