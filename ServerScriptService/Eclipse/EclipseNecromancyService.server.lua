--!strict
-- ECLIPSE | Necromancer souls, shadow extraction and permanent subject unlocks.
local Players=game:GetService("Players")
local ReplicatedStorage=game:GetService("ReplicatedStorage")
local DataStoreService=game:GetService("DataStoreService")
local Debris=game:GetService("Debris")
local Catalog=require(ReplicatedStorage:WaitForChild("Shared"):WaitForChild("EclipseCatalog"))
local store=DataStoreService:GetDataStore("EclipseNecromancy_v1")
local dataByUser:{[number]:any}={}
local loaded:{[number]:boolean}={}
local folder=ReplicatedStorage:FindFirstChild("EclipseNecromancy") or Instance.new("Folder")
folder.Name="EclipseNecromancy";folder.Parent=ReplicatedStorage
local function remote(name:string,className:string)
 local r=folder:FindFirstChild(name) or Instance.new(className);r.Name=name;r.Parent=folder;return r
end
local GetData=remote("GetData","RemoteFunction") :: RemoteFunction
local Action=remote("Action","RemoteEvent") :: RemoteEvent
local Feedback=remote("Feedback","RemoteEvent") :: RemoteEvent
local prices={AshWolf=0,HollowStalker=45,RuinKnight=120,Elf=250,AshenWarden=350,SnowGolem=400,DeathKnight=500,Krampus=600,Nutcracker=650,Dragon=700,Santa=800}
local names={AshWolf="Lobo das Cinzas",HollowStalker="Perseguidor Oco",RuinKnight="Cavaleiro da Ruína",Elf="Elfo de Noelheim",AshenWarden="Sentinela das Cinzas",SnowGolem="Guardião do Boneco de Neve",DeathKnight="Cavaleiro Sem Cabeça",Krampus="Krampus",Santa="Papai Noel",Nutcracker="General Quebra-Nozes",Dragon="Dragão Invasor"}
local function validClass(p:Player) return p:GetAttribute("EclipseClass")=="Necromancer" or p:GetAttribute("EclipseOwner")==true end
local function save(p:Player)
 local d=dataByUser[p.UserId];if not d then return end
 local ok,err=pcall(function() store:SetAsync("u_"..p.UserId,d) end)
 if not ok then warn("[ECLIPSE] Necromancy save failed: "..tostring(err)) end
end
local function publish(p:Player)
 local d=dataByUser[p.UserId];if not d then return end
 p:SetAttribute("EclipseSouls",d.Souls)
 p:SetAttribute("EclipseEquippedShadow",d.Equipped)
 d.ShadowLevels=d.ShadowLevels or {}
 p:SetAttribute("EclipseShadowLevel",math.clamp(tonumber(d.ShadowLevels[d.Equipped]) or 0,0,20))
 local tier=((d.Equipped=="AshenWarden" or d.Equipped=="SnowGolem" or d.Equipped=="DeathKnight" or d.Equipped=="Santa" or d.Equipped=="Krampus" or d.Equipped=="Nutcracker" or d.Equipped=="Dragon") and 5) or (d.Equipped=="RuinKnight" and 3) or (d.Equipped=="HollowStalker" and 2) or 1
 p:SetAttribute("EclipseShadowTier",tier)
 Feedback:FireClient(p,"Data",d)
end
local function ensure(p:Player)
 local d=dataByUser[p.UserId]
 if not d then d={Souls=0,Unlocked={AshWolf=true},Equipped="AshWolf"};dataByUser[p.UserId]=d end
 return d
end
local function addSouls(p:Player,amount:number)
 local d=ensure(p);d.Souls=math.clamp(d.Souls+math.max(0,math.floor(amount)),0,1000000000);publish(p);task.spawn(save,p)
