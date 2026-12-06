--!strict
-- ECLIPSE | Server API for rare weapon, boss and chest cinematics.
-- Require from server-side weapon/drop/boss/chest systems.
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local remote = ReplicatedStorage:WaitForChild("EclipseRemotes"):WaitForChild("Cinematic") :: RemoteEvent

local CinematicService = {}

local function send(player: Player, payload: {[string]: any})
    if player and player.Parent then remote:FireClient(player, payload) end
end

function CinematicService.PlayLegendaryWeapon(player: Player, weaponName: string, rarity: string?)
    send(player, {kind = "Weapon", title = weaponName, subtitle = rarity or "ARMA LENDÁRIA", duration = 5.5})
end

function CinematicService.PlayBossIntro(player: Player, bossName: string, bossPosition: Vector3)
    send(player, {kind = "Boss", title = bossName, subtitle = "UMA PRESENÇA ANTIGA DESPERTA", position = bossPosition, duration = 6.5})
end

function CinematicService.PlayChest(player: Player, chestPosition: Vector3, rarity: string?)
    send(player, {kind = "Chest", title = "TESOURO DESCOBERTO", subtitle = rarity or "RECOMPENSA", position = chestPosition, duration = 2.8})
end

return CinematicService
