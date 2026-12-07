--!strict
-- ECLIPSE | Realms, kings, citizens, taxes and timed kingdom wars.
local Players=game:GetService("Players")
local ReplicatedStorage=game:GetService("ReplicatedStorage")
local DataStoreService=game:GetService("DataStoreService")
local Catalog=require(ReplicatedStorage:WaitForChild("Shared"):WaitForChild("EclipseDynastyCatalog"))
local store=DataStoreService:GetDataStore("EclipseKingdoms_v1")
local folder=ReplicatedStorage:FindFirstChild("EclipseKingdoms") or Instance.new("Folder")
folder.Name="EclipseKingdoms";folder.Parent=ReplicatedStorage
local function remote(name:string,className:string)
    local r=folder:FindFirstChild(name) or Instance.new(className);r.Name=name;r.Parent=folder;return r
end
local GetData=remote("GetData","RemoteFunction") :: RemoteFunction
local Action=remote("Action","RemoteEvent") :: RemoteEvent
local Notice=remote("Notice","RemoteEvent") :: RemoteEvent
local function defaults()
    local out={}
    for id,def in pairs(Catalog.Kingdoms) do
        out[id]={KingUserId=0,KingName="Sem rei",Treasury=25000,TaxRate=5,Members={},War=nil,WarWins=0}
    end
    return out
end
local kingdoms=defaults()
local kingdomDirty=false
local function load()
    local ok,raw=pcall(function() return store:GetAsync("world") end)
    if ok and typeof(raw)=="table" then
        for id,state in pairs(raw) do
            if kingdoms[id] and typeof(state)=="table" then
                for k,v in pairs(state) do kingdoms[id][k]=v end
            end
        end
    elseif not ok then warn("[ECLIPSE] Kingdom registry load failed; temporary defaults active.") end
end
local function save()
    local snapshot=kingdoms
    local ok,err=pcall(function() store:SetAsync("world",snapshot) end)
    if not ok then warn("[ECLIPSE] Kingdom save failed: "..tostring(err)) else kingdomDirty=false end
end
-- Load the realm registry before processing the first joining player.
load()
local function publish(player:Player,message:string?)
    if message then Notice:FireClient(player,message) end
    GetData:SetAttribute("Revision", (GetData:GetAttribute("Revision") or 0)+1)
end
local function isOwner(player:Player)
    local api=_G.EclipseDynastyService
    return api and api.IsOwner and api.IsOwner(player)
end
local function getKingdom(player:Player)
    local api=_G.EclipseDynastyService
    local d=api and api.GetData(player)
    local id=d and d.Kingdom
    return id and kingdoms[id] and id or nil
end
local function role(player:Player,id:string)
    local state=kingdoms[id]
    if not state then return "Nenhum" end
    if isOwner(player) then return "Soberano Supremo" end
    if state.KingUserId==player.UserId then return "Rei" end
    local member=state.Members[tostring(player.UserId)]
    return typeof(member)=="string" and member or (member and "Cidadão" or "Visitante")
end
local function updateDynastyKingdom(player:Player,id:string?)
    local api=_G.EclipseDynastyService
    local d=api and api.GetData(player)
    if d then d.Kingdom=id end
    player:SetAttribute("EclipseKingdom",id or "Nenhum")
    player:SetAttribute("EclipseKingdomRole",id and role(player,id) or "Sem reino")
    if api and api.Refresh then api.Refresh(player) end
    if api and api.Save then api.Save(player) end
end
local function join(player:Player,id:string)
    if not Catalog.Kingdoms[id] then return end
    local current=getKingdom(player)
    if current==id then Notice:FireClient(player,"Você já pertence a "..Catalog.Kingdoms[id].Name..".");return end
    if current then
        kingdoms[current].Members[tostring(player.UserId)]=nil
    end
    kingdoms[id].Members[tostring(player.UserId)]="Cidadão"
    updateDynastyKingdom(player,id)
    save();Notice:FireClient(player,"Você jurou lealdade a "..Catalog.Kingdoms[id].Name..". Lute por seu povo!")
end
local function claimThrone(player:Player)
    local id=getKingdom(player)
    if not id then Notice:FireClient(player,"Escolha um reino antes de reivindicar um trono.");return end
    local state=kingdoms[id]
    if isOwner(player) then
        state.KingUserId=player.UserId;state.KingName=player.Name
        Notice:FireClient(player,"O título de Soberano Supremo foi reconhecido em "..Catalog.Kingdoms[id].Name..".")
    elseif state.KingUserId==0 or state.KingUserId==player.UserId then
        if (player:GetAttribute("EclipseLevel") or 1)<50 then Notice:FireClient(player,"Você precisa alcançar o nível 50 para reivindicar o trono.");return end
        state.KingUserId=player.UserId;state.KingName=player.Name
        Notice:FireClient(player,"Você foi coroado Rei de "..Catalog.Kingdoms[id].Name.."!")
    else
        Notice:FireClient(player,"Este reino já tem um rei: "..state.KingName..".")
        return
    end
    player:SetAttribute("EclipseKingdomRole","Rei");save()
