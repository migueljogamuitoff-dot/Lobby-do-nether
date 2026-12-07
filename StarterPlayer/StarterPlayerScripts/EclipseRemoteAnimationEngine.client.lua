--!strict
-- ECLIPSE ANIMATION ENGINE | Remote R15 pose renderer.
-- Renders the same procedural stance/locomotion language for other players on this client.
-- Motor6D.Transform is local animation state; this renderer lets everyone see the same
-- stance/locomotion from replicated movement, equipment and combat-intent attributes.
local Players=game:GetService("Players")
local RunService=game:GetService("RunService")
local CollectionService=game:GetService("CollectionService")
local localPlayer=Players.LocalPlayer
local states:{[Player]:any}={}
local UPDATE_STEP=1/30

local function findMotor(model:Model,name:string):Motor6D?
    local result=model:FindFirstChild(name,true)
    return result and result:IsA("Motor6D") and result or nil
end
local function stopDefaultTracks(character:Model,humanoid:Humanoid)
    local animate=character:FindFirstChild("Animate")
    if animate and animate:IsA("LocalScript") then animate.Disabled=true end
    local animator=humanoid:FindFirstChildOfClass("Animator")
    if animator then
        for _,track in ipairs(animator:GetPlayingAnimationTracks()) do
            local animation=track.Animation
            local name=animation and animation.Name or ""
            -- Preserve custom ECLIPSE clips that the owning client is replicating.
            if string.sub(name,1,8)~="Eclipse_" then
                pcall(function() track:Stop(0) end)
            end
        end
    end
end
local function bind(player:Player,character:Model)
    if player==localPlayer then return end
    local humanoid=character:WaitForChild("Humanoid",10) :: Humanoid?
    local root=character:WaitForChild("HumanoidRootPart",10) :: BasePart?
    local upper=character:WaitForChild("UpperTorso",10)
    local lower=character:WaitForChild("LowerTorso",10)
    if not humanoid or not root or not upper or not lower then return end
    stopDefaultTracks(character,humanoid)
    states[player]={
        Character=character,Humanoid=humanoid,Root=root,Accumulator=0,
        Motors={
            Waist=findMotor(character,"Waist"),Neck=findMotor(character,"Neck"),
            Right=findMotor(character,"RightShoulder"),Left=findMotor(character,"LeftShoulder"),
            RightHip=findMotor(character,"RightHip"),LeftHip=findMotor(character,"LeftHip"),
            RightKnee=findMotor(character,"RightKnee"),LeftKnee=findMotor(character,"LeftKnee"),
        },
        LastActionAt=0,LastTool=nil,EquipAt=0,EquipKind=nil,
    }
end
local function unbind(player:Player)
    states[player]=nil
end
local function onPlayer(player:Player)
    if player==localPlayer then return end
    player.CharacterAdded:Connect(function(character) task.spawn(bind,player,character) end)
    player.CharacterRemoving:Connect(function() unbind(player) end)
    if player.Character then task.spawn(bind,player,player.Character) end
end
for _,player in ipairs(Players:GetPlayers()) do onPlayer(player) end
Players.PlayerAdded:Connect(onPlayer)
Players.PlayerRemoving:Connect(unbind)

local function blend(motor:Motor6D?,pose:CFrame,alpha:number)
    if not motor then return end
    -- Match the owner's anatomical-to-Motor6D basis conversion so remote limbs
    -- keep the same shoulder/elbow/wrist/hip/knee orientation as the local rig.
    local name=motor.Name
    if name=="RightShoulder" or name=="LeftShoulder" or name=="RightElbow" or name=="LeftElbow"
        or name=="RightWrist" or name=="LeftWrist" or name=="RightHip" or name=="LeftHip"
        or name=="RightKnee" or name=="LeftKnee" then
        local basis=motor.C0.Rotation
        pose=basis:Inverse()*pose*basis
    end
    motor.Transform=motor.Transform:Lerp(pose,alpha)
