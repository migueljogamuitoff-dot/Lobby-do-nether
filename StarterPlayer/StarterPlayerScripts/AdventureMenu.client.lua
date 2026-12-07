--!strict
-- ECLIPSE | Adventure journal: race/clan, armor/status, quests, mounts, gliders and shops.
local Players=game:GetService("Players")
local ReplicatedStorage=game:GetService("ReplicatedStorage")
local player=Players.LocalPlayer
local Catalog=require(ReplicatedStorage:WaitForChild("Shared"):WaitForChild("EclipseCatalog"))
local adventure=ReplicatedStorage:WaitForChild("EclipseAdventure")
local getData=adventure:WaitForChild("GetData") :: RemoteFunction
local changed=adventure:WaitForChild("Changed") :: RemoteEvent
local action=adventure:WaitForChild("Action") :: RemoteEvent
local mountsRemote=adventure:WaitForChild("MountAction") :: RemoteEvent
local shopOpen=adventure:WaitForChild("ShopOpen") :: RemoteEvent
local shopBuy=adventure:WaitForChild("ShopBuy") :: RemoteEvent
local notice=adventure:WaitForChild("QuestNotice") :: RemoteEvent
local profileFolder=ReplicatedStorage:WaitForChild("EclipseRPG")
local getProfile=profileFolder:WaitForChild("GetProfile") :: RemoteFunction
local profileChanged=profileFolder:WaitForChild("ProfileChanged") :: RemoteEvent
local data=getData:InvokeServer()
local profile=getProfile:InvokeServer()
local activeTab="PERSONAGEM"
local currentShop:string?
local gliding=false
local traversalState=adventure:WaitForChild("TraversalState") :: RemoteEvent

local gui=Instance.new("ScreenGui");gui.Name="EclipseAdventureMenu";gui.ResetOnSpawn=false;gui.DisplayOrder=27;gui.Parent=player:WaitForChild("PlayerGui")
local function corner(i:Instance,r:number) local c=Instance.new("UICorner");c.CornerRadius=UDim.new(0,r);c.Parent=i end
local function label(parent:Instance,text:string,size:UDim2,pos:UDim2,font:number,color:Color3?)
    local l=Instance.new("TextLabel");l.Size=size;l.Position=pos;l.BackgroundTransparency=1;l.Text=text
    l.TextColor3=color or Color3.fromRGB(243,237,255);l.TextSize=font;l.Font=Enum.Font.GothamSemibold
    l.TextXAlignment=Enum.TextXAlignment.Left;l.TextYAlignment=Enum.TextYAlignment.Center;l.TextWrapped=true;l.Parent=parent;return l
end
local open=Instance.new("TextButton");open.Size=UDim2.fromOffset(104,42);open.Position=UDim2.new(0,14,1,-116)
open.BackgroundColor3=Color3.fromRGB(47,34,69);open.Text="JORNADA";open.TextColor3=Color3.new(1,1,1);open.TextSize=12;open.Font=Enum.Font.GothamBold;open.Parent=gui;corner(open,11)
local panel=Instance.new("Frame");panel.Size=UDim2.new(0.92,0,0.78,0);panel.Position=UDim2.new(0.04,0,0.11,0)
panel.BackgroundColor3=Color3.fromRGB(18,16,29);panel.Visible=false;panel.Parent=gui;corner(panel,17)
local constraint=Instance.new("UISizeConstraint");constraint.MaxSize=Vector2.new(560,680);constraint.Parent=panel
label(panel,"ECLIPSE  /  JORNADA",UDim2.new(1,-70,0,32),UDim2.fromOffset(16,8),18)
local close=Instance.new("TextButton");close.Size=UDim2.fromOffset(40,34);close.Position=UDim2.new(1,-52,0,7);close.Text="×";close.TextSize=24;close.TextColor3=Color3.new(1,1,1);close.BackgroundColor3=Color3.fromRGB(68,46,80);close.Parent=panel;corner(close,8)
local tabs=Instance.new("Frame");tabs.Size=UDim2.new(1,-28,0,38);tabs.Position=UDim2.fromOffset(14,47);tabs.BackgroundTransparency=1;tabs.Parent=panel
local tabLayout=Instance.new("UIListLayout");tabLayout.FillDirection=Enum.FillDirection.Horizontal;tabLayout.Padding=UDim.new(0,5);tabLayout.Parent=tabs
local content=Instance.new("ScrollingFrame");content.Size=UDim2.new(1,-28,1,-102);content.Position=UDim2.fromOffset(14,94)
content.BackgroundColor3=Color3.fromRGB(27,24,41);content.ScrollBarThickness=4;content.CanvasSize=UDim2.new();content.Parent=panel;corner(content,12)
local padding=Instance.new("UIPadding");padding.PaddingTop=UDim.new(0,9);padding.PaddingLeft=UDim.new(0,8);padding.PaddingRight=UDim.new(0,8);padding.Parent=content
local list=Instance.new("UIListLayout");list.Padding=UDim.new(0,7);list.Parent=content
list:GetPropertyChangedSignal("AbsoluteContentSize"):Connect(function() content.CanvasSize=UDim2.fromOffset(0,list.AbsoluteContentSize.Y+18) end)
local function clear()
    for _,child in ipairs(content:GetChildren()) do if child~=list and child~=padding then child:Destroy() end end