end
local API={}
function API.AddSouls(p:Player,amount:number) if validClass(p) then addSouls(p,amount) end end
function API.OnMonsterDefeated(killer:Player,model:Model,profile:any,isBoss:boolean?)
 while killer.Parent and not loaded[killer.UserId] do task.wait() end
 if not killer.Parent or not validClass(killer) then return end
 local d=ensure(killer)
 local monsterId=tostring(model:GetAttribute("EclipseChristmasBossId") or model:GetAttribute("BossId") or model:GetAttribute("MonsterId") or model.Name)
 if monsterId=="AshenWarden" or monsterId=="DeathKnight" or monsterId=="Krampus" or monsterId=="Santa" or monsterId=="Dragon" then
  addSouls(killer,5)
 else
  local health=tonumber(profile and profile.Health) or 200
  addSouls(killer,math.clamp(math.floor(health/180)+1,1,8))
 end
 local root=model:FindFirstChild("HumanoidRootPart") :: BasePart?
 if not root then return end
 local chance=isBoss and 0.025 or math.clamp(0.18*(200/(200+(tonumber(profile and profile.Health) or 200))),0.025,0.15)
 local prompt=Instance.new("ProximityPrompt");prompt.Name="EclipseShadowExtraction";prompt.ActionText="Extrair sombra";prompt.ObjectText=(names[monsterId] or model.Name).." • "..math.floor(chance*100).."%";prompt.HoldDuration=1.4;prompt.MaxActivationDistance=11;prompt.RequiresLineOfSight=false;prompt.Parent=root
 prompt.Triggered:Connect(function(p)
  if p~=killer or not validClass(p) or not p.Parent then return end
  if prompt:GetAttribute("Used")==true then return end
  prompt:SetAttribute("Used",true);prompt.Enabled=false
  local current=ensure(p)
  if math.random()<chance then
   if not current.Unlocked[monsterId] then current.Unlocked[monsterId]=true;Feedback:FireClient(p,"Extracted",names[monsterId] or monsterId)
   else addSouls(p,math.max(3,math.floor((tonumber(profile and profile.Health) or 100)/100)));Feedback:FireClient(p,"Duplicate","Sombra repetida convertida em almas") end
  else Feedback:FireClient(p,"Failed","A sombra resistiu à extração") end
  publish(p);task.spawn(save,p)
 end)
 Debris:AddItem(prompt,4.5)
end
_G.EclipseNecromancyService=API
Players.PlayerAdded:Connect(function(p)
 local ok,saved=pcall(function() return store:GetAsync("u_"..p.UserId) end)
 local d={Souls=0,Unlocked={AshWolf=true},Equipped="AshWolf",ShadowLevels={}}
 if ok and typeof(saved)=="table" then
  d.Souls=math.clamp(math.floor(tonumber(saved.Souls) or 0),0,1000000000)
  if typeof(saved.Unlocked)=="table" then for id,v in pairs(saved.Unlocked) do if v==true and names[id] then d.Unlocked[id]=true end end end
  if typeof(saved.ShadowLevels)=="table" then for id,level in pairs(saved.ShadowLevels) do if names[id] then d.ShadowLevels[id]=math.clamp(math.floor(tonumber(level) or 0),0,20) end end end
  if typeof(saved.Equipped)=="string" and d.Unlocked[saved.Equipped] then d.Equipped=saved.Equipped end
 end
 dataByUser[p.UserId]=d;loaded[p.UserId]=true;publish(p)
end)
GetData.OnServerInvoke=function(p)
 while p.Parent and not loaded[p.UserId] do task.wait() end
 return ensure(p)
end
Action.OnServerEvent:Connect(function(p,action,id)
 if not validClass(p) or typeof(action)~="string" then return end
 local d=ensure(p)
 if action=="UnlockShadow" and typeof(id)=="string" and prices[id] then
  if d.Unlocked[id] then return end
  local cost=prices[id];if d.Souls<cost then Feedback:FireClient(p,"NeedSouls",cost-d.Souls);return end
  d.Souls-=cost;d.Unlocked[id]=true;Feedback:FireClient(p,"Unlocked",names[id] or id)
 elseif action=="EquipShadow" and typeof(id)=="string" and d.Unlocked[id] then
  d.Equipped=id
 elseif action=="UpgradeShadow" then
  local current=math.clamp(math.floor(tonumber(d.ShadowLevels[d.Equipped]) or 0),0,20)
  if current>=20 then Feedback:FireClient(p,"MaxShadow");return end
  local cost=30*(current+1)
  if d.Souls<cost then Feedback:FireClient(p,"NeedSouls",cost-d.Souls);return end
  d.Souls-=cost;d.ShadowLevels[d.Equipped]=current+1
  Feedback:FireClient(p,"ShadowUpgrade",d.Equipped,current+1)
 else return end
 publish(p);task.spawn(save,p)
end)
Players.PlayerRemoving:Connect(function(p) save(p);dataByUser[p.UserId]=nil;loaded[p.UserId]=nil end)
game:BindToClose(function() for _,p in ipairs(Players:GetPlayers()) do save(p) end end)
