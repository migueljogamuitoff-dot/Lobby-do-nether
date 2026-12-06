--!strict
-- ECLIPSE | Procedural R15 combat animation layer.
-- Produces stance/locomotion/attack motion without fake AnimationIds.
-- Replace/augment with authored Animation Editor clips as the project gets its final rig.
local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local TweenService = game:GetService("TweenService")

local player = Players.LocalPlayer
local combatFolder = ReplicatedStorage:WaitForChild("EclipseCombat")
local actionRemote = combatFolder:WaitForChild("Action") :: RemoteEvent
local feedbackRemote = combatFolder:WaitForChild("Feedback") :: RemoteEvent

local character: Model?
local humanoid: Humanoid?
local root: BasePart?
local motors: {[string]: Motor6D} = {}
local pose = {Root=CFrame.identity, Neck=CFrame.identity, Right=CFrame.identity, Left=CFrame.identity, RightHip=CFrame.identity, LeftHip=CFrame.identity}
local attackUntil = 0
local attackKind = "Light"
local combo = 1
local weaponType = "Fists"
local sprinting = false
local lastPose = 0

local function findMotor(parent: Instance, name: string): Motor6D?
    local item = parent:FindFirstChild(name)
    return item and item:IsA("Motor6D") and item or nil
end

local function bindCharacter(model: Model)
    character = model
    humanoid = model:WaitForChild("Humanoid") :: Humanoid
    root = model:WaitForChild("HumanoidRootPart") :: BasePart
    local upper = model:WaitForChild("UpperTorso", 8)
    local lower = model:WaitForChild("LowerTorso", 8)
    local rightUpper = model:WaitForChild("RightUpperArm", 8)
    local leftUpper = model:WaitForChild("LeftUpperArm", 8)
    local rightLower = model:WaitForChild("RightUpperLeg", 8)
    local leftLower = model:WaitForChild("LeftUpperLeg", 8)
    if not upper or not lower or not rightUpper or not leftUpper then
        warn("[ECLIPSE] Custom combat animation currently expects an R15 character.")
        return
    end
    motors.Root = findMotor(root, "Root")
    motors.Waist = findMotor(lower, "Waist")
    motors.Neck = findMotor(upper, "Neck")
    motors.Right = findMotor(upper, "RightShoulder")
    motors.Left = findMotor(upper, "LeftShoulder")
    motors.RightHip = lower:FindFirstChild("RightHip") :: Motor6D?
    motors.LeftHip = lower:FindFirstChild("LeftHip") :: Motor6D?
end

local function getWeaponType()
    if not character then return "Fists" end
    for _, item in ipairs(character:GetChildren()) do
        if item:IsA("Tool") then
            local kind = item:GetAttribute("WeaponType")
            if typeof(kind) == "string" then return kind end
        end
    end
    return "Fists"
end

local function send(action: string, index: number?)
    actionRemote:FireServer(action, index)
end

local function playAttack(kind: string, index: number?)
    attackKind = kind
    combo = index or (combo % 4 + 1)
    attackUntil = os.clock() + (kind == "Heavy" and 0.72 or 0.42)
end

feedbackRemote.OnClientEvent:Connect(function(kind, a, b, c)
    if kind == "Attack" then
        playAttack(a, b)
    elseif kind == "Dodge" then
        attackKind = "Dodge"
        attackUntil = os.clock() + 0.32
    elseif kind == "Skill" then
        attackKind = "Skill"
        attackUntil = os.clock() + 0.8
    end
end)

local function blend(motor: Motor6D?, target: CFrame, alpha: number)
    if motor then motor.Transform = motor.Transform:Lerp(target, alpha) end
end

