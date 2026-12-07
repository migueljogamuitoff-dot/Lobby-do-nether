--!strict
-- ECLIPSE | Class abilities: parry, sword throw, bow, magic, shield and necromancy.
local Players=game:GetService("Players")
local ReplicatedStorage=game:GetService("ReplicatedStorage")
local CollectionService=game:GetService("CollectionService")
local Debris=game:GetService("Debris")
local remoteFolder=ReplicatedStorage:FindFirstChild("EclipseClassCombat") or Instance.new("Folder")
remoteFolder.Name="EclipseClassCombat";remoteFolder.Parent=ReplicatedStorage
local action=remoteFolder:FindFirstChild("Action") or Instance.new("RemoteEvent")
action.Name="Action";action.Parent=remoteFolder
local feedback=remoteFolder:FindFirstChild("Feedback") or Instance.new("RemoteEvent")
feedback.Name="Feedback";feedback.Parent=remoteFolder
local cooldowns:{[number]:{[string]:number}}={}
local summons:{[number]:{Model}}={}
local function classOf(p:Player):string
 if p:GetAttribute("EclipseOwner")==true then return "Owner" end
 return tostring(p:GetAttribute("EclipseClass") or "")
end
local function allowed(p:Player,classes:{string}):boolean
 local class=classOf(p);if class=="Owner" then return true end
 for _,v in ipairs(classes) do if class==v then return true end end
 return false
end
local function ready(p:Player,key:string,seconds:number):boolean
 local t=cooldowns[p.UserId] or {};cooldowns[p.UserId]=t
 local now=os.clock();if now<(t[key] or 0) then feedback:FireClient(p,"Cooldown",key,t[key]-now);return false end
 t[key]=now+seconds;return true
end
local function enemy(m:Model):boolean
 return CollectionService:HasTag(m,"EclipseMonster") or CollectionService:HasTag(m,"EclipseBoss")
end
local function hit(p:Player,m:Model,damage:number,element:string?)
 local hum=m:FindFirstChildOfClass("Humanoid");local root=m:FindFirstChild("HumanoidRootPart")
 local targetPlayer=Players:GetPlayerFromCharacter(m)
 local pvpAllowed=targetPlayer~=nil and targetPlayer~=p and p:GetAttribute("EclipsePvPEnabled")==true and targetPlayer:GetAttribute("EclipsePvPEnabled")==true
 if (not enemy(m) and not pvpAllowed) or not hum or not root or hum.Health<=0 then return end
 m:SetAttribute("LastDamagerUserId",p.UserId)
 local final=damage*(p:GetAttribute("EclipseClassAbilityDamageMultiplier") or 1)
 if element=="Wind" and (p:GetAttribute("EclipseClassWeaponBonus")=="Bow" or p:GetAttribute("EclipseClassWeaponBonus")=="All") then final*=1.12 end
 if targetPlayer then
  local targetChar=targetPlayer.Character
  final*=0.6
  if targetChar and targetChar:GetAttribute("EclipseBlocking")==true then final*=0.48 end
  final*=math.clamp(targetPlayer:GetAttribute("EclipseClassDefenseMultiplier") or 1,0.35,1.5)
  final*=1-math.clamp((targetChar and targetChar:GetAttribute("EclipseDefense") or 0)/120,0,0.55)
  p:SetAttribute("EclipsePvPCombatUntil",os.clock()+12);targetPlayer:SetAttribute("EclipsePvPCombatUntil",os.clock()+12)
 end
 hum:TakeDamage(final)
 if element then
  m:SetAttribute("EclipseElement",element)
  if element=="Fire" and m:GetAttribute("EclipseClassBurning")~=true then
   m:SetAttribute("EclipseClassBurning",true)
   task.spawn(function()
    for _=1,3 do task.wait(1);if not m.Parent or hum.Health<=0 then break end;m:SetAttribute("LastDamagerUserId",p.UserId);hum:TakeDamage(final*0.07) end
    if m.Parent then m:SetAttribute("EclipseClassBurning",false) end
   end)
  end
 end
