--!strict
-- ECLIPSE | Persistent mount childhood, rarity-scaled maturation and care bonuses.
local Players=game:GetService("Players")
local ReplicatedStorage=game:GetService("ReplicatedStorage")
local DataStoreService=game:GetService("DataStoreService")
local Dynasty=require(ReplicatedStorage:WaitForChild("Shared"):WaitForChild("EclipseDynastyCatalog"))
local Base=require(ReplicatedStorage:WaitForChild("Shared"):WaitForChild("EclipseCatalog"))
local store=DataStoreService:GetDataStore("EclipseMountGrowth_v1")
local profiles:{[number]:any}={}
local loaded:{[number]:boolean}={}
local durations={
    Common=3600,
    Uncommon=7200,
    Rare=18000,
    Epic=36000,
    Legendary=64800,
    Mythic=129600,
    Demon=259200,
    Archangel=604800,
}
local stageScale={Baby=0.48,Juvenile=0.66,Adolescent=0.84,Adult=1}
local function definition(id:string)
    if id==Dynasty.OwnerMount.Id then return {Id=id,Name=Dynasty.OwnerMount.Name,Rarity="Archangel",Kind="Celestial"} end
    for _,tier in pairs(Dynasty.Mounts) do
        for _,entry in ipairs(tier) do if entry.Id==id then return entry end end
    end
    if Dynasty.EventMounts and Dynasty.EventMounts[id] then return Dynasty.EventMounts[id] end
    local base=Base.Mounts[id]
    if base then
        local rarity=id=="RiftDrake" and "Epic" or id=="MoonStag" and "Rare" or "Common"
        return {Id=id,Name=base.Name,Rarity=rarity,Kind=id=="RiftDrake" and "Drake" or id=="MoonStag" and "Stag" or "Horse"}
    end
    return nil
end
local function defaultProfile() return {Version=1,Mounts={}} end
local function sanitize(raw:any)
    local p=defaultProfile()
    if typeof(raw)=="table" and typeof(raw.Mounts)=="table" then
        for id,data in pairs(raw.Mounts) do
            if typeof(id)=="string" and definition(id) and typeof(data)=="table" then
                p.Mounts[id]={
                    StartedAt=math.max(0,math.floor(tonumber(data.StartedAt) or os.time())),
                    CareSeconds=math.clamp(math.floor(tonumber(data.CareSeconds) or 0),0,100000000),
                }
            end
        end
    end
    return p
end
local function save(player:Player)
    local p=profiles[player.UserId];if not p then return end
    local ok,err=pcall(function() store:SetAsync("u_"..player.UserId,p) end)
    if not ok then warn("[ECLIPSE] Mount growth save failed: "..tostring(err)) end
end
local function ensureLoaded(player:Player)
    local started=os.clock()
    while player.Parent and not loaded[player.UserId] and os.clock()-started<20 do task.wait(0.1) end
    if not profiles[player.UserId] then return nil end
    return profiles[player.UserId]
end
local function owned(player:Player,id:string)
    if id=="SovereignSeraph" and player.Name:lower()==Dynasty.Owner.Username:lower() then return true end
    local dynasty=_G.EclipseDynastyService
    local dd=dynasty and dynasty.GetData(player)
    if dd and dd.OwnedRollMounts and dd.OwnedRollMounts[id]==true then return true end
    local adventure=_G.EclipseAdventureService
    local ad=adventure and adventure.GetData(player)
    return ad and ad.OwnedMounts and ad.OwnedMounts[id]==true or false
end
local function ensureEntry(player:Player,id:string)
    local profile=ensureLoaded(player);if not profile then return nil end
    if not owned(player,id) then return nil end
    local def=definition(id);if not def then return nil end
    local data=profile.Mounts[id]
    if not data then
        data={StartedAt=os.time(),CareSeconds=0}
        profile.Mounts[id]=data
        task.spawn(save,player)
    end
    return data,def
