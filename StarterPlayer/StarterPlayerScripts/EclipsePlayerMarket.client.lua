--!strict
-- ECLIPSE | Mobile player market interface.
local Players=game:GetService("Players")
local ReplicatedStorage=game:GetService("ReplicatedStorage")
local player=Players.LocalPlayer
local folder=ReplicatedStorage:WaitForChild("EclipseMarket")
local get=folder:WaitForChild("GetListings") :: RemoteFunction
local action=folder:WaitForChild("Action") :: RemoteEvent
local notice=folder:WaitForChild("Notice") :: RemoteEvent
local profile=ReplicatedStorage:WaitForChild("EclipseRPG"):WaitForChild("GetProfile") :: RemoteFunction
local gui=Instance.new("ScreenGui");gui.Name="EclipsePlayerMarketUI";gui.ResetOnSpawn=false;gui.DisplayOrder=42;gui.Parent=player:WaitForChild("PlayerGui")
local open=Instance.new("TextButton");open.Size=UDim2.fromOffset(1,1);open.Visible=false;open.Parent=gui
local panel=Instance.new("Frame");panel.Size=UDim2.new(0.92,0,0.78,0);panel.Position=UDim2.new(0.04,0,0.11,0);panel.BackgroundColor3=Color3.fromRGB(19,16,31);panel.Visible=false;panel.Parent=gui
local corner=Instance.new("UICorner");corner.CornerRadius=UDim.new(0,15);corner.Parent=panel
local title=Instance.new("TextLabel");title.Size=UDim2.new(1,-55,0,36);title.Position=UDim2.fromOffset(12,6);title.BackgroundTransparency=1;title.Text="MERCADO DOS AVENTUREIROS";title.TextColor3=Color3.fromRGB(246,224,255);title.Font=Enum.Font.GothamBlack;title.TextSize=14;title.Parent=panel
local close=Instance.new("TextButton");close.Size=UDim2.fromOffset(38,32);close.Position=UDim2.new(1,-46,0,7);close.Text="×";close.TextSize=22;close.Parent=panel
local list=Instance.new("ScrollingFrame");list.Size=UDim2.new(1,-20,0.53,0);list.Position=UDim2.fromOffset(10,48);list.BackgroundColor3=Color3.fromRGB(31,27,44);list.ScrollBarThickness=4;list.Parent=panel
local layout=Instance.new("UIListLayout");layout.Padding=UDim.new(0,5);layout.Parent=list
local item=Instance.new("TextBox");item.Size=UDim2.new(0.46,0,0,34);item.Position=UDim2.new(0,10,0.61,0);item.PlaceholderText="ID do item";item.Text="";item.Parent=panel
local amount=Instance.new("TextBox");amount.Size=UDim2.new(0.2,0,0,34);amount.Position=UDim2.new(0.5,0,0.61,0);amount.PlaceholderText="Qtd";amount.Text="1";amount.Parent=panel
local price=Instance.new("TextBox");price.Size=UDim2.new(0.25,0,0,34);price.Position=UDim2.new(0.72,0,0.61,0);price.PlaceholderText="Preço";price.Text="100";price.Parent=panel
local create=Instance.new("TextButton");create.Size=UDim2.new(1,-20,0,38);create.Position=UDim2.new(0,10,0.7,0);create.Text="CRIAR MINHA BARRACA / ANÚNCIO";create.Parent=panel
local refresh=Instance.new("TextButton");refresh.Size=UDim2.new(1,-20,0,32);refresh.Position=UDim2.new(0,10,0.83,0);refresh.Text="ATUALIZAR MERCADO";refresh.Parent=panel
local function style(b:TextButton) b.BackgroundColor3=Color3.fromRGB(83,57,112);b.TextColor3=Color3.new(1,1,1);b.Font=Enum.Font.GothamBold;b.TextSize=11;local c=Instance.new("UICorner");c.CornerRadius=UDim.new(0,7);c.Parent=b end
for _,b in ipairs({close,create,refresh}) do style(b) end
local function render()
 for _,v in ipairs(list:GetChildren()) do if v:IsA("Frame") then v:Destroy() end end
 local ok,entries=pcall(function() return get:InvokeServer() end);if not ok or typeof(entries)~="table" then return end
 for _,entry in ipairs(entries) do
  local row=Instance.new("Frame");row.Size=UDim2.new(1,-8,0,52);row.BackgroundColor3=Color3.fromRGB(48,39,61);row.Parent=list
  local label=Instance.new("TextLabel");label.Size=UDim2.new(0.67,0,1,0);label.BackgroundTransparency=1;label.Text=entry.Amount.."x "..entry.ItemId.." • "..entry.Seller.." • "..entry.Price.." ouro";label.TextColor3=Color3.new(1,1,1);label.TextSize=10;label.TextWrapped=true;label.Parent=row
  local buy=Instance.new("TextButton");buy.Size=UDim2.new(0.28,0,0.75,0);buy.Position=UDim2.new(0.7,0,0.12,0);buy.Text="COMPRAR";buy.Parent=row;style(buy);buy.Activated:Connect(function() action:FireServer("Buy",{Id=entry.Id});task.wait(0.4);render() end)
 end
 list.CanvasSize=UDim2.fromOffset(0,layout.AbsoluteContentSize.Y+8)
end
local function show()
 panel.Visible=true;render()
end
close.Activated:Connect(function() panel.Visible=false end)
create.Activated:Connect(function()
 action:FireServer("Create",{ItemId=item.Text,Amount=amount.Text,Price=price.Text});task.wait(0.4);render()
end)
refresh.Activated:Connect(render)
notice.OnClientEvent:Connect(function(message)
 if string.find(tostring(message),"Mercado aberto") then show() end
 local toast=Instance.new("TextLabel");toast.Size=UDim2.new(0.8,0,0,42);toast.Position=UDim2.new(0.1,0,0.08,0);toast.BackgroundColor3=Color3.fromRGB(36,28,49);toast.Text=tostring(message);toast.TextColor3=Color3.new(1,1,1);toast.TextWrapped=true;toast.Parent=gui;task.delay(3,function() if toast.Parent then toast:Destroy() end end)
end)
