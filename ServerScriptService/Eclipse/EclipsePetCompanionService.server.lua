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
 body.Color=def.Tier>=5 and Color3.fromRGB(177,123,230) or def.Tier>=3 and Color3.fromRGB(112,177,210) or Color3.fromRGB(133,157,140)
 body.Material=Enum.Material.SmoothPlastic;body.Anchored=true;body.CanCollide=false;body.CanTouch=false;body.Parent=model
 local eyeColor=Color3.fromRGB(24,20,33)
 for side=-1,1,2 do
  local eye=Instance.new("Part");eye.Name="Eye";eye.Shape=Enum.PartType.Ball;eye.Size=Vector3.new(0.14,0.14,0.08);eye.Color=eyeColor;eye.Anchored=true;eye.CanCollide=false;eye.Parent=model
  eye.CFrame=body.CFrame*CFrame.new(side*0.25,0.16,-0.57)
 end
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