end
local function declareWar(player:Player,target:string)
    local id=getKingdom(player)
    if not id or not Catalog.Kingdoms[target] or id==target then return end
    if role(player,id)~="Rei" and not isOwner(player) then Notice:FireClient(player,"Somente o rei pode declarar guerra.");return end
    local state=kingdoms[id]
    if state.War and state.War.EndsAt and state.War.EndsAt>os.time() then Notice:FireClient(player,"Seu reino já está em guerra.");return end
    state.War={Target=target,Attacker=id,StartedAt=os.time(),EndsAt=os.time()+900,AttackerScore=0,DefenderScore=0}
    Notice:FireAllClients("⚔ GUERRA REAL: "..Catalog.Kingdoms[id].Name.." declarou guerra contra "..Catalog.Kingdoms[target].Name.."! A batalha dura 15 minutos.")
    save()
end
local function setTax(player:Player,value:number)
    local id=getKingdom(player);if not id then return end
    if role(player,id)~="Rei" and not isOwner(player) then return end
    local n=math.clamp(math.floor(value),0,15)
    kingdoms[id].TaxRate=n;save();Notice:FireClient(player,"Imposto real definido em "..n.."%.")
end
local function donate(player:Player,amount:number)
    local id=getKingdom(player);local api=_G.EclipseProfileService
    amount=math.clamp(math.floor(amount),1,1000000)
    if not id or not api or not api.SpendGold or not api.SpendGold(player,amount) then return end
    kingdoms[id].Treasury=math.min(999999999,(kingdoms[id].Treasury or 0)+amount)
    save();Notice:FireClient(player,"Você contribuiu com "..amount.." ouro para o tesouro real.")
end
GetData.OnServerInvoke=function(player)
    local snapshot={}
    for id,state in pairs(kingdoms) do
        snapshot[id]={Name=Catalog.Kingdoms[id].Name,Capital=Catalog.Kingdoms[id].Capital,Color=Catalog.Kingdoms[id].Color,
            KingName=state.KingName,Treasury=state.Treasury,TaxRate=state.TaxRate,Members=state.Members,War=state.War,
            Role=role(player,id),KingUserId=state.KingUserId}
    end
    return snapshot,getKingdom(player)
end
Action.OnServerEvent:Connect(function(player,action,value)
    if action=="Join" and typeof(value)=="string" then join(player,value)
    elseif action=="ClaimThrone" then claimThrone(player)
    elseif action=="DeclareWar" and typeof(value)=="string" then declareWar(player,value)
    elseif action=="SetTax" and typeof(value)=="number" then setTax(player,value)
    elseif action=="Donate" and typeof(value)=="number" then donate(player,value) end
end)
local initialized:{[number]:boolean}={}
local function setupPlayer(player:Player)
    if initialized[player.UserId] then return end
    initialized[player.UserId]=true
    task.spawn(function()
        local started=os.clock()
        while player.Parent and os.clock()-started<30 and not (_G.EclipseDynastyService and _G.EclipseDynastyService.GetData(player)) do task.wait(0.25) end
        if not player.Parent then initialized[player.UserId]=nil;return end
        if isOwner(player) then
            local state=kingdoms.Luminara;state.KingUserId=player.UserId;state.KingName=player.Name
            updateDynastyKingdom(player,"Luminara")
        else
            local id=getKingdom(player)
            if id then kingdoms[id].Members[tostring(player.UserId)]="Cidadão";updateDynastyKingdom(player,id) end
        end
        publish(player)
    end)
end
Players.PlayerAdded:Connect(setupPlayer)
for _,player in ipairs(Players:GetPlayers()) do setupPlayer(player) end
Players.PlayerRemoving:Connect(function(player) initialized[player.UserId]=nil;save() end)
task.spawn(function()
    while true do
        task.wait(15)
        local changed=false
        for id,state in pairs(kingdoms) do
            if state.War and state.War.EndsAt and state.War.EndsAt<=os.time() then
                local winner=(state.War.AttackerScore or 0)>=(state.War.DefenderScore or 0) and id or state.War.Target
                if kingdoms[winner] then
                    kingdoms[winner].Treasury=(kingdoms[winner].Treasury or 0)+10000
                    kingdoms[winner].WarWins=(kingdoms[winner].WarWins or 0)+1
                end
                Notice:FireAllClients("🏰 A guerra terminou! "..Catalog.Kingdoms[winner].Name.." venceu e recebeu 10.000 de ouro no tesouro.")
                state.War=nil;changed=true
            end
        end
        if changed or kingdomDirty then save() end
    end
end)
local function getTax(player:Player)
    local id=getKingdom(player)
    return id and math.clamp(tonumber(kingdoms[id].TaxRate) or 0,0,15) or 0
end
local function collectTax(player:Player,amount:number)
    local id=getKingdom(player);amount=math.max(0,math.floor(amount))
    if not id or amount<=0 then return end
    kingdoms[id].Treasury=math.min(999999999,(kingdoms[id].Treasury or 0)+amount)
    kingdomDirty=true
end
_G.EclipseKingdomAPI={GetRole=role,GetKingdom=getKingdom,GetTax=getTax,CollectTax=collectTax,AddWarScore=function(player:Player,kills:number)
    local id=getKingdom(player);if not id then return end
    for realm,state in pairs(kingdoms) do
        local war=state.War
        if war and (id==war.Attacker or id==war.Target) then
            local key=id==war.Attacker and "AttackerScore" or "DefenderScore"
            war[key]=(war[key] or 0)+math.max(0,kills)
            kingdomDirty=true
        end
    end
end}
task.spawn(function() task.wait(8);save() end)
print("[ECLIPSE] Kingdoms, thrones and war registry initialized.")
