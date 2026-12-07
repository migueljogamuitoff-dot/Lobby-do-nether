--!strict
-- ECLIPSE | Server-authoritative profile, inventory, equipment and skill tree.
local Players=game:GetService("Players")
local ReplicatedStorage=game:GetService("ReplicatedStorage")
local DataStoreService=game:GetService("DataStoreService")
local ServerStorage=game:GetService("ServerStorage")
local Catalog=require(ReplicatedStorage:WaitForChild("Shared"):WaitForChild("EclipseCatalog"))
local store=DataStoreService:GetDataStore("EclipseProfiles_v2")
local profiles:{[number]:any}={}
local loaded:{[number]:boolean}={}

local folder=ReplicatedStorage:FindFirstChild("EclipseRPG") or Instance.new("Folder")
folder.Name="EclipseRPG";folder.Parent=ReplicatedStorage
local function remote(name:string,className:string)
    local item=folder:FindFirstChild(name) or Instance.new(className)
    item.Name=name;item.Parent=folder;return item
end
local GetProfile=remote("GetProfile","RemoteFunction") :: RemoteFunction
local ProfileChanged=remote("ProfileChanged","RemoteEvent") :: RemoteEvent
local Action=remote("ProfileAction","RemoteEvent") :: RemoteEvent

local function defaultProfile()
    return {Version=2,Level=1,XP=0,SkillPoints=0,Gold=0,
        Inventory={{Id="EmberPotion",Amount=3,Equipped=false}},
        UnlockedSkills={},EquippedSkills={},Equipment={Weapon="",Cosmetic="",Pet=""},ClassStarterGranted=false}
end
local function sanitize(data:any)
    local p=defaultProfile()
    if typeof(data)~="table" then return p end
    p.Level=math.clamp(math.floor(tonumber(data.Level) or 1),1,2500)
    p.XP=math.max(0,math.floor(tonumber(data.XP) or 0))
    p.SkillPoints=math.max(0,math.floor(tonumber(data.SkillPoints) or 0))
    p.Gold=math.max(0,math.floor(tonumber(data.Gold) or 0))
    if typeof(data.Inventory)=="table" then
        p.Inventory={}
        for _,entry in ipairs(data.Inventory) do
            if typeof(entry)=="table" and typeof(entry.Id)=="string" and (Catalog.Items[entry.Id] or Catalog.Weapons[entry.Id]) then
                table.insert(p.Inventory,{Id=entry.Id,Amount=math.clamp(math.floor(tonumber(entry.Amount) or 1),1,999),Equipped=entry.Equipped==true})
            end
        end
    end
    if typeof(data.UnlockedSkills)=="table" then p.UnlockedSkills=data.UnlockedSkills end
    if typeof(data.EquippedSkills)=="table" then p.EquippedSkills=data.EquippedSkills end
    if typeof(data.Equipment)=="table" then p.Equipment=data.Equipment end
    p.ClassStarterGranted=data.ClassStarterGranted==true
    return p
end
local function publish(player:Player)
    local p=profiles[player.UserId]
    if p then
        player:SetAttribute("EclipseLevel",p.Level)
        player:SetAttribute("EclipseGold",p.Gold)
        local tier=p.Gold<500 and "Pobre" or p.Gold<5000 and "Trabalhador" or p.Gold<50000 and "Rico" or p.Gold<500000 and "Nobre" or "Magnata"
        player:SetAttribute("EclipseWealthTier",tier)
        ProfileChanged:FireClient(player,p)
    end
end
local function save(player:Player)
    local data=profiles[player.UserId]
    if not data then return end
    local ok,err=pcall(function() store:SetAsync("u_"..player.UserId,data) end)
    if not ok then warn("[ECLIPSE] Profile save failed: "..tostring(err)) end
end
local function findItem(p:any,id:string)
    for _,entry in ipairs(p.Inventory) do if entry.Id==id then return entry end end
end
local function itemDefinition(id:string)
    return Catalog.Items[id] or Catalog.Weapons[id]
end
local function addItem(player:Player,id:string,amount:number)
    local p=profiles[player.UserId]
    local definition=itemDefinition(id)
    if not p or not definition or amount<=0 then return false end
    local stackLimit=definition.Stack or 1
    local remaining=math.floor(amount)
    for _,entry in ipairs(p.Inventory) do
        if entry.Id==id and entry.Amount<stackLimit and remaining>0 then
            local give=math.min(stackLimit-entry.Amount,remaining)
            entry.Amount+=give;remaining-=give
        end
    end
    while remaining>0 do
        local give=math.min(stackLimit,remaining)
        table.insert(p.Inventory,{Id=id,Amount=give,Equipped=false})
        remaining-=give
    end
    publish(player);task.spawn(save,player)
    local questService=_G.EclipseAdventureService
    if questService then questService.AdvanceQuest(player,"Collect",id,amount) end
    return true
