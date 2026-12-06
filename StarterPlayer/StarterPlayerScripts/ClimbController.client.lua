--!strict
-- ECLIPSE | Weight-aware wall climbing with dedicated mobile up/down controls.
local Players=game:GetService("Players")
local CollectionService=game:GetService("CollectionService")
local UserInputService=game:GetService("UserInputService")
local RunService=game:GetService("RunService")
local ReplicatedStorage=game:GetService("ReplicatedStorage")
local Workspace=game:GetService("Workspace")
local player=Players.LocalPlayer
local traversal=ReplicatedStorage:WaitForChild("EclipseAdventure"):WaitForChild("TraversalState") :: RemoteEvent
local climbing=false
local character:Model?
local humanoid:Humanoid?
local root:BasePart?
local climbNormal=Vector3.zero
local climbPart:Instance?
local oldAutoRotate=true
local climbUp=false
local climbDown=false
local rayParams=RaycastParams.new()
rayParams.FilterType=Enum.RaycastFilterType.Exclude
local controls=Instance.new("ScreenGui");controls.Name="EclipseClimbControls";controls.ResetOnSpawn=false;controls.DisplayOrder=39;controls.Enabled=false;controls.Parent=player:WaitForChild("PlayerGui")
local function climbButton(text:string,y:number)
    local b=Instance.new("TextButton");b.Size=UDim2.fromOffset(58,58);b.Position=UDim2.new(1,-80,0.55,y)
    b.BackgroundColor3=Color3.fromRGB(41,32,60);b.Text=text;b.TextColor3=Color3.new(1,1,1);b.TextSize=22;b.Font=Enum.Font.GothamBold;b.Parent=controls
    local c=Instance.new("UICorner");c.CornerRadius=UDim.new(1,0);c.Parent=b
    b.InputBegan:Connect(function(input) if input.UserInputType==Enum.UserInputType.Touch or input.UserInputType==Enum.UserInputType.MouseButton1 then
        if text=="▲" then climbUp=true else climbDown=true end
    end end)
    b.InputEnded:Connect(function(input) if input.UserInputType==Enum.UserInputType.Touch or input.UserInputType==Enum.UserInputType.MouseButton1 then
        if text=="▲" then climbUp=false else climbDown=false end
    end end)
end
climbButton("▲",-65);climbButton("▼",2)
local function findSurface()
    if not root or not character then return nil end
    rayParams.FilterDescendantsInstances={character}
    return Workspace:Raycast(root.Position+Vector3.new(0,1.2,0),root.CFrame.LookVector*4,rayParams)
end
local function isClimbable(hit:RaycastResult)
    if hit.Instance==Workspace.Terrain then
        local steep=hit.Normal.Y<0.58
        local rock=hit.Material==Enum.Material.Rock or hit.Material==Enum.Material.Slate or hit.Material==Enum.Material.Ground
        return steep and rock
    end
    return hit.Instance:IsA("BasePart") and CollectionService:HasTag(hit.Instance,"EclipseClimbable")
end
local function stopClimb()
    if not climbing then return end
    climbing=false;controls.Enabled=false;traversal:FireServer("Climb",false)
    if humanoid then
        humanoid:SetAttribute("EclipseClimbing",false)
        humanoid.AutoRotate=oldAutoRotate
        humanoid:ChangeState(Enum.HumanoidStateType.Freefall)
    end
    if root then
        for _,name in ipairs({"EclipseClimbAttachment","EclipseClimbVelocity","EclipseClimbAlign"}) do
            local obj=root:FindFirstChild(name);if obj then obj:Destroy() end
        end
    end
    climbPart=nil;climbUp=false;climbDown=false
