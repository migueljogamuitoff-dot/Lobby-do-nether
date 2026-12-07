--!strict
-- ECLIPSE | Mobile-first menu for rerolls, kingdom allegiance, faith, mounts and dungeon matchmaking.
local Players=game:GetService("Players")
local ReplicatedStorage=game:GetService("ReplicatedStorage")
local player=Players.LocalPlayer
local Shared=ReplicatedStorage:WaitForChild("Shared")
local Rarity=require(Shared:WaitForChild("EclipseDynastyCatalog"))
local Base=require(Shared:WaitForChild("EclipseCatalog"))
local Dynasty=ReplicatedStorage:WaitForChild("EclipseDynasty")
local dynastyGet=Dynasty:WaitForChild("GetData") :: RemoteFunction
local dynastyAction=Dynasty:WaitForChild("Action") :: RemoteEvent
local dynastyChanged=Dynasty:WaitForChild("Changed") :: RemoteEvent
local DynastyCatalog=ReplicatedStorage:WaitForChild("EclipseKingdoms")
local kingdomGet=DynastyCatalog:WaitForChild("GetData") :: RemoteFunction
local kingdomAction=DynastyCatalog:WaitForChild("Action") :: RemoteEvent
local Dungeon=ReplicatedStorage:WaitForChild("EclipseDungeons")
local dungeonGet=Dungeon:WaitForChild("GetStatus") :: RemoteFunction
local dungeonAction=Dungeon:WaitForChild("Action") :: RemoteEvent
local mountAction=ReplicatedStorage:WaitForChild("EclipseAdventure"):WaitForChild("MountAction") :: RemoteEvent
local adventureGet=ReplicatedStorage:WaitForChild("EclipseAdventure"):WaitForChild("GetData") :: RemoteFunction
local data:any={}
local faiths:any={}
local kingdoms:any={}
local currentKingdom:string?
local dungeonStatus:any={}
local dungeonDefs:any={}
local adventureData:any={}
local activeTab="PERSONAGEM"
local selectedTarget:string?
local gui=Instance.new("ScreenGui");gui.Name="EclipseDynastyMenu";gui.ResetOnSpawn=false;gui.DisplayOrder=39;gui.Parent=player:WaitForChild("PlayerGui")
local function corner(x:Instance,r:number)
    local c=Instance.new("UICorner");c.CornerRadius=UDim.new(0,r);c.Parent=x
end
local open=Instance.new("TextButton");open.Name="DestinyOpen";open.Size=UDim2.fromOffset(82,48)
open.Position=UDim2.new(0,12,0.27,0);open.BackgroundColor3=Color3.fromRGB(61,45,90)
open.Text="DESTINO";open.TextColor3=Color3.new(1,1,1);open.TextSize=11;open.Font=Enum.Font.GothamBlack;open.Parent=gui;corner(open,12)
local panel=Instance.new("Frame");panel.Name="DestinyPanel";panel.Size=UDim2.new(0.94,0,0.84,0)
panel.Position=UDim2.new(0.03,0,0.08,0);panel.BackgroundColor3=Color3.fromRGB(18,16,28);panel.Visible=false;panel.Parent=gui;corner(panel,16)
local constraint=Instance.new("UISizeConstraint");constraint.MaxSize=Vector2.new(620,780);constraint.Parent=panel
local title=Instance.new("TextLabel");title.Size=UDim2.new(1,-70,0,36);title.Position=UDim2.fromOffset(14,7)
title.BackgroundTransparency=1;title.Text="ECLIPSE • DESTINO";title.TextColor3=Color3.fromRGB(246,221,176)
title.Font=Enum.Font.GothamBlack;title.TextSize=14;title.TextXAlignment=Enum.TextXAlignment.Left;title.Parent=panel
local close=Instance.new("TextButton");close.Size=UDim2.fromOffset(40,34);close.Position=UDim2.new(1,-50,0,7)
close.BackgroundColor3=Color3.fromRGB(70,43,75);close.Text="×";close.TextColor3=Color3.new(1,1,1)
close.TextSize=22;close.Parent=panel;corner(close,8)
local tabs=Instance.new("ScrollingFrame");tabs.Size=UDim2.new(1,-24,0,40);tabs.Position=UDim2.fromOffset(12,46)
tabs.BackgroundTransparency=1;tabs.ScrollBarThickness=2;tabs.ScrollingDirection=Enum.ScrollingDirection.X
tabs.CanvasSize=UDim2.fromOffset(1060,0);tabs.Parent=panel
local tabLayout=Instance.new("UIListLayout");tabLayout.FillDirection=Enum.FillDirection.Horizontal;tabLayout.Padding=UDim.new(0,5);tabLayout.Parent=tabs
local content=Instance.new("ScrollingFrame");content.Size=UDim2.new(1,-24,1,-98);content.Position=UDim2.fromOffset(12,90)
content.BackgroundColor3=Color3.fromRGB(29,25,42);content.ScrollBarThickness=4
content.AutomaticCanvasSize=Enum.AutomaticSize.Y;content.CanvasSize=UDim2.new();content.Parent=panel;corner(content,12)
local padding=Instance.new("UIPadding");padding.PaddingTop=UDim.new(0,10);padding.PaddingLeft=UDim.new(0,9)
padding.PaddingRight=UDim.new(0,9);padding.PaddingBottom=UDim.new(0,12);padding.Parent=content
local list=Instance.new("UIListLayout");list.Padding=UDim.new(0,7);list.SortOrder=Enum.SortOrder.LayoutOrder;list.Parent=content
local function refresh()
    local ok,result,registry=pcall(function() return dynastyGet:InvokeServer() end)
    if ok then data=result or {};faiths=registry or {} end
    local good,k,chosen=pcall(function() return kingdomGet:InvokeServer() end)
    if good then kingdoms=k or {};currentKingdom=chosen end
    local dOk,status,defs=pcall(function() return dungeonGet:InvokeServer() end)
    if dOk then dungeonStatus=status or {};dungeonDefs=defs or {} end
    local advOk,adv=pcall(function() return adventureGet:InvokeServer() end)
    if advOk then adventureData=adv or {} end