end
local function addXP(player:Player,amount:number)
    local p=profiles[player.UserId];if not p then return end
    amount=math.max(0,math.floor(amount))\n    if game:GetService("Workspace"):GetAttribute("EclipseDoubleXP")==true then amount*=2 end\n    p.XP+=amount
    local function needed(level:number) return math.floor(100+level*level*22) end
    while p.Level<2500 and p.XP>=needed(p.Level) do
        p.XP-=needed(p.Level);p.Level+=1;p.SkillPoints+=1
    end
    local adventure=_G.EclipseAdventureService
    if adventure and adventure.RefreshStats then adventure.RefreshStats(player) end
    publish(player);task.spawn(save,player)
end
local function makeWeaponTool(player:Player,id:string)
    local definition=Catalog.Weapons[id]
    if not definition then return end
    local backpack=player:FindFirstChildOfClass("Backpack")
    if not backpack then return end
    for _,container in ipairs({backpack,player.Character,player:FindFirstChild("StarterGear")}) do
        if container then
            for _,child in ipairs(container:GetChildren()) do
                if child:IsA("Tool") and child:GetAttribute("EclipseWeapon")==true then child:Destroy() end
            end
        end
    end

    local tool=Instance.new("Tool")
    tool.Name=definition.Name
    tool.RequiresHandle=true
    tool.CanBeDropped=false
    tool:SetAttribute("EclipseWeapon",true)
    tool:SetAttribute("WeaponArchetype",definition.Archetype)
    tool:SetAttribute("WeaponType",definition.AnimationSet)
    tool:SetAttribute("WeaponId",id)
    tool:SetAttribute("WeaponDamage",definition.Damage or 10);tool:SetAttribute("WeaponReach",definition.Reach or 120);tool:SetAttribute("WeaponWeight",definition.Weight or (definition.Archetype=="HeavySword" and 14 or definition.Archetype=="Spear" and 8 or definition.Archetype=="DualBlades" and 4 or 3))

    local handle:Part
    local function detail(name:string,size:Vector3,offset:CFrame,color:Color3,material:Enum.Material,shape:Enum.PartType?)
        local p=Instance.new("Part")
        p.Name=name;p.Size=size;p.CFrame=offset;p.Color=color;p.Material=material
        p.CanCollide=false;p.CanTouch=false;p.CanQuery=false;p.Massless=true;p.CastShadow=false
        if shape then p.Shape=shape end
        p.Parent=tool
        local weld=Instance.new("WeldConstraint");weld.Part0=handle;weld.Part1=p;weld.Parent=p
        return p
    end
    handle=Instance.new("Part")
    handle.Name="Handle";handle.Size=Vector3.new(0.34,0.34,1.2)
    handle.CFrame=CFrame.identity;handle.Color=Color3.fromRGB(67,47,42)
    handle.Material=Enum.Material.Wood;handle.CanCollide=false;handle.CanTouch=false;handle.Massless=true;handle.Parent=tool

    local metal=definition.Rarity=="Legendary" and Color3.fromRGB(231,184,94)
        or definition.Rarity=="Mythic" and Color3.fromRGB(177,128,245)
        or definition.Rarity=="Epic" and Color3.fromRGB(188,199,235)
        or Color3.fromRGB(173,188,210)
    local glow=definition.Rarity=="Legendary" and Color3.fromRGB(255,194,79)
        or definition.Rarity=="Mythic" and Color3.fromRGB(190,105,255)
        or Color3.fromRGB(109,176,255)

    local bladeLength=definition.Archetype=="HeavySword" and 6.2 or definition.Archetype=="Spear" and 1.8 or 4.4
    if definition.Archetype=="Bow" then
        detail("BowUpperLimb",Vector3.new(0.24,2.3,0.24),CFrame.new(0,1.35,0)*CFrame.Angles(0,0,math.rad(-18)),Color3.fromRGB(145,91,52),Enum.Material.Wood)
        detail("BowLowerLimb",Vector3.new(0.24,2.3,0.24),CFrame.new(0,-1.35,0)*CFrame.Angles(0,0,math.rad(18)),Color3.fromRGB(145,91,52),Enum.Material.Wood)
        detail("BowString",Vector3.new(0.06,3.5,0.06),CFrame.new(0,0,-0.12),Color3.fromRGB(220,220,235),Enum.Material.Neon)
    elseif definition.Archetype=="Staff" then
        detail("StaffShaft",Vector3.new(0.3,6.4,0.3),CFrame.new(0,3,0),Color3.fromRGB(92,63,46),Enum.Material.Wood)
        detail("StaffCrystal",Vector3.new(1.05,1.05,1.05),CFrame.new(0,6.35,0),glow,Enum.Material.Neon,Enum.PartType.Ball)
        detail("StaffRing",Vector3.new(0.72,0.18,0.72),CFrame.new(0,5.7,0),metal,Enum.Material.Metal)
    elseif definition.Archetype=="Spear" then
        detail("SpearShaft",Vector3.new(0.24,6.7,0.24),CFrame.new(0,3.2,0),Color3.fromRGB(71,49,43),Enum.Material.Wood)
        detail("SpearHead",Vector3.new(0.72,1.65,0.25),CFrame.new(0,7.05,0),metal,Enum.Material.Metal)
        detail("SpearEdgeL",Vector3.new(0.28,1.2,0.12),CFrame.new(-0.25,7.1,-0.02)*CFrame.Angles(0,0,math.rad(-18)),glow,Enum.Material.Neon)
        detail("SpearEdgeR",Vector3.new(0.28,1.2,0.12),CFrame.new(0.25,7.1,-0.02)*CFrame.Angles(0,0,math.rad(18)),glow,Enum.Material.Neon)
    else
        local blade=detail("Blade",Vector3.new(definition.Archetype=="HeavySword" and 0.72 or 0.42,bladeLength,definition.Archetype=="HeavySword" and 0.22 or 0.14),
            CFrame.new(0,bladeLength*0.5+0.2,0),metal,Enum.Material.Metal)
        detail("BladeFuller",Vector3.new(0.08,bladeLength*0.73,0.035),CFrame.new(0,bladeLength*0.53,-0.09),glow,Enum.Material.Neon)
        if definition.Archetype=="HeavySword" then
            detail("HeavyBladeGuard",Vector3.new(1.35,0.28,0.32),CFrame.new(0,0.35,0),Color3.fromRGB(75,53,63),Enum.Material.Metal)
            detail("HeavyPommel",Vector3.new(0.78,0.78,0.78),CFrame.new(0,-0.8,0),glow,Enum.Material.Neon,Enum.PartType.Ball)
            for side=-1,1,2 do
                detail("BladeRune",Vector3.new(0.12,0.62,0.06),CFrame.new(side*0.23,2.1,-0.13)*CFrame.Angles(0,0,math.rad(side*12)),glow,Enum.Material.Neon)
            end
        else
            detail("CrossGuard",Vector3.new(1.08,0.18,0.24),CFrame.new(0,0.32,0),Color3.fromRGB(145,115,78),Enum.Material.Metal)
            detail("Pommel",Vector3.new(0.5,0.5,0.5),CFrame.new(0,-0.72,0),glow,Enum.Material.Neon,Enum.PartType.Ball)
        end
        if id=="Moonfang" then
            detail("LunarGem",Vector3.new(0.3,0.42,0.2),CFrame.new(0,0.32,-0.18),Color3.fromRGB(185,173,255),Enum.Material.Neon,Enum.PartType.Ball)
        end
        if definition.Rarity=="Legendary" or definition.Rarity=="Mythic" then
            local spark=Instance.new("Sparkles");spark.Name="RaritySparks";spark.SparkleColor=glow;spark.Parent=blade
            local light=Instance.new("PointLight");light.Color=glow;light.Range=9;light.Brightness=0.55;light.Parent=blade
        end
    end
    if definition.Archetype=="DualBlades" then
        detail("SecondDaggerBlade",Vector3.new(0.34,3.4,0.12),CFrame.new(0.9,1.8,0),metal,Enum.Material.Metal)
        detail("SecondDaggerGuard",Vector3.new(0.8,0.15,0.22),CFrame.new(0.9,0.25,0),glow,Enum.Material.Neon)
    end
    for i=1,4 do
        detail("GripWrap",Vector3.new(0.39,0.07,0.4),CFrame.new(0,-0.48+(i-1)*0.2,0),Color3.fromRGB(106,66,50),Enum.Material.Fabric)
    end
    tool.Grip=definition.Archetype=="Spear" and CFrame.new(0,-2.1,0)*CFrame.Angles(math.rad(90),0,0)
        or CFrame.new(0,-0.75,0)*CFrame.Angles(math.rad(90),0,0)
    tool.Parent=backpack
    task.defer(function()
        local character=player.Character
        local humanoid=character and character:FindFirstChildOfClass("Humanoid")
        if humanoid and tool.Parent==backpack then
            pcall(function() humanoid:EquipTool(tool) end)
        end
    end)
    local adventure=_G.EclipseAdventureService
    if adventure and adventure.RefreshStats then adventure.RefreshStats(player) end
