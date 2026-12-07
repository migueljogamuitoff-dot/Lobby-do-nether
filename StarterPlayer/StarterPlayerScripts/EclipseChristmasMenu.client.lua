--!strict
-- ECLIPSE | Christmas season menu: daily calendar, gingerbread shop and event crafting.
local Players=game:GetService("Players")
local ReplicatedStorage=game:GetService("ReplicatedStorage")
local player=Players.LocalPlayer
local folder=ReplicatedStorage:WaitForChild("EclipseChristmas",60)
if not folder then return end
local getStatus=folder:WaitForChild("GetStatus") :: RemoteFunction
local action=folder:WaitForChild("Action") :: RemoteEvent
local openMenu=folder:WaitForChild("OpenMenu") :: RemoteEvent
local notice=folder:WaitForChild("Notice") :: RemoteEvent
local state=folder:WaitForChild("State") :: RemoteEvent
local status:any={}
local tab="CALENDÁRIO"
local gui=Instance.new("ScreenGui");gui.Name="EclipseChristmasMenu";gui.ResetOnSpawn=false;gui.DisplayOrder=83;gui.Parent=player:WaitForChild("PlayerGui")
local function corner(x:Instance,r:number)
    local c=Instance.new("UICorner");c.CornerRadius=UDim.new(0,r);c.Parent=x
end
local open=Instance.new("TextButton");open.Name="ChristmasOpen";open.Size=UDim2.fromOffset(88,46)
open.Position=UDim2.new(0,12,0.35,0);open.BackgroundColor3=Color3.fromRGB(143,39,55)
open.Text="🎄 NATAL";open.TextColor3=Color3.fromRGB(255,239,209);open.Font=Enum.Font.GothamBlack
open.TextSize=11;open.Parent=gui;corner(open,12)
local panel=Instance.new("Frame");panel.Name="ChristmasPanel";panel.Size=UDim2.new(0.95,0,0.86,0)
panel.Position=UDim2.new(0.025,0,0.07,0);panel.BackgroundColor3=Color3.fromRGB(20,30,39)
panel.Visible=false;panel.Parent=gui;corner(panel,16)
local constraint=Instance.new("UISizeConstraint");constraint.MaxSize=Vector2.new(650,800);constraint.Parent=panel
local title=Instance.new("TextLabel");title.Size=UDim2.new(1,-60,0,38);title.Position=UDim2.fromOffset(14,8)
title.BackgroundTransparency=1;title.Text="❄ ECLIPSE • TEMPORADA DE NATAL ❄"
title.TextColor3=Color3.fromRGB(255,223,163);title.Font=Enum.Font.GothamBlack
title.TextSize=13;title.TextXAlignment=Enum.TextXAlignment.Left;title.Parent=panel
local close=Instance.new("TextButton");close.Size=UDim2.fromOffset(36,32);close.Position=UDim2.new(1,-46,0,8)
close.BackgroundColor3=Color3.fromRGB(93,39,51);close.Text="×";close.TextColor3=Color3.new(1,1,1)
close.Font=Enum.Font.GothamBlack;close.TextSize=20;close.Parent=panel;corner(close,8)
local tabs=Instance.new("Frame");tabs.Size=UDim2.new(1,-22,0,40);tabs.Position=UDim2.fromOffset(11,50)
tabs.BackgroundTransparency=1;tabs.Parent=panel
local tabsLayout=Instance.new("UIListLayout");tabsLayout.FillDirection=Enum.FillDirection.Horizontal
tabsLayout.Padding=UDim.new(0,6);tabsLayout.Parent=tabs
local content=Instance.new("ScrollingFrame");content.Size=UDim2.new(1,-22,1,-102)
content.Position=UDim2.fromOffset(11,95);content.BackgroundColor3=Color3.fromRGB(29,44,54)
content.ScrollBarThickness=4;content.AutomaticCanvasSize=Enum.AutomaticSize.Y
content.CanvasSize=UDim2.new();content.Parent=panel;corner(content,12)
local pad=Instance.new("UIPadding");pad.PaddingTop=UDim.new(0,9);pad.PaddingBottom=UDim.new(0,12)
pad.PaddingLeft=UDim.new(0,9);pad.PaddingRight=UDim.new(0,9);pad.Parent=content
local layout=Instance.new("UIListLayout");layout.Padding=UDim.new(0,7);layout.Parent=content
local function refresh()
    local ok,result=pcall(function() return getStatus:InvokeServer() end)
    if ok and typeof(result)=="table" then status=result end
