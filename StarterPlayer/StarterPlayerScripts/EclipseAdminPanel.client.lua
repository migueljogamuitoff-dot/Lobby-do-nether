--!strict
-- ECLIPSE | Mobile creator panel. Server remains the authority for every action.
local Players=game:GetService("Players")
local ReplicatedStorage=game:GetService("ReplicatedStorage")
local player=Players.LocalPlayer
if player.Name:lower()~="miguelff7_83738" then return end
local folder=ReplicatedStorage:WaitForChild("EclipseAdmin")
local action=folder:WaitForChild("Action") :: RemoteEvent
local feedback=folder:WaitForChild("Feedback") :: RemoteEvent
local openPanel=folder:WaitForChild("OpenPanel") :: RemoteEvent
local events=ReplicatedStorage:WaitForChild("EclipseEvents")
local gui=Instance.new("ScreenGui");gui.Name="EclipseCreatorPanel";gui.ResetOnSpawn=false;gui.DisplayOrder=70;gui.Parent=player:WaitForChild("PlayerGui")
local function corner(x:Instance,r:number)
    local c=Instance.new("UICorner");c.CornerRadius=UDim.new(0,r);c.Parent=x
end
local function button(parent:Instance,title:string,callback:()->(),height:number?)
    local b=Instance.new("TextButton");b.Size=UDim2.new(1,0,0,height or 40)
    b.BackgroundColor3=Color3.fromRGB(58,43,86);b.Text=title;b.TextColor3=Color3.fromRGB(248,243,255)
    b.Font=Enum.Font.GothamBold;b.TextSize=12;b.Parent=parent;corner(b,9);b.Activated:Connect(callback);return b
end
local function input(parent:Instance,placeholder:string,default:string?)
    local x=Instance.new("TextBox");x.Size=UDim2.new(1,0,0,38);x.BackgroundColor3=Color3.fromRGB(37,33,49)
    x.Text=default or "";x.PlaceholderText=placeholder;x.PlaceholderColor3=Color3.fromRGB(158,151,175)
    x.TextColor3=Color3.new(1,1,1);x.Font=Enum.Font.Gotham;x.TextSize=12;x.ClearTextOnFocus=false;x.Parent=parent;corner(x,8);return x
end
local panel=Instance.new("Frame");panel.Size=UDim2.new(0.9,0,0.82,0);panel.Position=UDim2.new(0.05,0,0.09,0)
panel.BackgroundColor3=Color3.fromRGB(20,17,32);panel.Visible=false;panel.Parent=gui;corner(panel,16)
local constraint=Instance.new("UISizeConstraint");constraint.MaxSize=Vector2.new(480,720);constraint.Parent=panel
local title=Instance.new("TextLabel");title.Size=UDim2.new(1,-58,0,38);title.Position=UDim2.fromOffset(14,8)
title.BackgroundTransparency=1;title.Text="ECLIPSE • PAINEL DO CRIADOR";title.TextColor3=Color3.fromRGB(255,225,154)
title.Font=Enum.Font.GothamBlack;title.TextSize=14;title.TextXAlignment=Enum.TextXAlignment.Left;title.Parent=panel
local close=button(panel,"FECHAR",function() panel.Visible=false end,34);close.Size=UDim2.fromOffset(74,32);close.Position=UDim2.new(1,-88,0,10)
local scroll=Instance.new("ScrollingFrame");scroll.Size=UDim2.new(1,-24,1,-62);scroll.Position=UDim2.fromOffset(12,50)
scroll.BackgroundColor3=Color3.fromRGB(29,25,43);scroll.ScrollBarThickness=4;scroll.AutomaticCanvasSize=Enum.AutomaticSize.Y
scroll.CanvasSize=UDim2.new();scroll.Parent=panel;corner(scroll,12)
local padding=Instance.new("UIPadding");padding.PaddingTop=UDim.new(0,10);padding.PaddingLeft=UDim.new(0,10);padding.PaddingRight=UDim.new(0,10);padding.PaddingBottom=UDim.new(0,10);padding.Parent=scroll
local layout=Instance.new("UIListLayout");layout.Padding=UDim.new(0,7);layout.Parent=scroll
local function heading(text:string)
    local x=Instance.new("TextLabel");x.Size=UDim2.new(1,0,0,26);x.BackgroundTransparency=1
    x.Text=text;x.TextColor3=Color3.fromRGB(207,174,255);x.Font=Enum.Font.GothamBlack;x.TextSize=12
    x.TextXAlignment=Enum.TextXAlignment.Left;x.Parent=scroll