end
local function grantClassStarter(player:Player)
    local p=profiles[player.UserId]
    local class=player:GetAttribute("EclipseClass")
    if not p or not loaded[player.UserId] or typeof(class)~="string" or class=="" or p.ClassStarterGranted then return end
    local starter={Warrior="TrainingBlade",Assassin="TrainingDaggers",Mage="ApprenticeStaff",Necromancer="SoulGrimoire",Medic="MedicStaff",Miner="MinerPickaxe",BeastTamer="TamerWhip",Smith="SmithHammer"}
    if class=="Owner" then
        for _,id in ipairs({"TrainingBlade","TrainingDaggers","ApprenticeStaff","SoulGrimoire","TrainingBow","TrainingShield"}) do if not findItem(p,id) then table.insert(p.Inventory,{Id=id,Amount=1,Equipped=false}) end end
        if not p.Equipment.Weapon or p.Equipment.Weapon=="" then p.Equipment.Weapon="TrainingBlade" end
    end
    local itemId=starter[class]
    if itemId and Catalog.Weapons[itemId] then
        if not findItem(p,itemId) then table.insert(p.Inventory,{Id=itemId,Amount=1,Equipped=true}) end
        p.Equipment.Weapon=itemId
        for _,entry in ipairs(p.Inventory) do if Catalog.Weapons[entry.Id] then entry.Equipped=entry.Id==itemId end end
    elseif class=="Owner" then
        -- The owner receives the full starter armory; their class skills remain unrestricted.
    elseif class=="Archer" then
        if not findItem(p,"TrainingBow") then table.insert(p.Inventory,{Id="TrainingBow",Amount=1,Equipped=true}) end
        p.Equipment.Weapon="TrainingBow"
    elseif class=="Tank" then
        if not findItem(p,"TrainingShield") then table.insert(p.Inventory,{Id="TrainingShield",Amount=1,Equipped=true}) end
        if not p.Equipment.Weapon or p.Equipment.Weapon=="" then
            if not findItem(p,"TrainingBlade") then table.insert(p.Inventory,{Id="TrainingBlade",Amount=1,Equipped=true}) end
            p.Equipment.Weapon="TrainingBlade"
        end
    else return end
    if class=="BeastTamer" then
        for _,toolId in ipairs({"PetPickaxe","PetAxe","PetBow"}) do if not findItem(p,toolId) then addItem(player,toolId,1) end end
    end
    p.ClassStarterGranted=true
    publish(player);task.spawn(save,player)
    if p.Equipment.Weapon and Catalog.Weapons[p.Equipment.Weapon] then task.defer(makeWeaponTool,player,p.Equipment.Weapon) end
