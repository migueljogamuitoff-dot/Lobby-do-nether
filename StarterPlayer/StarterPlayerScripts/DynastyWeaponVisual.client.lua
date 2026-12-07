--!strict
-- ECLIPSE | Local-only weapon silhouettes for seven mythic combat disciplines.
local Players=game:GetService("Players")
local player=Players.LocalPlayer
local function makePart(parent:Instance,name:string,size:Vector3,cf:CFrame,color:Color3,material:Enum.Material,shape:Enum.PartType?)
    local p=Instance.new("Part");p.Name=name;p.Size=size;p.CFrame=cf;p.Color=color;p.Material=material
    p.CanCollide=false;p.CanTouch=false;p.CanQuery=false;p.Massless=true;p.CastShadow=false
    if shape then p.Shape=shape end;p.Parent=parent;return p
end
local function link(hand:BasePart,part:BasePart)
    local w=Instance.new("WeldConstraint");w.Part0=hand;w.Part1=part;w.Parent=part
end
local function spawnStyle(character:Model,id:string)
    local old=character:FindFirstChild("EclipseStyleWeapon");if old then old:Destroy() end
    local oldTransparency={}
    for _,container in ipairs({character,player:FindFirstChildOfClass("Backpack")}) do
        if container then
            for _,tool in ipairs(container:GetChildren()) do
                if tool:IsA("Tool") and tool:GetAttribute("EclipseWeapon")==true then
                    for _,obj in ipairs(tool:GetDescendants()) do
                        if obj:IsA("BasePart") then
                            oldTransparency[obj]=obj.LocalTransparencyModifier
                            obj.LocalTransparencyModifier=1
                        end
                    end
                end
            end
        end
    end
    local folder=Instance.new("Folder");folder.Name="EclipseStyleWeapon";folder.Parent=character
    local right=character:FindFirstChild("RightHand") :: BasePart?
    local left=character:FindFirstChild("LeftHand") :: BasePart?
    if not right then return end
    local palette={
        Aurelia={Color3.fromRGB(255,230,152),Color3.fromRGB(255,255,235)},
        Elyon={Color3.fromRGB(142,219,255),Color3.fromRGB(235,244,255)},
        DemonKingBlood={Color3.fromRGB(123,35,50),Color3.fromRGB(39,29,39)},
        Hellflame={Color3.fromRGB(255,87,29),Color3.fromRGB(255,188,76)},
        AbyssDevourer={Color3.fromRGB(95,70,154),Color3.fromRGB(28,22,44)},
        NightmareBorn={Color3.fromRGB(130,101,189),Color3.fromRGB(37,31,55)},
        DreadSeraph={Color3.fromRGB(162,61,95),Color3.fromRGB(34,27,45)},
    }
    local colors=palette[id];if not colors then return end
    local primary,secondary=colors[1],colors[2]
    local function blade(hand:BasePart,name:string,length:number,width:number,color:Color3,offset:CFrame)
        local core=makePart(folder,name,Vector3.new(width,length,0.24),hand.CFrame*offset,color,Enum.Material.Neon)
        link(hand,core)
        local edge=makePart(folder,name.."Edge",Vector3.new(width*0.32,length*0.9,0.12),core.CFrame*CFrame.new(width*0.62,0,-0.02),secondary,Enum.Material.Metal)
        link(core,edge)
        local grip=makePart(folder,name.."Grip",Vector3.new(0.24,0.85,0.28),hand.CFrame*offset*CFrame.new(0,-length*0.53,0),Color3.fromRGB(53,39,43),Enum.Material.Fabric)
        link(hand,grip)
        local guard=makePart(folder,name.."Guard",Vector3.new(1.25,0.22,0.35),grip.CFrame*CFrame.new(0,0.48,0),primary,Enum.Material.Metal)
        link(grip,guard)
    end
    if id=="Aurelia" then
        blade(right,"SolarRapier",5.2,0.2,primary,CFrame.new(0,1.9,-0.12)*CFrame.Angles(math.rad(-8),0,math.rad(4)))
        local jewel=makePart(folder,"SolarGem",Vector3.new(0.38,0.38,0.38),right.CFrame*CFrame.new(0,0.4,-0.26),secondary,Enum.Material.Neon,Enum.PartType.Ball);link(right,jewel)
    elseif id=="Elyon" then
        blade(right,"AstralBlade_R",4.2,0.35,primary,CFrame.new(0,1.75,-0.1)*CFrame.Angles(0,0,math.rad(-12)))
        if left then blade(left,"AstralBlade_L",4.2,0.35,secondary,CFrame.new(0,1.75,-0.1)*CFrame.Angles(0,0,math.rad(12))) end
    elseif id=="DemonKingBlood" then
        blade(right,"TyrantGreatsword",6.6,1.0,primary,CFrame.new(0,2.2,-0.15)*CFrame.Angles(math.rad(-8),0,math.rad(6)))
        local spike=makePart(folder,"TyrantPommelSpike",Vector3.new(0.55,1.2,0.55),right.CFrame*CFrame.new(0,-0.65,-0.15),secondary,Enum.Material.Slate);link(right,spike)
    elseif id=="Hellflame" then
        for _,hand in ipairs({right,left}) do
            if hand then
                local cuff=makePart(folder,"InfernalGauntlet",Vector3.new(1.0,0.7,0.95),hand.CFrame*CFrame.new(0,0,0),primary,Enum.Material.Metal);link(hand,cuff)
                local flame=Instance.new("Fire");flame.Name="HellfireFist";flame.Color=primary;flame.SecondaryColor=secondary;flame.Heat=5;flame.Size=2.3;flame.Parent=cuff
                local glow=Instance.new("PointLight");glow.Color=primary;glow.Range=8;glow.Brightness=1.1;glow.Parent=cuff
            end
        end
    elseif id=="AbyssDevourer" then
        for _,hand in ipairs({right,left}) do
            if hand then
                local cuff=makePart(folder,"AbyssalClawCuff",Vector3.new(1,0.6,0.9),hand.CFrame,secondary,Enum.Material.Slate);link(hand,cuff)
                for n=1,3 do
                    local claw=makePart(folder,"VoidClaw",Vector3.new(0.18,1.8,0.2),hand.CFrame*CFrame.new((n-2)*0.28,0.75,-0.45)*CFrame.Angles(math.rad(-20),0,math.rad((n-2)*8)),primary,Enum.Material.Neon)
                    claw.Shape=Enum.PartType.Cylinder;link(hand,claw)
                end
            end
        end
    elseif id=="NightmareBorn" then
        blade(right,"NightmareTwinblade_R",4.5,0.34,primary,CFrame.new(0,1.9,-0.1)*CFrame.Angles(math.rad(-12),0,math.rad(15)))
        if left then blade(left,"NightmareTwinblade_L",4.5,0.34,secondary,CFrame.new(0,1.9,-0.1)*CFrame.Angles(math.rad(-12),0,math.rad(-15))) end
    elseif id=="DreadSeraph" then
        local shaft=makePart(folder,"FallenScytheShaft",Vector3.new(0.28,6.5,0.28),right.CFrame*CFrame.new(0,2.25,0),secondary,Enum.Material.Metal)
        link(right,shaft)
        local crescent=makePart(folder,"FallenScytheBlade",Vector3.new(2.8,0.42,0.48),right.CFrame*CFrame.new(1.15,5.1,0)*CFrame.Angles(0,0,math.rad(-28)),primary,Enum.Material.Neon)
        link(right,crescent)
        local spike=makePart(folder,"ScytheSpike",Vector3.new(0.28,1.1,0.28),right.CFrame*CFrame.new(-1.1,4.8,0),primary,Enum.Material.Metal)
        link(right,spike)
    end
    character:SetAttribute("EclipseStyleWeaponReady",true)
end
local function bind(character:Model)
    task.wait(0.7)
    local style=player:GetAttribute("EclipseCombatStyle")
    if typeof(style)=="string" and style~="" then spawnStyle(character,style)
    else
        local old=character:FindFirstChild("EclipseStyleWeapon");if old then old:Destroy() end
    end
end
player:GetAttributeChangedSignal("EclipseCombatStyle"):Connect(function()
    if player.Character then bind(player.Character) end
end)
if player.Character then task.spawn(bind,player.Character) end
player.CharacterAdded:Connect(bind)
