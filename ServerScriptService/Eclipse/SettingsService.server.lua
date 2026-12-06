--!strict
-- ECLIPSE | Player settings persistence + cinematic remote
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local DataStoreService = game:GetService("DataStoreService")

local folder = ReplicatedStorage:FindFirstChild("EclipseRemotes") or Instance.new("Folder")
folder.Name = "EclipseRemotes"
folder.Parent = ReplicatedStorage

local getSettings = folder:FindFirstChild("GetSettings") or Instance.new("RemoteFunction")
getSettings.Name = "GetSettings"
getSettings.Parent = folder

local updateSettings = folder:FindFirstChild("UpdateSettings") or Instance.new("RemoteEvent")
updateSettings.Name = "UpdateSettings"
updateSettings.Parent = folder

local cinematic = folder:FindFirstChild("Cinematic") or Instance.new("RemoteEvent")
cinematic.Name = "Cinematic"
cinematic.Parent = folder

local store = DataStoreService:GetDataStore("EclipsePlayerSettings_v1")
local defaults = {SkipChestCutscene = false, CameraFOV = 75, AimSensitivity = 1.0, CameraSensitivity = 1.0, MobileHUDScale = 1.0}
local cache: {[number]: {[string]: any}} = {}

local function sanitize(input: any)
    local result = table.clone(defaults)
    if typeof(input) ~= "table" then return result end
    if typeof(input.SkipChestCutscene) == "boolean" then result.SkipChestCutscene = input.SkipChestCutscene end
    if typeof(input.CameraFOV) == "number" then result.CameraFOV = math.clamp(input.CameraFOV, 60, 100) end
    if typeof(input.AimSensitivity) == "number" then result.AimSensitivity = math.clamp(input.AimSensitivity, 0.35, 2.5) end
    if typeof(input.CameraSensitivity) == "number" then result.CameraSensitivity = math.clamp(input.CameraSensitivity, 0.5, 2) end
    if typeof(input.MobileHUDScale) == "number" then result.MobileHUDScale = math.clamp(input.MobileHUDScale, 0.8, 1.25) end
    return result
end

Players.PlayerAdded:Connect(function(player)
    local ok, data = pcall(function() return store:GetAsync("u_" .. player.UserId) end)
    cache[player.UserId] = sanitize(ok and data or nil)
end)

getSettings.OnServerInvoke = function(player)
    if not cache[player.UserId] then cache[player.UserId] = table.clone(defaults) end
    return table.clone(cache[player.UserId])
end

updateSettings.OnServerEvent:Connect(function(player, incoming)
    local safe = sanitize(incoming)
    cache[player.UserId] = safe
    updateSettings:FireClient(player, safe)
    task.spawn(function()
        pcall(function() store:SetAsync("u_" .. player.UserId, safe) end)
    end)
end)

Players.PlayerRemoving:Connect(function(player)
    local data = cache[player.UserId]
    if data then pcall(function() store:SetAsync("u_" .. player.UserId, data) end) end
    cache[player.UserId] = nil
end)