end
local function equipCosmetic(player:Player,id:string)
    local char=player.Character;local hum=char and char:FindFirstChildOfClass("Humanoid")
    local def=Catalog.Cosmetics and Catalog.Cosmetics[id]
    if not char or not hum or not def then return end
    local old=char:FindFirstChild("EclipseEquippedCosmetic")
    if old then old:Destroy() end
    local accessory=Instance.new("Accessory");accessory.Name="EclipseEquippedCosmetic"
    local handle=Instance.new("Part");handle.Name="Handle";handle.Size=Vector3.new(1.1,0.55,1.1)
    if def.Family=="Halo" or def.Family=="Circlet" or def.Family=="CircletMoon" then handle.Size=Vector3.new(1.8,0.18,1.8) end
    handle.Shape=def.Shape=="Cylinder" and Enum.PartType.Cylinder or def.Shape=="Ball" and Enum.PartType.Ball or Enum.PartType.Block
    handle.Color=def.Color;handle.Material=(def.Rarity=="Legendary" or def.Rarity=="Mythic") and Enum.Material.Neon or Enum.Material.Metal
    handle.CanCollide=false;handle.CanTouch=false;handle.CanQuery=false;handle.Massless=true;handle.Parent=accessory
    local faceFamily=def.Family=="Mask" or def.Family=="MaskHalf" or def.Family=="Visor" or def.Family=="Goggles" or def.Family=="Monocle"
    local attachment=Instance.new("Attachment");attachment.Name=faceFamily and "FaceFrontAttachment" or "HatAttachment"
    attachment.Position=faceFamily and Vector3.new(0,0,-0.32) or Vector3.new(0,0.25,0);attachment.Parent=handle
    local function piece(name:string,size:Vector3,offset:CFrame,color:Color3,shape:Enum.PartType,material:Enum.Material?)
        local part=Instance.new("Part");part.Name=name;part.Size=size;part.Shape=shape;part.Color=color;part.Material=material or Enum.Material.Metal
        part.CanCollide=false;part.CanTouch=false;part.CanQuery=false;part.Massless=true;part.Parent=accessory
        part.CFrame=handle.CFrame*offset
        local weld=Instance.new("WeldConstraint");weld.Part0=handle;weld.Part1=part;weld.Parent=part
    end
    local gold=Color3.fromRGB(245,211,128)
    if def.Family=="Antlers" or def.Family=="Horns" then
        piece("LeftHorn",Vector3.new(0.28,1.25,0.3),CFrame.new(-0.52,0.72,0)*CFrame.Angles(0,0,math.rad(-25)),gold,Enum.PartType.Wedge)
        piece("RightHorn",Vector3.new(0.28,1.25,0.3),CFrame.new(0.52,0.72,0)*CFrame.Angles(0,0,math.rad(25)),gold,Enum.PartType.Wedge)
    elseif def.Family=="Ears" then
        piece("LeftEar",Vector3.new(0.38,0.9,0.28),CFrame.new(-0.65,0.45,0),def.Color,Enum.PartType.Wedge)
        piece("RightEar",Vector3.new(0.38,0.9,0.28),CFrame.new(0.65,0.45,0),def.Color,Enum.PartType.Wedge)
    elseif def.Family=="Crown" or def.Family=="Tiara" or def.Family=="Circlet" or def.Family=="CircletMoon" then
        for n=1,5 do local x=(n-3)*0.28;piece("CrownPoint"..n,Vector3.new(0.16,0.48,0.16),CFrame.new(x,0.42,0),gold,Enum.PartType.Wedge) end
    elseif def.Family=="Halo" then
        piece("HaloGlow",Vector3.new(1.95,0.1,1.95),CFrame.new(0,0.55,0),gold,Enum.PartType.Cylinder,Enum.Material.Neon)
    elseif def.Family=="Goggles" then
        piece("LensLeft",Vector3.new(0.48,0.38,0.18),CFrame.new(-0.32,0,-0.25),Color3.fromRGB(90,207,235),Enum.PartType.Ball,Enum.Material.Glass)
        piece("LensRight",Vector3.new(0.48,0.38,0.18),CFrame.new(0.32,0,-0.25),Color3.fromRGB(90,207,235),Enum.PartType.Ball,Enum.Material.Glass)
    elseif def.Family=="Monocle" then
        piece("MonocleLens",Vector3.new(0.55,0.55,0.14),CFrame.new(0.38,0,-0.25),Color3.fromRGB(115,210,245),Enum.PartType.Ball,Enum.Material.Glass)
    elseif def.Family=="Feather" then
        piece("FeatherPlume",Vector3.new(0.35,1.55,0.2),CFrame.new(0.45,0.72,0),gold,Enum.PartType.Wedge)
    elseif def.Family=="Star" then
        piece("StarVertical",Vector3.new(0.22,1.2,0.22),CFrame.new(0,0.7,0),gold,Enum.PartType.Block,Enum.Material.Neon)
        piece("StarHorizontal",Vector3.new(1.2,0.22,0.22),CFrame.new(0,0.7,0),gold,Enum.PartType.Block,Enum.Material.Neon)
    elseif def.Family=="Laurel" then
        for n=1,4 do piece("LaurelLeaf"..n,Vector3.new(0.25,0.4,0.18),CFrame.new((n-2.5)*0.42,0.38,0),Color3.fromRGB(93,174,112),Enum.PartType.Ball) end
    elseif def.Family=="Crest" then
        piece("CrestFin",Vector3.new(0.35,1.25,0.25),CFrame.new(0,0.72,0),gold,Enum.PartType.Wedge)
    elseif def.Family=="Hood" then
        piece("HoodRim",Vector3.new(1.45,0.2,1.25),CFrame.new(0,0.32,0),gold,Enum.PartType.Cylinder)
    elseif def.Family=="Visor" then
        piece("VisorFront",Vector3.new(1.7,0.28,0.2),CFrame.new(0,0,-0.25),gold,Enum.PartType.Block)
    elseif def.Family=="Bandana" then
        piece("BandanaKnot",Vector3.new(0.4,0.4,0.4),CFrame.new(0.58,-0.18,0.2),gold,Enum.PartType.Ball)
    elseif def.Family=="Mask" or def.Family=="MaskHalf" then
        piece("MaskPlate",Vector3.new(1.35,0.62,0.22),CFrame.new(0,-0.12,-0.3),def.Color,Enum.PartType.Block)
    elseif def.Family=="Christmas" then
        if id=="CosNoelChifres" then
            piece("ReindeerHornL",Vector3.new(0.28,1.25,0.28),CFrame.new(-0.5,0.72,0),gold,Enum.PartType.Wedge)
            piece("ReindeerHornR",Vector3.new(0.28,1.25,0.28),CFrame.new(0.5,0.72,0),gold,Enum.PartType.Wedge)
        elseif id=="CosNoelEstrela" then
            piece("NorthStar",Vector3.new(0.55,0.55,0.55),CFrame.new(0,0.7,0),gold,Enum.PartType.Ball,Enum.Material.Neon)
            piece("StarRay",Vector3.new(0.16,1.25,0.16),CFrame.new(0,0.7,0),gold,Enum.PartType.Block,Enum.Material.Neon)
        elseif id=="CosNoelCoroa" then
            for n=1,5 do piece("HolidayCrown"..n,Vector3.new(0.16,0.52,0.16),CFrame.new((n-3)*0.28,0.42,0),gold,Enum.PartType.Wedge) end
        elseif id=="CosNoelCapuz" then
            piece("SnowHoodTrim",Vector3.new(1.5,0.22,1.25),CFrame.new(0,0.36,0),Color3.fromRGB(245,250,255),Enum.PartType.Cylinder)
        else
            piece("AuroraHalo",Vector3.new(1.9,0.12,1.9),CFrame.new(0,0.56,0),Color3.fromRGB(95,218,255),Enum.PartType.Cylinder,Enum.Material.Neon)
        end
    end
    local accent=Instance.new("Part");accent.Name="CosmeticAccent";accent.Size=Vector3.new(0.28,0.28,0.28);accent.Shape=Enum.PartType.Ball;accent.Color=gold;accent.Material=Enum.Material.Neon;accent.CanCollide=false;accent.Massless=true;accent.Parent=accessory
    accent.CFrame=handle.CFrame*CFrame.new(0,0.42,-0.36)
    local weld=Instance.new("WeldConstraint");weld.Part0=handle;weld.Part1=accent;weld.Parent=accent
    hum:AddAccessory(accessory)
