--!strict
-- ECLIPSE | Character sheet, race/clan, armor weight and server-owned stamina.
local Players=game:GetService("Players")
local ReplicatedStorage=game:GetService("ReplicatedStorage")
local DataStoreService=game:GetService("DataStoreService")
local Catalog=require(ReplicatedStorage:WaitForChild("Shared"):WaitForChild("EclipseCatalog"))
local ArmorVisuals=require(script.Parent:WaitForChild("ArmorVisuals"))
local RaceVisuals=require(script.Parent:WaitForChild("RaceVisuals"))
local store=DataStoreService:GetDataStore("EclipseAdventureData_v1")
local profiles:{[number]:any}={}
local loaded:{[number]:boolean}={}
local folder=ReplicatedStorage:FindFirstChild("EclipseAdventure") or Instance.new("Folder")
folder.Name="EclipseAdventure";folder.Parent=ReplicatedStorage
local function remote(name:string,className:string)
    local r=folder:FindFirstChild(name) or Instance.new(className);r.Name=name;r.Parent=folder;return r
end
local GetData=remote("GetData","RemoteFunction") :: RemoteFunction
local Changed=remote("Changed","RemoteEvent") :: RemoteEvent
local Action=remote("Action","RemoteEvent") :: RemoteEvent
local TraversalState=remote("TraversalState","RemoteEvent") :: RemoteEvent

local function defaultData()
    return {Race="Human",RaceChosen=false,Class="",Clan="None",Armor="Traveler",Stats={Strength=0,Endurance=0,Agility=0,Spirit=0,Luck=0,Stealth=0,Intelligence=0,Defense=0,Vitality=0,Stamina=0},
        OwnedArmors={Traveler=true},OwnedMounts={AshenSteed=true},OwnedGliders={WandererGlider=true},
        ActiveQuest=nil,QuestProgress={},CompletedQuests={}}
end
local function sanitize(data:any)
    local d=defaultData();if typeof(data)~="table" then return d end
    if Catalog.Races[data.Race] then d.Race=data.Race end
    d.RaceChosen=data.RaceChosen==true
    if data.Class=="Archer" or data.Class=="Warrior" or data.Class=="Tank" or data.Class=="Mage" or data.Class=="Necromancer" or data.Class=="Assassin" or data.Class=="Medic" or data.Class=="Miner" or data.Class=="BeastTamer" or data.Class=="Smith" then d.Class=data.Class end
    if Catalog.Clans[data.Clan] then d.Clan=data.Clan end
    if Catalog.Armors[data.Armor] then d.Armor=data.Armor end
    if typeof(data.Stats)=="table" then
        for key in pairs(d.Stats) do d.Stats[key]=math.clamp(math.floor(tonumber(data.Stats[key]) or 0),0,100) end
    end
    if typeof(data.OwnedArmors)=="table" then
        for id,value in pairs(data.OwnedArmors) do if Catalog.Armors[id] and value==true then d.OwnedArmors[id]=true end end
    end
    for key in pairs(d.OwnedMounts) do d.OwnedMounts[key]=true end
    if typeof(data.OwnedMounts)=="table" then for id,value in pairs(data.OwnedMounts) do if Catalog.Mounts[id] and value==true then d.OwnedMounts[id]=true end end end
    if typeof(data.OwnedGliders)=="table" then for id,value in pairs(data.OwnedGliders) do if Catalog.Gliders[id] and value==true then d.OwnedGliders[id]=true end end end
    if typeof(data.ActiveQuest)=="string" and Catalog.Quests[data.ActiveQuest] then d.ActiveQuest=data.ActiveQuest end
    if typeof(data.QuestProgress)=="table" then d.QuestProgress=data.QuestProgress end
    if typeof(data.CompletedQuests)=="table" then d.CompletedQuests=data.CompletedQuests end
    return d
