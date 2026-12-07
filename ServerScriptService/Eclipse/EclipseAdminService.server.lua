--!strict
-- ECLIPSE | Secure creator administration. The server validates every command.
local Players=game:GetService("Players")
local ReplicatedStorage=game:GetService("ReplicatedStorage")
local DataStoreService=game:GetService("DataStoreService")
local ServerStorage=game:GetService("ServerStorage")
local TextChatService=game:GetService("TextChatService")
local Shared=ReplicatedStorage:WaitForChild("Shared")
local Catalog=require(Shared:WaitForChild("EclipseCatalog"))
local Dynasty=require(Shared:WaitForChild("EclipseDynastyCatalog"))
local tagsStore=DataStoreService:GetDataStore("EclipseAdminTags_v1")
local folder=ReplicatedStorage:FindFirstChild("EclipseAdmin") or Instance.new("Folder")
folder.Name="EclipseAdmin";folder.Parent=ReplicatedStorage
local function remote(name:string,className:string)
    local x=folder:FindFirstChild(name) or Instance.new(className);x.Name=name;x.Parent=folder;return x
end
local Action=remote("Action","RemoteEvent") :: RemoteEvent
local Feedback=remote("Feedback","RemoteEvent") :: RemoteEvent
local GetTargets=remote("GetTargets","RemoteFunction") :: RemoteFunction
local OpenPanel=remote("OpenPanel","RemoteEvent") :: RemoteEvent
local signals=ServerStorage:FindFirstChild("EclipseSignals") or Instance.new("Folder")
signals.Name="EclipseSignals";signals.Parent=ServerStorage
local eventControl=signals:FindFirstChild("EventControl") or Instance.new("BindableEvent")
eventControl.Name="EventControl";eventControl.Parent=signals
local tagOptions={
    ["Criador de Conteúdo"]="CRIADOR DE CONTEÚDO",
    ["Ajudante"]="AJUDANTE",
    ["Moderador"]="MODERADOR",
    ["VIP"]="VIP",
    ["Lenda"]="LENDA",
    ["Apoiador"]="APOIADOR",
    ["Caçador de Chefes"]="CAÇADOR DE CHEFES",
}
local eventOptions={NightOfDead=true,CherryFestival=true,BloodMoon=true,MeteorShower=true,GoldRush=true,DoubleXP=true,DragonInvasion=true,ChristmasFestival=true}
local cooldowns:{[number]:number}={}
local function isOwner(player:Player)
    return player.Name:lower()==Dynasty.Owner.Username:lower()
end
local function findPlayer(name:string)
    local key=name:lower()
    for _,p in ipairs(Players:GetPlayers()) do
        if p.Name:lower()==key or p.DisplayName:lower()==key then return p end
    end
end
local function tell(player:Player,message:string)
    Feedback:FireClient(player,message)
end
local function applyTag(player:Player,tag:string?)
    player:SetAttribute("EclipseAdminTag",tag or "")
    if tag and tagOptions[tag] then player:SetAttribute("EclipseTitle",tagOptions[tag]) end
    if not tag then player:SetAttribute("EclipseTitle",nil) end
    task.spawn(function()
        pcall(function() tagsStore:SetAsync("u_"..player.UserId,tag or "") end)
    end)
end
local function grantAll(target:Player)
    local inventory=_G.EclipseProfileService
    local adventure=_G.EclipseAdventureService
    local dynasty=_G.EclipseDynastyService
    if inventory and inventory.AddItem then
        for id in pairs(Catalog.Items) do inventory.AddItem(target,id,99) end
        for id in pairs(Catalog.Weapons) do inventory.AddItem(target,id,1) end
        inventory.AddGold(target,1000000000)
        if inventory.SetLevel then inventory.SetLevel(target,2500) end
    end
    if adventure and adventure.GetData then
        local d=adventure.GetData(target)
        if d then
            for id in pairs(Catalog.Armors) do adventure.OwnArmor(target,id) end
            for id in pairs(Catalog.Mounts) do adventure.OwnMount(target,id) end
            for id in pairs(Catalog.Gliders) do adventure.OwnGlider(target,id) end
        end
    end
    if dynasty and dynasty.OwnMount then
        for _,tier in pairs(Dynasty.Mounts) do
            for _,mount in ipairs(tier) do dynasty.OwnMount(target,mount.Id) end
        end
        for id in pairs(Dynasty.EventMounts or {}) do dynasty.OwnMount(target,id) end
    end
    target:SetAttribute("EclipseAdminGrantedAll",true)
end
GetTargets.OnServerInvoke=function(player:Player)
    if not isOwner(player) then return {} end
    local result={}
    for _,target in ipairs(Players:GetPlayers()) do
        table.insert(result,{Name=target.Name,DisplayName=target.DisplayName,UserId=target.UserId,Level=target:GetAttribute("EclipseLevel") or 1})
    end
    return result
