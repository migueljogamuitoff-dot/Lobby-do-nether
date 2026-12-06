--!strict
-- ECLIPSE | Persistent inventory, equipment, XP and skill unlocks.
local Players=game:GetService("Players")
local ReplicatedStorage=game:GetService("ReplicatedStorage")
local DataStoreService=game:GetService("DataStoreService")

local Catalog=require(ReplicatedStorage:WaitForChild("Shared"):WaitForChild("EclipseCatalog"))
local store=DataStoreService:GetDataStore("EclipseProfiles_v1")
local profiles:{[number]:any}={}
local loaded:{[number]:boolean}={}

local folder=ReplicatedStorage:FindFirstChild("EclipseRPG") or Instance.new("Folder")
folder.Name="EclipseRPG";folder.Parent=ReplicatedStorage
local function getRemote(name:string,className:string)
    local r=folder:FindFirstChild(name) or Instance.new(className)
    r.Name=name;r.Parent=folder;return r
end
local GetProfile=getRemote("GetProfile","RemoteFunction") :: RemoteFunction
local ProfileChanged=getRemote("ProfileChanged","RemoteEvent") :: RemoteEvent
local Action=getRemote("ProfileAction","RemoteEvent") :: RemoteEvent

local function defaultProfile()
    return {Version=1,Level=1,XP=0,SkillPoints=0,Gold=0,Inventory={
        {Id="TrainingBlade",Amount=1,Equipped=true},
        {Id="EmberPotion",Amount=3},
    },UnlockedSkills={},EquippedSkills={},Equipment={Weapon="TrainingBlade"}}
end
local function sanitize(data:any)
    if typeof(data)~="table" then return defaultProfile() end
    local p=defaultProfile()
    p.Level=math.clamp(tonumber(data.Level) or 1,1,1000)
    p.XP=math.max(0,tonumber(data.XP) or 0)
    p.SkillPoints=math.max(0,tonumber(data.SkillPoints) or 0)
    p.Gold=math.max(0,tonumber(data.Gold) or 0)
    if typeof(data.Inventory)=="table" then p.Inventory=data.Inventory end
    if typeof(data.UnlockedSkills)=="table" then p.UnlockedSkills=data.UnlockedSkills end
    if typeof(data.EquippedSkills)=="table" then p.EquippedSkills=data.EquippedSkills end
    if typeof(data.Equipment)=="table" then p.Equipment=data.Equipment end
    return p
end
local function save(player:Player)
    local p=profiles[player.UserId]
    if p then
        local ok,err=pcall(function() store:SetAsync("u_"..player.UserId,p) end)
        if not ok then warn("[ECLIPSE] Profile save failed: "..tostring(err)) end
    end
end
local function publish(player:Player)
    local p=profiles[player.UserId]
    if p then ProfileChanged:FireClient(player,p) end
end
local function findItem(p:any,id:string)
    for _,entry in ipairs(p.Inventory) do if entry.Id==id then return entry end end
end
local function xpNeeded(level:number) return math.floor(100+level*level*22) end
local function addXP(player:Player,amount:number)
    local p=profiles[player.UserId];if not p then return end
    p.XP+=math.max(0,math.floor(amount))
    while p.Level<1000 and p.XP>=xpNeeded(p.Level) do
        p.XP-=xpNeeded(p.Level);p.Level+=1;p.SkillPoints+=1
    end
    publish(player);task.spawn(save,player)
end
local function addItem(player:Player,id:string,amount:number)
    local p=profiles[player.UserId];local def=Catalog.Items[id]
    if not p or not def or amount<=0 then return false end
    local remaining=math.floor(amount)
    while remaining>0 do
        local entry=findItem(p,id)
        if not entry then
            local give=math.min(remaining,def.Stack or 1)
            table.insert(p.Inventory,{Id=id,Amount=give,Equipped=false})
            remaining-=give
        else
            local room=(def.Stack or 1)-entry.Amount
            if room<=0 then table.insert(p.Inventory,{Id=id,Amount=0,Equipped=false})
            else local give=math.min(room,remaining);entry.Amount+=give;remaining-=give end
        end
    end
    publish(player);task.spawn(save,player);return true
end

local API={}
function API.AddItem(player:Player,id:string,amount:number) return addItem(player,id,amount) end
function API.AddXP(player:Player,amount:number) addXP(player,amount) end
function API.GetProfile(player:Player) return profiles[player.UserId] end
_G.EclipseProfileService=API -- Server-only convenience for drop and quest modules.

Players.PlayerAdded:Connect(function(player)
    local ok,data=pcall(function() return store:GetAsync("u_"..player.UserId) end)
    profiles[player.UserId]=sanitize(ok and data or nil);loaded[player.UserId]=true
    if not ok then warn("[ECLIPSE] Profile load failed; using starter profile.") end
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
        local item=findItem(p,value);local def=Catalog.Weapons[value]
        if not item or not def then return end
        p.Equipment.Weapon=value
        for _,entry in ipairs(p.Inventory) do if Catalog.Weapons[entry.Id] then entry.Equipped=(entry.Id==value) end end
    elseif action=="UnlockSkill" and typeof(value)=="string" then
        local treeId,nodeId=value:match("^(%w+):([%w_]+)$")
        local tree=treeId and Catalog.SkillTrees[treeId]
        local node=tree and tree.Nodes[nodeId]
        if not node or p.UnlockedSkills[nodeId] or p.SkillPoints<node.Cost or p.Level<node.Level then return end
        for _,req in ipairs(node.Prerequisites) do if not p.UnlockedSkills[req] then return end end
        p.SkillPoints-=node.Cost;p.UnlockedSkills[nodeId]=true
    elseif action=="EquipSkill" and typeof(value)=="string" then
        local isUnlocked=false
        for treeId,tree in pairs(Catalog.SkillTrees) do
            for nodeId,node in pairs(tree.Nodes) do
                if node.SkillId==value and p.UnlockedSkills[nodeId] then isUnlocked=true end
            end
        end
        if not isUnlocked then return end
        p.EquippedSkills[value]=true
    elseif action=="UsePotion" and typeof(value)=="string" then
        local entry=findItem(p,value);local def=Catalog.Items[value]
        if not entry or entry.Amount<1 or not def or def.Type~="Consumable" then return end
        local character=player.Character;local hum=character and character:FindFirstChildOfClass("Humanoid")
        if hum and def.Heal then hum.Health=math.min(hum.MaxHealth,hum.Health+def.Heal) end
        entry.Amount-=1
        if entry.Amount<=0 then table.remove(p.Inventory,table.find(p.Inventory,entry)) end
    else return end
    publish(player);task.spawn(save,player)
end)

Players.PlayerRemoving:Connect(function(player) save(player);profiles[player.UserId]=nil;loaded[player.UserId]=nil end)
game:BindToClose(function() for _,player in ipairs(Players:GetPlayers()) do save(player) end end)