end
local function save(player:Player)
    local d=profiles[player.UserId];if not d then return end
    local ok,err=pcall(function() store:SetAsync("u_"..player.UserId,d) end)
    if not ok then warn("[ECLIPSE] Character data save failed: "..tostring(err)) end
end
local function publish(player:Player)
    local d=profiles[player.UserId];if d then Changed:FireClient(player,d) end
end

local function toggleWorldStatus(player:Player,on:boolean)
    local char=player.Character;local hum=char and char:FindFirstChildOfClass("Humanoid")
    local root=char and char:FindFirstChild("HumanoidRootPart") :: BasePart?;local d=profiles[player.UserId]
    if not char or not hum or not root or not d then return end
    local old=root:FindFirstChild("EclipseWorldStatus")
    if not on then
        if old then old:Destroy() end
        hum.WalkSpeed=hum:GetAttribute("EclipseStatusWalkSpeed") or 16
        hum.JumpPower=hum:GetAttribute("EclipseStatusJumpPower") or 50
        hum.JumpHeight=hum:GetAttribute("EclipseStatusJumpHeight") or 7.2
        hum.AutoRotate=hum:GetAttribute("EclipseStatusAutoRotate")~=false
        root.Anchored=root:GetAttribute("EclipseStatusAnchored")==true;root:SetAttribute("EclipseStatusAnchored",nil)
        char:SetAttribute("EclipseStatusOpen",false);return
    end
    if old then old:Destroy() end
    hum:SetAttribute("EclipseStatusWalkSpeed",hum.WalkSpeed);hum:SetAttribute("EclipseStatusJumpPower",hum.JumpPower)
    hum:SetAttribute("EclipseStatusJumpHeight",hum.JumpHeight);hum:SetAttribute("EclipseStatusAutoRotate",hum.AutoRotate)
    hum.WalkSpeed=0;hum.JumpPower=0;hum.JumpHeight=0;hum.AutoRotate=false;root.AssemblyLinearVelocity=Vector3.zero
    root:SetAttribute("EclipseStatusAnchored",root.Anchored);root.Anchored=true
    char:SetAttribute("EclipseStatusOpen",true)
    local gui=Instance.new("BillboardGui");gui.Name="EclipseWorldStatus";gui.Adornee=root;gui.Size=UDim2.fromOffset(360,242)
    gui.StudsOffset=Vector3.new(0,5.2,0);gui.MaxDistance=85;gui.AlwaysOnTop=false;gui.Parent=root
    local frame=Instance.new("Frame");frame.Size=UDim2.fromScale(1,1);frame.BackgroundColor3=Color3.fromRGB(14,12,25);frame.BackgroundTransparency=0.12;frame.BorderSizePixel=0;frame.Parent=gui
    local corner=Instance.new("UICorner");corner.CornerRadius=UDim.new(0,12);corner.Parent=frame
    local stroke=Instance.new("UIStroke");stroke.Color=Color3.fromRGB(157,119,211);stroke.Thickness=1.5;stroke.Parent=frame
    local title=Instance.new("TextLabel");title.Size=UDim2.new(1,-18,0,32);title.Position=UDim2.fromOffset(9,7);title.BackgroundTransparency=1
    title.Text="✦ STATUS DO AVENTUREIRO ✦";title.TextColor3=Color3.fromRGB(235,210,255);title.Font=Enum.Font.GothamBlack;title.TextSize=16;title.Parent=frame
    local names={Archer="ARQUEIRO",Warrior="GUERREIRO",Tank="TANQUE",Mage="MAGO",Necromancer="NECROMANTE",Assassin="ASSASSINO",Medic="MÉDICO",Miner="MINERADOR",BeastTamer="DOMADOR",Smith="FERREIRO",Owner="DONO"}
    local s=d.Stats;local profile=_G.EclipseProfileService and _G.EclipseProfileService.GetProfile(player)
    local body=Instance.new("TextLabel");body.Size=UDim2.new(1,-24,1,-52);body.Position=UDim2.fromOffset(12,43);body.BackgroundTransparency=1
    body.TextXAlignment=Enum.TextXAlignment.Left;body.TextYAlignment=Enum.TextYAlignment.Top;body.TextColor3=Color3.fromRGB(235,231,245)
    body.Font=Enum.Font.GothamMedium;body.TextSize=14;body.TextWrapped=true;body.RichText=true
    body.Text=string.format("<b>Classe:</b> %s     <b>Nível:</b> %d\n<b>Raça:</b> %s\n\n<b>FORÇA</b> %d    <b>DEFESA</b> %d\n<b>VIDA</b> %d    <b>STAMINA</b> %d\n<b>AGILIDADE</b> %d    <b>INTELIGÊNCIA</b> %d\n<b>SORTE</b> %d    <b>FURTIVIDADE</b> %d\n<b>ESPÍRITO</b> %d    <b>VIGOR</b> %d\n\n<font color='#C9A5F2'>Pontos disponíveis: %d</font>",
        names[player:GetAttribute("EclipseClass") or d.Class] or "AVENTUREIRO",player:GetAttribute("EclipseLevel") or 1,d.Race,
        s.Strength or 0,s.Defense or 0,s.Vitality or 0,s.Stamina or 0,s.Agility or 0,s.Intelligence or 0,s.Luck or 0,s.Stealth or 0,s.Spirit or 0,s.Endurance or 0,
        profile and profile.SkillPoints or 0)
    body.Parent=frame
