--!strict
-- ECLIPSE | Server-authoritative combat and ability cooldowns.
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Debris = game:GetService("Debris")

local Config = require(ReplicatedStorage:WaitForChild("Shared"):WaitForChild("CombatConfig"))
local remotes = ReplicatedStorage:FindFirstChild("EclipseCombat") or Instance.new("Folder")
remotes.Name = "EclipseCombat"
remotes.Parent = ReplicatedStorage
local actionRemote = remotes:FindFirstChild("Action") or Instance.new("RemoteEvent")
actionRemote.Name = "Action"
actionRemote.Parent = remotes
local feedbackRemote = remotes:FindFirstChild("Feedback") or Instance.new("RemoteEvent")
feedbackRemote.Name = "Feedback"
feedbackRemote.Parent = remotes

local state: {[number]: {energy:number, lastAttack:number, combo:number, cooldowns:{[number]:number}}} = {}
local function getState(player: Player)
    local s = state[player.UserId]
    if not s then
        s = {energy=Config.MaxEnergy, lastAttack=0, combo=0, cooldowns={}}
        state[player.UserId] = s
    end
    return s
end

local function getWeapon(player: Player)
    local character = player.Character
    if not character then return Config.Weapons.Fists end
    for _, child in ipairs(character:GetChildren()) do
        if child:IsA("Tool") then
            local key = child:GetAttribute("WeaponArchetype")
            if typeof(key) == "string" and Config.Weapons[key] then return Config.Weapons[key] end
        end
    end
    return Config.Weapons.Fists
end

local function targetsInFront(player: Player, radius: number, damage: number)
    local character = player.Character
    local root = character and character:FindFirstChild("HumanoidRootPart") :: BasePart?
    if not root then return end
    local center = root.Position + root.CFrame.LookVector * (radius * 0.48)
    local params = OverlapParams.new()
    params.FilterType = Enum.RaycastFilterType.Exclude
    params.FilterDescendantsInstances = {character :: Model}
    for _, part in ipairs(workspace:GetPartBoundsInRadius(center, radius, params)) do
        local model = part:FindFirstAncestorOfClass("Model")
        local humanoid = model and model:FindFirstChildOfClass("Humanoid")
        local targetRoot = model and model:FindFirstChild("HumanoidRootPart") :: BasePart?
        if humanoid and model ~= character and targetRoot and humanoid.Health > 0 and (targetRoot.Position - root.Position).Magnitude <= radius then
            local offset = targetRoot.Position - root.Position
            local direction = offset.Magnitude > 0 and offset.Unit or root.CFrame.LookVector
            if root.CFrame.LookVector:Dot(direction) > -0.05 then
                humanoid:TakeDamage(damage)
                feedbackRemote:FireClient(player, "Hit", damage)
                break
            end
        end
    end
end

actionRemote.OnServerEvent:Connect(function(player, action, skillIndex)
    if typeof(action) ~= "string" then return end
    local character = player.Character
    local humanoid = character and character:FindFirstChildOfClass("Humanoid")
    local root = character and character:FindFirstChild("HumanoidRootPart") :: BasePart?
    if not humanoid or humanoid.Health <= 0 or not root then return end
    local s = getState(player)
    local now = os.clock()
    local weapon = getWeapon(player)

    if action == "Light" or action == "Heavy" then
        local cooldown = action == "Heavy" and 0.9 / weapon.AttackSpeed or 0.48 / weapon.AttackSpeed
        if now - s.lastAttack < cooldown then return end
        if now - s.lastAttack > Config.ComboResetSeconds then s.combo = 0 end
        s.lastAttack = now
        s.combo = (s.combo % 4) + 1
        local damage = weapon.Damage * (action == "Heavy" and 1.8 or 1)
        targetsInFront(player, weapon.Reach, damage)
        feedbackRemote:FireClient(player, "Attack", action, s.combo, weapon.Type)
        return
    end

    if action == "Dodge" then
        if now - (s.cooldowns[0] or 0) < 1.2 then return end
        s.cooldowns[0] = now
        local direction = humanoid.MoveDirection
        if direction.Magnitude < 0.1 then direction = -root.CFrame.LookVector end
        root.AssemblyLinearVelocity = Vector3.new(direction.X * 48, math.max(root.AssemblyLinearVelocity.Y, 5), direction.Z * 48)
        feedbackRemote:FireClient(player, "Dodge")
        return
    end

    if action == "Skill" then
        if typeof(skillIndex) ~= "number" then return end
        local skill = Config.Skills[math.floor(skillIndex)]
        if not skill then return end
        if now < (s.cooldowns[skillIndex] or 0) or s.energy < skill.Cost then return end
        s.energy -= skill.Cost
        s.cooldowns[skillIndex] = now + skill.Cooldown
        if skill.Kind == "Dash" then
            root.AssemblyLinearVelocity = root.CFrame.LookVector * 72 + Vector3.new(0, 8, 0)
        elseif skill.Damage > 0 then
            targetsInFront(player, skill.Radius, skill.Damage)
        end
        feedbackRemote:FireClient(player, "Skill", skillIndex, s.energy, skill.Name)
    end
end)

task.spawn(function()
    while true do
        task.wait(1)
        for _, player in ipairs(Players:GetPlayers()) do
            local s = getState(player)
            s.energy = math.min(Config.MaxEnergy, s.energy + Config.EnergyRegenPerSecond)
            feedbackRemote:FireClient(player, "Energy", s.energy, Config.MaxEnergy)
        end
    end
end)

Players.PlayerRemoving:Connect(function(player) state[player.UserId] = nil end)
