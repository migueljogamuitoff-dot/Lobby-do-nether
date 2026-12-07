--!strict
-- ECLIPSE | Autosaved preferences + explicitly saved HUD layout.
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local DataStoreService = game:GetService("DataStoreService")

local folder = ReplicatedStorage:FindFirstChild("EclipseRemotes") or Instance.new("Folder")
folder.Name = "EclipseRemotes"
folder.Parent = ReplicatedStorage

local function remote(name: string, className: string)
    local item = folder:FindFirstChild(name) or Instance.new(className)
    item.Name = name
    item.Parent = folder
    return item
end
local getSettings = remote("GetSettings", "RemoteFunction") :: RemoteFunction
local updateSettings = remote("UpdateSettings", "RemoteEvent") :: RemoteEvent
local saveHUD = remote("SaveHUDSettings", "RemoteEvent") :: RemoteEvent
remote("Cinematic", "RemoteEvent")

local store = DataStoreService:GetDataStore("EclipsePlayerSettings_v2")
local defaults = {SkipChestCutscene=false, CameraFOV=75, AimSensitivity=1, CameraSensitivity=1, MobileHUDScale=1, HideOwnArmor=false, HideOtherArmor=false}
local cache: {[number]: {[string]: any}} = {}
local loaded: {[number]: boolean} = {}
local function sanitize(input: any)
    local result = table.clone(defaults)
    if typeof(input) ~= "table" then return result end
    if typeof(input.SkipChestCutscene) == "boolean" then result.SkipChestCutscene=input.SkipChestCutscene end
    if typeof(input.CameraFOV) == "number" then result.CameraFOV=math.clamp(input.CameraFOV,60,100) end
    if typeof(input.AimSensitivity) == "number" then result.AimSensitivity=math.clamp(input.AimSensitivity,0.35,2.5) end
    if typeof(input.CameraSensitivity) == "number" then result.CameraSensitivity=math.clamp(input.CameraSensitivity,0.5,2) end
    if typeof(input.MobileHUDScale) == "number" then result.MobileHUDScale=math.clamp(input.MobileHUDScale,0.8,1.25) end
    if typeof(input.HideOwnArmor)=="boolean" then result.HideOwnArmor=input.HideOwnArmor end
    if typeof(input.HideOtherArmor)=="boolean" then result.HideOtherArmor=input.HideOtherArmor end
    return result
end
local function save(player: Player)
    local data=cache[player.UserId]
    if not data then return end
    local ok,err=pcall(function() store:SetAsync("u_"..player.UserId,data) end)
    if not ok then warn("[ECLIPSE] Settings save failed for "..player.UserId..": "..tostring(err)) end
end
Players.PlayerAdded:Connect(function(player)
    local ok,data=pcall(function() return store:GetAsync("u_"..player.UserId) end)
    cache[player.UserId]=sanitize(ok and data or nil)
    loaded[player.UserId]=true
    if not ok then warn("[ECLIPSE] Settings load failed; defaults used for "..player.UserId) end
end)
getSettings.OnServerInvoke=function(player)
    while player.Parent and not loaded[player.UserId] do task.wait() end
    if not cache[player.UserId] then cache[player.UserId]=table.clone(defaults) end
    return table.clone(cache[player.UserId])
end
-- These preferences autosave immediately. HUD scale is deliberately excluded.
updateSettings.OnServerEvent:Connect(function(player,incoming)
    if not loaded[player.UserId] or typeof(incoming)~="table" then return end
    local safe=sanitize(incoming)
    local current=cache[player.UserId] or table.clone(defaults)
    current.SkipChestCutscene=safe.SkipChestCutscene
    current.CameraFOV=safe.CameraFOV
    current.AimSensitivity=safe.AimSensitivity
    current.CameraSensitivity=safe.CameraSensitivity
    current.HideOwnArmor=safe.HideOwnArmor
    current.HideOtherArmor=safe.HideOtherArmor
    cache[player.UserId]=current
    updateSettings:FireClient(player,table.clone(current))
    task.spawn(save,player)
end)
-- HUD scale only changes in persistent data after explicit confirmation.
saveHUD.OnServerEvent:Connect(function(player,value)
    if not loaded[player.UserId] or typeof(value)~="number" then return end
    local current=cache[player.UserId] or table.clone(defaults)
    current.MobileHUDScale=math.clamp(value,0.8,1.25)
    cache[player.UserId]=current
    save(player)
    saveHUD:FireClient(player,current.MobileHUDScale)
end)
Players.PlayerRemoving:Connect(function(player)
    save(player)
    cache[player.UserId]=nil
    loaded[player.UserId]=nil
end)
game:BindToClose(function()
    for _,player in ipairs(Players:GetPlayers()) do save(player) end
end)
