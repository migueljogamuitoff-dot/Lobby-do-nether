--!strict
-- ECLIPSE | Mobile-friendly distance LOD for event VFX.
local Players=game:GetService("Players")
local CollectionService=game:GetService("CollectionService")
local Workspace=game:GetService("Workspace")
local player=Players.LocalPlayer
local enabledState:{[Instance]:boolean}={}
local function setEffects(root:Instance,enabled:boolean)
    for _,object in ipairs(root:GetDescendants()) do
        if object:IsA("PointLight") or object:IsA("SpotLight") or object:IsA("SurfaceLight")
            or object:IsA("ParticleEmitter") or object:IsA("Trail") or object:IsA("Beam")
            or object:IsA("Fire") or object:IsA("Smoke") or object:IsA("Sparkles") then
            if enabledState[object]==nil then enabledState[object]=object.Enabled end
            object.Enabled=enabled and enabledState[object] or false
        end
    end
end
local accumulator=0
game:GetService("RunService").RenderStepped:Connect(function(dt)
    accumulator+=dt
    if accumulator<1 then return end
    accumulator=0
    local camera=Workspace.CurrentCamera
    if not camera then return end
    local cameraPosition=camera.CFrame.Position
    for _,item in ipairs(CollectionService:GetTagged("EclipseVFX")) do
        if item.Parent then
            local position
            if item:IsA("Model") then position=item:GetPivot().Position
            elseif item:IsA("BasePart") then position=item.Position end
            if position then
                local distance=(cameraPosition-position).Magnitude
                setEffects(item,distance<240)
            end
        end
    end
end)