end
local function applyStats(player:Player)
    local d=profiles[player.UserId];if not d then return end
    local race=Catalog.Races[d.Race];local armor=Catalog.Armors[d.Armor]
    local clan=Catalog.Clans[d.Clan];local bonus=clan and clan.Bonus or {}
    local stats=d.Stats;local weight=armor.Weight
    local passive={MaxHealth=0,DamageReduction=0,EnergyCostMultiplier=1,CounterDamage=1,ComboDamage=1,PoiseDamage=1,LastStand=false}
    local profileService=_G.EclipseProfileService
    local profile=profileService and profileService.GetProfile(player)
    if profile and profile.UnlockedSkills then
        for treeId,tree in pairs(Catalog.SkillTrees) do
            for nodeId,node in pairs(tree.Nodes) do
                if profile.UnlockedSkills[nodeId] and node.Passive then
                    for key,value in pairs(node.Passive) do
                        if key=="EnergyCostMultiplier" then passive[key]*=value
                        elseif key=="CounterDamage" or key=="ComboDamage" or key=="PoiseDamage" then passive[key]=math.max(passive[key],value)
                        elseif key=="LastStand" then passive[key]=value
                        else passive[key]=(passive[key] or 0)+value end
                    end
                end
            end
        end
    end
    local weaponId=profile and profile.Equipment and profile.Equipment.Weapon
    local level=profile and profile.Level or 1
    local weaponWeight=weaponId=="Kingsbane" and 14 or weaponId=="HollowSpear" and 8 or weaponId=="Moonfang" and 4 or 2
    weight=(weight+weaponWeight)/(race.Carry or 1)
    local dynastyHealth=player:GetAttribute("EclipseDynastyHealth") or 0
    local dynastyStrength=player:GetAttribute("EclipseDynastyStrength") or 0
    local dynastyEndurance=player:GetAttribute("EclipseDynastyEndurance") or 0
    local dynastyAgility=player:GetAttribute("EclipseDynastyAgility") or 0
    local dynastySpirit=player:GetAttribute("EclipseDynastySpirit") or 0
    local dynastyStamina=player:GetAttribute("EclipseDynastyStamina") or 0
    local potionStamina=player:GetAttribute("EclipsePotionStaminaBonus") or 0
    local potionEndurance=player:GetAttribute("EclipsePotionEnduranceBonus") or 0
    local maxStamina=(race.Stamina or 100)+(stats.Endurance+potionEndurance)*5+(stats.Stamina+potionStamina)*7+math.max(0,level-1)*0.35+dynastyStamina+dynastyEndurance*0.25
    player:SetAttribute("EclipseLevel",level)
    player:SetAttribute("EclipseRace",d.Race)
    local owner=player.Name=="miguelff7_83738"
    player:SetAttribute("EclipseOwner",owner)
    player:SetAttribute("EclipseClass",owner and "Owner" or d.Class)
    local classStats={Medic={Damage=0.88,AbilityDamage=1.22,Range=1,Defense=1},Miner={Damage=0.95,AbilityDamage=0.95,Range=1,Defense=1.08},BeastTamer={Damage=0.96,AbilityDamage=1.05,Range=1,Defense=1},Smith={Damage=1.08,AbilityDamage=0.98,Range=1,Defense=1.05},Archer={Damage=1,AbilityDamage=1.08,Range=1.25,Defense=1},Warrior={Damage=1.08,AbilityDamage=1.08,Range=1,Defense=1},Tank={Damage=0.92,AbilityDamage=0.92,Range=1,Defense=0.72},Mage={Damage=1,AbilityDamage=1.08,Range=1.2,Defense=1},Necromancer={Damage=1,AbilityDamage=1.04,Range=1.1,Defense=1},Assassin={Damage=1,AbilityDamage=1.05,Range=1,Defense=1.05}}
    local class=classStats[d.Class] or {Damage=1,AbilityDamage=1,Range=1,Defense=1}
    if owner then class={Damage=1.16,AbilityDamage=1.16,Range=1.25,Defense=0.72} end
    if not owner and d.Class=="Assassin" then class={Damage=1,AbilityDamage=1.05,Range=1,Defense=1.05} end
    player:SetAttribute("EclipseClassDamageMultiplier",class.Damage)
    player:SetAttribute("EclipseClassAbilityDamageMultiplier",class.AbilityDamage*(1+math.clamp(stats.Intelligence+(player:GetAttribute("EclipsePotionIntelligenceBonus") or 0),0,100)*0.003))
    player:SetAttribute("EclipseClassRangeMultiplier",class.Range)
    player:SetAttribute("EclipseClassDefenseMultiplier",class.Defense)
    player:SetAttribute("EclipseLuck",stats.Luck+(player:GetAttribute("EclipsePotionLuckBonus") or 0))
    player:SetAttribute("EclipseLuckDropBonus",math.clamp((stats.Luck+(player:GetAttribute("EclipsePotionLuckBonus") or 0))*0.004,0,0.40))
    player:SetAttribute("EclipseStealth",stats.Stealth+(player:GetAttribute("EclipsePotionStealthBonus") or 0)+(d.Class=="Assassin" and 25 or 0))
    player:SetAttribute("EclipseIntelligence",stats.Intelligence+(player:GetAttribute("EclipsePotionIntelligenceBonus") or 0))
    player:SetAttribute("EclipseDefense",stats.Defense+(player:GetAttribute("EclipsePotionDefenseBonus") or 0))
    player:SetAttribute("EclipsePotionDamageReduction",math.clamp((player:GetAttribute("EclipsePotionDefenseBonus") or 0)*0.003,0,0.45))
    player:SetAttribute("EclipseVitality",stats.Vitality)
    player:SetAttribute("EclipseStaminaStat",stats.Stamina+(player:GetAttribute("EclipsePotionStaminaBonus") or 0))
    player:SetAttribute("EclipseClassWeaponBonus",owner and "All" or d.Class=="Warrior" and "Sword" or d.Class=="Archer" and "Bow" or d.Class=="Tank" and "Shield" or d.Class=="Mage" and "Staff" or d.Class=="Necromancer" and "Grimoire" or d.Class=="Assassin" and "Daggers" or d.Class=="Medic" and "Staff" or d.Class=="Miner" and "Pickaxe" or d.Class=="BeastTamer" and "Whip" or d.Class=="Smith" and "Hammer" or "All")
    player:SetAttribute("EclipseClan",d.Clan)
    player:SetAttribute("EclipseArmor",d.Armor)
    player:SetAttribute("EclipseCarryWeight",weight)
    player:SetAttribute("EclipseMaxStamina",maxStamina)
    player:SetAttribute("EclipseStrength",stats.Strength+(player:GetAttribute("EclipsePotionStrengthBonus") or 0)+(bonus.Strength or 0)*100+dynastyStrength)
    player:SetAttribute("EclipseAgility",stats.Agility+(player:GetAttribute("EclipsePotionAgilityBonus") or 0)+(bonus.Agility or 0)*100+dynastyAgility)
    player:SetAttribute("EclipseSpirit",stats.Spirit+(player:GetAttribute("EclipsePotionSpiritBonus") or 0)+(bonus.Spirit or 0)*100+dynastySpirit)
    player:SetAttribute("EclipseClanEnduranceBonus",bonus.Endurance or 0)
    player:SetAttribute("EclipseClanStaminaBonus",bonus.Stamina or 0)
    player:SetAttribute("EclipseBonusMaxHealth",passive.MaxHealth)
    player:SetAttribute("EclipseDamageReduction",passive.DamageReduction)
    player:SetAttribute("EclipseEnergyCostMultiplier",passive.EnergyCostMultiplier)
    player:SetAttribute("EclipseCounterDamage",passive.CounterDamage)
    player:SetAttribute("EclipseComboDamage",passive.ComboDamage)
    player:SetAttribute("EclipsePoiseDamage",passive.PoiseDamage)
    player:SetAttribute("EclipseLastStand",passive.LastStand)
    player:SetAttribute("EclipseArmorWeight",armor.Weight)
    if player:GetAttribute("EclipseStamina")==nil then player:SetAttribute("EclipseStamina",maxStamina) end
    local char=player.Character
    if char then
        if char:GetAttribute("EclipseVisualArmor")~=d.Armor then
            ArmorVisuals.Apply(char,d.Armor)
            char:SetAttribute("EclipseVisualArmor",d.Armor)
        end
        if char:GetAttribute("EclipseVisualRace")~=d.Race then
            RaceVisuals.Apply(char,d.Race)
            char:SetAttribute("EclipseVisualRace",d.Race)
        end
        char:SetAttribute("EclipseDefense",armor.Defense+stats.Endurance*0.5+stats.Defense*0.75+dynastyEndurance*0.25)
        local hum=char:FindFirstChildOfClass("Humanoid")
        if hum then
            hum.MaxHealth=(race.Health or 100)+stats.Endurance*8+stats.Vitality*9+math.max(0,level-1)*2+passive.MaxHealth+dynastyHealth+dynastyEndurance*2
            hum.Health=math.min(hum.Health,hum.MaxHealth)
        end
    end