end
local function clear()
    for _,child in ipairs(content:GetChildren()) do if child~=list and child~=padding then child:Destroy() end end
end
local function heading(text:string)
    local label=Instance.new("TextLabel");label.Size=UDim2.new(1,0,0,26);label.BackgroundTransparency=1
    label.Text=text;label.TextColor3=Color3.fromRGB(207,176,255);label.Font=Enum.Font.GothamBlack
    label.TextSize=12;label.TextXAlignment=Enum.TextXAlignment.Left;label.Parent=content;return label
end
local function paragraph(text:string,height:number?)
    local label=Instance.new("TextLabel");label.Size=UDim2.new(1,0,0,height or 45)
    label.BackgroundColor3=Color3.fromRGB(39,34,53);label.Text=text;label.TextColor3=Color3.fromRGB(230,222,243)
    label.TextWrapped=true;label.TextXAlignment=Enum.TextXAlignment.Left;label.TextYAlignment=Enum.TextYAlignment.Center
    label.Font=Enum.Font.Gotham;label.TextSize=11;label.Parent=content;corner(label,9);return label
end
local function button(text:string,callback:()->(),disabled:boolean?)
    local b=Instance.new("TextButton");b.Size=UDim2.new(1,0,0,39)
    b.BackgroundColor3=disabled and Color3.fromRGB(52,48,62) or Color3.fromRGB(72,49,101)
    b.Text=text;b.TextColor3=disabled and Color3.fromRGB(157,148,166) or Color3.fromRGB(249,244,255)
    b.Font=Enum.Font.GothamBold;b.TextSize=11;b.AutoButtonColor=not disabled;b.Parent=content
    corner(b,9);b.Active=not disabled;if not disabled then b.Activated:Connect(callback) end;return b
end
local function input(placeholder:string,default:string?)
    local x=Instance.new("TextBox");x.Size=UDim2.new(1,0,0,38);x.BackgroundColor3=Color3.fromRGB(39,34,52)
    x.Text=default or "";x.PlaceholderText=placeholder;x.PlaceholderColor3=Color3.fromRGB(151,143,171)
    x.TextColor3=Color3.new(1,1,1);x.Font=Enum.Font.Gotham;x.TextSize=12;x.ClearTextOnFocus=false
    x.Parent=content;corner(x,8);return x