end
local function rayDamage(p:Player,origin:Vector3,direction:Vector3,range:number,damage:number,element:string?)
 local params=RaycastParams.new();params.FilterType=Enum.RaycastFilterType.Exclude;params.FilterDescendantsInstances={p.Character}
 range*=p:GetAttribute("EclipseClassRangeMultiplier") or 1
 local result=workspace:Raycast(origin,direction.Unit*range,params)
 if result then
  local model=result.Instance:FindFirstAncestorOfClass("Model")
  if model then hit(p,model,damage,element) end
  local orb=Instance.new("Part");orb.Shape=Enum.PartType.Ball;orb.Size=Vector3.new(0.65,0.65,0.65);orb.Material=Enum.Material.Neon
  orb.Color=element=="Fire" and Color3.fromRGB(255,105,45) or element=="Frost" and Color3.fromRGB(100,220,255) or Color3.fromRGB(187,120,255)
  orb.Anchored=true;orb.CanCollide=false;orb.CFrame=CFrame.new(result.Position);orb.Parent=workspace;Debris:AddItem(orb,0.2)
 end
end
local function projectile(p:Player,kind:string,damage:number,speed:number,range:number,element:string?)
 local char=p.Character;local root=char and char:FindFirstChild("HumanoidRootPart") :: BasePart?
 if not root then return end
 range*=p:GetAttribute("EclipseClassRangeMultiplier") or 1
 local start=root.Position+Vector3.new(0,1.4,0)+root.CFrame.LookVector*2
 local part=Instance.new("Part");part.Name="Eclipse"..kind;part.Shape=(kind=="Sword" or kind=="Arrow") and Enum.PartType.Block or Enum.PartType.Ball
 part.Size=kind=="Sword" and Vector3.new(0.32,0.32,4.8) or kind=="Arrow" and Vector3.new(0.16,0.16,2.6) or Vector3.new(1.1,1.1,1.1)
 part.Material=Enum.Material.Neon;part.Color=element=="Fire" and Color3.fromRGB(255,105,45) or element=="Frost" and Color3.fromRGB(110,220,255) or kind=="Sword" and Color3.fromRGB(205,210,225) or Color3.fromRGB(177,105,255)
 part.Anchored=true;part.CanCollide=false;part.CFrame=CFrame.lookAt(start,start+root.CFrame.LookVector);part.Parent=workspace
 local direction=root.CFrame.LookVector;local traveled=0;local previous=start;local params=RaycastParams.new()
 params.FilterType=Enum.RaycastFilterType.Exclude;params.FilterDescendantsInstances={char,part}
 local connection
 connection=game:GetService("RunService").Heartbeat:Connect(function(dt)
  if not part.Parent then connection:Disconnect();return end
  local step=math.min(speed*dt,range-traveled)
  local nextPos=previous+direction*step
  local result=workspace:Raycast(previous,direction*step,params)
  if result then
   local model=result.Instance:FindFirstAncestorOfClass("Model")
   if model then hit(p,model,damage,element) end
   part.Position=result.Position;connection:Disconnect();part:Destroy();return
  end
  traveled+=step;previous=nextPos;part.CFrame=CFrame.lookAt(nextPos,nextPos+direction)
  if traveled>=range then connection:Disconnect();part:Destroy() end
 end)
 Debris:AddItem(part,4)
