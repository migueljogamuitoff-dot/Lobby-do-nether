--!strict
-- ECLIPSE | Floating collectible companions. Pets follow and can be petted; they never fight.
local Players=game:GetService("Players")
local RunService=game:GetService("RunService")
local ReplicatedStorage=game:GetService("ReplicatedStorage")
local Catalog=require(ReplicatedStorage:WaitForChild("Shared"):WaitForChild("EclipseCatalog"))
local active:{[number]:Model}={}
local started={}
local function remove(player:Player)
 local pet=active[player.UserId];if pet then pet:Destroy();active[player.UserId]=nil end
end
local function spawn(player:Player)
 remove(player)
 local id=player:GetAttribute("EclipseEquippedPet")
 local def=typeof(id)=="string" and Catalog.Pets and Catalog.Pets[id]
 local char=player.Character;local root=char and char:FindFirstChild("HumanoidRootPart") :: BasePart?
 if not def or not root then return end
 local model=Instance.new("Model");model.Name="EclipsePet_"..id;model:SetAttribute("EclipsePet",true);model:SetAttribute("PetOwnerUserId",player.UserId)
 local body=Instance.new("Part");body.Name="HumanoidRootPart";body.Shape=Enum.PartType.Ball;body.Size=Vector3.new(1.35,1.35,1.35)
 local palette={AshWolfPet=Color3.fromRGB(132,139,145),HollowStalkerPet=Color3.fromRGB(83,75,132),RuinKnightPet=Color3.fromRGB(104,99,91),AshenWardenPet=Color3.fromRGB(179,105,58),DeathKnightPet=Color3.fromRGB(64,58,82),DragonPet=Color3.fromRGB(140,55,45),SnowGolemPet=Color3.fromRGB(178,225,244),KrampusPet=Color3.fromRGB(145,47,56),ToyGeneralPet=Color3.fromRGB(177,56,57),SantaPet=Color3.fromRGB(180,48,58)}
 body.Color=palette[id] or Color3.fromRGB(133,157,140)
 body.Material=Enum.Material.SmoothPlastic;body.Anchored=true;body.CanCollide=false;body.CanTouch=false;body.Parent=model
 local eyeColor=Color3.fromRGB(24,20,33)
 for side=-1,1,2 do
  local eye=Instance.new("Part");eye.Name="Eye";eye.Shape=Enum.PartType.Ball;eye.Size=Vector3.new(0.14,0.14,0.08);eye.Color=eyeColor;eye.Anchored=true;eye.CanCollide=false;eye.Parent=model
  eye.CFrame=body.CFrame*CFrame.new(side*0.25,0.16,-0.57)
 end
 local function ornament(name:string,size:Vector3,offset:Vector3,color:Color3,shape:Enum.PartType)
  local part=Instance.new("Part");part.Name=name;part.Size=size;part.Shape=shape;part.Color=color;part.Material=Enum.Material.SmoothPlastic;part.Anchored=true;part.CanCollide=false;part.CanTouch=false;part.Parent=model;part.CFrame=body.CFrame*CFrame.new(offset)
 end
 if id=="AshWolfPet" then
  ornament("EarL",Vector3.new(0.28,0.55,0.28),Vector3.new(-0.38,0.58,0),body.Color,Enum.PartType.Wedge)
  ornament("EarR",Vector3.new(0.28,0.55,0.28),Vector3.new(0.38,0.58,0),body.Color,Enum.PartType.Wedge)
 elseif id=="KrampusPet" then
  ornament("HornL",Vector3.new(0.25,0.72,0.25),Vector3.new(-0.43,0.58,0),Color3.fromRGB(225,192,143),Enum.PartType.Wedge)
  ornament("HornR",Vector3.new(0.25,0.72,0.25),Vector3.new(0.43,0.58,0),Color3.fromRGB(225,192,143),Enum.PartType.Wedge)
 elseif id=="SantaPet" then
  ornament("SantaHat",Vector3.new(0.82,0.28,0.82),Vector3.new(0,0.66,0),Color3.fromRGB(184,42,50),Enum.PartType.Cylinder)
  ornament("HatPom",Vector3.new(0.22,0.22,0.22),Vector3.new(0,0.91,0),Color3.fromRGB(255,245,230),Enum.PartType.Ball)
 elseif id=="DeathKnightPet" or id=="RuinKnightPet" then
  ornament("MiniCrown",Vector3.new(0.9,0.2,0.9),Vector3.new(0,0.63,0),Color3.fromRGB(197,169,112),Enum.PartType.Cylinder)
 elseif id=="SnowGolemPet" then
  ornament("SnowTop",Vector3.new(0.62,0.62,0.62),Vector3.new(0,0.78,0),Color3.fromRGB(221,244,255),Enum.PartType.Ball)
 end
 local nameTag=Instance.new("BillboardGui");nameTag.Name="PetName";nameTag.Size=UDim2.fromOffset(150,24);nameTag.StudsOffset=Vector3.new(0,1.1,0);nameTag.AlwaysOnTop=false;nameTag.MaxDistance=45;nameTag.Parent=body
 local nameLabel=Instance.new("TextLabel");nameLabel.Size=UDim2.fromScale(1,1);nameLabel.BackgroundTransparency=1;nameLabel.Text=def.Name;nameLabel.TextColor3=Color3.fromRGB(241,229,255);nameLabel.TextStrokeTransparency=0.35;nameLabel.Font=Enum.Font.GothamBold;nameLabel.TextSize=11;nameLabel.Parent=nameTag
 local glow=Instance.new("PointLight");glow.Color=body.Color;glow.Range=7;glow.Brightness=0.45;glow.Parent=body
 local prompt=Instance.new("ProximityPrompt");prompt.ActionText="Fazer carinho";prompt.ObjectText=def.Name;prompt.HoldDuration=0.5;prompt.MaxActivationDistance=8;prompt.RequiresLineOfSight=false;prompt.Parent=body
 prompt.Triggered:Connect(function(who)
  if who~=player then return end
  local old=model:FindFirstChild("PetAffection");if old then old:Destroy() end
  local bubble=Instance.new("BillboardGui");bubble.Name="PetAffection";bubble.Size=UDim2.fromOffset(130,34);bubble.StudsOffset=Vector3.new(0,1.4,0);bubble.AlwaysOnTop=false;bubble.Parent=body
  local label=Instance.new("TextLabel");label.Size=UDim2.fromScale(1,1);label.BackgroundTransparency=1;label.Text="♥ "..def.Name.." ♥";label.TextColor3=Color3.fromRGB(255,190,220);label.Font=Enum.Font.GothamBold;label.TextSize=13;label.Parent=bubble
  task.delay(1.8,function() if bubble.Parent then bubble:Destroy() end end)
 end)
 model.PrimaryPart=body;model.Parent=workspace;active[player.UserId]=model
