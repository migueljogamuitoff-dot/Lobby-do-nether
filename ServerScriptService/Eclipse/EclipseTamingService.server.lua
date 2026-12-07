--!strict
-- ECLIPSE | Beast tamer: tame wildlife, follow owner, and assign tool-based work.
local Players=game:GetService("Players")
local ReplicatedStorage=game:GetService("ReplicatedStorage")
local DataStoreService=game:GetService("DataStoreService")
local Workspace=game:GetService("Workspace")
local Catalog=require(ReplicatedStorage:WaitForChild("Shared"):WaitForChild("EclipseCatalog"))
local store=DataStoreService:GetDataStore("EclipseTamedAnimals_v1")
local folder=ReplicatedStorage:FindFirstChild("EclipseTaming") or Instance.new("Folder");folder.Name="EclipseTaming";folder.Parent=ReplicatedStorage
local getPets=folder:FindFirstChild("GetPets") or Instance.new("RemoteFunction");getPets.Name="GetPets";getPets.Parent=folder
local action=folder:FindFirstChild("Action") or Instance.new("RemoteEvent");action.Name="Action";action.Parent=folder
local notice=folder:FindFirstChild("Notice") or Instance.new("RemoteEvent");notice.Name="Notice";notice.Parent=folder
local owned:{[number]:any}={}
getPets.OnServerInvoke=function(player:Player)
 local copy={}
 for i,pet in ipairs(owned[player.UserId] or {}) do copy[i]={Species=pet.Species,Task=pet.Task,Tool=pet.Tool} end
 return copy
end
local active:{[number]:Model}={}
local RunService=game:GetService("RunService")
local followers:{[number]:{Model}}={}
local function buildFollower(player:Player,pet:any,index:number)
 local model=Instance.new("Model");model.Name="Companion_"..index.."_"..pet.Species
 local body=Instance.new("Part");body.Name="Body";body.Shape=Enum.PartType.Ball;body.Size=Vector3.new(1.7,1.2,1.4);body.Anchored=true;body.CanCollide=false
 body.Material=Enum.Material.SmoothPlastic;body.Color=pet.Species=="Wolf" and Color3.fromRGB(94,103,117) or pet.Species=="Deer" and Color3.fromRGB(164,119,76) or pet.Species=="Boar" and Color3.fromRGB(111,76,60) or Color3.fromRGB(236,228,210);body.Parent=model
 local head=Instance.new("Part");head.Name="Head";head.Shape=Enum.PartType.Ball;head.Size=Vector3.new(0.85,0.8,0.8);head.Anchored=true;head.CanCollide=false;head.Color=body.Color;head.Position=body.Position+Vector3.new(0,0.25,-0.75);head.Parent=model
 local eye=Instance.new("Part");eye.Name="Eye";eye.Size=Vector3.new(0.12,0.12,0.08);eye.Anchored=true;eye.CanCollide=false;eye.Material=Enum.Material.Neon;eye.Color=Color3.fromRGB(235,213,255);eye.Parent=model
 model.PrimaryPart=body;model.Parent=Workspace
 return model
end
local function rebuildFollowers(player:Player)
 for _,m in ipairs(followers[player.UserId] or {}) do if m.Parent then m:Destroy() end end
 followers[player.UserId]={}
 for i,pet in ipairs(owned[player.UserId] or {}) do
  if i<=3 then table.insert(followers[player.UserId],buildFollower(player,pet,i)) end
 end
