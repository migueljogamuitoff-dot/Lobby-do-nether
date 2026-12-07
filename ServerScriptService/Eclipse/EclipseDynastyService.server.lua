--!strict
-- ECLIPSE | Server-authoritative rerolls, bloodlines, faith and daily church blessing.
local Players=game:GetService("Players")
local ReplicatedStorage=game:GetService("ReplicatedStorage")
local DataStoreService=game:GetService("DataStoreService")
local Workspace=game:GetService("Workspace")
local CollectionService=game:GetService("CollectionService")
local HttpService=game:GetService("HttpService")
local Catalog=require(ReplicatedStorage:WaitForChild("Shared"):WaitForChild("EclipseDynastyCatalog"))
local DynastyVisuals=require(script.Parent:WaitForChild("DynastyVisuals"))
local DynastyCombat=require(ReplicatedStorage:WaitForChild("Shared"):WaitForChild("DynastyCombatConfig"))
local store=DataStoreService:GetDataStore("EclipseDynastyProfiles_v1")
local faithStore=DataStoreService:GetDataStore("EclipseFaithRegistry_v1")
local profiles:{[number]:any}={}
local loaded:{[number]:boolean}={}
local folder=ReplicatedStorage:FindFirstChild("EclipseDynasty") or Instance.new("Folder")
folder.Name="EclipseDynasty";folder.Parent=ReplicatedStorage
local function remote(name:string,className:string)
    local r=folder:FindFirstChild(name) or Instance.new(className);r.Name=name;r.Parent=folder;return r
end
local GetData=remote("GetData","RemoteFunction") :: RemoteFunction
local Action=remote("Action","RemoteEvent") :: RemoteEvent
local Notice=remote("Notice","RemoteEvent") :: RemoteEvent
local Changed=remote("Changed","RemoteEvent") :: RemoteEvent

local function findEntry(category:string,id:string)
    local groups=(Catalog :: any)[category]
    if not groups then return nil end
    for _,tier in pairs(groups) do
        for _,item in ipairs(tier) do if item.Id==id then return item end end
    end
    if category=="Mounts" and Catalog.EventMounts and Catalog.EventMounts[id] then return Catalog.EventMounts[id] end
    local ownerCategory=category=="Races" and "Race" or category=="Clans" and "Clan" or category=="Families" and "Family" or category=="Religions" and "Religion"
    local privateDefinition=ownerCategory and Catalog.OwnerOnly and Catalog.OwnerOnly[ownerCategory]
    if privateDefinition and privateDefinition.Id==id then return privateDefinition end
    return nil
end
local function defaultData()
    return {Version=1,RaceVariant="Human",ClanVariant="AshenGuard",Family="CommonerLine",Religion="DawnPilgrims",
        Kingdom=nil,OwnedRollMounts={},Blessed=false,PrayerStreak=0,PrayedPhases={},PlayerReligionId=nil,PlayerReligionName=nil,
        Titles={},LastRoll={},CreatedReligionIds={},PlayerReligionBonus=nil,PlayerReligionRarity="Common"}
