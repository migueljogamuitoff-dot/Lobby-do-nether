--!strict
-- ECLIPSE | Dungeon matchmaking. Requirements and payment are validated on the server.
local Players=game:GetService("Players")
local ReplicatedStorage=game:GetService("ReplicatedStorage")
local TeleportService=game:GetService("TeleportService")
local Catalog=require(ReplicatedStorage:WaitForChild("Shared"):WaitForChild("EclipseCatalog"))
local folder=ReplicatedStorage:FindFirstChild("EclipseDungeons") or Instance.new("Folder")
folder.Name="EclipseDungeons";folder.Parent=ReplicatedStorage
local function remote(name:string,className:string)
    local x=folder:FindFirstChild(name) or Instance.new(className);x.Name=name;x.Parent=folder;return x
end
local Action=remote("Action","RemoteEvent") :: RemoteEvent
local Notice=remote("Notice","RemoteEvent") :: RemoteEvent
local GetStatus=remote("GetStatus","RemoteFunction") :: RemoteFunction
local definitions={
    AshenCrypt={Name="Cripta das Cinzas",Level=10,Materials={DungeonKey=1,VoidShard=2},MinParty=1,MaxParty=4,Duration=18,Recommended=18},
    SunkenCathedral={Name="Catedral Submersa",Level=45,Materials={DungeonKey=1,SilverCarp=2,Moonpetal=2},MinParty=1,MaxParty=4,Duration=18,Recommended=55},
    AbyssGate={Name="Portão do Abismo",Level=120,Materials={DungeonKey=2,VoidEssence=4,IronOre=3},MinParty=1,MaxParty=4,Duration=22,Recommended=160},
    DragonSanctum={Name="Santuário do Dragão",Level=350,Materials={DungeonKey=3,BeastCore=8,RoyalSeal=1},MinParty=1,MaxParty=4,Duration=25,Recommended=420},
}
local queues:{[string]:{Players:{Player},OpenedAt:number,Busy:boolean}}={}
for id in pairs(definitions) do queues[id]={Players={},OpenedAt=0,Busy=false} end
local queuedByUser:{[number]:string}={}
local function api() return _G.EclipseProfileService end
local function validRequirements(player:Player,id:string)
    local def=definitions[id];if not def then return false,"Masmorra inválida." end
    if (player:GetAttribute("EclipseLevel") or 1)<def.Level then return false,"Nível mínimo: "..def.Level.."." end
    local service=api();if not service or not service.GetItemAmount then return false,"Inventário carregando." end
    for item,amount in pairs(def.Materials) do
        if service.GetItemAmount(player,item)<amount then return false,"Falta "..amount.."x "..item.."." end
    end
    return true,""
end
local function notify(players:{Player},message:string)
    for _,p in ipairs(players) do if p.Parent then Notice:FireClient(p,message) end end
end
local function refund(players:{Player},id:string)
    local service=api();if not service or not service.AddItem then return end
    for _,p in ipairs(players) do
        if p.Parent then for item,amount in pairs(definitions[id].Materials) do service.AddItem(p,item,amount) end end
    end
end
local function removeFromQueue(player:Player)
    local id=queuedByUser[player.UserId];if not id then return end
    queuedByUser[player.UserId]=nil
    local q=queues[id]
    if q then for i=#q.Players,1,-1 do if q.Players[i]==player then table.remove(q.Players,i) end end end
end
local function dispatch(id:string)
    local q=queues[id];local def=definitions[id]
    if not q or q.Busy then return end
    local party={}
    for _,p in ipairs(q.Players) do if p.Parent and queuedByUser[p.UserId]==id then table.insert(party,p) end end
    if #party==0 then q.Players={};q.OpenedAt=0;return end
    q.Busy=true
    local service=api()
    local allValid=true
    for _,p in ipairs(party) do
        local ok=validRequirements(p,id)
        if not ok then allValid=false;Notice:FireClient(p,"Requisitos não atendidos. Você saiu da fila.");removeFromQueue(p) end
    end
    if not allValid then
        q.Busy=false;task.defer(function() dispatch(id) end);return
    end
    -- Charge at launch time; roll back only the exact items already removed if a check fails.
    local deducted:{[Player]:{[string]:number}}={}
    for _,member in ipairs(party) do
        deducted[member]={}
        for item,amount in pairs(def.Materials) do
            if not service.RemoveItem(member,item,amount) then
                for refundPlayer,entries in pairs(deducted) do
                    for refundItem,refundAmount in pairs(entries) do
                        service.AddItem(refundPlayer,refundItem,refundAmount)
                    end
                end
                notify(party,"A expedição foi cancelada: os materiais mudaram durante a preparação. Tudo foi devolvido.")
                for _,queuedPlayer in ipairs(party) do removeFromQueue(queuedPlayer) end
                q.Players={};q.Busy=false;q.OpenedAt=0;return
            end
            deducted[member][item]=amount
        end
    end
    notify(party,"Portão aberto! Preparando a instância de "..def.Name..".")
    for _,p in ipairs(party) do queuedByUser[p.UserId]=nil end
    q.Players={};q.OpenedAt=0
    task.spawn(function()
        local ok,err=pcall(function()
            local code=TeleportService:ReserveServerAsync(game.PlaceId)
            local options=Instance.new("TeleportOptions")
            options.ReservedServerAccessCode=code
            options:SetTeleportData({EclipseDungeon=id,PartySize=#party,CreatedAt=os.time()})
            TeleportService:TeleportAsync(game.PlaceId,party,options)
        end)
        if not ok then
            warn("[ECLIPSE] Dungeon teleport failed: "..tostring(err))
            refund(party,id);notify(party,"Não foi possível abrir a instância. Seus materiais foram devolvidos.")
        end
        q.Busy=false
    end)
end
Action.OnServerEvent:Connect(function(player,action,id)
    if action=="Leave" then removeFromQueue(player);Notice:FireClient(player,"Você saiu da fila de masmorra.");return end
    if action~="Join" or typeof(id)~="string" then return end
    local q=queues[id];local def=definitions[id]
    if not q or not def or q.Busy then Notice:FireClient(player,"Esta masmorra não está aceitando jogadores agora.");return end
    local ok,reason=validRequirements(player,id)
    if not ok then Notice:FireClient(player,reason);return end
    if queuedByUser[player.UserId] then Notice:FireClient(player,"Você já está em uma fila.");return end
    if #q.Players>=def.MaxParty then Notice:FireClient(player,"A fila está cheia.");return end
    table.insert(q.Players,player);queuedByUser[player.UserId]=id
    if q.OpenedAt==0 then q.OpenedAt=os.clock() end
    notify(q.Players,"Fila: "..def.Name.." • "..#q.Players.."/"..def.MaxParty.." aventureiros")
    if #q.Players>=def.MaxParty then dispatch(id) end
end)
GetStatus.OnServerInvoke=function()
    local out={}
    for id,q in pairs(queues) do out[id]={Name=definitions[id].Name,Level=definitions[id].Level,Count=#q.Players,Max=definitions[id].MaxParty,Materials=definitions[id].Materials} end
    return out,definitions
end
Players.PlayerRemoving:Connect(removeFromQueue)
task.spawn(function()
    while true do
        task.wait(1)
        for id,q in pairs(queues) do
            if q.OpenedAt>0 and not q.Busy and os.clock()-q.OpenedAt>=definitions[id].Duration then dispatch(id) end
        end
    end
end)
print("[ECLIPSE] Dungeon matchmaking queues online.")
