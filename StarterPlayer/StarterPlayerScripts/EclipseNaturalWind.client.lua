--!strict
-- ECLIPSE | Client-side wind field for leaves, shrubs and grass.
-- Each client animates only nearby anchored foliage; no per-frame server physics.
local CollectionService=game:GetService("CollectionService")
local RunService=game:GetService("RunService")
local Workspace=game:GetService("Workspace")
local tracked:{[BasePart]:any}={}
local TAGS={"EclipseWindLeaf","EclipseWindGrass","EclipseWindBush"}
local UPDATE_RATE=1/24
local accumulator=0
local windDirection=Vector3.new(0.82,0,0.57).Unit
local function add(instance:Instance)
    if not instance:IsA("BasePart") or tracked[instance] then return end
    tracked[instance]={Base=instance.CFrame,Phase=instance:GetAttribute("WindPhase") or math.random()*math.pi*2,
        Strength=instance:GetAttribute("WindStrength") or (CollectionService:HasTag(instance,"EclipseWindGrass") and 0.16 or 0.045),
        Kind=CollectionService:HasTag(instance,"EclipseWindGrass") and "Grass" or CollectionService:HasTag(instance,"EclipseWindBush") and "Bush" or "Leaf"}
end
local function remove(instance:Instance)
    if instance:IsA("BasePart") then
        local state=tracked[instance]
        if state and instance.Parent then instance.CFrame=state.Base end
        tracked[instance]=nil
    end
end
for _,tag in ipairs(TAGS) do
    for _,instance in ipairs(CollectionService:GetTagged(tag)) do add(instance) end
    CollectionService:GetInstanceAddedSignal(tag):Connect(add)
    CollectionService:GetInstanceRemovedSignal(tag):Connect(remove)
end
RunService:BindToRenderStep("EclipseNaturalWind",Enum.RenderPriority.Last.Value,function(dt)
    accumulator+=dt
    if accumulator<UPDATE_RATE then return end
    local step=accumulator;accumulator=0
    local camera=Workspace.CurrentCamera
    if not camera then return end
    local now=os.clock()
    local gust=0.72+0.28*math.sin(now*0.31)+0.12*math.sin(now*0.83)
    local wind=windDirection*(0.72+0.28*math.sin(now*0.12))
    for part,state in pairs(tracked) do
        if not part.Parent then tracked[part]=nil;continue end
        local distance=(part.Position-camera.CFrame.Position).Magnitude
        if distance>230 then
            if state.Active then part.CFrame=state.Base;state.Active=false end
            continue
        end
        state.Active=true
        local phase=now*(state.Kind=="Grass" and 2.6 or 1.15)+state.Phase
        local strength=state.Strength*gust*(1-math.clamp(distance/300,0,0.75))
        local sway=math.sin(phase)*strength
        local flutter=math.sin(phase*1.73+state.Phase)*strength*0.38
        local yaw=math.sin(phase*0.47+state.Phase)*strength*0.22
        local rotation
        if state.Kind=="Grass" then
            rotation=CFrame.Angles(sway,0,-sway*0.78)
        elseif state.Kind=="Bush" then
            rotation=CFrame.Angles(flutter*0.42,yaw, -sway*0.5)
        else
            rotation=CFrame.Angles(flutter*0.65,yaw,sway)
        end
        local drift=CFrame.new(wind.X*strength*0.12,0,wind.Z*strength*0.12)
        part.CFrame=state.Base*drift*rotation
    end
end)