end
local function clear()
    for _,child in ipairs(content:GetChildren()) do if child~=pad and child~=layout then child:Destroy() end end
end
local function heading(message:string)
    local label=Instance.new("TextLabel");label.Size=UDim2.new(1,0,0,27);label.BackgroundTransparency=1
    label.Text=message;label.TextColor3=Color3.fromRGB(255,216,158);label.Font=Enum.Font.GothamBlack
    label.TextSize=12;label.TextXAlignment=Enum.TextXAlignment.Left;label.Parent=content
end
local function paragraph(message:string,height:number?)
    local label=Instance.new("TextLabel");label.Size=UDim2.new(1,0,0,height or 42)
    label.BackgroundColor3=Color3.fromRGB(42,60,69);label.Text=message;label.TextColor3=Color3.fromRGB(237,242,245)
    label.TextWrapped=true;label.TextXAlignment=Enum.TextXAlignment.Left;label.TextYAlignment=Enum.TextYAlignment.Center
    label.Font=Enum.Font.Gotham;label.TextSize=11;label.Parent=content;corner(label,8)
end
local function button(message:string,callback:()->(),disabled:boolean?)
    local b=Instance.new("TextButton");b.Size=UDim2.new(1,0,0,39)
    b.BackgroundColor3=disabled and Color3.fromRGB(57,65,68) or Color3.fromRGB(153,48,60)
    b.Text=message;b.TextColor3=disabled and Color3.fromRGB(162,173,177) or Color3.fromRGB(255,245,225)
    b.Font=Enum.Font.GothamBold;b.TextSize=11;b.Parent=content;b.Active=not disabled
    corner(b,9);if not disabled then b.Activated:Connect(callback) end;return b
end
local function costText(costs:any)
    local parts={}
    for id,amount in pairs(costs or {}) do table.insert(parts,tostring(amount).."x "..id) end
    table.sort(parts)
    return table.concat(parts," • ")
end
local renderCalendar,renderShop,renderForge
local function afterAction()
    task.delay(0.45,function()
        refresh()
        if panel.Visible then
            local wanted=tab
            if wanted=="CALENDÁRIO" then renderCalendar()
            elseif wanted=="LOJA" then renderShop()
            else renderForge() end
        end
    end)
end
renderCalendar=function()
    clear()
    local day=tonumber(status.Day) or 0
    heading("DIÁRIO DE NATAL • DIA "..day.." DE 25")
    paragraph("Ganhe um presente por dia real até 25 de dezembro. As recompensas não precisam ser obtidas em sequência; cada dia libera o presente correspondente.",54)
    paragraph("Suas moedas: "..tostring(status.Gingerbread or 0).." biscoitos • "..tostring(status.SnowflakeCoin or 0)..
        " flocos • "..tostring(status.CandyCane or 0).." bengalas doces",48)
    local eventTime=tonumber(status.NextEventAt) or 0
    local minutes=math.max(0,math.floor((eventTime-os.time())/60))
    paragraph("Próxima aparição dos chefes: aproximadamente "..minutes.." min • O festival acontece a cada 3 horas.",42)
    heading("25 PRESENTES")
    for i,reward in ipairs(status.Rewards or {}) do
        local stateText=i<day and "DIA ENCERRADO" or i==day and (status.ClaimedToday and "RESGATADO" or "PRESENTE DE HOJE") or "BLOQUEADO"
        local bonus=reward.BonusItem and (" + "..reward.BonusAmount.."x "..reward.BonusItem) or ""
        paragraph("DIA "..i.." • "..reward.Title.."\n"..tostring(reward.Amount).."x "..reward.Item..bonus.."\n"..stateText,54)
    end
    button(status.ClaimedToday and "PRESENTE DE HOJE JÁ RESGATADO" or ("RESGATAR PRESENTE DO DIA "..day),function()
        action:FireServer("ClaimDaily");afterAction()
    end,not status.Active or day<1 or day>25 or status.ClaimedToday)
