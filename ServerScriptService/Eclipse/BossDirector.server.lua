--!strict
-- ECLIPSE | Multi-phase boss controller.
-- Tag a humanoid Model with EclipseBoss and set BossId="AshenWarden".
local CollectionService=game:GetService("CollectionService")
local Players=game:GetService("Players")
local ReplicatedStorage=game:GetService("ReplicatedStorage")
local Catalog=require(ReplicatedStorage:WaitForChild("Shared"):WaitForChild("EclipseCatalog"))
local profiles=Catalog.Bosses
local Cinematic=require(script.Parent:WaitForChild("CinematicService"))
local tracked={}
local rng=Random.new()

local function phaseFor(profile:any,ratio:number)
    local chosen=profile.Phases[1]
    for _,phase in ipairs(profile.Phases) do if ratio<=phase.At then chosen=phase end end
    return chosen
end
local function nearestPlayers(position:Vector3,radius:number)
    local result={}
    for _,player in ipairs(Players:GetPlayers()) do
        local char=player.Character;local root=char and char:FindFirstChild("HumanoidRootPart") :: BasePart?
        if root and (root.Position-position).Magnitude<=radius then table.insert(result,player) end
    end
    return result
end
local function shockwave(model:Model,root:BasePart,phase:any)
    model:SetAttribute("BossTelegraph",true)
    local warning=Instance.new("Part")
    warning.Name="BossAttackWarning";warning.Shape=Enum.PartType.Cylinder
    warning.Size=Vector3.new(0.35,phase.Radius*2,phase.Radius*2)
    warning.CFrame=CFrame.new(root.Position+Vector3.new(0,-2.5,0))*CFrame.Angles(0,0,math.rad(90))
    warning.Anchored=true;warning.CanCollide=false;warning.CanTouch=false
    warning.Material=Enum.Material.Neon;warning.Color=Color3.fromRGB(190,55,90);warning.Transparency=0.55
    warning.Parent=workspace
    task.wait(1.2)
    if not model.Parent then warning:Destroy();return end
    for _,player in ipairs(nearestPlayers(root.Position,phase.Radius)) do
        local char=player.Character;local hum=char and char:FindFirstChildOfClass("Humanoid")
        if hum then hum:TakeDamage(phase.Damage) end
    end
    warning:Destroy();model:SetAttribute("BossTelegraph",false)
end
local function register(instance:Instance)
    if not instance:IsA("Model") or tracked[instance] then return end
    local hum=instance:FindFirstChildOfClass("Humanoid");local root=instance:FindFirstChild("HumanoidRootPart")
    if not hum or not root or not root:IsA("BasePart") then return end
    local id=instance:GetAttribute("BossId") or "AshenWarden"
    local profile=profiles[id];if not profile then warn("[ECLIPSE] Unknown boss id "..tostring(id));return end
    hum.MaxHealth=profile.Health;hum.Health=profile.Health
    local state={Phase=0,Busy=false,LastMove=0}
    tracked[instance]=state
    for _,player in ipairs(nearestPlayers(root.Position,220)) do Cinematic.PlayBossIntro(player,profile.Name,root.Position) end
    task.spawn(function()
        while instance.Parent and hum.Health>0 do
            local ratio=hum.Health/hum.MaxHealth
            local phase=phaseFor(profile,ratio)
            if state.Phase~=phase then
                state.Phase=phase;hum.WalkSpeed=phase.Speed
                instance:SetAttribute("BossPhase",phase.Name)
                instance:SetAttribute("BossPhaseAt",phase.At)
            end
            if not state.Busy and os.clock()-state.LastMove>=phase.AttackDelay then
                state.Busy=true;state.LastMove=os.clock()
                if phase.Shockwave then shockwave(instance,root,phase) end
                if phase.Summon then
                    instance:SetAttribute("BossSummonRequested",true)
                    task.delay(0.5,function() if instance.Parent then instance:SetAttribute("BossSummonRequested",false) end end)
                end
                state.Busy=false
            end
            task.wait(0.2)
        end
        if instance.Parent then
            instance:SetAttribute("BossPhase","Defeated")
            for _,player in ipairs(nearestPlayers(root.Position,260)) do
                local remotes=ReplicatedStorage:FindFirstChild("EclipseRemotes")
                local remote=remotes and remotes:FindFirstChild("Cinematic")
                if remote and remote:IsA("RemoteEvent") then
                    remote:FireClient(player,{kind="Boss",title=profile.Name.." DERROTADA",subtitle="A TERRA SILENCIA",position=root.Position,duration=3.5})
                end
            end
        end
        tracked[instance]=nil
    end)
end
for _,boss in ipairs(CollectionService:GetTagged("EclipseBoss")) do register(boss) end
CollectionService:GetInstanceAddedSignal("EclipseBoss"):Connect(register)
