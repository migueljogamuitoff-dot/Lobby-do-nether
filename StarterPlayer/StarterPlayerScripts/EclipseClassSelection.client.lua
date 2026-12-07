--!strict
-- ECLIPSE | First-login selection for all ten permanent classes.
local Players=game:GetService("Players")
local ReplicatedStorage=game:GetService("ReplicatedStorage")
local player=Players.LocalPlayer
local adventure=ReplicatedStorage:WaitForChild("EclipseAdventure")
local get=adventure:WaitForChild("GetData") :: RemoteFunction
local action=adventure:WaitForChild("Action") :: RemoteEvent
local classes={
 {Id="Warrior",Name="Guerreiro",Desc="Combate corpo a corpo e dano consistente."},
 {Id="Archer",Name="Arqueiro",Desc="Ataques à distância e precisão."},
 {Id="Tank",Name="Tanque",Desc="Defesa elevada e proteção do grupo."},
 {Id="Mage",Name="Mago",Desc="Magia ofensiva e controle."},
 {Id="Necromancer",Name="Necromante",Desc="Invocações e domínio das sombras."},
 {Id="Assassin",Name="Assassino",Desc="Mobilidade, furtividade e dano explosivo."},
 {Id="Medic",Name="Médico",Desc="Cura aliados e concede bônus de combate."},
 {Id="Miner",Name="Minerador",Desc="Coleta minério com eficiência superior."},
 {Id="BeastTamer",Name="Domador",Desc="Domestica animais e os envia para trabalhar."},
 {Id="Smith",Name="Ferreiro",Desc="Especialista em armas pesadas e forja."},
}
local function check()
 local ok,data=pcall(function() return get:InvokeServer() end)
 if not ok or typeof(data)~="table" or data.Class~="" or player.Name=="miguelff7_83738" then return end
 local gui=Instance.new("ScreenGui");gui.Name="EclipseClassSelection";gui.ResetOnSpawn=false;gui.DisplayOrder=60;gui.Parent=player:WaitForChild("PlayerGui")
 local panel=Instance.new("Frame");panel.Size=UDim2.new(0.92,0,0.82,0);panel.Position=UDim2.new(0.04,0,0.09,0);panel.BackgroundColor3=Color3.fromRGB(17,14,28);panel.Parent=gui
 local corner=Instance.new("UICorner");corner.CornerRadius=UDim.new(0,16);corner.Parent=panel
 local title=Instance.new("TextLabel");title.Size=UDim2.new(1,-20,0,48);title.Position=UDim2.fromOffset(10,5);title.BackgroundTransparency=1;title.Text="ESCOLHA SUA CLASSE";title.TextColor3=Color3.fromRGB(236,210,255);title.Font=Enum.Font.GothamBlack;title.TextSize=19;title.Parent=panel
 local subtitle=Instance.new("TextLabel");subtitle.Size=UDim2.new(1,-20,0,30);subtitle.Position=UDim2.fromOffset(10,47);subtitle.BackgroundTransparency=1;subtitle.Text="A escolha é permanente. Seu equipamento inicial acompanha a classe.";subtitle.TextColor3=Color3.fromRGB(192,181,207);subtitle.TextWrapped=true;subtitle.Font=Enum.Font.Gotham;subtitle.TextSize=10;subtitle.Parent=panel
 local scroll=Instance.new("ScrollingFrame");scroll.Size=UDim2.new(1,-20,1,-90);scroll.Position=UDim2.fromOffset(10,82);scroll.BackgroundTransparency=1;scroll.ScrollBarThickness=4;scroll.Parent=panel
 local layout=Instance.new("UIListLayout");layout.Padding=UDim.new(0,6);layout.Parent=scroll
 for _,entry in ipairs(classes) do
  local button=Instance.new("TextButton");button.Size=UDim2.new(1,-6,0,62);button.BackgroundColor3=Color3.fromRGB(45,36,61);button.Text="";button.Parent=scroll
  local round=Instance.new("UICorner");round.CornerRadius=UDim.new(0,9);round.Parent=button
  local name=Instance.new("TextLabel");name.Size=UDim2.new(1,-14,0,25);name.Position=UDim2.fromOffset(8,4);name.BackgroundTransparency=1;name.Text=entry.Name;name.TextColor3=Color3.fromRGB(255,232,194);name.Font=Enum.Font.GothamBold;name.TextSize=13;name.TextXAlignment=Enum.TextXAlignment.Left;name.Parent=button
  local desc=Instance.new("TextLabel");desc.Size=UDim2.new(1,-14,0,25);desc.Position=UDim2.fromOffset(8,30);desc.BackgroundTransparency=1;desc.Text=entry.Desc;desc.TextColor3=Color3.fromRGB(202,192,216);desc.Font=Enum.Font.Gotham;desc.TextSize=10;desc.TextXAlignment=Enum.TextXAlignment.Left;desc.Parent=button
  button.Activated:Connect(function() action:FireServer("ChooseClass",entry.Id);task.wait(0.5);local latest=get:InvokeServer();if latest and latest.Class==entry.Id then gui:Destroy() end end)
 end
 task.defer(function() task.wait();scroll.CanvasSize=UDim2.fromOffset(0,layout.AbsoluteContentSize.Y+8) end)
end
task.wait(2);check()