end
local function findEntry(category:string,id:string)
    for tier,entries in pairs((Rarity :: any)[category] or {}) do
        for _,entry in ipairs(entries) do if entry.Id==id then return entry,tier end end
    end
    if category=="Mounts" and Rarity.EventMounts and Rarity.EventMounts[id] then return Rarity.EventMounts[id],Rarity.EventMounts[id].Rarity end
    local privateKey=category=="Clans" and "Clan" or category=="Families" and "Family" or category=="Religions" and "Religion"
    local private=privateKey and Rarity.OwnerOnly and Rarity.OwnerOnly[privateKey]
    if private and private.Id==id then return private,private.Rarity end
    return nil,nil
end
local function rarityText(tier:string?)
    local rarity=tier and Rarity.Rarities[tier]
    return rarity and (rarity.Name.." • "..tostring(rarity.Chance).."%") or "Comum"
end
local function renderCharacter()
    clear()
    local race,tier=findEntry("Races",data.RaceVariant or "Human")
    local clan,clanTier=findEntry("Clans",data.ClanVariant or "AshenGuard")
    local family,familyTier=findEntry("Families",data.Family or "CommonerLine")
    local religion,religionTier=findEntry("Religions",data.Religion or "DawnPilgrims")
    heading("SUA JORNADA")
    paragraph("Nível "..tostring(player:GetAttribute("EclipseLevel") or 1).." • Ouro "..tostring(player:GetAttribute("EclipseGold") or 0)..
        " • Riqueza: "..tostring(player:GetAttribute("EclipseWealthTier") or "Pobre"),38)
    paragraph("RAÇA: "..(race and race.Name or data.RaceVariant or "Humano").." • "..rarityText(tier)..
        "\nCLÃ: "..(clan and clan.Name or data.ClanVariant or "Nenhum").." • "..rarityText(clanTier),56)
    paragraph("FAMÍLIA: "..(family and family.Name or data.Family or "Comum").." • "..rarityText(familyTier)..
        "\nRELIGIÃO: "..(data.PlayerReligionName or (religion and religion.Name) or "Nenhuma").." • "..rarityText(data.PlayerReligionRarity or religionTier),56)
    paragraph("ESTILO DE COMBATE: "..tostring(player:GetAttribute("EclipseCombatStyleName") or "Combate Comum")..
        "\nBÊNÇÃO: "..(data.Blessed and "Santo / escolhido" or "Ainda não escolhido"),50)
    button("RAÇA & CLÃ",function() activeTab="RAÇA";render() end)
    button("FAMÍLIA",function() activeTab="FAMÍLIA";render() end)
    button("RELIGIÃO & IGREJA",function() activeTab="RELIGIÃO";render() end)