RunService.RenderStepped:Connect(function(dt)
    if not humanoid or humanoid.Health <= 0 or not root then return end
    weaponType = getWeaponType()
    local moving = humanoid.MoveDirection.Magnitude > 0.08
    local speed = root.AssemblyLinearVelocity.Magnitude
    local run = moving and (sprinting or speed > 17)
    local t = os.clock()
    local wave = math.sin(t * (run and 12 or 7))
    humanoid.WalkSpeed = sprinting and (weaponType == "Heavy" and 20 or 25) or (weaponType == "Heavy" and 13 or 16)
    local fade = math.clamp(dt * 12, 0, 1)

    local right, left, waist, neck = CFrame.identity, CFrame.identity, CFrame.identity, CFrame.identity
    local hipR, hipL = CFrame.identity, CFrame.identity
    if weaponType == "Heavy" then
        right = CFrame.Angles(math.rad(-48), math.rad(8), math.rad(32))
        left = CFrame.Angles(math.rad(-24), math.rad(-10), math.rad(-22))
        waist = CFrame.Angles(math.rad(4), math.rad(-7), 0)
    elseif weaponType == "Light" then
        right = CFrame.Angles(math.rad(-28), math.rad(5), math.rad(18))
        left = CFrame.Angles(math.rad(-8), math.rad(-8), math.rad(-10))
        waist = CFrame.Angles(0, math.rad(-5), 0)
    elseif weaponType == "Dual" then
        right = CFrame.Angles(math.rad(-32), math.rad(5), math.rad(20))
        left = CFrame.Angles(math.rad(-32), math.rad(-5), math.rad(-20))
    elseif weaponType == "Spear" then
        right = CFrame.Angles(math.rad(-35), math.rad(12), math.rad(12))
        left = CFrame.Angles(math.rad(-45), math.rad(-12), math.rad(-12))
    else
        right = CFrame.Angles(math.rad(-8), 0, math.rad(8))
        left = CFrame.Angles(math.rad(-8), 0, math.rad(-8))
    end

    if humanoid:GetAttribute("EclipseClimbing") == true then
        right = CFrame.Angles(math.rad(-95 + wave * 8), 0, math.rad(12))
        left = CFrame.Angles(math.rad(-95 - wave * 8), 0, math.rad(-12))
        waist = CFrame.Angles(math.rad(-12), 0, 0)
        hipR = CFrame.Angles(math.rad(wave * 9), 0, 0)
        hipL = CFrame.Angles(math.rad(-wave * 9), 0, 0)
    elseif humanoid:GetState() == Enum.HumanoidStateType.Jumping or humanoid:GetState() == Enum.HumanoidStateType.Freefall then
        right *= CFrame.Angles(math.rad(-24), 0, math.rad(12))
        left *= CFrame.Angles(math.rad(-24), 0, math.rad(-12))
        waist *= CFrame.Angles(math.rad(-8), 0, 0)
        hipR = CFrame.Angles(math.rad(-18), 0, 0)
        hipL = CFrame.Angles(math.rad(18), 0, 0)
    elseif moving then
        local amount = run and 1 or 0.45
        hipR = CFrame.Angles(wave * math.rad(22) * amount, 0, 0)
        hipL = CFrame.Angles(-wave * math.rad(22) * amount, 0, 0)
        waist *= CFrame.Angles(math.rad(math.abs(wave) * (run and 5 or 2)), 0, 0)
        if weaponType == "Heavy" then
            right *= CFrame.Angles(0, 0, math.rad(wave * 3))
        else
            right *= CFrame.Angles(math.rad(wave * 5), 0, 0)
        end
    else
        local breathe = math.sin(t * 1.7) * math.rad(1.2)
        waist *= CFrame.Angles(breathe, 0, 0)
        right *= CFrame.Angles(math.sin(t * 1.5) * math.rad(1.3), 0, 0)
        left *= CFrame.Angles(math.sin(t * 1.5 + 0.7) * math.rad(1.1), 0, 0)
    end

    if t < attackUntil then
        local progress = 1 - (attackUntil - t) / (attackKind == "Heavy" and 0.72 or 0.42)
        local swing = math.sin(progress * math.pi)
        if attackKind == "Equip" then
            right *= CFrame.Angles(math.rad(-55 * (1 - progress)), 0, math.rad(30 * (1 - progress)))
            left *= CFrame.Angles(math.rad(-20 * (1 - progress)), 0, math.rad(-12 * (1 - progress)))
        elseif attackKind == "Dodge" then
            waist *= CFrame.Angles(math.rad(-20), 0, math.rad(18))
        elseif attackKind == "Skill" then
            right *= CFrame.Angles(math.rad(-80 * swing), 0, math.rad(55 * swing))
            left *= CFrame.Angles(math.rad(-65 * swing), 0, math.rad(-35 * swing))
            waist *= CFrame.Angles(math.rad(-18 * swing), math.rad(20 * swing), 0)
        elseif attackKind == "Heavy" then
            right *= CFrame.Angles(math.rad(-100 * swing), 0, math.rad(80 * swing))
            waist *= CFrame.Angles(math.rad(25 * swing), math.rad(-18 * swing), 0)
        else
            local side = (combo % 2 == 0) and -1 or 1
            right *= CFrame.Angles(math.rad(-65 * swing), math.rad(20 * side * swing), math.rad(65 * side * swing))
            waist *= CFrame.Angles(math.rad(8 * swing), math.rad(-22 * side * swing), 0)
        end
    end

    blend(motors.Right, right, fade)
    blend(motors.Left, left, fade)
    blend(motors.Waist, waist, fade)
    blend(motors.Neck, neck, fade)
    blend(motors.RightHip, hipR, fade)
    blend(motors.LeftHip, hipL, fade)
end)