end
local function startClimb(hit:RaycastResult)
    if not humanoid or not root then return end
    climbing=true;controls.Enabled=UserInputService.TouchEnabled
    traversal:FireServer("Climb",true)
    humanoid:SetAttribute("EclipseClimbing",true)
    climbPart=hit.Instance;climbNormal=hit.Normal
    oldAutoRotate=humanoid.AutoRotate;humanoid.AutoRotate=false
    humanoid:ChangeState(Enum.HumanoidStateType.Physics)
    local attachment=Instance.new("Attachment");attachment.Name="EclipseClimbAttachment";attachment.Parent=root
    local align=Instance.new("AlignOrientation");align.Name="EclipseClimbAlign";align.Mode=Enum.OrientationAlignmentMode.OneAttachment
    align.Attachment0=attachment;align.Responsiveness=20;align.MaxTorque=50000
    align.CFrame=CFrame.lookAt(Vector3.zero,-climbNormal);align.Parent=root
    local velocity=Instance.new("LinearVelocity");velocity.Name="EclipseClimbVelocity";velocity.Attachment0=attachment
    velocity.RelativeTo=Enum.ActuatorRelativeTo.World;velocity.MaxForce=50000;velocity.VectorVelocity=Vector3.zero;velocity.Parent=root
end
local function bind(model:Model)
    stopClimb();character=model
    humanoid=model:WaitForChild("Humanoid") :: Humanoid
    root=model:WaitForChild("HumanoidRootPart") :: BasePart
end
if player.Character then bind(player.Character) end
player.CharacterAdded:Connect(bind)
UserInputService.InputBegan:Connect(function(input,processed)
    if processed then return end
    if input.KeyCode==Enum.KeyCode.Space and climbing then stopClimb()
    elseif input.KeyCode==Enum.KeyCode.W or input.KeyCode==Enum.KeyCode.Up then climbUp=true
    elseif input.KeyCode==Enum.KeyCode.S or input.KeyCode==Enum.KeyCode.Down then climbDown=true end
end)
UserInputService.InputEnded:Connect(function(input)
    if input.KeyCode==Enum.KeyCode.W or input.KeyCode==Enum.KeyCode.Up then climbUp=false
    elseif input.KeyCode==Enum.KeyCode.S or input.KeyCode==Enum.KeyCode.Down then climbDown=false end
end)
RunService.Heartbeat:Connect(function()
    if not humanoid or not root then return end
    if not climbing then
        if humanoid.MoveDirection.Magnitude>0.1 and (player:GetAttribute("EclipseStamina") or 100)>3 then
            local hit=findSurface()
            if hit and isClimbable(hit) then startClimb(hit) end
        end
        return
    end
    local stamina=player:GetAttribute("EclipseStamina") or 0
    if stamina<=0 or not climbPart or not climbPart.Parent then stopClimb();return end
    local velocity=root:FindFirstChild("EclipseClimbVelocity") :: LinearVelocity?
    if not velocity then stopClimb();return end
    local weight=player:GetAttribute("EclipseCarryWeight") or 0
    local speed=math.max(4.2,12-weight*0.3)
    local vertical=(climbUp and 1 or 0)-(climbDown and 1 or 0)
    if not UserInputService.TouchEnabled and not climbUp and not climbDown then
        vertical=humanoid.MoveDirection:Dot(Workspace.CurrentCamera and Workspace.CurrentCamera.CFrame.LookVector or Vector3.zAxis)
    end
    local side=climbNormal:Cross(Vector3.yAxis)
    if side.Magnitude>0 then side=side.Unit else side=Vector3.xAxis end
    local lateral=0
    if UserInputService:IsKeyDown(Enum.KeyCode.D) then lateral+=1 end
    if UserInputService:IsKeyDown(Enum.KeyCode.A) then lateral-=1 end
    velocity.VectorVelocity=Vector3.yAxis*vertical*speed+side*lateral*speed*0.55
    if velocity.VectorVelocity.Magnitude<0.1 then velocity.VectorVelocity=Vector3.zero end
    local check=Workspace:Raycast(root.Position+climbNormal*1.4,-climbNormal*3,rayParams)
    if not check then stopClimb() end
end)
