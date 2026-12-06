--!strict
-- ECLIPSE | Contextual climbing for parts tagged "EclipseClimbable".
-- Tag cliffs/walls that have safe handholds. Keeps climbing client responsive;
-- server validates character physics through normal Roblox ownership/character replication.
local Players = game:GetService("Players")
local CollectionService = game:GetService("CollectionService")
local UserInputService = game:GetService("UserInputService")
local RunService = game:GetService("RunService")
local Workspace = game:GetService("Workspace")

local player = Players.LocalPlayer
local climbing = false
local character: Model?
local humanoid: Humanoid?
local root: BasePart?
local climbNormal = Vector3.zero
local climbPart: BasePart?
local oldAutoRotate = true
local climbSpeed = 11
local rayParams = RaycastParams.new()
rayParams.FilterType = Enum.RaycastFilterType.Exclude

local function findClimbSurface()
    if not root or not character then return nil end
    rayParams.FilterDescendantsInstances = {character}
    local origin = root.Position + Vector3.new(0, 1.2, 0)
    local result = Workspace:Raycast(origin, root.CFrame.LookVector * 4, rayParams)
    if result and result.Instance:IsA("BasePart") and CollectionService:HasTag(result.Instance, "EclipseClimbable") then
        return result
    end
    return nil
end

local function stopClimb()
    if not climbing then return end
    climbing = false
    if humanoid then
        humanoid:SetAttribute("EclipseClimbing", false)
        humanoid.AutoRotate = oldAutoRotate
        humanoid:ChangeState(Enum.HumanoidStateType.Freefall)
    end
    if root then
        local attachment = root:FindFirstChild("EclipseClimbAttachment")
        if attachment then attachment:Destroy() end
        local velocity = root:FindFirstChild("EclipseClimbVelocity")
        if velocity then velocity:Destroy() end
        local align = root:FindFirstChild("EclipseClimbAlign")
        if align then align:Destroy() end
    end
    climbPart = nil
end

local function startClimb(hit: RaycastResult)
    if not humanoid or not root then return end
    climbing = true
    humanoid:SetAttribute("EclipseClimbing", true)
    climbPart = hit.Instance :: BasePart
    climbNormal = hit.Normal
    oldAutoRotate = humanoid.AutoRotate
    humanoid.AutoRotate = false
    humanoid:ChangeState(Enum.HumanoidStateType.Physics)

    local attachment = Instance.new("Attachment")
    attachment.Name = "EclipseClimbAttachment"
    attachment.Parent = root

    local align = Instance.new("AlignOrientation")
    align.Name = "EclipseClimbAlign"
    align.Mode = Enum.OrientationAlignmentMode.OneAttachment
    align.Attachment0 = attachment
    align.Responsiveness = 18
    align.MaxTorque = 50000
    align.CFrame = CFrame.lookAt(root.Position, root.Position - climbNormal)
    align.Parent = root

    local velocity = Instance.new("LinearVelocity")
    velocity.Name = "EclipseClimbVelocity"
    velocity.Attachment0 = attachment
    velocity.RelativeTo = Enum.ActuatorRelativeTo.World
    velocity.MaxForce = 50000
    velocity.VectorVelocity = Vector3.zero
    velocity.Parent = root
end

local function bind(model: Model)
    stopClimb()
    character = model
    humanoid = model:WaitForChild("Humanoid") :: Humanoid
    root = model:WaitForChild("HumanoidRootPart") :: BasePart
end
if player.Character then bind(player.Character) end
player.CharacterAdded:Connect(bind)

UserInputService.InputBegan:Connect(function(input, processed)
    if processed then return end
    if input.KeyCode == Enum.KeyCode.Space and climbing then
        stopClimb()
    end
end)

RunService.Heartbeat:Connect(function()
    if not humanoid or not root then return end
    if not climbing then
        if humanoid.MoveDirection.Magnitude > 0.1 then
            local hit = findClimbSurface()
            if hit then startClimb(hit) end
        end
        return
    end
    if not climbPart or not climbPart.Parent then stopClimb() return end
    local velocity = root:FindFirstChild("EclipseClimbVelocity") :: LinearVelocity?
    if not velocity then stopClimb() return end
    local vertical = 0
    if UserInputService:IsKeyDown(Enum.KeyCode.W) or UserInputService:IsKeyDown(Enum.KeyCode.Up) then vertical += 1 end
    if UserInputService:IsKeyDown(Enum.KeyCode.S) or UserInputService:IsKeyDown(Enum.KeyCode.Down) then vertical -= 1 end
    local horizontal = 0
    if UserInputService:IsKeyDown(Enum.KeyCode.D) then horizontal += 1 end
    if UserInputService:IsKeyDown(Enum.KeyCode.A) then horizontal -= 1 end
    if UserInputService.TouchEnabled then
        vertical = humanoid.MoveDirection.Magnitude > 0.1 and 1 or 0
    end
    local tangent = Vector3.yAxis
    local side = climbNormal:Cross(tangent).Unit
    velocity.VectorVelocity = tangent * vertical * climbSpeed + side * horizontal * climbSpeed
    if humanoid.MoveDirection.Magnitude < 0.05 and vertical == 0 and horizontal == 0 then
        velocity.VectorVelocity = Vector3.zero
    end
    local origin = root.Position + climbNormal * 1.4
    local check = Workspace:Raycast(origin, -climbNormal * 3, rayParams)
    if not check then stopClimb() end
end)