end
local function makeMinion(p:Player,index:number):Model?
 local char=p.Character;local root=char and char:FindFirstChild("HumanoidRootPart") :: BasePart?
 if not root then return nil end
 local shadowId=tostring(p:GetAttribute("EclipseEquippedShadow") or "AshWolf")
 local shadowStats=({AshWolf={Health=180,PvE=18,PvP=100,Color=Color3.fromRGB(67,55,75)},HollowStalker={Health=230,PvE=25,PvP=150,Color=Color3.fromRGB(55,73,105)},RuinKnight={Health=320,PvE=35,PvP=220,Color=Color3.fromRGB(92,78,67)},Elf={Health=270,PvE=38,PvP=250,Color=Color3.fromRGB(78,139,89)},AshenWarden={Health=420,PvE=60,PvP=500,Color=Color3.fromRGB(133,92,63)},SnowGolem={Health=400,PvE=55,PvP=450,Color=Color3.fromRGB(174,220,242)},Nutcracker={Health=400,PvE=65,PvP=480,Color=Color3.fromRGB(150,65,68)},Dragon={Health=500,PvE=85,PvP=500,Color=Color3.fromRGB(125,54,48)},DeathKnight={Health=460,PvE=80,PvP=500,Color=Color3.fromRGB(65,59,76)},Krampus={Health=430,PvE=75,PvP=480,Color=Color3.fromRGB(125,48,54)},Santa={Health=480,PvE=85,PvP=500,Color=Color3.fromRGB(164,49,58)}})[shadowId] or {Health=180,PvE=22,PvP=100,Color=Color3.fromRGB(67,55,75)}
 local shadowLevel=math.clamp(p:GetAttribute("EclipseShadowLevel") or 0,0,20)
 shadowStats.Health*=1+shadowLevel*0.15;shadowStats.PvE*=1+shadowLevel*0.5;shadowStats.PvP=math.min(500,shadowStats.PvP*(1+shadowLevel*0.12))
 local m=Instance.new("Model");m.Name="Súdito • "..shadowId.." • Nv."..shadowLevel;m:SetAttribute("EclipseSummon",true);m:SetAttribute("SummonerUserId",p.UserId);m:SetAttribute("SummonPvPDamage",shadowStats.PvP)
 local function body(name:string,size:Vector3,pos:Vector3,color:Color3)
  local part=Instance.new("Part");part.Name=name;part.Size=size;part.Position=pos;part.Color=color;part.Material=Enum.Material.Slate;part.CanCollide=false;part.Parent=m
  return part
 end
 local pos=root.Position+root.CFrame.RightVector*(index==1 and -4 or 4)+Vector3.new(0,1,0)
 local hrp=body("HumanoidRootPart",Vector3.new(2,2,1),pos,Color3.fromRGB(35,28,48));hrp.Transparency=1
 local torso=body("Torso",Vector3.new(2,2,1),pos,shadowStats.Color)
 local head=body("Head",Vector3.new(1.2,1.2,1.2),pos+Vector3.new(0,1.6,0),shadowStats.Color:Lerp(Color3.new(1,1,1),0.35));head.Shape=Enum.PartType.Ball
 local armL=body("Left Arm",Vector3.new(0.65,1.8,0.65),pos+Vector3.new(-1.3,0,0),Color3.fromRGB(65,48,86))
 local armR=body("Right Arm",Vector3.new(0.65,1.8,0.65),pos+Vector3.new(1.3,0,0),Color3.fromRGB(65,48,86))
 local legL=body("Left Leg",Vector3.new(0.75,1.5,0.75),pos+Vector3.new(-0.5,-1.6,0),Color3.fromRGB(40,34,54))
 local legR=body("Right Leg",Vector3.new(0.75,1.5,0.75),pos+Vector3.new(0.5,-1.6,0),Color3.fromRGB(40,34,54))
 local function joint(a:BasePart,b:BasePart,c0:CFrame,c1:CFrame)
  local j=Instance.new("Motor6D");j.Part0=a;j.Part1=b;j.C0=c0;j.C1=c1;j.Parent=a
 end
 joint(hrp,torso,CFrame.new(),CFrame.new());joint(torso,head,CFrame.new(0,1.5,0),CFrame.new())
 joint(torso,armL,CFrame.new(-1.2,0.3,0),CFrame.new(0,0.2,0));joint(torso,armR,CFrame.new(1.2,0.3,0),CFrame.new(0,0.2,0))
 joint(torso,legL,CFrame.new(-0.5,-1.2,0),CFrame.new(0,0.4,0));joint(torso,legR,CFrame.new(0.5,-1.2,0),CFrame.new(0,0.4,0))
 local hum=Instance.new("Humanoid");hum.MaxHealth=shadowStats.Health;hum.Health=shadowStats.Health;hum.WalkSpeed=19;hum.DisplayName="Súdito";hum.Parent=m
 m.PrimaryPart=hrp;m.Parent=workspace
 pcall(function() hrp:SetNetworkOwner(nil) end)
 CollectionService:AddTag(m,"EclipseSummon")
 local list=summons[p.UserId] or {};summons[p.UserId]=list;table.insert(list,m)
 hum.Died:Connect(function() for i,v in ipairs(list) do if v==m then table.remove(list,i);break end end;Debris:AddItem(m,2) end)
 task.spawn(function()
  local last=0;local lastPvP=0
  while m.Parent and hum.Health>0 and p.Parent do
   task.wait(0.35)
   local ownerChar=p.Character;local ownerRoot=ownerChar and ownerChar:FindFirstChild("HumanoidRootPart") :: BasePart?
   if not ownerRoot then break end
   local target:Model?;local best=48*(p:GetAttribute("EclipseClassRangeMultiplier") or 1)
   local candidates=CollectionService:GetTagged("EclipseMonster")
   for _,boss in ipairs(CollectionService:GetTagged("EclipseBoss")) do table.insert(candidates,boss) end
   for _,candidate in ipairs(candidates) do
    if candidate:IsA("Model") and candidate.Parent and candidate:GetAttribute("EclipseSummon")~=true then
     local tr=candidate:FindFirstChild("HumanoidRootPart") :: BasePart?;local th=candidate:FindFirstChildOfClass("Humanoid")
     if tr and th and th.Health>0 then local d=(tr.Position-hrp.Position).Magnitude;if d<best then best=d;target=candidate end end
    end
   end
   local pvpTarget:Player?;local pvpDistance=math.huge
   if p:GetAttribute("EclipsePvPEnabled")==true then
    for _,other in ipairs(Players:GetPlayers()) do
     if other~=p and other:GetAttribute("EclipsePvPEnabled")==true and (other:GetAttribute("EclipsePvPCombatUntil") or 0)>os.clock() then
      local otherChar=other.Character;local otherRoot=otherChar and otherChar:FindFirstChild("HumanoidRootPart") :: BasePart?
      local otherHum=otherChar and otherChar:FindFirstChildOfClass("Humanoid")
      if otherRoot and otherHum and otherHum.Health>0 then local d=(otherRoot.Position-hrp.Position).Magnitude;if d<pvpDistance and d<42 then pvpDistance=d;pvpTarget=other end end
     end
    end
   end
   if pvpTarget then
    local otherChar=pvpTarget.Character;local otherRoot=otherChar and otherChar:FindFirstChild("HumanoidRootPart") :: BasePart?
    local otherHum=otherChar and otherChar:FindFirstChildOfClass("Humanoid")
    if otherRoot and otherHum then
     hum:MoveTo(otherRoot.Position)
     if pvpDistance<5 and os.clock()-lastPvP>=3.5 then
      lastPvP=os.clock();local damage=shadowStats.PvP
      if otherChar:GetAttribute("EclipseBlocking")==true then damage*=0.48 end
      damage*=math.clamp(pvpTarget:GetAttribute("EclipseClassDefenseMultiplier") or 1,0.35,1.5)
      damage*=1-math.clamp((otherChar:GetAttribute("EclipseDefense") or 0)/120,0,0.55)
      otherHum:TakeDamage(damage);pvpTarget:SetAttribute("EclipsePvPCombatUntil",os.clock()+12)
     end
    end
   elseif target then
    local tr=target:FindFirstChild("HumanoidRootPart") :: BasePart?
    if tr then hum:MoveTo(tr.Position);if best<5 and os.clock()-last>1.8 then last=os.clock();hit(p,target,shadowStats.PvE,"Shadow") end end
   else hum:MoveTo(ownerRoot.Position+ownerRoot.CFrame.RightVector*(index==1 and -3 or 3)-ownerRoot.CFrame.LookVector*3) end
  end
 end)
 return m