local function bindTool(tool: Tool)
    tool.Equipped:Connect(function()
        local kind = tool:GetAttribute("WeaponType")
        if typeof(kind) == "string" then weaponType = kind end
        attackKind = "Equip"
        attackUntil = os.clock() + 0.5
    end)
    tool.Unequipped:Connect(function()
        weaponType = "Fists"
        attackKind = "Equip"
        attackUntil = os.clock() + 0.35
    end)
end

local function onCharacter(model: Model)
    bindCharacter(model)
    for _, item in ipairs(model:GetChildren()) do if item:IsA("Tool") then bindTool(item) end end
    model.ChildAdded:Connect(function(item) if item:IsA("Tool") then bindTool(item) end end)
end
if player.Character then onCharacter(player.Character) end
player.CharacterAdded:Connect(onCharacter)

local function makeTouchButton(text: string, pos: UDim2, callback: () -> ())
    local gui = player:WaitForChild("PlayerGui"):FindFirstChild("EclipseCombatTouch") :: ScreenGui?
    if not gui then
        gui = Instance.new("ScreenGui")
        gui.Name = "EclipseCombatTouch"
        gui.ResetOnSpawn = false
        gui.DisplayOrder = 35
        gui.Parent = player.PlayerGui
    end
    local button = Instance.new("TextButton")
    button.Size = UDim2.fromOffset(62, 62)
    button.Position = pos
    button.BackgroundColor3 = Color3.fromRGB(37, 29, 54)
    button.BackgroundTransparency = 0.12
    button.Text = text
    button.TextColor3 = Color3.fromRGB(255, 245, 255)
    button.TextSize = 14
    button.Font = Enum.Font.GothamBold
    button.Parent = gui
    local corner = Instance.new("UICorner")
    corner.CornerRadius = UDim.new(1, 0)
    corner.Parent = button
    local stroke = Instance.new("UIStroke")
    stroke.Color = Color3.fromRGB(159, 113, 225)
    stroke.Transparency = 0.2
    stroke.Parent = button
    button.Activated:Connect(callback)
end

if UserInputService.TouchEnabled then
    makeTouchButton("ATQ", UDim2.new(1, -150, 1, -178), function() send("Light") end)
    makeTouchButton("FORTE", UDim2.new(1, -82, 1, -238), function() send("Heavy") end)
    makeTouchButton("ESQ", UDim2.new(1, -220, 1, -112), function() send("Dodge") end)
    makeTouchButton("H1", UDim2.new(1, -220, 1, -188), function() send("Skill", 1) end)
    makeTouchButton("H2", UDim2.new(1, -150, 1, -250), function() send("Skill", 2) end)
    makeTouchButton("H3", UDim2.new(1, -82, 1, -310), function() send("Skill", 3) end)
end

UserInputService.InputBegan:Connect(function(input, processed)
    if processed then return end
    if input.KeyCode == Enum.KeyCode.LeftShift then sprinting = true
    elseif input.UserInputType == Enum.UserInputType.MouseButton1 then send("Light")
    elseif input.KeyCode == Enum.KeyCode.R then send("Heavy")
    elseif input.KeyCode == Enum.KeyCode.Q then send("Dodge")
    elseif input.KeyCode == Enum.KeyCode.One then send("Skill", 1)
    elseif input.KeyCode == Enum.KeyCode.Two then send("Skill", 2)
    elseif input.KeyCode == Enum.KeyCode.Three then send("Skill", 3) end
end)
UserInputService.InputEnded:Connect(function(input)
    if input.KeyCode == Enum.KeyCode.LeftShift then sprinting = false end
end)