end
local function sanitize(raw:any)
    local d=defaultData()
    if typeof(raw)~="table" then return d end
    if findEntry("Races",tostring(raw.RaceVariant or "")) then d.RaceVariant=raw.RaceVariant end
    if findEntry("Clans",tostring(raw.ClanVariant or "")) then d.ClanVariant=raw.ClanVariant end
    if findEntry("Families",tostring(raw.Family or "")) then d.Family=raw.Family end
    if findEntry("Religions",tostring(raw.Religion or "")) then d.Religion=raw.Religion end
    if typeof(raw.Kingdom)=="string" and Catalog.Kingdoms[raw.Kingdom] then d.Kingdom=raw.Kingdom end
    if typeof(raw.OwnedRollMounts)=="table" then
        for id,v in pairs(raw.OwnedRollMounts) do if v==true and findEntry("Mounts",id) then d.OwnedRollMounts[id]=true end end
    end
    d.Blessed=raw.Blessed==true;d.PrayerStreak=math.max(0,math.floor(tonumber(raw.PrayerStreak) or 0))
    if typeof(raw.PrayedPhases)=="table" then d.PrayedPhases=raw.PrayedPhases end
    if typeof(raw.PlayerReligionId)=="string" then d.PlayerReligionId=raw.PlayerReligionId end
    if typeof(raw.PlayerReligionName)=="string" then d.PlayerReligionName=raw.PlayerReligionName end
    if typeof(raw.PlayerReligionBonus)=="table" then
        d.PlayerReligionBonus={}
        for key,value in pairs(raw.PlayerReligionBonus) do
            if typeof(key)=="string" and typeof(value)=="number" then d.PlayerReligionBonus[key]=math.clamp(value,0,500) end
        end
    end
    if typeof(raw.PlayerReligionRarity)=="string" and Catalog.Rarities[raw.PlayerReligionRarity] then d.PlayerReligionRarity=raw.PlayerReligionRarity end
    if typeof(raw.Titles)=="table" then d.Titles=raw.Titles end
    if typeof(raw.LastRoll)=="table" then d.LastRoll=raw.LastRoll end
    if typeof(raw.CreatedReligionIds)=="table" then d.CreatedReligionIds=raw.CreatedReligionIds end
    return d
end
local function save(player:Player)
    local d=profiles[player.UserId];if not d then return end
    local ok,err=pcall(function() store:SetAsync("u_"..player.UserId,d) end)
    if not ok then warn("[ECLIPSE] Dynasty save failed: "..tostring(err)) end
end
local function publish(player:Player)
    local d=profiles[player.UserId]
    if d then Changed:FireClient(player,d) end
end
local function getProfileAPI()
    return _G.EclipseProfileService
end
local function waitForCore(player:Player)
    local started=os.clock()
    while player.Parent and os.clock()-started<45 do
        local p=getProfileAPI()
        local a=_G.EclipseAdventureService
        if p and p.GetProfile and p.GetProfile(player) and a and a.GetData and a.GetData(player) then return p,a end
        task.wait(0.25)
    end
    return getProfileAPI(),_G.EclipseAdventureService
end
local function DynastyCombatStyleId(id:string)
    local available={Aurelia=true,Elyon=true,DemonKingBlood=true,Hellflame=true,AbyssDevourer=true,NightmareBorn=true,DreadSeraph=true}
    return available[id] and id or ""
