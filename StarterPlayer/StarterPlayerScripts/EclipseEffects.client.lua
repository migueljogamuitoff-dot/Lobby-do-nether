--!strict
-- ECLIPSE | Lightweight local combat VFX/SFX, scalable for mobile.
local Players=game:GetService("Players")
local ReplicatedStorage=game:GetService("ReplicatedStorage")
local TweenService=game:GetService("TweenService")
local Debris=game:GetService("Debris")
local Workspace=game:GetService("Workspace")
local player=Players.LocalPlayer
local feedback=ReplicatedStorage:WaitForChild("EclipseCombat"):WaitForChild("Feedback") :: RemoteEvent
local Audio=require(ReplicatedStorage:WaitForChild("Shared"):WaitForChild("AudioManifest"))
local function rootPart()
    local char=player.Character
    return char and char:FindFirstChild("HumanoidRootPart") :: BasePart?
end
local function sound(key:string)
    local id=Audio[key]
    local root=rootPart()
    if typeof(id)~="string" or id=="" or not root then return end
    local s=Instance.new("Sound");s.SoundId=id;s.Volume=0.65;s.RollOffMaxDistance=65;s.Parent=root;s:Play()
    Debris:AddItem(s,5)
end
local function neonPart(name:string,size:Vector3,cf:CFrame,color:Color3,material:Enum.Material?)
    local p=Instance.new("Part");p.Name=name;p.Size=size;p.CFrame=cf;p.Anchored=true
    p.CanCollide=false;p.CanTouch=false;p.CanQuery=false;p.Material=material or Enum.Material.Neon
    p.Color=color;p.Transparency=0.22;p.CastShadow=false;p.Parent=Workspace
    Debris:AddItem(p,1.2);return p
end
local function slash(kind:string,combo:number)
    local root=rootPart();if not root then return end
    local heavy=kind=="Heavy"
    local color=heavy and Color3.fromRGB(255,104,75) or Color3.fromRGB(157,111,255)
    local offset=CFrame.new(0,1.3,-4)*CFrame.Angles(math.rad(-18),0,math.rad((combo%2==0) and -35 or 35))
    local blade=neonPart("EclipseSlash",Vector3.new(0.18,heavy and 7 or 5,heavy and 12 or 9),root.CFrame*offset,color)
    blade.Shape=Enum.PartType.Block
    blade.Transparency=0.14
    TweenService:Create(blade,TweenInfo.new(0.32,Enum.EasingStyle.Quint,Enum.EasingDirection.Out),{
        Size=Vector3.new(0.06,heavy and 10 or 7,heavy and 16 or 12),
        Transparency=1,
        CFrame=blade.CFrame*CFrame.Angles(0,math.rad(70),0),
    }):Play()
    sound(heavy and "HeavySwing" or "LightSwing")
end
local function burst(radius:number,color:Color3)
    local root=rootPart();if not root then return end
    local ring=neonPart("EclipseShockRing",Vector3.new(0.3,2,2),CFrame.new(root.Position+Vector3.new(0,-2.4,0))*CFrame.Angles(0,0,math.rad(90)),color)
    ring.Shape=Enum.PartType.Cylinder
    TweenService:Create(ring,TweenInfo.new(0.45,Enum.EasingStyle.Quart,Enum.EasingDirection.Out),{
        Size=Vector3.new(0.3,radius*2,radius*2),Transparency=1,
    }):Play()
end
local function dash()
    local root=rootPart();if not root then return end
    for i=1,3 do
        local ghost=neonPart("EclipseDashAfterimage",Vector3.new(2,4,1),root.CFrame*CFrame.new(0,0,i*1.5),Color3.fromRGB(104,180,255))
        ghost.Transparency=0.48+i*0.12
        TweenService:Create(ghost,TweenInfo.new(0.3),{Transparency=1}):Play()
    end
    sound("Dodge")
end
feedback.OnClientEvent:Connect(function(kind,a,b,c)
    if kind=="Attack" then
        slash(tostring(a),tonumber(b) or 1)
    elseif kind=="Dodge" then
        dash()
    elseif kind=="Skill" then
        local index=tonumber(a) or 1
        if index==2 then dash()
        else
            burst(index==3 and 17 or 12,index==3 and Color3.fromRGB(255,190,80) or Color3.fromRGB(151,83,255))
            sound(index==3 and "SkillCleave" or "SkillShadow")
        end
    elseif kind=="Hit" then
        -- A small impact pulse; no screen shake on low-end devices.
        burst(3,Color3.fromRGB(255,235,195))
        sound("FistsHit")
    end
end)
