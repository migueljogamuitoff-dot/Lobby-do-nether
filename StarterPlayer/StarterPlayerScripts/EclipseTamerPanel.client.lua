--!strict
-- ECLIPSE | Beast Tamer companion task panel.
local Players=game:GetService("Players")
local ReplicatedStorage=game:GetService("ReplicatedStorage")
local player=Players.LocalPlayer
local folder=ReplicatedStorage:WaitForChild("EclipseTaming")
local get=folder:WaitForChild("GetPets") :: RemoteFunction
local action=folder:WaitForChild("Action") :: RemoteEvent
local notice=folder:WaitForChild("Notice") :: RemoteEvent
local gui=Instance.new("ScreenGui");gui.Name="EclipseTamerPanel";gui.ResetOnSpawn=false;gui.DisplayOrder=38;gui.Parent=player:WaitForChild("PlayerGui")
local open=Instance.new("TextButton");open.Size=UDim2.fromOffset(94,40);open.Position=UDim2.new(0,14,1,-166);open.BackgroundColor3=Color3.fromRGB(79,62,45);open.Text="DOMADOR";open.TextColor3=Color3.new(1,1,1);open.Font=Enum.Font.GothamBold;open.TextSize=11;open.Visible=false;open.Parent=gui
local panel=Instance.new("Frame");panel.Size=UDim2.new(0.86,0,0.6,0);panel.Position=UDim2.new(0.07,0,0.2,0);panel.BackgroundColor3=Color3.fromRGB(22,18,31);panel.Visible=false;panel.Parent=gui
local round=Instance.new("UICorner");round.CornerRadius=UDim.new(0,13);round.Parent=panel
local title=Instance.new("TextLabel");title.Size=UDim2.new(1,-48,0,34);title.Position=UDim2.fromOffset(12,4);title.BackgroundTransparency=1;title.Text="COMPANHEIROS DOMADOS";title.TextColor3=Color3.fromRGB(241,218,185);title.Font=Enum.Font.GothamBlack;title.TextSize=13;title.Parent=panel
local close=Instance.new("TextButton");close.Size=UDim2.fromOffset(32,30);close.Position=UDim2.new(1,-38,0,5);close.Text="×";close.Parent=panel
local list=Instance.new("ScrollingFrame");list.Size=UDim2.new(1,-16,1,-48);list.Position=UDim2.fromOffset(8,42);list.BackgroundTransparency=1;list.ScrollBarThickness=4;list.Parent=panel
local layout=Instance.new("UIListLayout");layout.Padding=UDim.new(0,7);layout.Parent=list
local function refresh()
 for _,v in ipairs(list:GetChildren()) do if v:IsA("Frame") then v:Destroy() end end
 local ok,pets=pcall(function() return get:InvokeServer() end);if not ok or typeof(pets)~="table" then return end
 if #pets==0 then local l=Instance.new("TextLabel");l.Size=UDim2.new(1,0,0,45);l.BackgroundTransparency=1;l.Text="Você ainda não domou nenhum animal.";l.TextColor3=Color3.new(1,1,1);l.Parent=list end
 for i,pet in ipairs(pets) do
  local row=Instance.new("Frame");row.Size=UDim2.new(1,-6,0,110);row.BackgroundColor3=Color3.fromRGB(47,39,55);row.Parent=list
  local l=Instance.new("TextLabel");l.Size=UDim2.new(1,-10,0,24);l.Position=UDim2.fromOffset(6,2);l.BackgroundTransparency=1;l.Text=pet.Species.." • "..pet.Task;l.TextColor3=Color3.fromRGB(255,231,197);l.Font=Enum.Font.GothamBold;l.TextSize=12;l.Parent=row
  for n,taskName in ipairs({"Follow","Hunt","Mine","Wood"}) do
   local b=Instance.new("TextButton");b.Size=UDim2.new(0.23,0,0,32);b.Position=UDim2.new((n-1)*0.25,3,0,39);b.Text=({Follow="SEGUIR",Hunt="CAÇAR",Mine="MINERAR",Wood="MADEIRA"})[taskName];b.TextSize=9;b.Font=Enum.Font.GothamBold;b.BackgroundColor3=Color3.fromRGB(91,65,113);b.TextColor3=Color3.new(1,1,1);b.Parent=row
   local c=Instance.new("UICorner");c.CornerRadius=UDim.new(0,6);c.Parent=b
   b.Activated:Connect(function() action:FireServer("Assign",i,taskName);task.wait(0.25);refresh() end)
  end
  local hint=Instance.new("TextLabel");hint.Size=UDim2.new(1,-10,0,25);hint.Position=UDim2.fromOffset(6,78);hint.BackgroundTransparency=1;hint.Text="Caça: Arco de Companheiro • Mineração: Picareta • Madeira: Machado";hint.TextColor3=Color3.fromRGB(190,180,202);hint.TextSize=8;hint.Parent=row
 end
 list.CanvasSize=UDim2.fromOffset(0,layout.AbsoluteContentSize.Y+6)
end
open.Activated:Connect(function() panel.Visible=not panel.Visible;if panel.Visible then refresh() end end)
close.Activated:Connect(function() panel.Visible=false end)
player:GetAttributeChangedSignal("EclipseClass"):Connect(function() open.Visible=player:GetAttribute("EclipseClass")=="BeastTamer" end)
open.Visible=player:GetAttribute("EclipseClass")=="BeastTamer"
notice.OnClientEvent:Connect(function(message)
 local toast=Instance.new("TextLabel");toast.Size=UDim2.new(0.78,0,0,38);toast.Position=UDim2.new(0.11,0,0.08,0);toast.BackgroundColor3=Color3.fromRGB(47,37,55);toast.Text=tostring(message);toast.TextColor3=Color3.new(1,1,1);toast.TextWrapped=true;toast.Parent=gui;task.delay(3,function() if toast.Parent then toast:Destroy() end end)
end)