end
RunService.Heartbeat:Connect(function()
 for userId,models in pairs(followers) do
  local player=Players:GetPlayerByUserId(userId);local root=player and player.Character and player.Character:FindFirstChild("HumanoidRootPart")
  if root then
   for i,model in ipairs(models) do
    if model.Parent then
     local petData=(owned[userId] or {})[i]
     local offset=CFrame.new((i-2)*2.5,math.sin(os.clock()*2+i)*0.25,4+math.floor((i-1)/2)*1.8)
     local target=root.CFrame*offset
     model:PivotTo(model:GetPivot():Lerp(target,0.16))
    end
   end
  end
 end
end)
getPets.OnServerInvoke=function(player) local list=owned[player.UserId] or {};local copy={};for i,pet in ipairs(list) do copy[i]={Species=pet.Species,Task=pet.Task,Tool=pet.Tool} end;return copy end
local function api() return _G.EclipseProfileService end
local function save(p:Player) local data=owned[p.UserId];if data then pcall(function() store:SetAsync("u_"..p.UserId,data) end) end end
local function makeAnimal(species:string,pos:Vector3,index:number)
 local model=Instance.new("Model");model.Name=species.."Wild_"..index;model:SetAttribute("EclipseWildAnimal",true);model:SetAttribute("TameDifficulty",species=="Wolf" and 0.22 or species=="Deer" and 0.4 or species=="Boar" and 0.32 or 0.7)
 local body=Instance.new("Part");body.Name="HumanoidRootPart";body.Size=Vector3.new(2.2,1.4,3.2);body.Position=pos;body.Anchored=true;body.CanCollide=false;body.Color=species=="Wolf" and Color3.fromRGB(92,91,101) or species=="Deer" and Color3.fromRGB(143,105,70) or species=="Boar" and Color3.fromRGB(91,61,48) or Color3.fromRGB(225,220,205);body.Parent=model
 local head=Instance.new("Part");head.Name="Head";head.Size=Vector3.new(1.3,1.2,1.2);head.Position=pos+Vector3.new(0,0.35,-1.8);head.Anchored=true;head.CanCollide=false;head.Color=body.Color;head.Parent=model
 local hum=Instance.new("Humanoid");hum.MaxHealth=35;hum.Health=35;hum.DisplayDistanceType=Enum.HumanoidDisplayDistanceType.None;hum.Parent=model
 model.PrimaryPart=body;model.Parent=Workspace
 local prompt=Instance.new("ProximityPrompt");prompt.ActionText="Tentar domar";prompt.ObjectText=species;prompt.HoldDuration=1.2;prompt.MaxActivationDistance=10;prompt.RequiresLineOfSight=false;prompt.Parent=head
 prompt.Triggered:Connect(function(player)
  if player:GetAttribute("EclipseClass")~="BeastTamer" then notice:FireClient(player,"Somente a classe Domador pode domar animais.");return end
  local list=owned[player.UserId] or {};if #list>=3 then notice:FireClient(player,"Você já possui o limite de 3 animais.");return end
  local need=species=="Rabbit" and "Carrot" or "RawMeat"
  local service=api();if not service or service.GetItemAmount(player,need)<1 then notice:FireClient(player,"Precisa de "..need.." para atrair esse animal.");return end
  local distance=(player.Character and player.Character:FindFirstChild("HumanoidRootPart") and (player.Character.HumanoidRootPart.Position-body.Position).Magnitude) or 999
  if distance>14 then return end
  local difficulty=model:GetAttribute("TameDifficulty") or 0.5
  local chance=math.clamp(0.88-difficulty+(player:GetAttribute("EclipseIntelligence") or 0)*0.001,0.12,0.94)
  if not service.RemoveItem(player,need,1) then return end
  if math.random()>chance then notice:FireClient(player,"O animal resistiu! Tente novamente mais tarde.");return end
  table.insert(list,{Species=species,Task="Follow",Tool=""});owned[player.UserId]=list;save(player);rebuildFollowers(player)
  model:Destroy();notice:FireClient(player,"Você domou: "..species.."! Use o menu de Domador para escolher uma atividade.")
 end)
 return model
end
local world=Workspace:WaitForChild("EclipseGeneratedWorld",120)
if world then
 local base=Vector3.new(0,5,0);local spots={Vector3.new(-150,5,-140),Vector3.new(-175,5,-120),Vector3.new(155,5,-145),Vector3.new(180,5,-125),Vector3.new(-210,5,190),Vector3.new(210,5,190),Vector3.new(-240,5,-220),Vector3.new(240,5,-220)}
 for i,pos in ipairs(spots) do makeAnimal(({"Rabbit","Deer","Wolf","Boar"})[(i-1)%4+1],pos,i) end
end
action.OnServerEvent:Connect(function(player,mode,index,taskName,toolId)
 if player:GetAttribute("EclipseClass")~="BeastTamer" or mode~="Assign" then return end
 local list=owned[player.UserId] or {};index=math.floor(tonumber(index) or 0);local pet=list[index]
 if not pet then return end
 if taskName~="Follow" and taskName~="Hunt" and taskName~="Mine" and taskName~="Wood" then return end
 local required={Hunt="PetBow",Mine="PetPickaxe",Wood="PetAxe"}
 if required[taskName] then
  local service=api();if not service or service.GetItemAmount(player,required[taskName])<1 then notice:FireClient(player,"Você precisa ter "..required[taskName].." no inventário.");return end
  pet.Tool=required[taskName]
 end
 pet.Task=taskName;owned[player.UserId]=list;save(player);notice:FireClient(player,pet.Species.." agora está em: "..taskName)
end)
Players.PlayerAdded:Connect(function(p)
 local ok,data=pcall(function() return store:GetAsync("u_"..p.UserId) end);owned[p.UserId]=ok and typeof(data)=="table" and data or {}
 p.CharacterAdded:Connect(function() task.wait(1);rebuildFollowers(p) end)
 if p.Character then task.defer(rebuildFollowers,p) end
end)
Players.PlayerRemoving:Connect(function(p) save(p);for _,m in ipairs(followers[p.UserId] or {}) do if m.Parent then m:Destroy() end end;followers[p.UserId]=nil;owned[p.UserId]=nil end)
task.spawn(function()
 while true do
  task.wait(45)
  for _,p in ipairs(Players:GetPlayers()) do
   local list=owned[p.UserId] or {};local service=api()
   for _,pet in ipairs(list) do
    if service and pet.Task=="Mine" and pet.Tool=="PetPickaxe" then service.AddItem(p,"CopperOre",1)
    elseif service and pet.Task=="Wood" and pet.Tool=="PetAxe" then service.AddItem(p,"WoodLog",1)
    elseif service and pet.Task=="Hunt" and pet.Tool=="PetBow" then service.AddItem(p,"RawMeat",1) end
   end
   if #list>0 then notice:FireClient(p,"Seus animais concluíram o trabalho e trouxeram recursos.") end
   if service then save(p) end
  end
 end
end)
print("[ECLIPSE] Wildlife taming and companion professions enabled.")