end
local API={}
function API.AddItem(player:Player,id:string,amount:number) return addItem(player,id,amount) end
function API.GetItemAmount(player:Player,id:string)
    local p=profiles[player.UserId];if not p then return 0 end
    local total=0;for _,entry in ipairs(p.Inventory) do if entry.Id==id then total+=entry.Amount end end
    return total
end
function API.RemoveItem(player:Player,id:string,amount:number)
    local p=profiles[player.UserId];amount=math.max(0,math.floor(amount))
    if not p or amount<=0 then return false end
    local total=API.GetItemAmount(player,id);if total<amount then return false end
    local remaining=amount
    for i=#p.Inventory,1,-1 do
        local entry=p.Inventory[i]
        if entry.Id==id and remaining>0 then
            local take=math.min(entry.Amount,remaining);entry.Amount-=take;remaining-=take
            if entry.Amount<=0 then table.remove(p.Inventory,i) end
        end
    end
    if typeof(p.Equipment.Weapon)=="string" and p.Equipment.Weapon~="" and API.GetItemAmount(player,p.Equipment.Weapon)==0 then
        local removedWeapon=p.Equipment.Weapon;p.Equipment.Weapon=""
        for _,container in ipairs({player:FindFirstChildOfClass("Backpack"),player.Character,player:FindFirstChild("StarterGear")}) do
            if container then for _,tool in ipairs(container:GetChildren()) do if tool:IsA("Tool") and tool:GetAttribute("WeaponId")==removedWeapon then tool:Destroy() end end end
        end
    end
    if typeof(p.Equipment.Cosmetic)=="string" and p.Equipment.Cosmetic~="" and API.GetItemAmount(player,p.Equipment.Cosmetic)==0 then
        p.Equipment.Cosmetic=""
        local character=player.Character;local worn=character and character:FindFirstChild("EclipseEquippedCosmetic")
        if worn then worn:Destroy() end
    end
    if typeof(p.Equipment.Pet)=="string" and p.Equipment.Pet~="" and API.GetItemAmount(player,p.Equipment.Pet)==0 then
        p.Equipment.Pet="";player:SetAttribute("EclipseEquippedPet","")
    end
    publish(player);task.spawn(save,player);return true
