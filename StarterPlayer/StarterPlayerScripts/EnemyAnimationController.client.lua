--!strict
-- ECLIPSE | Client-side procedural monster animation layer (no default Roblox NPC clips).
local CollectionService=game:GetService("CollectionService")
local RunService=game:GetService("RunService")
local tracked:{[Model]:any}={}
local function motor(model:Model,name:string):Motor6D?
    local item=model:FindFirstChild(name,true)
    return item and item:IsA("Motor6D") and item or nil
end
local function register(instance:Instance)
    if not instance:IsA("Model") or tracked[instance] then return end
    local hum=instance:FindFirstChildOfClass("Humanoid")
    local root=instance:FindFirstChild("HumanoidRootPart")
    if not hum or not root then return end
    local animator=hum:FindFirstChildOfClass("Animator")
    if animator then for _,track in ipairs(animator:GetPlayingAnimationTracks()) do pcall(function() track:Stop(0) end) end end
    local animate=instance:FindFirstChild("Animate")
    if animate and animate:IsA("LocalScript") then animate.Disabled=true end
    tracked[instance]={
        Humanoid=hum,Root=root,
        Waist=motor(instance,"Waist"),Neck=motor(instance,"Neck"),
        Right=motor(instance,"RightShoulder"),Left=motor(instance,"LeftShoulder"),
        RightHip=motor(instance,"RightHip"),LeftHip=motor(instance,"LeftHip"),
        RightKnee=motor(instance,"RightKnee"),LeftKnee=motor(instance,"LeftKnee"),
        LastAttack=0,AttackStarted=0,AttackUntil=0,
    }
end
local function untrack(instance:Instance) if instance:IsA("Model") then tracked[instance]=nil end end
for _,model in ipairs(CollectionService:GetTagged("EclipseMonster")) do register(model) end
for _,model in ipairs(CollectionService:GetTagged("EclipseBoss")) do register(model) end
CollectionService:GetInstanceAddedSignal("EclipseMonster"):Connect(register)
CollectionService:GetInstanceAddedSignal("EclipseBoss"):Connect(register)
CollectionService:GetInstanceRemovedSignal("EclipseMonster"):Connect(untrack)
CollectionService:GetInstanceRemovedSignal("EclipseBoss"):Connect(untrack)

local function blend(m:Motor6D?,pose:CFrame,alpha:number)
    if m then m.Transform=m.Transform:Lerp(pose,alpha) end
end
RunService:BindToRenderStep("EclipseEnemyMotion",Enum.RenderPriority.Character.Value+2,function(dt)
    local t=os.clock()
    local remove={}
    for model,b in pairs(tracked) do
        if not model.Parent or b.Humanoid.Health<=0 then table.insert(remove,model);continue end
        local speed=Vector3.new(b.Root.AssemblyLinearVelocity.X,0,b.Root.AssemblyLinearVelocity.Z).Magnitude
        local moving=speed>1.5
        local state=model:GetAttribute("AIState") or "Patrol"
        local id=model:GetAttribute("MonsterId") or "AshWolf"
        local boss=CollectionService:HasTag(model,"EclipseBoss")
        local gait=math.sin(t*(moving and 11 or 2.1))
        local armR,armL,waist,neck=CFrame.identity,CFrame.identity,CFrame.identity,CFrame.identity
        local hipR,hipL,kneeR,kneeL=CFrame.identity,CFrame.identity,CFrame.identity,CFrame.identity
        if boss then
            waist=CFrame.Angles(math.rad(5+gait*1.5),0,0)
            neck=CFrame.Angles(math.rad(-5),0,0)
            armR=CFrame.Angles(math.rad(-38+gait*4),0,math.rad(28))
            armL=CFrame.Angles(math.rad(-38-gait*4),0,math.rad(-28))
        elseif id=="AshWolf" then
            waist=CFrame.Angles(math.rad(-8),0,0)
            neck=CFrame.Angles(math.rad(9+gait*2),0,0)
            armR=CFrame.Angles(math.rad(-16+gait*12),0,math.rad(12))
            armL=CFrame.Angles(math.rad(-16-gait*12),0,math.rad(-12))
        elseif id=="HollowStalker" then
            waist=CFrame.Angles(math.rad(17+gait*2),0,0)
            neck=CFrame.Angles(math.rad(-18),0,0)
            armR=CFrame.Angles(math.rad(-75+gait*8),0,math.rad(26))
            armL=CFrame.Angles(math.rad(-75-gait*8),0,math.rad(-26))
        else
            waist=CFrame.Angles(math.rad(3),0,0)
            armR=CFrame.Angles(math.rad(-20+gait*5),0,math.rad(10))
            armL=CFrame.Angles(math.rad(-20-gait*5),0,math.rad(-10))
        end
        if moving then
            hipR=CFrame.Angles(gait*math.rad(boss and 17 or 25),0,0)
            hipL=CFrame.Angles(-gait*math.rad(boss and 17 or 25),0,0)
            kneeR=CFrame.Angles(math.max(0,-gait)*math.rad(25),0,0)
            kneeL=CFrame.Angles(math.max(0,gait)*math.rad(25),0,0)
        end
        local lastAttack=model:GetAttribute("LastAttackAt")
        if typeof(lastAttack)=="number" and lastAttack>b.LastAttack then
            b.LastAttack=lastAttack;b.AttackStarted=t;b.AttackUntil=t+(boss and 0.8 or 0.55)
        end
        if t<b.AttackUntil then
            local p=math.clamp((t-b.AttackStarted)/(b.AttackUntil-b.AttackStarted),0,1)
            local impact=math.sin(p*math.pi)
            armR*=CFrame.Angles(math.rad(-85*impact),0,math.rad(45*impact))
            armL*=CFrame.Angles(math.rad(-65*impact),0,math.rad(-32*impact))
            waist*=CFrame.Angles(math.rad(18*impact),math.rad(12*impact),0)
        elseif state=="Dodge" then
            waist*=CFrame.Angles(math.rad(-20),0,math.rad(25))
        elseif state=="Guard" or model:GetAttribute("IsGuarding")==true then
            armR*=CFrame.Angles(math.rad(-60),0,math.rad(25))
            armL*=CFrame.Angles(math.rad(-60),0,math.rad(-25))
        end
        local alpha=math.clamp(dt*13,0,1)
        blend(b.Waist,waist,alpha);blend(b.Neck,neck,alpha)
        blend(b.Right,armR,alpha);blend(b.Left,armL,alpha)
        blend(b.RightHip,hipR,alpha);blend(b.LeftHip,hipL,alpha)
        blend(b.RightKnee,kneeR,alpha);blend(b.LeftKnee,kneeL,alpha)
    end
    for _,model in ipairs(remove) do tracked[model]=nil end
end)