end
Action.OnServerEvent:Connect(function(player:Player,command:string,data:any)
    if not isOwner(player) or typeof(command)~="string" or typeof(data)~="table" then return end
    local now=os.clock()
    if now-(cooldowns[player.UserId] or 0)<0.12 then return end
    cooldowns[player.UserId]=now
    local target=findPlayer(tostring(data.Target or ""))
    if command~="EventStart" and command~="EventStop" and command~="GrantAll" and command~="SpawnHeadlessRider" and not target then
        tell(player,"Jogador não encontrado. Informe o nome exato de alguém online.");return
    end
    if command=="GiveItem" then
        local id=tostring(data.Item or "")
        local amount=math.clamp(math.floor(tonumber(data.Amount) or 1),1,999)
        if not Catalog.Items[id] and not Catalog.Weapons[id] then tell(player,"Item inválido: "..id);return end
        local api=_G.EclipseProfileService
        if not api or not api.AddItem or not api.AddItem(target,id,amount) then tell(player,"Não foi possível entregar o item.");return end
        tell(player,"Entregue "..amount.."x "..id.." para "..target.Name..".")
        Feedback:FireClient(target,"Você recebeu "..amount.."x "..id.." do criador.")
    elseif command=="GiveGold" then
        local amount=math.clamp(math.floor(tonumber(data.Amount) or 1),1,1000000000)
        local api=_G.EclipseProfileService
        if api and api.AddGold then api.AddGold(target,amount);tell(player,"Você deu "..amount.." ouro para "..target.Name..".") end
    elseif command=="SetLevel" then
        local level=math.clamp(math.floor(tonumber(data.Amount) or 1),1,2500)
        local api=_G.EclipseProfileService
        if api and api.SetLevel then api.SetLevel(target,level);tell(player,"Nível de "..target.Name.." definido para "..level..".") end
    elseif command=="RemoveItem" then
        local id=tostring(data.Item or "")
        local amount=math.clamp(math.floor(tonumber(data.Amount) or 1),1,999)
        local api=_G.EclipseProfileService
        if not Catalog.Items[id] and not Catalog.Weapons[id] then tell(player,"ID de item inválido.");return end
        if api and api.RemoveItem and api.RemoveItem(target,id,amount) then
            tell(player,"Removido "..amount.."x "..id.." de "..target.Name..".")
            Feedback:FireClient(target,"O criador removeu "..amount.."x "..id.." do seu inventário.")
        else tell(player,"O jogador não possui essa quantidade do item.") end
    elseif command=="SetClan" then
        local clanId=tostring(data.Clan or "")
        local adventure=_G.EclipseAdventureService
        if not Catalog.Clans[clanId] then tell(player,"Clã inválido.");return end
        if not adventure or not adventure.SetClan or not adventure.SetClan(target,clanId) then tell(player,"Não foi possível alterar o clã.");return end
        tell(player,"Clã de "..target.Name.." definido para "..Catalog.Clans[clanId].Name..".")
        Feedback:FireClient(target,"Seu clã foi alterado pelo criador.")
    elseif command=="GrantAll" then
        grantAll(target);tell(player,"Todos os itens e montarias foram concedidos para "..target.Name..".")
    elseif command=="SetTag" then
        local tag=tostring(data.Tag or "")
        if tagOptions[tag] then applyTag(target,tag);tell(player,"Tag "..tag.." concedida para "..target.Name..".")
        elseif tag=="Nenhuma" then applyTag(target,nil);tell(player,"Tag removida de "..target.Name..".")
        else tell(player,"Tag não permitida. Tags especiais só podem ser atribuídas por você.") end
    elseif command=="SpawnHeadlessRider" then
        local location=tostring(data.Location or "Random")
        local validLocations={Front=true,Random=true,Emberfall=true,Luminara=true,Noxvale=true,Sylvaris=true,Greywatch=true,Oakgrove=true,Lakefall=true,Ashport=true,Noelheim=true}
        if not validLocations[location] then tell(player,"Local de aparição inválido.");return end
        eventControl:Fire("SpawnHeadlessRider",location,0,player)
        tell(player,"Comando enviado: Cavaleiro Sem Cabeça • "..location..".")
    elseif command=="EventStart" then
        local id=tostring(data.Event or "")
        if not eventOptions[id] then tell(player,"Evento inválido.");return end
        local duration=math.clamp(math.floor(tonumber(data.Duration) or 900),60,7200)
        eventControl:Fire("Start",id,duration);tell(player,"Evento iniciado: "..id..".")
    elseif command=="EventStop" then
        eventControl:Fire("Stop","",0);tell(player,"Comando de encerramento de evento enviado.")
    else
        tell(player,"Comando administrativo desconhecido.")
    end
end)
Players.PlayerAdded:Connect(function(player)
    task.spawn(function()
        local ok,tag=pcall(function() return tagsStore:GetAsync("u_"..player.UserId) end)
        if ok and typeof(tag)=="string" and tagOptions[tag] then applyTag(player,tag) end
        if isOwner(player) then
            player:SetAttribute("EclipseOwner",true)
            player:SetAttribute("EclipseTitle",Dynasty.Owner.Title)
        end
    end)
end)

-- TextChatCommand consumes /painel before it is displayed in public chat.
local panelCommand=TextChatService:FindFirstChild("EclipseAdminPanelCommand") or Instance.new("TextChatCommand")
panelCommand.Name="EclipseAdminPanelCommand"
panelCommand.PrimaryAlias="/painel"
panelCommand.SecondaryAlias="/adminpainel"
panelCommand.AutocompleteVisible=false
panelCommand.DeliverMessage=false
panelCommand.Parent=TextChatService
panelCommand.Triggered:Connect(function(originTextSource)
    local caller=originTextSource and Players:GetPlayerByUserId(originTextSource.UserId)
    if caller and isOwner(caller) then OpenPanel:FireClient(caller) end
end)

Players.PlayerRemoving:Connect(function(player) cooldowns[player.UserId]=nil end)
print("[ECLIPSE] Creator-only admin panel service is online.")