end
local function giveBow(player:Player)
 local backpack=player:FindFirstChildOfClass("Backpack")
 if not backpack then return end
 local starterGear=player:FindFirstChild("StarterGear")
 local template=starterGear and starterGear:FindFirstChild("Arco do Explorador")
 for _,container in pairs({backpack,player.Character,starterGear}) do if container then for _,tool in ipairs(container:GetChildren()) do if tool:IsA("Tool") and tool:GetAttribute("WeaponArchetype")=="Bow" then return end end end end
 if template then
  if not backpack:FindFirstChild(template.Name) and not (player.Character and player.Character:FindFirstChild(template.Name)) then template:Clone().Parent=backpack end
  return
 end
 if backpack:FindFirstChild("Arco do Explorador") or (player.Character and player.Character:FindFirstChild("Arco do Explorador")) then return end
 local tool=Instance.new("Tool");tool.Name="Arco do Explorador";tool.RequiresHandle=true;tool.CanBeDropped=false;tool:SetAttribute("EclipseBow",true);tool:SetAttribute("EclipseWeapon",true);tool:SetAttribute("WeaponArchetype","Bow");tool:SetAttribute("WeaponDamage",12);tool:SetAttribute("WeaponReach",150);tool.Parent=starterGear or backpack
 local handle=Instance.new("Part");handle.Name="Handle";handle.Size=Vector3.new(0.28,2.4,0.28);handle.Color=Color3.fromRGB(111,72,45);handle.Material=Enum.Material.Wood;handle.CanCollide=false;handle.Parent=tool
 local function limb(name:string,size:Vector3,offset:CFrame,color:Color3,material:Enum.Material)
  local part=Instance.new("Part");part.Name=name;part.Size=size;part.CFrame=handle.CFrame*offset;part.Color=color;part.Material=material;part.CanCollide=false;part.Parent=tool
  local weld=Instance.new("WeldConstraint");weld.Part0=handle;weld.Part1=part;weld.Parent=part
 end
 limb("UpperBowLimb",Vector3.new(0.22,1.25,0.22),CFrame.new(0,1.55,0)*CFrame.Angles(0,0,math.rad(-22)),Color3.fromRGB(145,91,52),Enum.Material.Wood)
 limb("LowerBowLimb",Vector3.new(0.22,1.25,0.22),CFrame.new(0,-1.55,0)*CFrame.Angles(0,0,math.rad(22)),Color3.fromRGB(145,91,52),Enum.Material.Wood)
 limb("BowString",Vector3.new(0.07,2.8,0.07),CFrame.new(0,0,-0.12),Color3.fromRGB(220,220,235),Enum.Material.Neon)
 if starterGear then tool:Clone().Parent=backpack end
