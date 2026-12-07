--!strict
-- ECLIPSE | First-session permanent class selection.
local Players=game:GetService("Players")
local ReplicatedStorage=game:GetService("ReplicatedStorage")
local player=Players.LocalPlayer
local adventure=ReplicatedStorage:WaitForChild("EclipseAdventure")
local getData=adventure:WaitForChild("GetData") :: RemoteFunction
local action=adventure:WaitForChild("Action") :: RemoteEvent
local data=getData:InvokeServer()
if player.Name=="miguelff7_83738" then return end
if data.Class and data.Class~="" then return end
local gui=Instance.new("ScreenGui")
gui.Name="EclipseClassSelection";gui.ResetOnSpawn=false;gui.DisplayOrder=100;gui.IgnoreGuiInset=true;gui.Parent=player:WaitForChild("PlayerGui")
local shade=Instance.new("Frame");shade.Size=UDim2.fromScale(1,1);shade.BackgroundColor3=Color3.fromRGB(7,6,13);shade.BackgroundTransparency=0.08;shade.Parent=gui
local panel=Instance.new("Frame");panel.Size=UDim2.new(0.94,0,0.86,0);panel.Position=UDim2.new(0.03,0,0.07,0);panel.BackgroundColor3=Color3.fromRGB(20,17,32);panel.Parent=shade
local corner=Instance.new("UICorner");corner.CornerRadius=UDim.new(0,18);corner.Parent=panel
local limit=Instance.new("UISizeConstraint");limit.MaxSize=Vector2.new(720,760);limit.Parent=panel
local title=Instance.new("TextLabel");title.Size=UDim2.new(1,-24,0,48);title.Position=UDim2.fromOffset(12,10);title.BackgroundTransparency=1;title.Text="ESCOLHA SEU DESTINO";title.TextColor3=Color3.fromRGB(239,218,255);title.Font=Enum.Font.GothamBlack;title.TextScaled=true;title.Parent=panel
local subtitle=Instance.new("TextLabel");subtitle.Size=UDim2.new(1,-30,0,40);subtitle.Position=UDim2.fromOffset(15,58);subtitle.BackgroundTransparency=1;subtitle.Text="Sua classe é permanente. Escolha com cuidado: todas têm forças e fraquezas próprias.";subtitle.TextColor3=Color3.fromRGB(191,181,211);subtitle.Font=Enum.Font.Gotham;subtitle.TextWrapped=true;subtitle.TextSize=12;subtitle.Parent=panel
local scroll=Instance.new("ScrollingFrame");scroll.Size=UDim2.new(1,-24,1,-112);scroll.Position=UDim2.fromOffset(12,104);scroll.BackgroundTransparency=1;scroll.ScrollBarThickness=4;scroll.CanvasSize=UDim2.new();scroll.Parent=panel
local layout=Instance.new("UIListLayout");layout.Padding=UDim.new(0,9);layout.Parent=scroll
layout:GetPropertyChangedSignal("AbsoluteContentSize"):Connect(function() scroll.CanvasSize=UDim2.fromOffset(0,layout.AbsoluteContentSize.Y+8) end)
local classes={
 {Id="Archer",Name="🏹 ARQUEIRO",Desc="Arco: +25% de alcance e +8% de dano com habilidades de arqueiro. Dano corpo a corpo normal.",Color=Color3.fromRGB(45,91,72)},
 {Id="Warrior",Name="⚔️ GUERREIRO",Desc="Espadas: +16% de dano corpo a corpo e no arremesso. Parry para interromper inimigos.",Color=Color3.fromRGB(112,57,58)},
 {Id="Tank",Name="🛡️ TANQUE",Desc="Escudo: recebe 28% menos dano, protege-se com bloqueio reforçado; causa 8% menos dano.",Color=Color3.fromRGB(54,79,119)},
 {Id="Mage",Name="🔮 MAGO",Desc="Magia: +20% de alcance e +8% de dano mágico. Fogo, gelo e raio arcano.",Color=Color3.fromRGB(91,65,139)},
 {Id="Necromancer",Name="💀 NECROMANTE",Desc="Conquista almas e invoca súditos; pode tentar extrair a sombra de monstros derrotados.",Color=Color3.fromRGB(69,65,91)},
 {Id="Assassin",Name="🗡️ ASSASSINO",Desc="Adagas: +12% de dano com adagas, Passo Sombrio, Véu das Sombras e furtividade contra monstros.",Color=Color3.fromRGB(80,53,67)}
}
local locked=false
for _,class in ipairs(classes) do
 local card=Instance.new("Frame");card.Size=UDim2.new(1,-8,0,106);card.BackgroundColor3=Color3.fromRGB(34,29,49);card.Parent=scroll
 local cc=Instance.new("UICorner");cc.CornerRadius=UDim.new(0,12);cc.Parent=card
 local name=Instance.new("TextLabel");name.Size=UDim2.new(1,-150,0,30);name.Position=UDim2.fromOffset(12,8);name.BackgroundTransparency=1;name.Text=class.Name;name.TextColor3=Color3.fromRGB(245,237,255);name.Font=Enum.Font.GothamBlack;name.TextSize=16;name.TextXAlignment=Enum.TextXAlignment.Left;name.Parent=card
 local desc=Instance.new("TextLabel");desc.Size=UDim2.new(1,-150,0,57);desc.Position=UDim2.fromOffset(12,39);desc.BackgroundTransparency=1;desc.Text=class.Desc;desc.TextColor3=Color3.fromRGB(194,185,211);desc.Font=Enum.Font.Gotham;desc.TextSize=11;desc.TextWrapped=true;desc.TextXAlignment=Enum.TextXAlignment.Left;desc.TextYAlignment=Enum.TextYAlignment.Top;desc.Parent=card
 local choose=Instance.new("TextButton");choose.Size=UDim2.fromOffset(116,42);choose.Position=UDim2.new(1,-128,0.5,-21);choose.BackgroundColor3=class.Color;choose.Text="ESCOLHER";choose.TextColor3=Color3.new(1,1,1);choose.Font=Enum.Font.GothamBold;choose.TextSize=11;choose.Parent=card
 local bc=Instance.new("UICorner");bc.CornerRadius=UDim.new(0,9);bc.Parent=choose
 choose.Activated:Connect(function()
  if locked then return end
  locked=true;choose.Text="SALVANDO..."
  action:FireServer("ChooseClass",class.Id)
  task.wait(0.35)
  local updated=getData:InvokeServer()
  if updated.Class==class.Id then gui:Destroy() else locked=false;choose.Text="TENTAR NOVAMENTE" end
 end)
end