end
function API.AddXP(player:Player,amount:number) addXP(player,amount) end
function API.GetProfile(player:Player) return profiles[player.UserId] end
function API.Save(player:Player) task.spawn(save,player) end
function API.SetLevel(player:Player,level:number)
    local p=profiles[player.UserId];if not p then return false end
    p.Level=math.clamp(math.floor(level),1,2500);p.XP=0;publish(player);task.spawn(save,player)
    local adventure=_G.EclipseAdventureService;if adventure and adventure.RefreshStats then adventure.RefreshStats(player) end
    return true
end
function API.SpendSkillPoint(player:Player)
    local p=profiles[player.UserId]
    if not p or p.SkillPoints<1 then return false end
    p.SkillPoints-=1;publish(player);task.spawn(save,player);return true
end
function API.AddGold(player:Player,amount:number)
    local p=profiles[player.UserId];if not p then return false end
    local gross=math.max(0,math.floor(amount))
    local kingdomAPI=_G.EclipseKingdomAPI
    local taxRate=kingdomAPI and kingdomAPI.GetTax and kingdomAPI.GetTax(player) or 0
    local tax=math.floor(gross*math.clamp(tonumber(taxRate) or 0,0,15)/100)
    p.Gold=math.max(0,p.Gold+gross-tax)
    if kingdomAPI and kingdomAPI.CollectTax and tax>0 then kingdomAPI.CollectTax(player,tax) end
    publish(player);task.spawn(save,player);return true