end
local function getData(player:Player) return profiles[player.UserId] end
local API={}
function API.GetData(player:Player) return getData(player) end
function API.RefreshStats(player:Player) applyStats(player) end
function API.SetClan(player:Player,clanId:string)
    local d=getData(player)
    if not d or typeof(clanId)~="string" or not Catalog.Clans[clanId] then return false end
    d.Clan=clanId
    applyStats(player)
    publish(player)
    task.spawn(save,player)
    return true
end
function API.StartQuest(player:Player,id:string)
    local d=getData(player);local q=Catalog.Quests[id]
    if not d or not q or d.ActiveQuest or d.CompletedQuests[id] then return false end
    d.ActiveQuest=id;d.QuestProgress[id]=d.QuestProgress[id] or 0
    publish(player);task.spawn(save,player);return true
end
function API.OwnArmor(player:Player,id:string)
    local d=getData(player);if not d or not Catalog.Armors[id] then return false end
    d.OwnedArmors[id]=true;publish(player);task.spawn(save,player);return true
end
function API.OwnMount(player:Player,id:string)
    local d=getData(player);if not d or not Catalog.Mounts[id] then return false end
    d.OwnedMounts[id]=true
    local growth=_G.EclipseMountGrowthService
    if growth and growth.Begin then growth.Begin(player,id) end
    publish(player);task.spawn(save,player);return true
