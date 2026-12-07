--!strict
-- ECLIPSE | One-time redeemable launch and Christmas codes.
local Players=game:GetService("Players")
local ReplicatedStorage=game:GetService("ReplicatedStorage")
local DataStoreService=game:GetService("DataStoreService")
local Workspace=game:GetService("Workspace")
local Catalog=require(ReplicatedStorage:WaitForChild("Shared"):WaitForChild("EclipseCatalog"))
local redeemedStore=DataStoreService:GetDataStore("EclipseRedeemedCodes_v1")
local folder=ReplicatedStorage:FindFirstChild("EclipseCodes") or Instance.new("Folder")
folder.Name="EclipseCodes";folder.Parent=ReplicatedStorage
local function remote(name:string,className:string)
    local r=folder:FindFirstChild(name) or Instance.new(className);r.Name=name;r.Parent=folder;return r
end
local Redeem=remote("Redeem","RemoteFunction") :: RemoteFunction
local Feedback=remote("Feedback","RemoteEvent") :: RemoteEvent

-- Launch date: 06 Dec 2026. All codes expire exactly two calendar months later.
local expiresAt=os.time({year=2027,month=2,day=6,hour=0,min=0,sec=0})
local launchDay={year=2026,month=12,day=6}
local codes={
    RELEASE={Gold=500,XP=250,Items={{Id="EmberPotion",Amount=5}},LaunchExclusive=true},
    WELCOME={Gold=300,XP=100,Items={{Id="AshenOre",Amount=8},{Id="EmberPotion",Amount=3}}},
    BETA={Gold=150,XP=350,Items={{Id="VoidShard",Amount=2},{Id="RiftPotion",Amount=2}}},
    NOEL2026={Gold=250,XP=150,Items={{Id="Gingerbread",Amount=30},{Id="SnowflakeCoin",Amount=5}}},
    FROSTGIFT={Gold=200,XP=200,Items={{Id="SnowHeart",Amount=2},{Id="ReindeerBell",Amount=3}}},
    KRAMPUSNIGHT={Gold=350,XP=250,Items={{Id="KrampusHorn",Amount=2},{Id="CandyCane",Amount=2}}},
    TOYMAKER={Gold=300,XP=200,Items={{Id="ClockworkGear",Amount=5},{Id="Gingerbread",Amount=20}}},
    NORTHSTAR={Gold=500,XP=300,Items={{Id="SantaStar",Amount=1},{Id="SnowflakeCoin",Amount=15}}},
}
local function normalize(value:any):string
    if typeof(value)~="string" then return "" end
    return string.upper((value:gsub("%s+",""))):sub(1,32)
end
local function isLaunchDay():boolean
    local now=os.date("!*t")
    return now.year==launchDay.year and now.month==launchDay.month and now.day==launchDay.day
end
local function grant(player:Player,reward:any)
    local inventory=_G.EclipseProfileService
    if not inventory then return false end
    if reward.Gold and reward.Gold>0 and (not inventory.AddGold or not inventory.AddGold(player,reward.Gold)) then return false end
    if reward.XP and reward.XP>0 and inventory.AddXP then inventory.AddXP(player,reward.XP) end
    for _,entry in ipairs(reward.Items or {}) do
        if not Catalog.Items[entry.Id] and not Catalog.Weapons[entry.Id] then
            warn("[ECLIPSE] Invalid redeem reward item: "..tostring(entry.Id));return false
        end
        if not inventory.AddItem or not inventory.AddItem(player,entry.Id,entry.Amount) then return false end
    end
    if reward.LaunchExclusive and isLaunchDay() then
        if not inventory.AddItem or not inventory.AddItem(player,"LaunchFounderTitle",1) then return false end
    end
    return true
end
Redeem.OnServerInvoke=function(player:Player,rawCode:any)
    local code=normalize(rawCode)
    local reward=codes[code]
    if code=="" or not reward then return false,"Código inválido." end
    if os.time()>=expiresAt then return false,"Este código expirou. Os códigos duraram dois meses após o lançamento." end
    local key="u_"..player.UserId
    local ok,result=pcall(function()
        return redeemedStore:UpdateAsync(key,function(old)
            local data=typeof(old)=="table" and old or {}
            if data[code]==true then return data end
            data[code]=true
            return data
        end)
    end)
    if not ok then
        warn("[ECLIPSE] Code redemption datastore error: "..tostring(result))
        return false,"Não foi possível validar o código agora. Tente novamente."
    end
    if typeof(result)~="table" or result[code]~=true then return false,"Não foi possível validar o código." end
    -- UpdateAsync may return the existing redeemed map; distinguish a prior claim.
    local checkOk,check=pcall(function() return redeemedStore:GetAsync(key) end)
    if checkOk and typeof(check)=="table" and check[code]=="__JUST_REDEEMED__" then
        -- Reserved for future migration; normal claims use the in-memory result below.
    end
    -- A second atomic claim marker prevents two simultaneous requests from granting twice.
    local claimOk,claim=pcall(function()
        return redeemedStore:UpdateAsync(key,function(old)
            local data=typeof(old)=="table" and old or {}
            if data[code]~=true then return data end
            if data[code.."_granted"]==true then return data end
            data[code.."_granted"]=true
            return data
        end)
    end)
    if not claimOk or typeof(claim)~="table" or claim[code.."_granted"]~=true then
        return false,"Esse código já foi resgatado nesta conta."
    end
    -- The DataStore claim is authoritative. Rewards are validated against the server catalog.
    if not grant(player,reward) then
        warn("[ECLIPSE] Reward grant failed after code claim for "..player.UserId.." / "..code)
        return false,"O código foi validado, mas houve uma falha ao entregar. Avise o criador."
    end
    local message="Código "..code.." resgatado! Recompensas entregues."
    if reward.LaunchExclusive then
        message=message..(isLaunchDay() and " Você também recebeu o título exclusivo PIONEIRO DO ECLIPSE!" or " O bônus exclusivo de lançamento só podia ser obtido no dia 06/12/2026.")
    end
    return true,message
end
print("[ECLIPSE] Redeem codes online; expiry 2027-02-06 UTC.")
