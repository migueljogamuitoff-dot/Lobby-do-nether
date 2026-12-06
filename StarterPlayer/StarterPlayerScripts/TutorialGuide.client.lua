--!strict
-- ECLIPSE | First-session onboarding. Ends after the first mentor quest is completed.
local Players=game:GetService("Players")
local ReplicatedStorage=game:GetService("ReplicatedStorage")
local player=Players.LocalPlayer
local folder=ReplicatedStorage:WaitForChild("EclipseAdventure")
local getData=folder:WaitForChild("GetData") :: RemoteFunction
local changed=folder:WaitForChild("Changed") :: RemoteEvent
local data=getData:InvokeServer()
if data.CompletedQuests and data.CompletedQuests.Tutorial_01 then return end

local gui=Instance.new("ScreenGui");gui.Name="EclipseTutorialGuide";gui.ResetOnSpawn=false;gui.DisplayOrder=60;gui.Parent=player:WaitForChild("PlayerGui")
local panel=Instance.new("Frame");panel.Size=UDim2.new(0.86,0,0,210);panel.Position=UDim2.new(0.07,0,0.14,0)
panel.BackgroundColor3=Color3.fromRGB(20,17,31);panel.BackgroundTransparency=0.03;panel.Parent=gui
local c=Instance.new("UICorner");c.CornerRadius=UDim.new(0,16);c.Parent=panel
local title=Instance.new("TextLabel");title.Size=UDim2.new(1,-28,0,34);title.Position=UDim2.fromOffset(14,12)
title.BackgroundTransparency=1;title.Text="DESPERTAR DO AVENTUREIRO";title.TextColor3=Color3.fromRGB(244,218,179)
title.Font=Enum.Font.GothamBlack;title.TextSize=16;title.TextXAlignment=Enum.TextXAlignment.Left;title.Parent=panel
local body=Instance.new("TextLabel");body.Size=UDim2.new(1,-28,0,92);body.Position=UDim2.fromOffset(14,54)
body.BackgroundTransparency=1;body.TextColor3=Color3.fromRGB(232,224,245);body.TextWrapped=true;body.TextYAlignment=Enum.TextYAlignment.Top
body.Font=Enum.Font.Gotham;body.TextSize=13;body.TextXAlignment=Enum.TextXAlignment.Left;body.Parent=panel
local next=Instance.new("TextButton");next.Size=UDim2.new(0.42,0,0,38);next.Position=UDim2.new(0.54,0,1,-50)
next.BackgroundColor3=Color3.fromRGB(93,61,143);next.Text="PRÓXIMO";next.TextColor3=Color3.new(1,1,1);next.Font=Enum.Font.GothamBold;next.TextSize=12;next.Parent=panel
local nc=Instance.new("UICorner");nc.CornerRadius=UDim.new(0,9);nc.Parent=next
local skip=Instance.new("TextButton");skip.Size=UDim2.new(0.42,0,0,38);skip.Position=UDim2.new(0.04,0,1,-50)
skip.BackgroundColor3=Color3.fromRGB(49,43,61);skip.Text="FECHAR";skip.TextColor3=Color3.fromRGB(216,207,232);skip.Font=Enum.Font.GothamBold;skip.TextSize=12;skip.Parent=panel
local sc=Instance.new("UICorner");sc.CornerRadius=UDim.new(0,9);sc.Parent=skip
local steps={
    {"MOVIMENTO","Use o direcional do celular para andar. Arraste o lado direito da tela para girar a câmera. Toque em CORRER para gastar fôlego e ganhar velocidade."},
    {"COMBATE","ATQ faz combos; FORTE quebra a guarda; ESQ esquiva. Segure DEF para reduzir dano. H1, H2 e H3 ativam habilidades equipadas."},
    {"EQUIPAMENTO","Abra BOLSA para ver itens e armas. Abra JORNADA para atributos, armaduras, raças, clãs, missões e montarias."},
    {"SUA PRIMEIRA MISSÃO","Encontre Rowan, o Mentor, em Greywatch. Aproxime-se e toque no botão de interação. Ele vai ensinar a sobreviver no Vale das Cinzas."},
}
local index=1
local function render()
    title.Text=steps[index][1]
    body.Text=steps[index][2]
    next.Text=index==#steps and "ENTENDI" or "PRÓXIMO"
end
next.Activated:Connect(function()
    index+=1
    if index>#steps then gui:Destroy() else render() end
end)
skip.Activated:Connect(function() gui:Destroy() end)
changed.OnClientEvent:Connect(function(updated)
    data=updated
    if data.CompletedQuests and data.CompletedQuests.Tutorial_01 then gui:Destroy() end
end)
render()
