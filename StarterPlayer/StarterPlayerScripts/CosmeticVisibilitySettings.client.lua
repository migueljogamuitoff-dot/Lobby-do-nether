--!strict
-- ECLIPSE | Local-only cosmetic visibility settings.
local Players=game:GetService("Players")
local ReplicatedStorage=game:GetService("ReplicatedStorage")
local player=Players.LocalPlayer
local remotes=ReplicatedStorage:WaitForChild("EclipseRemotes")
local getSettings=remotes:WaitForChild("GetSettings") :: RemoteFunction
local updateSettings=remotes:WaitForChild("UpdateSettings") :: RemoteEvent
local settings=getSettings:InvokeServer()
local gui=Instance.new("ScreenGui");gui.Name="EclipseCosmeticSettings";gui.ResetOnSpawn=false;gui.DisplayOrder=25;gui.Parent=player:WaitForChild("PlayerGui")
local function corner(x:Instance) local c=Instance.new("UICorner");c.CornerRadius=UDim.new(0,9);c.Parent=x end
local open=Instance.new("TextButton");open.Size=UDim2.fromOffset(100,38);open.Position=UDim2.new(0,14,1,-158);open.Text="VISUAL";open.Font=Enum.Font.GothamBold;open.TextSize=12;open.TextColor3=Color3.new(1,1,1);open.BackgroundColor3=Color3.fromRGB(42,37,58);open.Parent=gui;corner(open)
local panel=Instance.new("Frame");panel.Size=UDim2.fromOffset(270,148);panel.Position=UDim2.new(0,14,1,-316);panel.BackgroundColor3=Color3.fromRGB(18,16,29);panel.Visible=false;panel.Parent=gui;corner(panel)
local title=Instance.new("TextLabel");title.Size=UDim2.new(1,-16,0,28);title.Position=UDim2.fromOffset(8,7);title.BackgroundTransparency=1;title.Text="COSMÉTICOS • VISIBILIDADE";title.TextColor3=Color3.fromRGB(235,218,255);title.Font=Enum.Font.GothamBlack;title.TextSize=12;title.Parent=panel
local function applyArmorVisibility()
 for _,p in ipairs(Players:GetPlayers()) do
  local char=p.Character
  local armor=char and char:FindFirstChild("EclipseArmorVisuals")
  if armor then
   local hide=(p==player and settings.HideOwnArmor==true) or (p~=player and settings.HideOtherArmor==true)
   for _,part in ipairs(armor:GetDescendants()) do if part:IsA("BasePart") then part.LocalTransparencyModifier=hide and 1 or 0 end end
  end
 end
end
local function makeToggle(y:number,labelText:string,key:string)
 local b=Instance.new("TextButton");b.Size=UDim2.new(1,-16,0,42);b.Position=UDim2.fromOffset(8,y);b.BackgroundColor3=Color3.fromRGB(49,41,68);b.TextColor3=Color3.new(1,1,1);b.Font=Enum.Font.GothamSemibold;b.TextSize=11;b.Parent=panel;corner(b)
 local function refresh() b.Text=labelText..(settings[key] and "  •  LIGADO" or "  •  DESLIGADO");b.BackgroundColor3=settings[key] and Color3.fromRGB(84,57,111) or Color3.fromRGB(49,41,68) end
 b.Activated:Connect(function()
  settings[key]=not settings[key];refresh();updateSettings:FireServer(settings);applyArmorVisibility()
 end)
 refresh()
end
makeToggle(40,"Esconder minha armadura","HideOwnArmor")
makeToggle(88,"Esconder armadura dos outros","HideOtherArmor")
open.Activated:Connect(function() panel.Visible=not panel.Visible end)
local function bindCharacter(char:Model)
 char.DescendantAdded:Connect(function(d)
  if d.Name=="EclipseArmorVisuals" then task.defer(applyArmorVisibility) end
 end)
 task.defer(applyArmorVisibility)
end
for _,p in ipairs(Players:GetPlayers()) do
 if p.Character then bindCharacter(p.Character) end
 p.CharacterAdded:Connect(bindCharacter)
end
Players.PlayerAdded:Connect(function(p) p.CharacterAdded:Connect(bindCharacter) end)
Players.PlayerRemoving:Connect(function() task.defer(applyArmorVisibility) end)