end
local function refreshClassGear(player:Player)
 local class=classOf(player)
 if class=="Archer" or class=="Owner" then giveBow(player) end
end
local function setShieldVisual(char:Model,on:boolean)
 local old=char:FindFirstChild("EclipseClassShield")
 if old then old:Destroy() end
 if not on then return end
 local arm=char:FindFirstChild("LeftHand") or char:FindFirstChild("Left Arm")
 if not arm or not arm:IsA("BasePart") then return end
 local model=Instance.new("Model");model.Name="EclipseClassShield";model.Parent=char
 local plate=Instance.new("Part");plate.Name="ShieldPlate";plate.Size=Vector3.new(1.65,2.15,0.28);plate.Color=Color3.fromRGB(56,76,112);plate.Material=Enum.Material.Metal;plate.CanCollide=false;plate.Massless=true;plate.Parent=model
 plate.CFrame=arm.CFrame*CFrame.new(0,-0.05,-0.72)*CFrame.Angles(0,0,math.rad(-8))
 local weld=Instance.new("WeldConstraint");weld.Part0=arm;weld.Part1=plate;weld.Parent=plate
 local crest=Instance.new("Part");crest.Name="ShieldCrest";crest.Size=Vector3.new(0.16,1.65,0.08);crest.Color=Color3.fromRGB(190,211,245);crest.Material=Enum.Material.Neon;crest.CanCollide=false;crest.Massless=true;crest.Parent=model
 crest.CFrame=plate.CFrame*CFrame.new(0,0,-0.19)
 local cw=Instance.new("WeldConstraint");cw.Part0=plate;cw.Part1=crest;cw.Parent=crest
 local bar=Instance.new("Part");bar.Name="ShieldCross";bar.Size=Vector3.new(1.2,0.14,0.08);bar.Color=Color3.fromRGB(205,177,115);bar.Material=Enum.Material.Metal;bar.CanCollide=false;bar.Massless=true;bar.Parent=model
 bar.CFrame=plate.CFrame*CFrame.new(0,0.25,-0.2)
 local bw=Instance.new("WeldConstraint");bw.Part0=plate;bw.Part1=bar;bw.Parent=bar