end
function API.OwnGlider(player:Player,id:string)
    local d=getData(player);if not d or not Catalog.Gliders[id] then return false end
    d.OwnedGliders[id]=true;publish(player);task.spawn(save,player);return true
end
function API.AdvanceQuest(player:Player,kind:string,target:string,amount:number)
    local d=getData(player);if not d or not d.ActiveQuest then return end
    local q=Catalog.Quests[d.ActiveQuest]
    local targetMatches=q and q.Target==target
    if q and kind=="EquipWeapon" and q.Target=="TrainingBlade" and (target=="TrainingDaggers" or target=="ApprenticeStaff" or target=="SoulGrimoire" or target=="TrainingBow") then targetMatches=true end
    if not q or q.Type~=kind or not targetMatches then return end
    d.QuestProgress[d.ActiveQuest]=math.min(q.Count,(d.QuestProgress[d.ActiveQuest] or 0)+amount)
    if d.QuestProgress[d.ActiveQuest]>=q.Count then
        local completedId=d.ActiveQuest
        local service=_G.EclipseProfileService
        if service then service.AddXP(player,q.XP);service.AddGold(player,q.Gold) end
        d.CompletedQuests[completedId]=true
        d.ActiveQuest=nil
        if completedId=="Main_02" then player:SetAttribute("EclipseSecretMerchantUnlocked",true) end
        player:SetAttribute("EclipseQuestReady",true)
    end
    publish(player);task.spawn(save,player)
