--!strict
-- ECLIPSE | Client-side gait animation for tagged mounts.
local CollectionService=game:GetService("CollectionService")
local RunService=game:GetService("RunService")
local tracked:{[Model]:any}={}

local function register(instance:Instance)
    if not instance:IsA("Model") or tracked[instance] then return end
    -- Authored per-mount AnimationController tracks take precedence. This legacy
    -- procedural leg fallback must not write the same Motor6D.Transform values.
    if instance:FindFirstChildOfClass("AnimationController")
        or instance:FindFirstChildOfClass("Humanoid")
        or instance:FindFirstChild("EclipseAnimations") then return end
    local root=instance:FindFirstChild("MountRoot") :: BasePart?
    if not root then return end
    local joints={}
    for _,descendant in ipairs(root:GetDescendants()) do
        if descendant:IsA("Motor6D") and descendant.Name=="LegJoint" then
            table.insert(joints,descendant)
        end
    end
    if #joints==0 then return end
    tracked[instance]={Root=root,Joints=joints,Phase=0}
end
local function unregister(instance:Instance)
    if instance:IsA("Model") then tracked[instance]=nil end
end
for _,mount in ipairs(CollectionService:GetTagged("EclipseMount")) do register(mount) end
CollectionService:GetInstanceAddedSignal("EclipseMount"):Connect(register)
CollectionService:GetInstanceRemovedSignal("EclipseMount"):Connect(unregister)

RunService.RenderStepped:Connect(function(dt)
    for model,state in pairs(tracked) do
        if not model.Parent or not state.Root.Parent then tracked[model]=nil;continue end
        local velocity=state.Root.AssemblyLinearVelocity
        local speed=Vector3.new(velocity.X,0,velocity.Z).Magnitude
        local moving=speed>1.4
        local phaseRate=math.clamp(speed*0.55,2.5,13)
        if moving then state.Phase+=dt*phaseRate end
        local stride=moving and math.sin(state.Phase) or 0
        local isDrake=model.Name=="RiftDrake"
        local isStag=model.Name=="MoonStag"
        for index,joint in ipairs(state.Joints) do
            local diagonal=(index==1 or index==4) and 1 or -1
            local amplitude=isStag and 18 or isDrake and 26 or 22
            local swing=stride*math.rad(amplitude)*diagonal
            if not moving then swing=math.sin(os.clock()*1.4+index)*math.rad(1.2) end
            joint.Transform=joint.Transform:Lerp(CFrame.Angles(swing,0,0),math.clamp(dt*12,0,1))
        end
    end
end)
