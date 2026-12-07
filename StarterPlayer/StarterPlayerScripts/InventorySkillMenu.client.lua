--!strict
-- ECLIPSE | Inventory + skill constellation interface.
local Players=game:GetService("Players")
local ReplicatedStorage=game:GetService("ReplicatedStorage")
local player=Players.LocalPlayer
local folder=ReplicatedStorage:WaitForChild("EclipseRPG")
local getProfile=folder:WaitForChild("GetProfile") :: RemoteFunction
local changed=folder:WaitForChild("ProfileChanged") :: RemoteEvent
local action=folder:WaitForChild("ProfileAction") :: RemoteEvent
local Catalog=require(ReplicatedStorage:WaitForChild("Shared"):WaitForChild("EclipseCatalog"))
local profile=getProfile:InvokeServer()
local activeTab="INVENTÁRIO"
local chosenSlot=1

local gui=Instance.new("ScreenGui");gui.Name="EclipseInventory";gui.ResetOnSpawn=false;gui.DisplayOrder=28;gui.Parent=player:WaitForChild("PlayerGui")
local function corner(i:Instance,r:number) local c=Instance.new("UICorner");c.CornerRadius=UDim.new(0,r);c.Parent=i end
local function label(parent:Instance,text:string,size:UDim2,pos:UDim2,font:number)
    local l=Instance.new("TextLabel");l.Size=size;l.Position=pos;l.BackgroundTransparency=1;l.Text=text
    l.TextColor3=Color3.fromRGB(243,237,255);l.TextSize=font;l.Font=Enum.Font.GothamSemibold;l.TextXAlignment=Enum.TextXAlignment.Left;l.Parent=parent;return l
end
local open=Instance.new("TextButton");open.Size=UDim2.fromOffset(92,42);open.Position=UDim2.new(0,14,1,-64)
open.BackgroundColor3=Color3.fromRGB(42,31,62);open.Text="BOLSA";open.TextColor3=Color3.new(1,1,1);open.TextSize=13;open.Font=Enum.Font.GothamBold;open.Parent=gui;corner(open,11)
local panel=Instance.new("Frame");panel.Size=UDim2.new(0.92,0,0.76,0);panel.Position=UDim2.new(0.04,0,0.12,0)
panel.BackgroundColor3=Color3.fromRGB(18,16,28);panel.Visible=false;panel.Parent=gui;corner(panel,17)
local constraint=Instance.new("UISizeConstraint");constraint.MaxSize=Vector2.new(560,650);constraint.Parent=panel
local header=label(panel,"ECLIPSE  /  AVENTUREIRO",UDim2.new(1,-30,0,30),UDim2.fromOffset(15,10),18)
local close=Instance.new("TextButton");close.Size=UDim2.fromOffset(38,34);close.Position=UDim2.new(1,-50,0,8);close.Text="×";close.TextSize=24;close.TextColor3=Color3.new(1,1,1);close.BackgroundColor3=Color3.fromRGB(65,45,78);close.Parent=panel;corner(close,8)
local tabs=Instance.new("Frame");tabs.Size=UDim2.new(1,-30,0,40);tabs.Position=UDim2.fromOffset(15,48);tabs.BackgroundTransparency=1;tabs.Parent=panel
local tabLayout=Instance.new("UIListLayout");tabLayout.FillDirection=Enum.FillDirection.Horizontal;tabLayout.Padding=UDim.new(0,8);tabLayout.Parent=tabs
local content=Instance.new("ScrollingFrame");content.Size=UDim2.new(1,-30,1,-150);content.Position=UDim2.fromOffset(15,100);content.BackgroundColor3=Color3.fromRGB(27,24,41);content.ScrollBarThickness=4;content.CanvasSize=UDim2.new();content.Parent=panel;corner(content,12)
local contentLayout=Instance.new("UIListLayout");contentLayout.Padding=UDim.new(0,7);contentLayout.Parent=content
contentLayout:GetPropertyChangedSignal("AbsoluteContentSize"):Connect(function() content.CanvasSize=UDim2.fromOffset(0,contentLayout.AbsoluteContentSize.Y+12) end)
local function clear() for _,child in ipairs(content:GetChildren()) do if child~=contentLayout then child:Destroy() end end end
local function row(titleText:string,description:string,buttonText:string,callback:()->(),color:Color3?)
    local frame=Instance.new("Frame");frame.Size=UDim2.new(1,-12,0,74);frame.BackgroundColor3=Color3.fromRGB(39,34,55);frame.Parent=content;corner(frame,9)
    label(frame,titleText,UDim2.new(0.64,0,0,24),UDim2.fromOffset(10,6),13)
    local desc=label(frame,description,UDim2.new(0.64,0,0,32),UDim2.fromOffset(10,32),10);desc.TextColor3=Color3.fromRGB(180,171,201);desc.TextWrapped=true
    local b=Instance.new("TextButton");b.Size=UDim2.new(0.28,0,0,38);b.Position=UDim2.new(0.69,0,0.5,-19);b.BackgroundColor3=color or Color3.fromRGB(91,64,135);b.Text=buttonText;b.TextColor3=Color3.new(1,1,1);b.TextSize=11;b.Font=Enum.Font.GothamBold;b.Parent=frame;corner(b,8);b.Activated:Connect(callback)
