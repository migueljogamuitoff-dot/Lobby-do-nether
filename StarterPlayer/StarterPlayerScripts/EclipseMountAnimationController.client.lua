--!strict
-- ECLIPSE | Independent animation controller for every mount creature.
-- Tag a mount Model with CollectionService tag "EclipseMount" or set Attribute EclipseMount=true.
-- Add an AnimationController (or Humanoid) and a child Folder named EclipseAnimations.
-- Each mount supplies its OWN Animation objects/IDs; no horse/default set is shared.
local CollectionService=game:GetService("CollectionService")
local RunService=game:GetService("RunService")
local bound:{[Model]:any}={}
local STEP=1/20

local function getRoot(model:Model):BasePart?
    if model.PrimaryPart then return model.PrimaryPart end
    local root=model:FindFirstChild("HumanoidRootPart",true)
    if root and root:IsA("BasePart") then return root end
    return model:FindFirstChildWhichIsA("BasePart",true)
end

local function bind(model:Model)
    if bound[model] or not model:IsA("Model") then return end
    local controller=model:FindFirstChildOfClass("AnimationController")
    local humanoid=model:FindFirstChildOfClass("Humanoid")
    local animator=(humanoid and humanoid:FindFirstChildOfClass("Animator"))
        or (controller and controller:FindFirstChildOfClass("Animator"))
    if not animator then
        if humanoid then
            animator=Instance.new("Animator")
            animator.Parent=humanoid
        elseif controller then
            animator=Instance.new("Animator")
            animator.Parent=controller
        else
            warn("[ECLIPSE MOUNT] "..model:GetFullName().." precisa de AnimationController ou Humanoid.")
            return
        end
    end
    local folder=model:FindFirstChild("EclipseAnimations")
    if not folder or not folder:IsA("Folder") then
        warn("[ECLIPSE MOUNT] "..model.Name.." não possui a pasta EclipseAnimations.")
        return
    end
    local tracks:{[string]:AnimationTrack}={}
    for _,item in ipairs(folder:GetChildren()) do
        if item:IsA("Animation") and item.AnimationId~="" then
            local ok,track=pcall(function() return animator:LoadAnimation(item) end)
            if ok and track then
                track.Priority=Enum.AnimationPriority.Movement
                track.Looped=item.Name=="Idle" or item.Name=="Walk" or item.Name=="Run"
                    or item.Name=="Sprint" or item.Name=="TurnLeft" or item.Name=="TurnRight"
                tracks[item.Name]=track
            end
        end
    end
    bound[model]={Root=getRoot(model),Tracks=tracks,Current=nil,Accumulator=0}
    model.Destroying:Connect(function() bound[model]=nil end)
end

local function unbind(model:Model)
    local state=bound[model]
    if not state then return end
    for _,track in pairs(state.Tracks) do
        pcall(function() track:Stop(0.1) end)
    end
    bound[model]=nil
end

for _,model in ipairs(CollectionService:GetTagged("EclipseMount")) do
    if model:IsA("Model") then bind(model) end
end
CollectionService:GetInstanceAddedSignal("EclipseMount"):Connect(function(instance)
    if instance:IsA("Model") then task.defer(bind,instance) end
end)
CollectionService:GetInstanceRemovedSignal("EclipseMount"):Connect(function(instance)
    if instance:IsA("Model") then unbind(instance) end
end)
workspace.DescendantAdded:Connect(function(instance)
    if instance:IsA("Model") and instance:GetAttribute("EclipseMount")==true then
        task.defer(function()
            if instance.Parent then bind(instance) end
        end)
    end
end)
for _,instance in ipairs(workspace:GetDescendants()) do
    if instance:IsA("Model") and instance:GetAttribute("EclipseMount")==true then bind(instance) end
end

local function play(state:any,name:string)
    local nextTrack=state.Tracks[name]
    if not nextTrack then return end
    if state.Current==nextTrack and nextTrack.IsPlaying then return end
    if state.Current and state.Current.IsPlaying then state.Current:Stop(0.12) end
    nextTrack:Play(0.12)
    state.Current=nextTrack
end

RunService.Heartbeat:Connect(function(dt)
    for model,state in pairs(bound) do
        if not model.Parent then unbind(model);continue end
        state.Accumulator+=dt
        if state.Accumulator<STEP then continue end
        state.Accumulator=0
        local root=state.Root or getRoot(model)
        state.Root=root
        if not root then continue end
        local velocity=root.AssemblyLinearVelocity
        local speed=Vector3.new(velocity.X,0,velocity.Z).Magnitude
        local turn=root.AssemblyAngularVelocity.Y
        local name
        if velocity.Y>3 then
            name="Jump"
        elseif velocity.Y< -3 then
            name="Fall"
        elseif math.abs(turn)>1.25 then
            name=turn>0 and "TurnLeft" or "TurnRight"
        elseif speed>=(model:GetAttribute("EclipseMountSprintSpeed") or 20) then
            name="Sprint"
        elseif speed>=(model:GetAttribute("EclipseMountRunSpeed") or 10) then
            name="Run"
        elseif speed>1 then
            name="Walk"
        else
            name="Idle"
        end
        play(state,name)
    end
end)