end
_G.EclipseAdventureService=API

Players.PlayerAdded:Connect(function(player)
    local ok,data=pcall(function() return store:GetAsync("u_"..player.UserId) end)
    profiles[player.UserId]=sanitize(ok and data or nil);loaded[player.UserId]=true
    if not ok then warn("[ECLIPSE] Character data load failed; defaults used.") end
    applyStats(player)
    player:SetAttribute("EclipseRaceChosen",profiles[player.UserId].RaceChosen)
    if profiles[player.UserId].CompletedQuests.Main_02 then player:SetAttribute("EclipseSecretMerchantUnlocked",true) end
    player.CharacterAdded:Connect(function() task.wait(0.4);applyStats(player);player:SetAttribute("EclipseStatusOpen",false) end)
    publish(player)
end)
GetData.OnServerInvoke=function(player)
    while player.Parent and not loaded[player.UserId] do task.wait() end
    return profiles[player.UserId] or defaultData()
end
Action.OnServerEvent:Connect(function(player,action,value)
    local d=getData(player);if not d or typeof(action)~="string" then return end
    if action=="ToggleWorldStatus" and typeof(value)=="boolean" then toggleWorldStatus(player,value);return
    elseif action=="TogglePvP" and typeof(value)=="boolean" then player:SetAttribute("EclipsePvPEnabled",value);return
    elseif action=="ChooseRace" and typeof(value)=="string" and Catalog.Races[value] then
        if d.RaceChosen then return end
        d.Race=value;d.RaceChosen=true;player:SetAttribute("EclipseRaceChosen",true)
    elseif action=="ChooseClass" and typeof(value)=="string" and (value=="Archer" or value=="Warrior" or value=="Tank" or value=="Mage" or value=="Necromancer" or value=="Assassin" or value=="Medic" or value=="Miner" or value=="BeastTamer" or value=="Smith") then
        if d.Class~="" or player.Name=="miguelff7_83738" then return end
        d.Class=value
    elseif action=="JoinClan" and typeof(value)=="string" and Catalog.Clans[value] then
        d.Clan=value
    elseif action=="EquipArmor" and typeof(value)=="string" and Catalog.Armors[value] and d.OwnedArmors[value] then
        d.Armor=value
    elseif action=="AllocateStat" and typeof(value)=="string" and d.Stats[value]~=nil then
        local service=_G.EclipseProfileService
        if not service or not service.SpendSkillPoint or not service.SpendSkillPoint(player) then return end
        d.Stats[value]+=1
    else return end
    applyStats(player);publish(player);task.spawn(save,player)
end)