end
local function heading(text:string)
    local l=label(content,text,UDim2.new(1,-8,0,28),UDim2.new(),14,Color3.fromRGB(203,173,255));l.LayoutOrder=#content:GetChildren()
end
local function row(name:string,desc:string,buttonText:string,callback:()->(),color:Color3?)
    local frame=Instance.new("Frame");frame.Size=UDim2.new(1,-8,0,67);frame.BackgroundColor3=Color3.fromRGB(40,35,56);frame.Parent=content;corner(frame,9)
    label(frame,name,UDim2.new(0.62,0,0,23),UDim2.fromOffset(10,5),12)
    label(frame,desc,UDim2.new(0.62,0,0,30),UDim2.fromOffset(10,30),10,Color3.fromRGB(181,172,204))
    local b=Instance.new("TextButton");b.Size=UDim2.new(0.31,0,0,38);b.Position=UDim2.new(0.66,0,0.5,-19)
    b.BackgroundColor3=color or Color3.fromRGB(91,63,137);b.Text=buttonText;b.TextColor3=Color3.new(1,1,1);b.TextSize=10;b.Font=Enum.Font.GothamBold;b.Parent=frame;corner(b,8)
    b.Activated:Connect(callback)
end
local render
local function renderCharacter()
    clear()
    heading("STATUS DO AVENTUREIRO")
    local classNames={Archer="Arqueiro",Warrior="Guerreiro",Tank="Tanque",Mage="Mago",Necromancer="Necromante",Assassin="Assassino",Medic="Médico",Miner="Minerador",BeastTamer="Domador",Smith="Ferreiro"}
    local currentClass=player:GetAttribute("EclipseOwner")==true and "Dono • todas as classes" or classNames[data.Class] or "Não escolhida"
    row("Classe: "..currentClass,"A classe escolhida é permanente e define suas habilidades.","FIXA",function() end)
    row("Nível "..profile.Level,"XP: "..profile.XP.."  •  Ouro: "..profile.Gold.."  •  Pontos: "..profile.SkillPoints,"ATUALIZAR",function()
        data=getData:InvokeServer();profile=getProfile:InvokeServer();render()
    end)
    row("Raça: "..(Catalog.Races[data.Race] and Catalog.Races[data.Race].Name or data.Race),"A raça concede bônus naturais.","RAÇAS",function() activeTab="RAÇAS";render() end)
    row("Clã: "..(Catalog.Clans[data.Clan] and Catalog.Clans[data.Clan].Name or data.Clan),"Juramentos oferecem bônus e identidade.","CLÃS",function() activeTab="CLÃS";render() end)
    heading("ARMADURA E CARGA")
    local armor=Catalog.Armors[data.Armor]
    row(armor and armor.Name or data.Armor,"Peso: "..(armor and armor.Weight or 0).."  •  Defesa: "..(armor and armor.Defense or 0),"TROCAR",function() activeTab="ARMADURAS";render() end)
    row("Peso carregado",tostring(player:GetAttribute("EclipseCarryWeight") or 0).." kg estimados • afeta corrida, escalada e fôlego","",function() end)
    heading("ATRIBUTOS  •  1 PONTO POR MELHORIA")
    local statNames={Strength="FORÇA",Endurance="VIGOR",Agility="AGILIDADE",Spirit="ESPÍRITO",Luck="SORTE",Stealth="FURTIVIDADE",Intelligence="INTELIGÊNCIA",Defense="DEFESA",Vitality="VIDA",Stamina="STAMINA"}
    for _,key in ipairs({"Strength","Endurance","Agility","Spirit","Luck","Stealth","Intelligence","Defense","Vitality","Stamina"}) do
        local current=data.Stats[key] or 0
        row(statNames[key],"Nível "..current,profile.SkillPoints>0 and "+1" or "SEM PONTOS",function() action:FireServer("AllocateStat",key) end)
    end
