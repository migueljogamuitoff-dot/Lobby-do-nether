--!strict
-- Replicated owner-only black aura with orbiting raven silhouettes.
-- The owner identity is checked on the server; this is cosmetic only.
local Players=game:GetService("Players")
local RunService=game:GetService("RunService")
local ReplicatedStorage=game:GetService("ReplicatedStorage")

local Config=require(ReplicatedStorage:WaitForChild("Shared"):WaitForChild("OwnerStyleConfig"))
local states:{[Player]:{Folder:Folder,Birds:{Model},Started:number,Connection:RBXScriptConnection?}}={}

local function part(parent:Instance,name:string,size:Vector3,color:Color3):Part
    local p=Instance.new("Part")
    p.Name=name
    p.Size=size
    p.Color=color
    p.Material=Enum.Material.SmoothPlastic
    p.Anchored=true
    p.CanCollide=false
    p.CanTouch=false
    p.CanQuery=false
    p.CastShadow=false
    p.Parent=parent
    return p
end

local function makeRaven(parent:Instance,index:number):Model
    local model=Instance.new("Model")
    model.Name="EclipseRaven_"..index
    model.Parent=parent
    local black=Color3.fromRGB(8,8,12)
    local body=part(model,"Body",Vector3.new(0.8,0.38,0.34),black)
    local head=part(model,"Head",Vector3.new(0.32,0.3,0.3),black)
    local beak=part(model,"Beak",Vector3.new(0.22,0.1,0.12),Color3.fromRGB(24,20,22))
    local left=part(model,"LeftWing",Vector3.new(0.9,0.08,0.38),black)
    local right=part(model,"RightWing",Vector3.new(0.9,0.08,0.38),black)
    head.Parent=model;beak.Parent=model;left.Parent=model;right.Parent=model
    model.PrimaryPart=body
    model:SetAttribute("RavenIndex",index)
    return model
end

local function clear(player:Player)
    local state=states[player]
    if not state then return end
    if state.Connection then state.Connection:Disconnect() end
    state.Folder:Destroy()
    states[player]=nil
end

local function attach(player:Player,character:Model)
    clear(player)
    if not Config.Aura.Enabled or player.Name~=Config.OwnerUsername then return end
    local root=character:WaitForChild("HumanoidRootPart",10) :: BasePart?
    if not root or not character.Parent then return end

    local folder=Instance.new("Folder")
    folder.Name="EclipseOwnerBlackAura"
    folder.Parent=character

    local aura=Instance.new("ParticleEmitter")
    aura.Name="BlackShadowAura"
    aura.Texture="rbxasset://textures/particles/smoke_main.dds"
    aura.Color=ColorSequence.new(Color3.fromRGB(5,5,9),Color3.fromRGB(35,30,42))
    aura.LightEmission=0
    aura.Rate=28
    aura.Lifetime=NumberRange.new(0.7,1.35)
    aura.Speed=NumberRange.new(0.5,2.2)
    aura.SpreadAngle=Vector2.new(180,180)
    aura.Rotation=NumberRange.new(0,360)
    aura.RotSpeed=NumberRange.new(-45,45)
    aura.Size=NumberSequence.new({NumberSequenceKeypoint.new(0,0.8),NumberSequenceKeypoint.new(0.55,1.7),NumberSequenceKeypoint.new(1,0)})
    aura.Transparency=NumberSequence.new({NumberSequenceKeypoint.new(0,0.25),NumberSequenceKeypoint.new(1,1)})
    aura.Parent=root

    local birds={}
    for i=1,math.clamp(Config.Aura.RavenCount,1,5) do
        birds[i]=makeRaven(folder,i)
    end
    local started=os.clock()
    local connection
    connection=RunService.Heartbeat:Connect(function()
        if not character.Parent or not root.Parent then clear(player);return end
        local t=os.clock()-started
        for i,bird in ipairs(birds) do
            local angle=t*Config.Aura.OrbitSpeed+(i-1)*(math.pi*2/#birds)
            local radius=Config.Aura.OrbitRadius+(math.sin(t*1.7+i)*0.55)
            local height=Config.Aura.OrbitHeight+math.sin(t*2.1+i*2)*0.9
            local position=root.Position+Vector3.new(math.cos(angle)*radius,height,math.sin(angle)*radius)
            local nextAngle=angle+0.08
            local target=root.Position+Vector3.new(math.cos(nextAngle)*radius,height,math.sin(nextAngle)*radius)
            local cf=CFrame.lookAt(position,target)
            local body=bird:FindFirstChild("Body") :: BasePart?
            if body then
                body.CFrame=cf
                local head=bird:FindFirstChild("Head") :: BasePart?
                local beak=bird:FindFirstChild("Beak") :: BasePart?
                local left=bird:FindFirstChild("LeftWing") :: BasePart?
                local right=bird:FindFirstChild("RightWing") :: BasePart?
                if head then head.CFrame=cf*CFrame.new(0,0.05,-0.42) end
                if beak then beak.CFrame=cf*CFrame.new(0,0.02,-0.64) end
                local flap=math.sin(t*15+i)*0.65
                if left then left.CFrame=cf*CFrame.new(-0.5,0.08,0)*CFrame.Angles(0,0,flap) end
                if right then right.CFrame=cf*CFrame.new(0.5,0.08,0)*CFrame.Angles(0,0,-flap) end
            end
        end
    end)
    states[player]={Folder=folder,Birds=birds,Started=started,Connection=connection}
end

local function setup(player:Player)
    if player.Name~=Config.OwnerUsername then return end
    player.CharacterAdded:Connect(function(character) task.spawn(attach,player,character) end)
    if player.Character then task.spawn(attach,player,player.Character) end
end

Players.PlayerAdded:Connect(setup)
Players.PlayerRemoving:Connect(clear)
for _,player in ipairs(Players:GetPlayers()) do setup(player) end
