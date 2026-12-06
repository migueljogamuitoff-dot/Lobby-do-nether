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
        Inventory={{Id="TrainingBlade",Amount=1,Equipped=true},{Id="EmberPotion",Amount=3,Equipped=false}},
        UnlockedSkills={},EquippedSkills={},Equipment={Weapon="TrainingBlade"}}
end
local function sanitize(data:any)
    local p=defaultProfile()
    if typeof(data)~="table" then return p end
    p.Level=math.clamp(math.floor(tonumber(data.Level) or 1),1,1000)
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
    return p
end
local function publish(player:Player)
    local p=profiles[player.UserId]
    if p then
        player:SetAttribute("EclipseLevel",p.Level)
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
    p.XP+=math.max(0,math.floor(amount))
    local function needed(level:number) return math.floor(100+level*level*22) end
    while p.Level<1000 and p.XP>=needed(p.Level) do
        p.XP-=needed(p.Level);p.Level+=1;p.SkillPoints+=1
    end
    publish(player);task.spawn(save,player)
end
local function makeWeaponTool(player:Player,id:string)
    local definition=Catalog.Weapons[id]
    if not definition then return end
    local backpack=player:FindFirstChildOfClass("Backpack")
    if not backpack then return end
    for _,container in ipairs({backpack,player.Character}) do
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
    local handle=Instance.new("Part")
    handle.Name="Handle";handle.Size=Vector3.new(0.38,0.38,1.25)
    handle.Color=Color3.fromRGB(73,53,48);handle.Material=Enum.Material.Metal
    handle.CanCollide=false;handle.Massless=true;handle.Parent=tool
    local blade=Instance.new("Part")
    blade.Name="Blade";blade.Size=Vector3.new(0.22,definition.Archetype=="HeavySword" and 5.8 or 4.2,0.5)
    blade.CFrame=handle.CFrame*CFrame.new(0,blade.Size.Y*0.5+0.2,0)
    blade.Color=definition.Rarity=="Legendary" and Color3.fromRGB(226,169,75) or Color3.fromRGB(171,187,216)
    blade.Material=Enum.Material.Metal;blade.CanCollide=false;blade.Massless=true;blade.Parent=tool
    local weld=Instance.new("WeldConstraint");weld.Part0=handle;weld.Part1=blade;weld.Parent=handle
    local guard=Instance.new("Part")
    guard.Name="Guard";guard.Size=Vector3.new(1.15,0.18,0.28);guard.CFrame=handle.CFrame*CFrame.new(0,0.25,0)
    guard.Color=Color3.fromRGB(158,110,61);guard.Material=Enum.Material.Metal;guard.CanCollide=false;guard.Massless=true;guard.Parent=tool
    local guardWeld=Instance.new("WeldConstraint");guardWeld.Part0=handle;guardWeld.Part1=guard;guardWeld.Parent=handle
    tool.Grip=CFrame.new(0,-0.75,0)*CFrame.Angles(math.rad(90),0,0)
    tool.Parent=backpack
    local adventure=_G.EclipseAdventureService
    if adventure and adventure.RefreshStats then adventure.RefreshStats(player) end
end
local API={}
function API.AddItem(player:Player,id:string,amount:number) return addItem(player,id,amount) end
function API.AddXP(player:Player,amount:number) addXP(player,amount) end
function API.GetProfile(player:Player) return profiles[player.UserId] end
function API.Save(player:Player) task.spawn(save,player) end
function API.SpendSkillPoint(player:Player)
    local p=profiles[player.UserId]
    if not p or p.SkillPoints<1 then return false end
    p.SkillPoints-=1;publish(player);task.spawn(save,player);return true
end
function API.AddGold(player:Player,amount:number)
    local p=profiles[player.UserId];if not p then return false end
    p.Gold=math.max(0,p.Gold+math.floor(amount));publish(player);task.spawn(save,player);return true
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
    local weaponId=p.Equipment and p.Equipment.Weapon
    if weaponId and Catalog.Weapons[weaponId] then
        player.CharacterAdded:Connect(function()
            task.wait(0.5);makeWeaponTool(player,weaponId)
        end)
        if player.Character then task.defer(makeWeaponTool,player,weaponId) end
    end
    publish(player)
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
        entry.Amount-=1
        if entry.Amount<=0 then table.remove(p.Inventory,table.find(p.Inventory,entry)) end
    else return end
    local adventure=_G.EclipseAdventureService
    if adventure and adventure.RefreshStats then adventure.RefreshStats(player) end
    publish(player);task.spawn(save,player)
end)

Players.PlayerRemoving:Connect(function(player) save(player);profiles[player.UserId]=nil;loaded[player.UserId]=nil end)
game:BindToClose(function() for _,player in ipairs(Players:GetPlayers()) do save(player) end end)