local traversal:{[number]:{Sprint:boolean,Climb:boolean,Glide:boolean}}={}
TraversalState.OnServerEvent:Connect(function(player,mode,on)
    if typeof(mode)~="string" or typeof(on)~="boolean" then return end
    local t=traversal[player.UserId] or {Sprint=false,Climb=false,Glide=false}
    if mode=="Sprint" then
        t.Sprint=on
        player:SetAttribute("EclipseSprinting",on)
    elseif mode=="Climb" then
        t.Climb=on
        player:SetAttribute("EclipseClimbing",on)
    elseif mode=="Glide" then
        t.Glide=on
    else return end
    traversal[player.UserId]=t
end)
task.spawn(function()
    while true do
        task.wait(0.2)
        for _,player in ipairs(Players:GetPlayers()) do
            local d=profiles[player.UserId];local t=traversal[player.UserId]
            if d then
                local race=Catalog.Races[d.Race];local armor=Catalog.Armors[d.Armor]
                local max=(race.Stamina or 100)+d.Stats.Endurance*5+d.Stats.Stamina*7+math.max(0,(player:GetAttribute("EclipseLevel") or 1)-1)*0.35+(player:GetAttribute("EclipseClanStaminaBonus") or 0)*100
                local stamina=player:GetAttribute("EclipseStamina") or max
                local weight=player:GetAttribute("EclipseCarryWeight") or armor.Weight
                local state=t or {Sprint=false,Climb=false,Glide=false}
                local cost=0
                if state.Sprint then cost+=4.2 end
                if state.Climb then
                    local climbMultiplier=1
                    local character=player.Character
                    local equipped=character and character:FindFirstChildOfClass("Tool")
                    local weaponType=equipped and (equipped:GetAttribute("EclipseWeaponSet") or equipped:GetAttribute("EclipseWeaponType") or equipped:GetAttribute("WeaponType"))
                    if weaponType=="Heavy" or weaponType=="Axe" or weaponType=="Hammer" or weaponType=="Greatsword" or weaponType=="Scythe" or weaponType=="Mace" then
                        climbMultiplier=2.05
                    elseif weaponType=="Sword" or weaponType=="Light" or weaponType=="Spear" or weaponType=="Pickaxe" then
                        climbMultiplier=1.42
                    elseif weaponType=="Bow" or weaponType=="Dagger" or weaponType=="Dual" then
                        climbMultiplier=1.18
                    end
                    cost+=6.5*armor.StaminaCost*(1+weight/30)*climbMultiplier
                end
                if state.Glide or player:GetAttribute("EclipseGliding")==true then
                    local gliderId=player:GetAttribute("EclipseActiveGlider") or "WandererGlider"
                    local glider=Catalog.Gliders[gliderId] or Catalog.Gliders.WandererGlider
                    cost+=glider.Drain
                end
                if cost>0 then stamina=math.max(0,stamina-cost*0.2)
                else stamina=math.min(max,stamina+5.5*0.2) end
                player:SetAttribute("EclipseStamina",stamina)
                player:SetAttribute("EclipseMaxStamina",max)
                if stamina<=0 then
                    if t then t.Sprint=false;t.Climb=false;t.Glide=false end
                    player:SetAttribute("EclipseSprinting",false)
                    player:SetAttribute("EclipseClimbing",false)
                    if player:GetAttribute("EclipseGliding")==true then player:SetAttribute("EclipseGliding",false) end
                end
            end
        end
    end
end)
Players.PlayerRemoving:Connect(function(player)
    save(player);profiles[player.UserId]=nil;loaded[player.UserId]=nil;traversal[player.UserId]=nil
end)
game:BindToClose(function() for _,player in ipairs(Players:GetPlayers()) do save(player) end end)