end
function API.SpendGold(player:Player,amount:number)
    local p=profiles[player.UserId];amount=math.max(0,math.floor(amount))
    if not p or p.Gold<amount then return false end
    p.Gold-=amount;publish(player);task.spawn(save,player);return true
end
_G.EclipseProfileService=API

Players.PlayerAdded:Connect(function(player)
    local ok,data=pcall(function() return store:GetAsync("u_"..player.UserId) end)
    profiles[player.UserId]=sanitize(ok and data or nil);loaded[player.UserId]=true
    if not ok then warn("[ECLIPSE] Profile load failed; starter profile used.") end
    local p=profiles[player.UserId]
    local function refreshEquippedGear()
        task.wait(0.5)
        local current=profiles[player.UserId];if not current then return end
        local weaponId=current.Equipment and current.Equipment.Weapon
        if weaponId and Catalog.Weapons[weaponId] then makeWeaponTool(player,weaponId) end
        local cosmeticId=current.Equipment and current.Equipment.Cosmetic
        if cosmeticId and cosmeticId~="" then equipCosmetic(player,cosmeticId) end
    end
    player.CharacterAdded:Connect(refreshEquippedGear)
    if player.Character then task.defer(refreshEquippedGear) end
    player:SetAttribute("EclipseEquippedPet",p.Equipment.Pet or "")
    publish(player)
    player:GetAttributeChangedSignal("EclipseClass"):Connect(function() task.defer(grantClassStarter,player) end)
    task.delay(1.5,function() grantClassStarter(player) end)
end)
GetProfile.OnServerInvoke=function(player)
    while player.Parent and not loaded[player.UserId] do task.wait() end
    return profiles[player.UserId] or defaultProfile()
end