end
render=function()
    if activeTab=="PERSONAGEM" then renderCharacter();return end
    clear()
    if activeTab=="RAÇAS" then
        heading("ESCOLHA SUA ORIGEM")
        for id,race in pairs(Catalog.Races) do
            local raceButton=data.Race==id and "ATUAL" or (data.RaceChosen and "BLOQUEADO" or "ESCOLHER")
            row(race.Name,race.Description.."  •  Vida "..race.Health.."  •  Fôlego "..race.Stamina,raceButton,function()
                if not data.RaceChosen then action:FireServer("ChooseRace",id) end
            end)
        end
    elseif activeTab=="CLÃS" then
        heading("JURAMENTOS DISPONÍVEIS")
        for id,clan in pairs(Catalog.Clans) do
            row(clan.Name,clan.Description,data.Clan==id and "ATUAL" or "ENTRAR",function() action:FireServer("JoinClan",id) end)
        end
    elseif activeTab=="ARMADURAS" then
        heading("ARMADURAS QUE VOCÊ POSSUI")
        for id,armor in pairs(Catalog.Armors) do
            if data.OwnedArmors and data.OwnedArmors[id] then
                row(armor.Name,"Peso "..armor.Weight.."  •  Defesa "..armor.Defense.."  •  Fôlego x"..armor.StaminaCost,data.Armor==id and "EQUIPADA" or "EQUIPAR",function() action:FireServer("EquipArmor",id) end)
            end
        end
        row("Voltar","","VOLTAR",function() activeTab="PERSONAGEM";render() end)
    elseif activeTab=="MISSÕES" then
        heading("JORNADA PRINCIPAL")
        local questId=data.ActiveQuest
        if questId then
            local q=Catalog.Quests[questId]
            row(q.Title,q.Description.."  •  "..(data.QuestProgress[questId] or 0).."/"..q.Count,"EM ANDAMENTO",function() end)
        else
            row("Nenhuma missão ativa","Procure Rowan, Mira ou Iven em Greywatch.","VOLTAR",function() activeTab="PERSONAGEM";render() end)
        end
        for id,q in pairs(Catalog.Quests) do
            if data.CompletedQuests and data.CompletedQuests[id] then row(q.Title,"Concluída • +"..q.XP.." XP • +"..q.Gold.." ouro","CONCLUÍDA",function() end,Color3.fromRGB(54,94,73)) end
        end
    elseif activeTab=="MONTARIAS" then
        heading("MONTARIAS")
        for id,mount in pairs(Catalog.Mounts) do
            if data.OwnedMounts and data.OwnedMounts[id] then
                row(mount.Name,mount.Description.."  •  Velocidade "..mount.Speed,"MONTAR",function() mountsRemote:FireServer("Mount",id) end)
            end
        end
        heading("PLANADORES")
        for id,glider in pairs(Catalog.Gliders) do
            if data.OwnedGliders and data.OwnedGliders[id] then
                row(glider.Name,glider.Description,"SELECIONAR",function() player:SetAttribute("EclipseSelectedGlider",id) end)
            end
        end
        row("Planar","Só funciona no ar. Consome fôlego.",gliding and "FECHAR" or "ABRIR",function()
            gliding=not gliding
            mountsRemote:FireServer(gliding and "Glide" or "StopGlide",player:GetAttribute("EclipseSelectedGlider") or "WandererGlider")
        end)
    elseif activeTab=="LOJA" and currentShop then
        heading(Catalog.Shops[currentShop].Name)
        for itemId,price in pairs(Catalog.Shops[currentShop].Items) do
            local item=Catalog.Items[itemId] or Catalog.Weapons[itemId] or Catalog.Armors[itemId] or Catalog.Mounts[itemId] or Catalog.Gliders[itemId]
            local itemName=item and item.Name or itemId
            row(itemName,"Preço: "..price.." ouro","COMPRAR",function() shopBuy:FireServer(currentShop,itemId) end)
        end
    end
end
local function setTab(tab:string)
    activeTab=tab;currentShop=nil;render()
end
for _,tab in ipairs({"PERSONAGEM","MISSÕES","MONTARIAS"}) do
    local b=Instance.new("TextButton");b.Size=UDim2.new(1/3,-4,1,0);b.BackgroundColor3=Color3.fromRGB(70,51,101)
    b.Text=tab;b.TextColor3=Color3.new(1,1,1);b.TextSize=9;b.Font=Enum.Font.GothamBold;b.Parent=tabs;corner(b,7)
    b.Activated:Connect(function() setTab(tab) end)
end
open.Activated:Connect(function()
    panel.Visible=not panel.Visible
    if panel.Visible then data=getData:InvokeServer();profile=getProfile:InvokeServer();setTab("PERSONAGEM") end
end)
close.Activated:Connect(function() panel.Visible=false end)
changed.OnClientEvent:Connect(function(updated) data=updated;if panel.Visible then render() end end)
profileChanged.OnClientEvent:Connect(function(updated) profile=updated;if panel.Visible and activeTab=="PERSONAGEM" then render() end end)
shopOpen.OnClientEvent:Connect(function(shopId,shop)
    currentShop=shopId;activeTab="LOJA";panel.Visible=true;data=getData:InvokeServer();profile=getProfile:InvokeServer();render()
end)
traversalState.OnClientEvent:Connect(function(mode,value)
    if mode=="Glide" then gliding=value==true end
end)
notice.OnClientEvent:Connect(function(message)
    local toast=Instance.new("TextLabel");toast.Size=UDim2.new(0.86,0,0,48);toast.Position=UDim2.new(0.07,0,0.08,0)
    toast.BackgroundColor3=Color3.fromRGB(28,22,42);toast.Text=tostring(message);toast.TextWrapped=true
    toast.TextColor3=Color3.fromRGB(247,237,255);toast.Font=Enum.Font.GothamSemibold;toast.TextSize=13;toast.Parent=gui;corner(toast,10)
    task.delay(4,function() if toast.Parent then toast:Destroy() end end)
end)