end
function renderShop()
    clear()
    heading("LOJA DO POLO NORTE")
    paragraph("Gengibre é a moeda mais comum. Flocos são mais difíceis de conseguir e bengalas doces são a moeda mais rara.",45)
    paragraph("Biscoitos: "..tostring(status.Gingerbread or 0).." • Flocos: "..tostring(status.SnowflakeCoin or 0)..
        " • Bengalas: "..tostring(status.CandyCane or 0),40)
    for id,item in pairs(status.Shop or {}) do
        paragraph(item.Name.."\n"..item.Description.."\nPreço: "..costText(item.Costs),64)
        button("COMPRAR • "..item.Name,function() action:FireServer("Buy",id);afterAction() end,not status.Active)
    end
end
function renderForge()
    clear()
    heading("OFICINA DOS ELFOS")
    paragraph("Os quatro chefes deixam materiais exclusivos. Traga os materiais até Mestre Elo para transformar as lembranças das batalhas em equipamentos.",52)
    for id,recipe in pairs(status.Recipes or {}) do
        paragraph(recipe.Name.."\n"..recipe.Description.."\nMateriais: "..costText(recipe.Costs),64)
        button("FORJAR • "..recipe.Name,function() action:FireServer("Craft",id);afterAction() end,not status.Active)
    end
end
local function render()
    refresh()
    if tab=="CALENDÁRIO" then renderCalendar()
    elseif tab=="LOJA" then renderShop()
    else renderForge() end
end
local function selectTab(name:string)
    tab=name;render()
end
for _,name in ipairs({"CALENDÁRIO","LOJA","FORJA"}) do
    local b=Instance.new("TextButton");b.Size=UDim2.new(1/3,-5,1,0)
    b.BackgroundColor3=Color3.fromRGB(51,93,76);b.Text=name
    b.TextColor3=Color3.fromRGB(245,248,235);b.Font=Enum.Font.GothamBlack;b.TextSize=10;b.Parent=tabs
    corner(b,8);b.Activated:Connect(function() selectTab(name) end)
end
local function show(which:string?)
    panel.Visible=true
    tab=which=="Shop" and "LOJA" or which=="Smith" and "FORJA" or "CALENDÁRIO"
    render()
end
open.Activated:Connect(function()
    if panel.Visible then panel.Visible=false else show("Calendar") end
end)
close.Activated:Connect(function() panel.Visible=false end)
openMenu.OnClientEvent:Connect(show)
notice.OnClientEvent:Connect(function(message)
    local toast=Instance.new("TextLabel");toast.Size=UDim2.new(0.9,0,0,48);toast.Position=UDim2.new(0.05,0,0.11,0)
    toast.BackgroundColor3=Color3.fromRGB(31,67,54);toast.Text=tostring(message)
    toast.TextWrapped=true;toast.TextColor3=Color3.fromRGB(255,236,193)
    toast.Font=Enum.Font.GothamBold;toast.TextSize=11;toast.Parent=gui;corner(toast,10)
    task.delay(4.5,function() if toast.Parent then toast:Destroy() end end)
end)
state.OnClientEvent:Connect(function(newState)
    if typeof(newState)=="table" then
        status.EventActive=newState.Active;status.NextEventAt=newState.NextEventAt
        if panel.Visible then render() end
    end
end)
if status.Active then open.Visible=true end
task.spawn(function()
    while gui.Parent do
        refresh()
        open.Visible=status.Active==true or status.EventActive==true
        if panel.Visible then
            local was=tab;render()
        end
        task.wait(60)
    end
end)