Action.OnServerEvent:Connect(function(player,action,value)
    local p=profiles[player.UserId]
    if not p or typeof(action)~="string" then return end
    if action=="EquipWeapon" and typeof(value)=="string" then
        local entry=findItem(p,value)
        local definition=Catalog.Weapons[value]
        if not entry or not definition or entry.Amount<1 then return end
        p.Equipment.Weapon=value
        for _,item in ipairs(p.Inventory) do if Catalog.Weapons[item.Id] then item.Equipped=(item.Id==value) end end
        makeWeaponTool(player,value)
        local adventure=_G.EclipseAdventureService
        if adventure then
            adventure.AdvanceQuest(player,"EquipWeapon",value,1)
            adventure.RefreshStats(player)
        end
    elseif action=="EquipPet" and typeof(value)=="string" then
        local entry=findItem(p,value);if not entry or entry.Amount<1 or not (Catalog.Pets and Catalog.Pets[value]) then return end
        p.Equipment.Pet=value;player:SetAttribute("EclipseEquippedPet",value)
    elseif action=="UnequipPet" then
        p.Equipment.Pet="";player:SetAttribute("EclipseEquippedPet","")
    elseif action=="EquipCosmetic" and typeof(value)=="string" then
        local entry=findItem(p,value);if not entry or entry.Amount<1 or not (Catalog.Cosmetics and Catalog.Cosmetics[value]) then return end
        p.Equipment.Cosmetic=value;equipCosmetic(player,value)
    elseif action=="UnlockSkill" and typeof(value)=="string" then
        local treeId,nodeId=value:match("^(%w+):([%w_]+)$")
        local tree=treeId and Catalog.SkillTrees[treeId]
        local node=tree and tree.Nodes[nodeId]
        if not node or p.UnlockedSkills[nodeId] or p.SkillPoints<node.Cost or p.Level<node.Level then return end
        for _,required in ipairs(node.Prerequisites) do if not p.UnlockedSkills[required] then return end end
        p.SkillPoints-=node.Cost;p.UnlockedSkills[nodeId]=true
    elseif action=="EquipSkill" and typeof(value)=="table" then
        local skillId=value.SkillId;local slot=math.clamp(math.floor(tonumber(value.Slot) or 1),1,3)
        local unlocked=false
        for _,tree in pairs(Catalog.SkillTrees) do
            for nodeId,node in pairs(tree.Nodes) do if node.SkillId==skillId and p.UnlockedSkills[nodeId] then unlocked=true end end
        end
        if not unlocked then return end
        p.EquippedSkills[slot]=skillId
    elseif action=="UsePotion" and typeof(value)=="string" then
        local entry=findItem(p,value);local def=Catalog.Items[value]
        if not entry or entry.Amount<1 or not def or def.Type~="Consumable" then return end
        local character=player.Character;local hum=character and character:FindFirstChildOfClass("Humanoid")
        if hum and def.Heal then hum.Health=math.min(hum.MaxHealth,hum.Health+def.Heal) end
        if hum and typeof(def.Buff)=="table" then
            local token=(player:GetAttribute("EclipsePotionBuffToken") or 0)+1
            player:SetAttribute("EclipsePotionBuffToken",token)
            local duration=math.clamp(tonumber(def.Duration) or 60,5,600)
            for stat,bonus in pairs(def.Buff) do
                if stat=="XP" then player:SetAttribute("EclipsePotionXPBonus",tonumber(bonus) or 0)
                elseif stat=="Speed" then player:SetAttribute("EclipsePotionSpeedBonus",tonumber(bonus) or 0)
                elseif stat=="MaxHealth" then player:SetAttribute("EclipsePotionHealthBonus",tonumber(bonus) or 0)
                else player:SetAttribute("EclipsePotion"..stat.."Bonus",tonumber(bonus) or 0) end
            end
            if def.Buff.MaxHealth then hum.MaxHealth+=def.Buff.MaxHealth;hum.Health=math.min(hum.MaxHealth,hum.Health+def.Buff.MaxHealth) end
            if def.Buff.Speed then hum.WalkSpeed=math.min(32,hum.WalkSpeed+def.Buff.Speed) end
            task.delay(duration,function()
                if player.Parent and player:GetAttribute("EclipsePotionBuffToken")==token then
                    for stat in pairs(def.Buff) do
                        if stat=="XP" then player:SetAttribute("EclipsePotionXPBonus",0)
                        elseif stat=="Speed" then player:SetAttribute("EclipsePotionSpeedBonus",0)
                        elseif stat=="MaxHealth" then player:SetAttribute("EclipsePotionHealthBonus",0)
                        else player:SetAttribute("EclipsePotion"..stat.."Bonus",0) end
                    end
                    if hum.Parent and def.Buff.MaxHealth then hum.MaxHealth=math.max(100,hum.MaxHealth-def.Buff.MaxHealth);hum.Health=math.min(hum.Health,hum.MaxHealth) end
                    if hum.Parent and def.Buff.Speed then hum.WalkSpeed=16 end
                end
            end)
        end
        entry.Amount-=1
        if entry.Amount<=0 then table.remove(p.Inventory,table.find(p.Inventory,entry)) end
    else return end
    local adventure=_G.EclipseAdventureService
    if adventure and adventure.RefreshStats then adventure.RefreshStats(player) end
    publish(player);task.spawn(save,player)
end)

Players.PlayerRemoving:Connect(function(player) save(player);profiles[player.UserId]=nil;loaded[player.UserId]=nil end)
game:BindToClose(function() for _,player in ipairs(Players:GetPlayers()) do save(player) end end)