end
local function applyBuffs(player:Player)
    local d=profiles[player.UserId];if not d then return end
    local total={Health=0,Strength=0,Endurance=0,Agility=0,Spirit=0,Stamina=0,Energy=0,Gold=0,Healing=0,Damage=0,Defense=0,Gathering=0,Mining=0,Fishing=0,Hunting=0,Trade=0}
    local dominantRarity="Common"
    local rarityRank={Common=1,Uncommon=2,Rare=3,Epic=4,Legendary=5,Mythic=6,Demon=7,Archangel=8}
    local sources={{"Races",d.RaceVariant},{"Clans",d.ClanVariant},{"Families",d.Family}}
    if not d.PlayerReligionId then table.insert(sources,{"Religions",d.Religion}) end
    local exclusive={}
    for _,pair in ipairs(sources) do
        local def=findEntry(pair[1],pair[2])
        if def and def.Bonus then
            local perk=Catalog.RarityPerks[def.Rarity] or Catalog.RarityPerks.Common
            for key,value in pairs(def.Bonus) do
                if total[key]~=nil then total[key]+=math.floor((tonumber(value) or 0)*perk.Multiplier) end
            end
            if (rarityRank[def.Rarity] or 1)>(rarityRank[dominantRarity] or 1) then dominantRarity=def.Rarity end
            local ability=Catalog.RarityAbility[def.Rarity]
            if ability then table.insert(exclusive,ability) end
        end
    end
    if d.PlayerReligionId and typeof(d.PlayerReligionBonus)=="table" then
        local rarity=d.PlayerReligionRarity or "Common"
        local perk=Catalog.RarityPerks[rarity] or Catalog.RarityPerks.Common
        for key,value in pairs(d.PlayerReligionBonus) do
            if total[key]~=nil then total[key]+=math.floor((tonumber(value) or 0)*perk.Multiplier) end
        end
        if (rarityRank[rarity] or 1)>(rarityRank[dominantRarity] or 1) then dominantRarity=rarity end
    end
    player:SetAttribute("EclipseDominantRarity",dominantRarity)
    player:SetAttribute("EclipseRarityPerk",(Catalog.RarityPerks[dominantRarity] or Catalog.RarityPerks.Common).Perk)
    player:SetAttribute("EclipseExclusiveAbilities",table.concat(exclusive,","))
    player:SetAttribute("EclipseDynastyDamage",total.Strength+total.Spirit*0.35)
    player:SetAttribute("EclipseDynastyDefense",total.Endurance+total.Health*0.15)
    player:SetAttribute("EclipseDynastyEnergy",total.Energy+total.Spirit)
    player:SetAttribute("EclipseDynastyGoldBonus",total.Gold)
    player:SetAttribute("EclipseDynastyHealing",total.Healing)
    player:SetAttribute("EclipseDynastyGathering",total.Gathering+total.Mining+total.Fishing+total.Hunting)
    player:SetAttribute("EclipseDynastyMining",total.Mining)
    player:SetAttribute("EclipseDynastyFishing",total.Fishing)
    player:SetAttribute("EclipseDynastyHunting",total.Hunting)
    player:SetAttribute("EclipseDynastyTrade",total.Trade)
    local raceVisualId=d.RaceVariant
    local character=player.Character
    if character and character:GetAttribute("EclipseDynastyVisualId")~=raceVisualId then
        DynastyVisuals.Apply(character,"Races",raceVisualId)
        character:SetAttribute("EclipseDynastyVisualId",raceVisualId)
    end
    local isOwner=player.Name:lower()==Catalog.Owner.Username:lower()
    if d.Blessed or isOwner then dominantRarity="Archangel" end
    player:SetAttribute("EclipseDominantRarity",dominantRarity)
    player:SetAttribute("EclipseRarityPerk",(Catalog.RarityPerks[dominantRarity] or Catalog.RarityPerks.Common).Perk)
    local combatPerk=Catalog.RarityCombatPerks[dominantRarity] or Catalog.RarityCombatPerks.Common
    player:SetAttribute("EclipseRarityDamageMultiplier",isOwner and 100 or combatPerk.Damage)
    player:SetAttribute("EclipseRarityEnergyRegen",isOwner and 100 or combatPerk.EnergyRegen)
    player:SetAttribute("EclipseRarityHealthRegen",isOwner and 100 or combatPerk.HealthRegen)
    player:SetAttribute("EclipseRarityElementalGuard",isOwner and 0.95 or combatPerk.ElementalGuard)
    player:SetAttribute("EclipseRarityGatherChance",isOwner and 1 or combatPerk.GatherChance)
    if d.Blessed or isOwner then
        total.Health+=1000;total.Strength+=1000;total.Endurance+=1000;total.Agility+=1000;total.Spirit+=1000
        total.Stamina+=1000;total.Energy+=1000;total.Healing+=1000
    end
    if isOwner then
        for key in pairs(total) do total[key]=999999 end
        player:SetAttribute("EclipseOwner",true)
        player:SetAttribute("EclipseTitle",Catalog.Owner.Title)
    elseif d.Blessed then
        player:SetAttribute("EclipseTitle","Santo")
    end
    local character=player.Character
    if character and isOwner and character:GetAttribute("EclipseDynastyVisualId")~="FirstCreator" then
        DynastyVisuals.Apply(character,"Races","FirstCreator")
        character:SetAttribute("EclipseDynastyVisualId","FirstCreator")
    end
    for key,value in pairs(total) do player:SetAttribute("EclipseDynasty"..key,value) end
    player:SetAttribute("EclipseDynastyDamage",isOwner and 1000000000 or (total.Strength+total.Spirit*0.35))
    player:SetAttribute("EclipseDynastyDefense",total.Endurance+total.Health*0.15)
    player:SetAttribute("EclipseDynastyEnergy",total.Energy+total.Spirit)
    player:SetAttribute("EclipseDynastyGoldBonus",total.Gold)
    player:SetAttribute("EclipseDynastyHealing",total.Healing)
    local race=findEntry("Races",d.RaceVariant)
    local clan=findEntry("Clans",d.ClanVariant)
    local family=findEntry("Families",d.Family)
    local religion=findEntry("Religions",d.Religion)
    player:SetAttribute("EclipseRaceVariant",d.RaceVariant)
    local combatStyleId=DynastyCombatStyleId(d.RaceVariant)
    player:SetAttribute("EclipseCombatStyle",combatStyleId)
    player:SetAttribute("EclipseCombatStyleName",combatStyleId~="" and (DynastyCombat.Get(combatStyleId).Name) or "Combate Comum")
    if player.Character then player.Character:SetAttribute("EclipseCombatStyle",player:GetAttribute("EclipseCombatStyle")) end
    player:SetAttribute("EclipseClanVariant",d.ClanVariant)
    player:SetAttribute("EclipseFamily",d.Family)
    player:SetAttribute("EclipseReligion",d.PlayerReligionName or (religion and religion.Name) or "Sem religião")
    player:SetAttribute("EclipseRaceRarity",race and race.Rarity or "Common")
    player:SetAttribute("EclipseClanRarity",clan and clan.Rarity or "Common")
    player:SetAttribute("EclipseFamilyRarity",family and family.Rarity or "Common")
    player:SetAttribute("EclipseReligionRarity",d.PlayerReligionId and (d.PlayerReligionRarity or "Common") or (religion and religion.Rarity or "Common"))
    local canFly=isOwner or d.RaceVariant=="FirstCreator" or d.RaceVariant=="Aurelia" or d.RaceVariant=="Elyon" or d.RaceVariant=="DreadSeraph"
    player:SetAttribute("EclipseCanFly",canFly)
    player:SetAttribute("EclipseBlessed",d.Blessed or isOwner)
    player:SetAttribute("EclipsePrayerStreak",d.PrayerStreak)
    local adventure=_G.EclipseAdventureService
    if adventure and adventure.RefreshStats then adventure.RefreshStats(player) end