end
local function getGrowth(player:Player,id:string)
    local data,def=ensureEntry(player,id)
    if not data or not def then return nil end
    local duration=durations[def.Rarity] or durations.Common
    local elapsed=math.max(0,os.time()-data.StartedAt)+(data.CareSeconds or 0)
    local progress=math.clamp(elapsed/duration,0,1)
    local stage=progress<0.25 and "Baby" or progress<0.55 and "Juvenile" or progress<0.85 and "Adolescent" or "Adult"
    return {
        Stage=stage,Progress=progress,Scale=stageScale[stage],Duration=duration,
        Remaining=math.max(0,duration-elapsed),Rarity=def.Rarity or "Common",
        Name=def.Name,Kind=def.Kind,CareSeconds=data.CareSeconds or 0,
    }
end
local function feed(player:Player,id:string,itemId:string)
    if typeof(itemId)~="string" then return false,"Alimento inválido." end
    local data,def=ensureEntry(player,id)
    if not data or not def then return false,"Esta montaria não pertence a você." end
    local growth=getGrowth(player,id)
    if not growth or growth.Stage=="Adult" then return false,"Essa montaria já cresceu completamente." end
    local allowed={Carrot=true,RawMeat=true,RiverFish=true,SilverCarp=true,Moonpetal=true,BeastCore=true,UnicornMane=true}
    if not allowed[itemId] then return false,"Esse alimento não serve para montarias." end
    local duration=growth.Duration
    local maxCare=math.floor(duration*0.4)
    local grant=math.floor(duration*0.035)
    local before=data.CareSeconds or 0
    if before>=maxCare then return false,"Sua montaria já recebeu o máximo de cuidados aceleradores." end
    local inventory=_G.EclipseProfileService
    if not inventory or not inventory.RemoveItem or not inventory.RemoveItem(player,itemId,1) then return false,"Você não possui esse alimento." end
    data.CareSeconds=math.min(maxCare,before+grant)
    task.spawn(save,player)
    local updated=getGrowth(player,id)
    return true,"Cuidado recebido! Crescimento: "..math.floor((updated and updated.Progress or 0)*100).."%."
end
Players.PlayerAdded:Connect(function(player)
    local ok,raw=pcall(function() return store:GetAsync("u_"..player.UserId) end)
    profiles[player.UserId]=sanitize(ok and raw or nil);loaded[player.UserId]=true
    if not ok then warn("[ECLIPSE] Mount growth data unavailable; new growth timers started.") end
    task.spawn(function()
        local started=os.clock()
        while player.Parent and os.clock()-started<45 do
            local adventure=_G.EclipseAdventureService
            local dynasty=_G.EclipseDynastyService
            if adventure and adventure.GetData(player) and dynasty and dynasty.GetData(player) then break end
            task.wait(0.25)
        end
        if not player.Parent then return end
        local adventure=_G.EclipseAdventureService
        local ad=adventure and adventure.GetData(player)
        if ad and ad.OwnedMounts then
            for id,ownedMount in pairs(ad.OwnedMounts) do if ownedMount then ensureEntry(player,id) end end
        end
        local dynasty=_G.EclipseDynastyService
        local dd=dynasty and dynasty.GetData(player)
        if dd and dd.OwnedRollMounts then
            for id,ownedMount in pairs(dd.OwnedRollMounts) do if ownedMount then ensureEntry(player,id) end end
        end
    end)
end)
Players.PlayerRemoving:Connect(function(player) save(player);profiles[player.UserId]=nil;loaded[player.UserId]=nil end)
game:BindToClose(function() for _,player in ipairs(Players:GetPlayers()) do save(player) end end)
_G.EclipseMountGrowthService={
    GetGrowth=getGrowth,
    Feed=feed,
    GetDuration=function(id:string) local d=definition(id);return d and (durations[d.Rarity] or durations.Common) or durations.Common end,
    Begin=function(player:Player,id:string) local d=ensureEntry(player,id);return d~=nil end,
}
print("[ECLIPSE] Mount growth service online. Rarity controls real-time maturation.")