end
local accumulator=0
RunService.Heartbeat:Connect(function(dt)
 accumulator+=dt;if accumulator<0.05 then return end;accumulator=0
 local now=os.clock()
 for userId,pet in pairs(active) do
  local player=Players:GetPlayerByUserId(userId);local char=player and player.Character
  local root=char and char:FindFirstChild("HumanoidRootPart") :: BasePart?
  if not player or not pet.Parent or not root then
   if pet.Parent then pet:Destroy() end;active[userId]=nil
  else
   local bob=math.sin(now*2.6+userId%7)*0.28
   local pos=root.Position+root.CFrame.RightVector*2.3+root.CFrame.LookVector*1.6+Vector3.new(0,1.7+bob,0)
   pet:PivotTo(CFrame.lookAt(pos,pos+root.CFrame.LookVector))
  end
 end
end)
local function bind(player:Player)
 if started[player.UserId] then return end;started[player.UserId]=true
 player.CharacterAdded:Connect(function() task.wait(0.6);spawn(player) end)
 player:GetAttributeChangedSignal("EclipseEquippedPet"):Connect(function() spawn(player) end)
 if player.Character then task.delay(0.7,function() spawn(player) end) end
end
Players.PlayerAdded:Connect(bind)
Players.PlayerRemoving:Connect(function(player) remove(player);started[player.UserId]=nil end)
for _,player in ipairs(Players:GetPlayers()) do bind(player) end