end
local function renderRoll(category:string)
    clear()
    local categoryName=category=="Races" and "RAÇA" or category=="Clans" and "CLÃ" or category=="Families" and "FAMÍLIA" or "RELIGIÃO"
    local currentId=category=="Races" and data.RaceVariant or category=="Clans" and data.ClanVariant or category=="Families" and data.Family or data.Religion
    local entry,tier=findEntry(category,currentId or "")
    heading("RERROL • "..categoryName)
    paragraph("Atual: "..(entry and entry.Name or tostring(currentId)).." • "..rarityText(tier),42)
    local key=category=="Races" and "Race" or category=="Clans" and "Clan" or category=="Families" and "Family" or "Religion"
    button("RERROLAR • "..tostring(Rarity.RollCosts[key]).." OURO",function()
        dynastyAction:FireServer("Roll",key)
        task.delay(0.45,function() refresh();if panel.Visible then renderRoll(category) end end)
    end)
    heading("LINHAGENS DISPONÍVEIS")
    for _,rarity in ipairs(Rarity.RarityOrder) do
        local entries=Rarity[category][rarity] or {}
        local names={}
        for _,option in ipairs(entries) do table.insert(names,option.Name) end
        paragraph(rarityText(rarity).."\n"..table.concat(names," • "),math.clamp(28+math.ceil(#table.concat(names," • ")/50)*16,44,82))
    end
end
local function renderFaith()
    clear()
    local entry,tier=findEntry("Religions",data.Religion or "DawnPilgrims")
    heading("FÉ, IGREJA E RELIGIÃO")
    paragraph("Religião atual: "..(data.PlayerReligionName or (entry and entry.Name) or "Nenhuma")..
        " • "..rarityText(data.PlayerReligionRarity or tier).."\nOrações nesta jornada: "..tostring(data.PrayerStreak or 0),52)
    button("ORAR NO ALTAR • UMA VEZ POR FASE DO DIA",function() dynastyAction:FireServer("Pray") end)
    button("RERROLAR RELIGIÃO • "..Rarity.RollCosts.Religion.." OURO",function()
        dynastyAction:FireServer("Roll","Religion");task.delay(0.5,function() refresh();if panel.Visible then renderFaith() end end)
    end)
    heading("FUNDAR SUA PRÓPRIA RELIGIÃO")
    local name=input("Nome da religião (3 a 28 caracteres)")
    button("CRIAR RELIGIÃO • 10.000 OURO",function() dynastyAction:FireServer("CreateReligion",name.Text) end)
    heading("RELIGIÕES CRIADAS PELOS JOGADORES")
    local count=0
    for id,faith in pairs(faiths) do
        if count>=25 then break end
        count+=1
        paragraph((faith.Name or "Religião").." • "..tostring(faith.Members or 1).." membros • Fundador: "..tostring(faith.FounderName or "?"),38)
        button("ENTRAR • "..tostring(faith.Name),function() dynastyAction:FireServer("JoinReligion",id) end)
    end
    if count==0 then paragraph("Ainda não existem religiões criadas por jogadores neste servidor.",38) end
end
local function renderKingdoms()
    clear()
    heading("ESCOLHA SEU REINO")
    local selected=currentKingdom and kingdoms[currentKingdom]
    paragraph("Reino atual: "..(selected and selected.Name or "Nenhum").."\nCargo: "..tostring(player:GetAttribute("EclipseKingdomRole") or "Visitante"),46)
    for id,realm in pairs(kingdoms) do
        paragraph(realm.Name.." • Rei: "..tostring(realm.KingName).."\nTesouro: "..tostring(realm.Treasury).." • Imposto: "..tostring(realm.TaxRate).."%",48)
        button(currentKingdom==id and "REINO ATUAL" or ("JURAR LEALDADE • "..realm.Name),function()
            kingdomAction:FireServer("Join",id);task.delay(0.35,function() refresh();if panel.Visible then renderKingdoms() end end)
        end,currentKingdom==id)
    end
    button("REIVINDICAR O TRONO (NÍVEL 50)",function() kingdomAction:FireServer("ClaimThrone") end)
    local tax=input("Imposto real de 0 a 15","5")
    button("DEFINIR IMPOSTO",function() kingdomAction:FireServer("SetTax",tonumber(tax.Text) or 5) end)
    local donate=input("Ouro para o tesouro","100")
    button("DOAR AO REINO",function() kingdomAction:FireServer("Donate",tonumber(donate.Text) or 100) end)
    heading("GUERRAS REAIS")
    local target=input("ID do reino rival: Emberfall / Luminara / Noxvale / Sylvaris / Noelheim")
    button("DECLARAR GUERRA",function() kingdomAction:FireServer("DeclareWar",target.Text) end)
end
local function renderMounts()
    clear()
    heading("MONTARIAS • TODAS NASCEM FILHOTES")
    paragraph("O crescimento continua enquanto você estiver offline. Raridades maiores levam mais tempo. Alimente a montaria para acelerar até o limite de cuidado.",52)
    button("RERROLAR MONTARIA • "..Rarity.RollCosts.Mount.." OURO",function()
        dynastyAction:FireServer("Roll","Mount")
        task.delay(0.5,function() refresh();if panel.Visible then renderMounts() end end)
    end)
    for _,rarity in ipairs(Rarity.RarityOrder) do
        heading(rarityText(rarity).." • MONTARIAS")
        for _,mount in ipairs(Rarity.Mounts[rarity] or {}) do
            local owned=data.OwnedRollMounts and data.OwnedRollMounts[mount.Id]==true
            local status=owned and "DESPERTAR / MONTAR" or (mount.Rollable==false and "ENCONTRO ESPECIAL" or "NÃO POSSUI")
            paragraph(mount.Name.." • "..(mount.Flying and "Voa" or "Terrestre").." • Velocidade "..tostring(mount.Speed),34)
            button(status.." • "..mount.Name,function() mountAction:FireServer("Mount",mount.Id) end,not owned)
        end
    end
    if Rarity.EventMounts then
        heading("MONTARIAS DE EVENTO E CHEFES")
        for id,mount in pairs(Rarity.EventMounts) do
            local owned=data.OwnedRollMounts and data.OwnedRollMounts[id]==true
            paragraph(mount.Name.." • "..rarityText(mount.Rarity).." • "..tostring(mount.Speed).." velocidade",34)
            button(owned and "MONTAR" or "SÓ POR RECOMPENSA ESPECIAL",function() mountAction:FireServer("Mount",id) end,not owned)
        end
    end
    heading("MONTARIAS INICIAIS")
    for id,mount in pairs(Base.Mounts) do
        local owned=(adventureData.OwnedMounts and adventureData.OwnedMounts[id]) or (data.OwnedRollMounts and data.OwnedRollMounts[id])
        paragraph(mount.Name.." • Velocidade "..tostring(mount.Speed),32)
        button(owned and "MONTAR" or ("COMPRAR • "..tostring(mount.Price)),function()
            if owned then mountAction:FireServer("Mount",id) end
        end,not owned)
    end
end
local function renderDungeons()
    clear()
    heading("MATCHMAKING • MASMORRAS EM INSTÂNCIAS SEPARADAS")
    paragraph("Cada expedição verifica nível e materiais no servidor. A fila reúne até quatro aventureiros e só consome itens quando o portão é aberto.",50)
    button("SAIR DA FILA ATUAL",function() dungeonAction:FireServer("Leave") end)
    for id,status in pairs(dungeonStatus) do
        local def=dungeonDefs[id]
        if def then
            local costs={}
            for item,amount in pairs(def.Materials or {}) do table.insert(costs,tostring(amount).."x "..item) end
            paragraph(status.Name.." • Nível "..tostring(status.Level).." mínimo\nFila: "..tostring(status.Count).."/"..tostring(status.Max).." • Materiais: "..table.concat(costs,", "),60)
            button("ENTRAR NA FILA • "..status.Name,function() dungeonAction:FireServer("Join",id) end)
        end
    end
end
local function renderOdds()
    clear()
    heading("TABELA DE RARIDADES")
    for _,tier in ipairs(Rarity.RarityOrder) do
        local r=Rarity.Rarities[tier]
        paragraph(r.Name.." • "..tostring(r.Chance).."%",27)
    end
    paragraph("Arcanjo: 0,00001% (1 em 10 milhões). Só existem duas linhagens Arcanjo e cinco linhagens Demônio. Os buffs, habilidades e aparências mudam de acordo com a raridade.",65)
    paragraph("Oração: chance inicial de 1 em 1.000 de ser escolhido; cada fase diária válida aumenta a chance, até o limite do sistema.",45)
    paragraph("Um dia completo no mundo dura 1 hora real. Ouro e XP: 30% cada por dia; Chuva de Meteoros: 10%; Lua de Sangue: 5%; Cherry: 1%; Noite dos Mortos: 0,001%.",60)
end
local render
render=function()
    if activeTab=="PERSONAGEM" then renderCharacter()
    elseif activeTab=="RAÇA" then renderRoll("Races")
    elseif activeTab=="CLÃ" then renderRoll("Clans")
    elseif activeTab=="FAMÍLIA" then renderRoll("Families")
    elseif activeTab=="RELIGIÃO" then renderFaith()
    elseif activeTab=="REINOS" then renderKingdoms()
    elseif activeTab=="MONTARIAS" then renderMounts()
    elseif activeTab=="MASMORRAS" then renderDungeons()
    elseif activeTab=="CHANCES" then renderOdds()
    end
end
local function chooseTab(name:string)
    activeTab=name;refresh();render()
end
for _,name in ipairs({"PERSONAGEM","RAÇA","CLÃ","FAMÍLIA","RELIGIÃO","REINOS","MONTARIAS","MASMORRAS","CHANCES"}) do
    local b=Instance.new("TextButton");b.Size=UDim2.fromOffset(94,34);b.BackgroundColor3=Color3.fromRGB(66,49,94)
    b.Text=name;b.TextColor3=Color3.new(1,1,1);b.Font=Enum.Font.GothamBold;b.TextSize=10;b.Parent=tabs;corner(b,8)
    b.Activated:Connect(function() chooseTab(name) end)
end
open.Activated:Connect(function()
    panel.Visible=not panel.Visible
    if panel.Visible then chooseTab("PERSONAGEM") end
end)
close.Activated:Connect(function() panel.Visible=false end)
dynastyChanged.OnClientEvent:Connect(function(updated,registry)
    data=updated or data;if registry then faiths=registry end
    if panel.Visible then render() end
end)
dynastyAction.OnClientEvent:Connect(function() task.defer(refresh) end)