end
RunService:BindToRenderStep("EclipseRemoteAnimationEngine",Enum.RenderPriority.Character.Value+1,function(dt)
    for player,state in pairs(states) do
        state.Accumulator+=dt
        if state.Accumulator<UPDATE_STEP then continue end
        local step=state.Accumulator;state.Accumulator=0
        local character=state.Character :: Model
        local humanoid=state.Humanoid :: Humanoid
        local root=state.Root :: BasePart
        if not character.Parent or humanoid.Health<=0 then continue end
        local distance=(root.Position-(workspace.CurrentCamera and workspace.CurrentCamera.CFrame.Position or root.Position)).Magnitude
        if distance>260 then continue end
        local t=os.clock()
        local tool=character:FindFirstChildOfClass("Tool")
        local weaponType=tool and (tool:GetAttribute("EclipseWeaponSet") or tool:GetAttribute("EclipseWeaponType") or tool:GetAttribute("WeaponType")) or "Fists"
        local aliases={Light="Sword",Daggers="Dual",Katana="Sword",Greatsword="Heavy",Scythe="Heavy",Mace="Heavy",Claws="Dual",Lance="Spear",Crossbow="Bow",FishingRod="Staff",Hoe="Pickaxe",Sickle="Dual"};weaponType=aliases[weaponType] or weaponType
        local drawn=tool~=nil
        local toolIdentity=tool and (tool:GetAttribute("WeaponId") or tool.Name) or nil
        if toolIdentity~=state.LastTool then
            state.LastTool=toolIdentity
            state.EquipAt=t
            state.EquipKind=toolIdentity and "Equip" or "Unequip"
        end
        local moving=Vector3.new(root.AssemblyLinearVelocity.X,0,root.AssemblyLinearVelocity.Z).Magnitude>1.2
        local sprinting=player:GetAttribute("EclipseSprinting")==true
        local climbing=player:GetAttribute("EclipseClimbing")==true
        local gliding=player:GetAttribute("EclipseGliding")==true
        local wave=math.sin(t*(sprinting and 12 or 7))
        local right,left,waist,neck=CFrame.identity,CFrame.identity,CFrame.identity,CFrame.identity
        local hipR,hipL,kneeR,kneeL=CFrame.identity,CFrame.identity,CFrame.identity,CFrame.identity
        if drawn and weaponType=="Heavy" then
            right=CFrame.Angles(math.rad(-48),math.rad(8),math.rad(34))
            left=CFrame.Angles(math.rad(-38),math.rad(-12),math.rad(-25))
            waist=CFrame.Angles(math.rad(5),math.rad(-7),0)
        elseif drawn and weaponType=="Dual" then
            right=CFrame.Angles(math.rad(-34),math.rad(8),math.rad(24))
            left=CFrame.Angles(math.rad(-35),math.rad(-8),math.rad(-24))
        elseif drawn and weaponType=="Spear" then
            right=CFrame.Angles(math.rad(-48),math.rad(15),math.rad(16))
            left=CFrame.Angles(math.rad(-68),math.rad(-15),math.rad(-14))
        elseif drawn and (weaponType=="Sword" or weaponType=="Light" or weaponType=="Katana") then
            right=CFrame.Angles(math.rad(-30),math.rad(5),math.rad(20))
            left=CFrame.Angles(math.rad(-8),math.rad(-8),math.rad(-8))
            waist=CFrame.Angles(0,math.rad(-5),0)
        elseif drawn and (weaponType=="Bow" or weaponType=="Crossbow") then
            right=CFrame.Angles(math.rad(-22),math.rad(10),math.rad(30))
            left=CFrame.Angles(math.rad(-58),math.rad(-8),math.rad(-28))
        elseif drawn and (weaponType=="Staff" or weaponType=="FishingRod" or weaponType=="Spear" or weaponType=="Lance") then
            right=CFrame.Angles(math.rad(-48),math.rad(12),math.rad(24))
            left=CFrame.Angles(math.rad(-42),math.rad(-12),math.rad(-24))
        elseif drawn and weaponType=="Shield" then
            right=CFrame.Angles(math.rad(-22),math.rad(5),math.rad(18))
            left=CFrame.Angles(math.rad(-54),math.rad(-8),math.rad(-34))
        elseif drawn and weaponType=="Grimoire" then
            right=CFrame.Angles(math.rad(-38),math.rad(8),math.rad(30))
            left=CFrame.Angles(math.rad(-52),math.rad(-8),math.rad(-28))
        elseif drawn and (weaponType=="Dagger" or weaponType=="Whip" or weaponType=="Sickle") then
            right=CFrame.Angles(math.rad(-28),math.rad(8),math.rad(26))
            left=CFrame.Angles(math.rad(-10),math.rad(-8),math.rad(-12))
        elseif drawn and (weaponType=="Axe" or weaponType=="Hammer" or weaponType=="Pickaxe"
            or weaponType=="Greatsword" or weaponType=="Scythe" or weaponType=="Mace") then
            right=CFrame.Angles(math.rad(-48),math.rad(8),math.rad(34))
            left=CFrame.Angles(math.rad(-38),math.rad(-12),math.rad(-25))
            waist=CFrame.Angles(math.rad(5),math.rad(-7),0)
        elseif drawn and (weaponType=="Dual" or weaponType=="Claws") then
            right=CFrame.Angles(math.rad(-34),math.rad(8),math.rad(24))
            left=CFrame.Angles(math.rad(-35),math.rad(-8),math.rad(-24))
        else
            right=CFrame.Angles(math.rad(-7),0,math.rad(8))
            left=CFrame.Angles(math.rad(-7),0,math.rad(-8))
        end
        if humanoid.SeatPart then
            -- Remote rider pose mirrors the owner's controller without taking over the mount.
            local seat=humanoid.SeatPart
            local mount=seat:FindFirstAncestorOfClass("Model")
            local mountRoot=(mount and (mount.PrimaryPart or mount:FindFirstChild("HumanoidRootPart"))) or seat
            local turn=math.clamp(mountRoot.AssemblyAngularVelocity.Y*0.22,-1,1)
            local verticalSpeed=mountRoot.AssemblyLinearVelocity.Y
            local function mountNumber(attribute:string,default:number)
                local value=seat:GetAttribute(attribute)
                if typeof(value)~="number" and mount then value=mount:GetAttribute(attribute) end
                return typeof(value)=="number" and value or default
            end
            local spread=math.rad(math.clamp(mountNumber("EclipseRiderLegSpread",24),0,48))
            local lean=math.clamp(mountNumber("EclipseRiderLeanScale",1),0,2)
            local pitch=math.clamp(-verticalSpeed*0.45,-12,12)
            hipR=CFrame.Angles(math.rad(-68),0,spread)
            hipL=CFrame.Angles(math.rad(-68),0,-spread)
            kneeR=CFrame.Angles(math.rad(12),0,0);kneeL=CFrame.Angles(math.rad(12),0,0)
            waist=CFrame.Angles(math.rad(-4+pitch*0.35),0,math.rad(-turn*13*lean))
            neck=CFrame.Angles(math.rad(-pitch*0.2),math.rad(-turn*5),math.rad(turn*3))
            if not drawn then
                local hasReins=mountNumber("EclipseHasReins",1)>0
                local armPitch=hasReins and -58 or -42
                right=CFrame.Angles(math.rad(armPitch),0,math.rad(8))
                left=CFrame.Angles(math.rad(armPitch),0,math.rad(-8))
            elseif weaponType=="Bow" or weaponType=="Crossbow" or weaponType=="Staff"
                or weaponType=="Spear" or weaponType=="Lance" or weaponType=="Heavy"
                or weaponType=="Axe" or weaponType=="Hammer" or weaponType=="Greatsword"
                or weaponType=="Scythe" or weaponType=="Mace" then
                -- Keep the weapon family's two-handed pose; no generic rider override.
            else
                -- Keep the weapon arm and use the free hand to stabilize the rider.
                left=CFrame.Angles(math.rad(-58),0,math.rad(-8))
            end
            right*=CFrame.Angles(0,math.rad(turn*4),math.rad(turn*3))
            left*=CFrame.Angles(0,math.rad(turn*4),math.rad(turn*3))
        elseif character:GetAttribute("EclipsePlanting")==true then
            local plantWave=math.sin(t*5.2)
            waist=CFrame.Angles(math.rad(24+plantWave*3),0,0)
            neck=CFrame.Angles(math.rad(-12),0,0)
            right=CFrame.Angles(math.rad(-72+plantWave*8),0,math.rad(18))
            left=CFrame.Angles(math.rad(-68-plantWave*8),0,math.rad(-18))
            hipR=CFrame.Angles(math.rad(-24),0,0);hipL=CFrame.Angles(math.rad(-24),0,0)
            kneeR=CFrame.Angles(math.rad(28),0,0);kneeL=CFrame.Angles(math.rad(28),0,0)
        elseif climbing then
            local climbWave=math.sin(t*5.5)
            local heavy=drawn and (weaponType=="Heavy" or weaponType=="Axe" or weaponType=="Hammer")
            right=CFrame.Angles(math.rad(-105+climbWave*24),0,math.rad(12))
            left=CFrame.Angles(math.rad(-105-climbWave*24),0,math.rad(-12))
            if drawn and (weaponType=="Sword" or weaponType=="Dagger" or weaponType=="Dual") then
                right=CFrame.Angles(math.rad(-76+climbWave*15),math.rad(8),math.rad(34))
                left=CFrame.Angles(math.rad(-112-climbWave*20),0,math.rad(-10))
            elseif heavy then
                right=CFrame.Angles(math.rad(-54+climbWave*10),math.rad(12),math.rad(46))
                left=CFrame.Angles(math.rad(-92-climbWave*12),0,math.rad(-18))
                waist=CFrame.Angles(math.rad(-34),math.rad(-5),0)
            else
                waist=CFrame.Angles(math.rad(-15),0,0)
            end
            hipR=CFrame.Angles(math.rad(climbWave*17),0,0)
            hipL=CFrame.Angles(math.rad(-climbWave*17),0,0)
        elseif gliding then
            right=CFrame.Angles(math.rad(-18),0,math.rad(78))
            left=CFrame.Angles(math.rad(-18),0,math.rad(-78))
            waist=CFrame.Angles(math.rad(-8),0,0)
        elseif moving then
            local amount=sprinting and 1 or 0.62
            hipR=CFrame.Angles(wave*math.rad(27)*amount,0,0)
            hipL=CFrame.Angles(-wave*math.rad(27)*amount,0,0)
            kneeR=CFrame.Angles(math.max(0,-wave)*math.rad(28)*amount,0,0)
            kneeL=CFrame.Angles(math.max(0,wave)*math.rad(28)*amount,0,0)
            waist*=CFrame.Angles(math.rad(math.abs(wave)*(sprinting and 5 or 2)),math.rad(wave*2),0)
            if not drawn then
                right=CFrame.Angles(-wave*math.rad(23)*amount,0,math.rad(6))
                left=CFrame.Angles(wave*math.rad(23)*amount,0,math.rad(-6))
            elseif weaponType=="Dual" then
                right*=CFrame.Angles(-wave*math.rad(17),0,math.rad(5))
                left*=CFrame.Angles(wave*math.rad(17),0,math.rad(-5))
            elseif weaponType=="Heavy" then
                right*=CFrame.Angles(-wave*math.rad(5),0,0)
            end
        else
            local breath=math.sin(t*1.55)*math.rad(1.2)
            waist*=CFrame.Angles(breath,0,0)
        end

        local animator=humanoid:FindFirstChildOfClass("Animator")
        local authoredPlaying=false
        if animator then
            for _,track in ipairs(animator:GetPlayingAnimationTracks()) do
                local animation=track.Animation
                local animationName=animation and animation.Name or ""
                if track.IsPlaying and string.sub(animationName,1,8)=="Eclipse_" then
                    authoredPlaying=true
                    break
                end
            end
        end
        if authoredPlaying then continue end

        if state.EquipKind and t-state.EquipAt<0.52 then
            local p=math.clamp((t-state.EquipAt)/0.52,0,1)
            if state.EquipKind=="Equip" then
                right*=CFrame.Angles(math.rad(-52*(1-p)),0,math.rad(25*(1-p)))
                left*=CFrame.Angles(math.rad(-20*(1-p)),0,math.rad(-10*(1-p)))
            else
                right*=CFrame.Angles(math.rad(24*p),0,math.rad(-18*p))
            end
        end

        local action=character:GetAttribute("LastCombatAction")
        local actionAt=character:GetAttribute("LastCombatActionAt") or 0
        if actionAt>state.LastActionAt then
            state.LastActionAt=actionAt
        end
        local elapsed=t-state.LastActionAt
        if action and elapsed>=0 and elapsed<0.85 then
            local p=math.clamp(elapsed/(action=="Heavy" and 0.84 or 0.54),0,1)
            local hit=math.sin(p*math.pi)
            if action=="Heavy" then
                right*=CFrame.Angles(math.rad(-85*(1-p)+110*hit),0,math.rad(72*(1-p)))
                left*=CFrame.Angles(math.rad(-40*(1-p)+55*hit),0,math.rad(-28*(1-p)))
                waist*=CFrame.Angles(math.rad(20*hit),math.rad(-22*hit),0)
            elseif action=="Light" then
                right*=CFrame.Angles(math.rad(-68*hit),math.rad(15*hit),math.rad(50*hit))
                waist*=CFrame.Angles(math.rad(8*hit),math.rad(-18*hit),0)
            elseif action=="Dodge" then
                waist*=CFrame.Angles(math.rad(-20),0,math.rad(18))
            end
        end
        if character:GetAttribute("EclipseBlocking")==true then
            right*=CFrame.Angles(math.rad(-55),0,math.rad(24))
            left*=CFrame.Angles(math.rad(-55),0,math.rad(-24))
        end
        local alpha=math.clamp(step*13,0,1)
        local m=state.Motors
        blend(m.Right,right,alpha);blend(m.Left,left,alpha);blend(m.Waist,waist,alpha);blend(m.Neck,neck,alpha)
        blend(m.RightHip,hipR,alpha);blend(m.LeftHip,hipL,alpha)
        blend(m.RightKnee,kneeR,alpha);blend(m.LeftKnee,kneeL,alpha)
    end
end)