end
heading("ENTREGAS • USE O NICK EXATO")
local target=input(scroll,"Jogador alvo")
local item=input(scroll,"ID do item (ex.: Kingsbane)")
local amount=input(scroll,"Quantidade / nível","1")
button(scroll,"ENTREGAR ITEM",function() action:FireServer("GiveItem",{Target=target.Text,Item=item.Text,Amount=amount.Text}) end)
button(scroll,"REMOVER ITEM DO JOGADOR",function() action:FireServer("RemoveItem",{Target=target.Text,Item=item.Text,Amount=amount.Text}) end)
button(scroll,"DAR OURO",function() action:FireServer("GiveGold",{Target=target.Text,Amount=amount.Text}) end)
button(scroll,"DEFINIR NÍVEL (1–2500)",function() action:FireServer("SetLevel",{Target=target.Text,Amount=amount.Text}) end)
heading("CLÃ • ADMINISTRAÇÃO")
local clanName=input(scroll,"ID do clã: None / Ashen / Moon / Rift")
button(scroll,"DEFINIR CLÃ DO JOGADOR",function() action:FireServer("SetClan",{Target=target.Text,Clan=clanName.Text}) end)
button(scroll,"DAR TODOS OS ITENS E MONTARIAS",function() action:FireServer("GrantAll",{Target=target.Text}) end)
heading("TAGS • ATRIBUIÇÃO MANUAL")
local tagName=input(scroll,"Tag: Criador de Conteúdo / Ajudante / Moderador / VIP / Lenda / Apoiador / Caçador de Chefes / Nenhuma")
button(scroll,"APLICAR TAG",function() action:FireServer("SetTag",{Target=target.Text,Tag=tagName.Text}) end)
heading("CAVALEIRO SEM CABEÇA • INVOCAÇÃO MANUAL")
local spawnLocations={
    {label="Na minha frente",id="Front"},
    {label="Lugar aleatório do mapa",id="Random"},
    {label="Cidadela das Brasas • Emberfall",id="Emberfall"},
    {label="Aurora Dourada • Luminara",id="Luminara"},
    {label="Fortaleza Sombria • Noxvale",id="Noxvale"},
    {label="Bosque-Coroa • Sylvaris",id="Sylvaris"},
    {label="Vila Cinzafria",id="Greywatch"},
    {label="Aldeia do Carvalho",id="Oakgrove"},
    {label="Vila do Lago",id="Lakefall"},
    {label="Porto das Cinzas",id="Ashport"},
}
local selectedSpawn=2
local chooseSpawn=button(scroll,"LOCAL: "..spawnLocations[selectedSpawn].label.."  ◀▶",function()
    selectedSpawn=selectedSpawn%#spawnLocations+1
    chooseSpawn.Text="LOCAL: "..spawnLocations[selectedSpawn].label.."  ◀▶"
end,44)
button(scroll,"INVOCAR CAVALEIRO SEM CABEÇA",function()
    action:FireServer("SpawnHeadlessRider",{Location=spawnLocations[selectedSpawn].id})
end,48)
heading("EVENTOS DO MUNDO")
local eventDuration=input(scroll,"Duração em segundos","900")
local list={
    {"Noite dos Mortos","NightOfDead"},{"Festival Cherry","CherryFestival"},{"Lua de Sangue","BloodMoon"},
    {"Chuva de Meteoros","MeteorShower"},{"Corrida do Ouro","GoldRush"},{"XP em Dobro","DoubleXP"},{"Invasão Dracônica","DragonInvasion"},{"Festival de Natal","ChristmasFestival"},
}
for _,entry in ipairs(list) do
    button(scroll,"INICIAR • "..entry[1],function()
        action:FireServer("EventStart",{Event=entry[2],Duration=eventDuration.Text})
    end)
end
button(scroll,"ENCERRAR EVENTO ATUAL",function() action:FireServer("EventStop",{}) end,44)
feedback.OnClientEvent:Connect(function(message)
    local toast=Instance.new("TextLabel");toast.Size=UDim2.new(0.84,0,0,44);toast.Position=UDim2.new(0.08,0,0.1,0)
    toast.BackgroundColor3=Color3.fromRGB(35,29,49);toast.Text=tostring(message);toast.TextWrapped=true
    toast.TextColor3=Color3.fromRGB(249,240,255);toast.Font=Enum.Font.GothamSemibold;toast.TextSize=12;toast.Parent=gui;corner(toast,10)
    task.delay(4,function() if toast.Parent then toast:Destroy() end end)
end)
openPanel.OnClientEvent:Connect(function() panel.Visible=not panel.Visible end)