end
action.OnServerEvent:Connect(function(p:Player,move:any,spell:any)
 if typeof(move)~="string" then return end
 local char=p.Character;local hum=char and char:FindFirstChildOfClass("Humanoid")
 local root=char and char:FindFirstChild("HumanoidRootPart") :: BasePart?
 if not char or not hum or hum.Health<=0 or not root then return end
 if move=="ParryStart" then
  if not ready(p,"Parry",0.85) then return end
  char:SetAttribute("EclipseParryUntil",os.clock()+0.34);char:SetAttribute("LastCombatAction","Parry");char:SetAttribute("LastCombatActionAt",os.clock())
  feedback:FireClient(p,"ParryWindow");return
 elseif move=="ParryEnd" then return
 elseif move=="ShieldStart" then
  if not allowed(p,{"Tank"}) then return end
  char:SetAttribute("EclipseShieldRaised",true);char:SetAttribute("EclipseBlocking",true);setShieldVisual(char,true);feedback:FireClient(p,"Shield",true);return
 elseif move=="ShieldEnd" then
  char:SetAttribute("EclipseShieldRaised",false);char:SetAttribute("EclipseBlocking",false);setShieldVisual(char,false);feedback:FireClient(p,"Shield",false);return
 elseif move=="ThrowSword" then
  if not allowed(p,{"Warrior"}) then return end
  local tool;for _,v in ipairs(char:GetChildren()) do
   if v:IsA("Tool") and v:GetAttribute("EclipseWeapon")==true then
    local archetype=v:GetAttribute("WeaponArchetype")
    if archetype=="LightSword" or archetype=="HeavySword" or archetype=="DualBlades" then tool=v;break end
   end
  end
  if not tool then feedback:FireClient(p,"NeedWeapon");return end
  if not ready(p,"ThrowSword",8) then return end
  projectile(p,"Sword",58,105,90,"Steel");feedback:FireClient(p,"Ability","Arremesso de Espada")
 elseif move=="ShootArrow" then
  if not allowed(p,{"Archer"}) then return end
  local bow:Tool?;for _,tool in ipairs(char:GetChildren()) do if tool:IsA("Tool") and tool:GetAttribute("WeaponArchetype")=="Bow" then bow=tool;break end end
  if not bow then feedback:FireClient(p,"NeedWeapon");return end
  if not ready(p,"Arrow",0.65) then return end
  projectile(p,"Arrow",bow:GetAttribute("WeaponDamage") or 12,150,bow:GetAttribute("WeaponReach") or 150,"Wind");feedback:FireClient(p,"Ability","Disparo Preciso")
 elseif move=="CastSpell" then
  if not allowed(p,{"Mage"}) or not ready(p,"Spell",spell=="Frost" and 7 or spell=="Arcane" and 4 or 5) then return end
  if spell=="Frost" then
   local center=root.Position+root.CFrame.LookVector*15
   local sphere=Instance.new("Part");sphere.Shape=Enum.PartType.Ball;sphere.Size=Vector3.new(18,18,18);sphere.CFrame=CFrame.new(center);sphere.Anchored=true;sphere.CanCollide=false;sphere.Transparency=0.55;sphere.Material=Enum.Material.Neon;sphere.Color=Color3.fromRGB(105,215,255);sphere.Parent=workspace;Debris:AddItem(sphere,0.35)
   local affected={}
   local radius=9*(p:GetAttribute("EclipseClassRangeMultiplier") or 1)
   for _,part in ipairs(workspace:GetPartBoundsInRadius(center,radius)) do local model=part:FindFirstAncestorOfClass("Model");local targetPlayer=model and Players:GetPlayerFromCharacter(model);local pvpAllowed=targetPlayer and targetPlayer~=p and p:GetAttribute("EclipsePvPEnabled")==true and targetPlayer:GetAttribute("EclipsePvPEnabled")==true;if model and (enemy(model) or pvpAllowed) and not affected[model] then affected[model]=true;hit(p,model,68,"Frost");if enemy(model) then model:SetAttribute("EclipseFrozenUntil",os.clock()+2) end end end
   feedback:FireClient(p,"Ability","Nova Glacial")
  elseif spell=="Arcane" then
   rayDamage(p,root.Position+Vector3.new(0,1,0),root.CFrame.LookVector,160,55,"Arcane");feedback:FireClient(p,"Ability","Raio Arcano")
  else
   projectile(p,"Fireball",74,88,115,"Fire");feedback:FireClient(p,"Ability","Bola de Fogo")
  end
 elseif move=="AssassinSkill" then
  if not allowed(p,{"Assassin"}) then return end
  local skill=typeof(spell)=="string" and spell or ""
  local charRoot=root
  if skill=="SmokeVeil" then
   if not ready(p,"Assassin_SmokeVeil",28) then return end
   char:SetAttribute("EclipseStealthActiveUntil",os.clock()+8)
   local smoke=Instance.new("Part");smoke.Name="AssassinSmoke";smoke.Shape=Enum.PartType.Ball;smoke.Size=Vector3.new(10,10,10);smoke.Transparency=0.72;smoke.Material=Enum.Material.Neon;smoke.Color=Color3.fromRGB(74,67,105);smoke.Anchored=true;smoke.CanCollide=false;smoke.CFrame=charRoot.CFrame;smoke.Parent=workspace;Debris:AddItem(smoke,1.4)
   feedback:FireClient(p,"Ability","Véu das Sombras • furtividade por 8s")
  elseif skill=="ShadowStep" then
   if not ready(p,"Assassin_ShadowStep",12) then return end
   char:SetAttribute("EclipseInvulnerable",true);charRoot.AssemblyLinearVelocity=charRoot.CFrame.LookVector*78+Vector3.new(0,8,0)
   task.delay(0.28,function() if char.Parent then char:SetAttribute("EclipseInvulnerable",false) end end)
   feedback:FireClient(p,"Ability","Passo Sombrio")
  elseif skill=="Execution" then
   local target:Model?;local nearest=14
   local candidates=CollectionService:GetTagged("EclipseMonster")
   for _,boss in ipairs(CollectionService:GetTagged("EclipseBoss")) do table.insert(candidates,boss) end
   for _,candidate in ipairs(candidates) do
    if candidate:IsA("Model") and candidate.Parent then
     local tr=candidate:FindFirstChild("HumanoidRootPart") :: BasePart?;local th=candidate:FindFirstChildOfClass("Humanoid")
     if tr and th and th.Health>0 then local d=(tr.Position-charRoot.Position).Magnitude;if d<nearest then nearest=d;target=candidate end end
    end
   end
   if p:GetAttribute("EclipsePvPEnabled")==true then
    for _,other in ipairs(Players:GetPlayers()) do
     if other~=p and other:GetAttribute("EclipsePvPEnabled")==true and (other:GetAttribute("EclipsePvPCombatUntil") or 0)>os.clock() then
      local otherChar=other.Character;local otherRoot=otherChar and otherChar:FindFirstChild("HumanoidRootPart") :: BasePart?;local otherHum=otherChar and otherChar:FindFirstChildOfClass("Humanoid")
      if otherChar and otherRoot and otherHum and otherHum.Health>0 then local d=(otherRoot.Position-charRoot.Position).Magnitude;if d<nearest then nearest=d;target=otherChar end end
     end
    end
   end
   if not target then feedback:FireClient(p,"NeedTarget");return end
   if not ready(p,"Assassin_Execution",18) then return end
   local tr=target:FindFirstChild("HumanoidRootPart") :: BasePart?
   if tr then
    local behind=tr.Position-tr.CFrame.LookVector*3
    charRoot.CFrame=CFrame.lookAt(behind,tr.Position)
    hit(p,target,112,"Shadow")
    feedback:FireClient(p,"Ability","Execução Sombria")
   end
  end
 elseif move=="Summon" then
  if not allowed(p,{"Necromancer"}) then return end
  local list=summons[p.UserId] or {};summons[p.UserId]=list
  for i=#list,1,-1 do if not list[i].Parent then table.remove(list,i) end end
  if #list>=2 then feedback:FireClient(p,"SummonLimit");return end
  if not ready(p,"Summon",24) then return end
  if not makeMinion(p,#list+1) then return end
  feedback:FireClient(p,"Ability","Servo Espectral invocado")
 end
end)
Players.PlayerAdded:Connect(function(p)
 p.CharacterAdded:Connect(function()
  task.wait(0.8);refreshClassGear(p)
 end)
 p.CharacterRemoving:Connect(function()
  for _,m in ipairs(summons[p.UserId] or {}) do if m.Parent then m:Destroy() end end
  summons[p.UserId]={}
 end)
 p:GetAttributeChangedSignal("EclipseClass"):Connect(function() task.defer(refreshClassGear,p) end)
 p:GetAttributeChangedSignal("EclipseOwner"):Connect(function() task.defer(refreshClassGear,p) end)
 task.delay(1,refreshClassGear,p)
end)
for _,p in ipairs(Players:GetPlayers()) do task.defer(refreshClassGear,p) end
Players.PlayerRemoving:Connect(function(p)
 cooldowns[p.UserId]=nil
 for _,m in ipairs(summons[p.UserId] or {}) do if m.Parent then m:Destroy() end end
 summons[p.UserId]=nil
end)