end
local function renderInventory()
    clear()
    label(content,"NÍVEL "..profile.Level.."   •   XP "..profile.XP.."   •   PONTOS "..profile.SkillPoints,UDim2.new(1,-20,0,28),UDim2.fromOffset(10,6),12)
    for _,entry in ipairs(profile.Inventory or {}) do
        local item=Catalog.Items[entry.Id] or Catalog.Weapons[entry.Id]
        if item and entry.Amount>0 then
            local rarity=item.Rarity or "Common"
            local actionText=(item.Type=="Weapon" or Catalog.Weapons[entry.Id]~=nil) and "EQUIPAR" or "USAR"
            if item.Type=="Material" then actionText="MATERIAL" end
            if actionText=="EQUIPAR" then
                row(item.Name,rarity.."  •  Quantidade: "..entry.Amount,actionText,function() action:FireServer("EquipWeapon",entry.Id) end)
            elseif item.Type=="Consumable" then
                row(item.Name,item.Description or rarity.."  •  x"..entry.Amount,"USAR",function() action:FireServer("UsePotion",entry.Id) end)
            elseif item.Type=="Cosmetic" then
                row(item.Name,item.Description or rarity,"EQUIPAR",function() action:FireServer("EquipCosmetic",entry.Id) end)
            elseif item.Type=="Pet" then
                row(item.Name,item.Description or rarity,"EQUIPAR",function() action:FireServer("EquipPet",entry.Id) end)
            else
                row(item.Name,rarity.."  •  x"..entry.Amount,"DETALHES",function() end)
            end
        end
    end
end
local function renderSkills()
    clear()
    label(content,"ESCOLHA UM ESPAÇO DE HABILIDADE",UDim2.new(1,-20,0,25),UDim2.fromOffset(10,6),12)
    for slot=1,3 do
        row("ESPAÇO "..slot,profile.EquippedSkills and tostring(profile.EquippedSkills[slot] or "Vazio") or "Vazio",slot==chosenSlot and "SELECIONADO" or "ESCOLHER",function() chosenSlot=slot;renderSkills() end)
    end
    for treeId,tree in pairs(Catalog.SkillTrees) do
        label(content,tree.Name,UDim2.new(1,-20,0,26),UDim2.fromOffset(10,4),14)
        for nodeId,node in pairs(tree.Nodes) do
            local unlocked=profile.UnlockedSkills and profile.UnlockedSkills[nodeId]==true
            local prereq=true
            for _,requirement in ipairs(node.Prerequisites) do if not profile.UnlockedSkills[requirement] then prereq=false end end
            local canUnlock=not unlocked and prereq and profile.Level>=node.Level and profile.SkillPoints>=node.Cost
            local buttonText
            if unlocked then
                buttonText=node.SkillId and "EQUIPAR" or "PASSIVA ATIVA"
            else
                buttonText=canUnlock and ("DESBLOQUEAR • "..node.Cost) or ("NÍVEL "..node.Level)
            end
            row(node.Name,node.Description.."  •  "..node.Cost.." ponto(s)",buttonText,function()
                if unlocked and node.SkillId then action:FireServer("EquipSkill",{SkillId=node.SkillId,Slot=chosenSlot})
                elseif canUnlock then action:FireServer("UnlockSkill",treeId..":"..nodeId) end
            end)
        end
    end
end
local function setTab(tab:string)
    activeTab=tab
    if tab=="INVENTÁRIO" then renderInventory() else renderSkills() end
end
for _,tab in ipairs({"INVENTÁRIO","HABILIDADES"}) do
    local b=Instance.new("TextButton");b.Size=UDim2.new(0.48,0,1,0);b.BackgroundColor3=Color3.fromRGB(71,52,101);b.Text=tab;b.TextColor3=Color3.new(1,1,1);b.Font=Enum.Font.GothamBold;b.TextSize=12;b.Parent=tabs;corner(b,8);b.Activated:Connect(function() setTab(tab) end)
end
open.Activated:Connect(function() panel.Visible=not panel.Visible;if panel.Visible then setTab(activeTab) end end)
close.Activated:Connect(function() panel.Visible=false end)
changed.OnClientEvent:Connect(function(updated) profile=updated;if panel.Visible then setTab(activeTab) end end)
setTab("INVENTÁRIO")