end
task.spawn(function()
    while true do
        task.wait(2)
        for _,player in ipairs(Players:GetPlayers()) do
            local character=player.Character
            local humanoid=character and character:FindFirstChildOfClass("Humanoid")
            local regen=player:GetAttribute("EclipseRarityHealthRegen") or 0
            if humanoid and humanoid.Health>0 and humanoid.Health<humanoid.MaxHealth and regen>0 then
                humanoid.Health=math.min(humanoid.MaxHealth,humanoid.Health+regen*2)
            end
        end
    end
end)
local function getFaithRegistry()
    local ok,value=pcall(function() return faithStore:GetAsync("all") end)
    return ok and typeof(value)=="table" and value or {}
end
local function publishFull(player:Player)
    local d=profiles[player.UserId]
    if d then Changed:FireClient(player,d,getFaithRegistry()) end
end
local function rarityPick(category:string)
    local ticket=math.random(1,Catalog.TotalTickets)
    local selected="Common"
    local cumulative=0
    for _,rarity in ipairs(Catalog.RarityOrder) do
        cumulative+=Catalog.Rarities[rarity].Tickets
        if ticket<=cumulative then selected=rarity;break end
    end
    local list=(Catalog :: any)[category][selected]
    if not list or #list==0 then return nil end
    if category=="Mounts" then
        local eligible={}
        for _,entry in ipairs(list) do if entry.Rollable~=false then table.insert(eligible,entry) end end
        list=eligible
    end
    if #list==0 then return nil end
    local totalWeight=0
    for _,entry in ipairs(list) do totalWeight+=math.max(0,tonumber(entry.RollWeight) or 1) end
    if totalWeight<=0 then return list[math.random(1,#list)] end
    local ticket=math.random()*totalWeight
    local cumulative=0
    for _,entry in ipairs(list) do
        cumulative+=math.max(0,tonumber(entry.RollWeight) or 1)
        if ticket<=cumulative then return entry end
    end
    return list[#list]
end
local function announce(player:Player,message:string)
    Notice:FireClient(player,message)
end
local function grantOwner(player:Player)
    local d=profiles[player.UserId];if not d then return end
    d.RaceVariant="FirstCreator";d.ClanVariant="OwnerClan";d.Family="OwnerFamily";d.Religion="OwnerReligion"
    d.Blessed=true;d.PrayerStreak=999999
    d.OwnedRollMounts={}
    for _,tier in pairs(Catalog.Mounts) do for _,m in ipairs(tier) do d.OwnedRollMounts[m.Id]=true end end
    for id in pairs(Catalog.EventMounts or {}) do d.OwnedRollMounts[id]=true end
    d.OwnedRollMounts[Catalog.OwnerMount.Id]=true
    local _,adventure=waitForCore(player)
    local adventureData=adventure and adventure.GetData(player)
    if adventureData then
        adventureData.Race="Sylvan";adventureData.RaceChosen=true;adventureData.Clan="Rift"
        for id in pairs(adventureData.OwnedArmors or {}) do adventureData.OwnedArmors[id]=true end
        for id in pairs(adventureData.OwnedMounts or {}) do adventureData.OwnedMounts[id]=true end
        for id in pairs(adventureData.OwnedGliders or {}) do adventureData.OwnedGliders[id]=true end
        for id in pairs(require(ReplicatedStorage.Shared.EclipseCatalog).Armors) do adventureData.OwnedArmors[id]=true end
        for id in pairs(require(ReplicatedStorage.Shared.EclipseCatalog).Mounts) do adventureData.OwnedMounts[id]=true end
        for id in pairs(require(ReplicatedStorage.Shared.EclipseCatalog).Gliders) do adventureData.OwnedGliders[id]=true end
        adventure.RefreshStats(player)
    end
    local profileAPI=getProfileAPI()
    local inventory=profileAPI and profileAPI.GetProfile(player)
    if inventory and profileAPI.AddItem then
        local baseCatalog=require(ReplicatedStorage.Shared.EclipseCatalog)
        for id in pairs(baseCatalog.Items) do profileAPI.AddItem(player,id,1) end
        for id in pairs(baseCatalog.Weapons) do profileAPI.AddItem(player,id,1) end
        for id in pairs(baseCatalog.Items) do
            local entry=findEntry("Mounts",id)
            if entry then d.OwnedRollMounts[id]=true end
        end
    end
    local growth=_G.EclipseMountGrowthService
    if growth and growth.Begin then
        for id in pairs(d.OwnedRollMounts) do growth.Begin(player,id) end
    end
    applyBuffs(player);publishFull(player);task.spawn(save,player)
end

local function localPhase()
    local utc=os.time()
    local localStamp=utc-3*60*60
    local t=os.date("!*t",localStamp)
    local phase
    if t.hour>=6 and t.hour<12 then phase="Manhã"
    elseif t.hour>=12 and t.hour<18 then phase="Tarde"
    else phase="Noite" end
    local day=os.date("!%Y-%m-%d",localStamp)
    if phase=="Noite" and t.hour<6 then day=os.date("!%Y-%m-%d",localStamp-86400) end
    return day,phase
end
local function nearChurch(player:Player)
    local char=player.Character;local root=char and char:FindFirstChild("HumanoidRootPart") :: BasePart?
    if not root then return false end
    for _,obj in ipairs(CollectionService:GetTagged("EclipseChurchAltar")) do
        if obj:IsA("BasePart") and (obj.Position-root.Position).Magnitude<=18 then return true end
    end
    return false
end
local function pray(player:Player)
    local d=profiles[player.UserId];if not d then return end
    if player.Name:lower()==Catalog.Owner.Username:lower() then
        d.Blessed=true;applyBuffs(player);announce(player,"Você já carrega o título Arcanjo de Deus. A bênção eterna está ativa.");return
    end
    if not nearChurch(player) then announce(player,"Você precisa estar diante do altar de uma igreja para orar.");return end
    local day,phase=localPhase();local key=day..":"..phase
    if d.PrayedPhases[key] then announce(player,"Você já orou durante a fase "..phase.." de hoje. Volte na próxima fase da vida real.");return end
    d.PrayedPhases[key]=true;d.PrayerStreak+=1
    local chance=math.min(0.001+(d.PrayerStreak-1)*0.0002,0.05)
    local chosen=math.random()<chance
    if chosen then
        d.Blessed=true;d.Titles.Santo=true
        local api=getProfileAPI()
        if api and api.AddItem then api.AddItem(player,"BlessedSigil",1) end
        announce(player,"✨ VOCÊ FOI ESCOLHIDO! A Igreja reconhece um Santo. Todos os seus atributos foram abençoados.")
    else
        announce(player,"Sua oração foi ouvida. Chance atual de ser escolhido: "..string.format("%.3f",chance*100).."% • Próxima fase: "..phase..".")
    end
    applyBuffs(player);publishFull(player);task.spawn(save,player)
end
local function roll(player:Player,category:string)
    local d=profiles[player.UserId];if not d then return end
    local categoryMap={Race="Races",Clan="Clans",Family="Families",Religion="Religions",Mount="Mounts"}
    local key=categoryMap[category];if not key then return end
    local api=getProfileAPI()
    local isOwner=player.Name:lower()==Catalog.Owner.Username:lower()
    local cost=Catalog.RollCosts[category] or 0
    if not isOwner and (not api or not api.SpendGold or not api.SpendGold(player,cost)) then
        announce(player,"O rerrol custa "..cost.." de ouro. Junte moedas ou peça ao rei uma recompensa.");return
    end
    local result=rarityPick(key);if not result then return end
    if category=="Race" then
        d.RaceVariant=result.Id
        local adv=_G.EclipseAdventureService;local ad=adv and adv.GetData(player)
        if ad and result.Base then ad.Race=result.Base;ad.RaceChosen=true;adv.RefreshStats(player) end
    elseif category=="Clan" then
        d.ClanVariant=result.Id
        local adv=_G.EclipseAdventureService;local ad=adv and adv.GetData(player)
        if ad and result.Base then ad.Clan=result.Base;adv.RefreshStats(player) end
    elseif category=="Family" then d.Family=result.Id
    elseif category=="Religion" then d.Religion=result.Id;d.PlayerReligionId=nil;d.PlayerReligionName=nil;d.PlayerReligionBonus=nil;d.PlayerReligionRarity="Common"
    elseif category=="Mount" then
        d.OwnedRollMounts[result.Id]=true
        local growth=_G.EclipseMountGrowthService
        if growth and growth.Begin then growth.Begin(player,result.Id) end
        local adv=_G.EclipseAdventureService;local ad=adv and adv.GetData(player)
        if ad then ad.OwnedMounts[result.Id]=true end
    end
    d.LastRoll[category]=os.time()
    applyBuffs(player);publishFull(player);task.spawn(save,player)
    announce(player,"RERROL "..category..": "..result.Name.." • "..Catalog.Rarities[result.Rarity].Name.." ("..tostring(Catalog.Rarities[result.Rarity].Chance).."% )")
end

local function createReligion(player:Player,name:string)
    local d=profiles[player.UserId];if not d then return end
    name=name:gsub("[%c]",""):gsub("^%s+",""):gsub("%s+$","")
    if #name<3 or #name>28 or not name:match("^[%wÀ-ÿ%s%-']+$") then announce(player,"Nome inválido: use de 3 a 28 letras.");return end
    local api=getProfileAPI();local owner=player.Name:lower()==Catalog.Owner.Username:lower()
    if not owner and (not api or not api.SpendGold(player,10000)) then announce(player,"Criar uma religião custa 10.000 de ouro.");return end
    local id=HttpService:GenerateGUID(false)
    local registry=getFaithRegistry()
    local faith={Id=id,Name=name,Founder=player.UserId,FounderName=player.Name,Members=1,CreatedAt=os.time(),Rarity="Common",Bonus={Spirit=5,Healing=3,Stamina=3}}
    registry[id]=faith
    local ok,err=pcall(function()
        faithStore:UpdateAsync("all",function(old)
            local current=typeof(old)=="table" and old or {}
            if # ({} ) >= 999999 then return current end
            current[id]=faith;return current
        end)
    end)
    if not ok then if not owner and api then api.AddGold(player,10000) end;warn("[ECLIPSE] Faith save failed: "..tostring(err));announce(player,"Não foi possível registrar sua religião. O ouro foi devolvido.");return end
    d.PlayerReligionId=id;d.PlayerReligionName=name;d.PlayerReligionBonus=faith.Bonus;d.PlayerReligionRarity=faith.Rarity
    table.insert(d.CreatedReligionIds,id);applyBuffs(player);publishFull(player);task.spawn(save,player)
    announce(player,"A religião "..name.." foi fundada! Outros aventureiros podem se juntar a ela.")
end
local function joinReligion(player:Player,id:string)
    local registry=getFaithRegistry();local faith=registry[id]
    if not faith then announce(player,"Essa religião não existe mais.");return end
    local d=profiles[player.UserId];if not d then return end
    d.PlayerReligionId=id;d.PlayerReligionName=faith.Name;d.PlayerReligionBonus=faith.Bonus or {Spirit=5,Healing=3};d.PlayerReligionRarity=faith.Rarity or "Common"
    pcall(function()
        faithStore:UpdateAsync("all",function(old)
            local current=typeof(old)=="table" and old or {}
            if current[id] then current[id].Members=(current[id].Members or 0)+1 end
            return current
        end)
    end)
    applyBuffs(player);publishFull(player);task.spawn(save,player)
    announce(player,"Você se juntou à religião "..faith.Name..".")
end

GetData.OnServerInvoke=function(player)
    local started=os.clock()
    while player.Parent and not loaded[player.UserId] and os.clock()-started<20 do task.wait(0.1) end
    local d=profiles[player.UserId] or defaultData()
    return d,getFaithRegistry()
end
Action.OnServerEvent:Connect(function(player,action,value)
    if typeof(action)~="string" then return end
    if action=="Roll" and typeof(value)=="string" then roll(player,value)
    elseif action=="Pray" then pray(player)
    elseif action=="CreateReligion" and typeof(value)=="string" then createReligion(player,value)
    elseif action=="JoinReligion" and typeof(value)=="string" then joinReligion(player,value) end
end)

Players.PlayerAdded:Connect(function(player)
    local ok,raw=pcall(function() return store:GetAsync("u_"..player.UserId) end)
    profiles[player.UserId]=sanitize(ok and raw or nil);loaded[player.UserId]=true
    if not ok then warn("[ECLIPSE] Dynasty data unavailable; safe defaults loaded.") end
    if player.Name:lower()==Catalog.Owner.Username:lower() then
        task.spawn(grantOwner,player)
    else
        task.spawn(function()
            waitForCore(player);applyBuffs(player);publishFull(player)
        end)
    end
    player.CharacterAdded:Connect(function()
        task.wait(0.65);applyBuffs(player)
    end)
end)
Players.PlayerRemoving:Connect(function(player) save(player);profiles[player.UserId]=nil;loaded[player.UserId]=nil end)
game:BindToClose(function() for _,player in ipairs(Players:GetPlayers()) do save(player) end end)

local API={}
function API.GetData(player:Player) return profiles[player.UserId] end
function API.GetMount(player:Player,id:string)
    local d=profiles[player.UserId]
    if not d then return false end
    if id==Catalog.OwnerMount.Id then return player.Name:lower()==Catalog.Owner.Username:lower() end
    return d.OwnedRollMounts[id]==true
end
function API.OwnMount(player:Player,id:string)
    local d=profiles[player.UserId]
    if not d or not findEntry("Mounts",id) then return false end
    d.OwnedRollMounts[id]=true
    local growth=_G.EclipseMountGrowthService
    if growth and growth.Begin then growth.Begin(player,id) end
    applyBuffs(player);publishFull(player);task.spawn(save,player);return true
end
function API.Refresh(player:Player) applyBuffs(player);publishFull(player) end
function API.Save(player:Player) task.spawn(save,player) end
function API.IsOwner(player:Player) return player.Name:lower()==Catalog.Owner.Username:lower() end
_G.EclipseDynastyService=API
print("[ECLIPSE] Dynasty, rarity and real-time church system online.")
