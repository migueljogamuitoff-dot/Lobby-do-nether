--!strict
-- ECLIPSE ANIMATION ENGINE | Native procedural R15 motion controller.
-- Owns local-player locomotion, weapon stance, combat arcs, dash, jump/fall and landing poses.
-- Authored clips remain optional overrides through WeaponAnimationLoader + AnimationManifest.
local Players=game:GetService("Players")
local RunService=game:GetService("RunService")
local UserInputService=game:GetService("UserInputService")
local ReplicatedStorage=game:GetService("ReplicatedStorage")
local player=Players.LocalPlayer
local traversal=ReplicatedStorage:WaitForChild("EclipseAdventure"):WaitForChild("TraversalState") :: RemoteEvent

local character:Model?
local humanoid:Humanoid?
local root:BasePart?
local motors:{[string]:Motor6D}={}
local weaponType="Fists"
local weaponDrawn=false
local activeCombatStyle=""
local sprinting=false
local attackKind=""
local attackStarted=0
local attackDuration=0.55
local lastGrounded=0
local landingUntil=0
local seed=0
local combo=0

local function stopRobloxAnimator(model:Model)
    local animate=model:FindFirstChild("Animate")
    if animate and animate:IsA("LocalScript") then animate.Disabled=true end
    local hum=model:FindFirstChildOfClass("Humanoid")
    if hum then
        local animator=hum:FindFirstChildOfClass("Animator")
        if animator then
            for _,track in ipairs(animator:GetPlayingAnimationTracks()) do
                pcall(function() track:Stop(0) end)
            end
        end
    end
end
local function motor(parent:Instance,name:string):Motor6D?
    local found=parent:FindFirstChild(name,true)
    return found and found:IsA("Motor6D") and found or nil
end
local function findWeapon(model:Model)
    local tool=model:FindFirstChildOfClass("Tool")
    if not tool then return "Fists",false end
    local kind=tool:GetAttribute("EclipseWeaponSet") or tool:GetAttribute("EclipseWeaponType") or tool:GetAttribute("WeaponType")
    if typeof(kind)~="string" then kind="Sword" end
    local aliases={Light="Sword",Sword="Sword",Heavy="Heavy",Dual="Dual",Bow="Bow",Staff="Staff",
        Shield="Shield",Dagger="Dagger",Daggers="Dual",Spear="Spear",Grimoire="Grimoire",
        Pickaxe="Pickaxe",Axe="Axe",Hammer="Hammer",Whip="Whip",Katana="Sword",Greatsword="Heavy",
        Scythe="Heavy",Mace="Heavy",Claws="Dual",Lance="Spear",Crossbow="Bow",FishingRod="Staff",Hoe="Pickaxe",Sickle="Dual"}
    return aliases[kind] or kind,true
end
local function bind(model:Model)
    character=model
    stopRobloxAnimator(model)
    humanoid=model:WaitForChild("Humanoid") :: Humanoid
    root=model:WaitForChild("HumanoidRootPart") :: BasePart
    local upper=model:WaitForChild("UpperTorso",10)
    local lower=model:WaitForChild("LowerTorso",10)
    if not upper or not lower then warn("[ECLIPSE] O animador próprio requer rig R15.");return end
    motors.Root=motor(root,"Root")
    motors.Waist=motor(lower,"Waist")
    motors.Neck=motor(upper,"Neck")
    motors.RightShoulder=motor(upper,"RightShoulder")
    motors.LeftShoulder=motor(upper,"LeftShoulder")
    motors.RightElbow=motor(model,"RightElbow")
    motors.LeftElbow=motor(model,"LeftElbow")
    motors.RightWrist=motor(model,"RightWrist")
    motors.LeftWrist=motor(model,"LeftWrist")
    motors.RightHip=motor(lower,"RightHip")
    motors.LeftHip=motor(lower,"LeftHip")
    motors.RightKnee=motor(model,"RightKnee")
    motors.LeftKnee=motor(model,"LeftKnee")
    weaponType,weaponDrawn=findWeapon(model)
    activeCombatStyle=tostring(model:GetAttribute("EclipseCombatStyle") or "")
    model:GetAttributeChangedSignal("EclipseCombatStyle"):Connect(function() activeCombatStyle=tostring(model:GetAttribute("EclipseCombatStyle") or "") end)
    seed=os.clock()%100
    model.ChildAdded:Connect(function(child)
        if child:IsA("Tool") then
            task.wait()
            weaponType,weaponDrawn=findWeapon(model)
            attackKind="Equip";attackStarted=os.clock();attackDuration=0.62
        end
    end)
    model.ChildRemoved:Connect(function(child)
        if child:IsA("Tool") then
            weaponType="Fists";weaponDrawn=false
            attackKind="Unequip";attackStarted=os.clock();attackDuration=0.4
        end
    end)
    humanoid.StateChanged:Connect(function(_,newState)
        if newState==Enum.HumanoidStateType.Landed then
            landingUntil=os.clock()+0.28
        end
    end)
end
local function apply(name:string,target:CFrame,alpha:number)
    local m=motors[name]
    if not m then return end
    -- Pose values are authored in the anatomical parent-part frame. R15 shoulder,
    -- elbow, wrist, hip and knee Motor6D C0 frames are rotated differently; convert
    -- through each joint's actual C0 basis before writing Transform. This prevents
    -- mirrored/backwards limb axes on standard R15 rigs.
    if name=="RightShoulder" or name=="LeftShoulder" or name=="RightElbow" or name=="LeftElbow"
        or name=="RightWrist" or name=="LeftWrist" or name=="RightHip" or name=="LeftHip"
        or name=="RightKnee" or name=="LeftKnee" then
        local basis=m.C0.Rotation
        target=basis:Inverse()*target*basis
    end
    m.Transform=m.Transform:Lerp(target,alpha)
end

local bindName="EclipseAnimationEngine"
RunService:BindToRenderStep(bindName,Enum.RenderPriority.Character.Value+1,function(dt)
    if not character or not humanoid or not root or humanoid.Health<=0 then return end
    if humanoid:GetAttribute("EclipseUseAuthoredAnimation")==true then return end
    local t=os.clock()
    local moving=humanoid.MoveDirection.Magnitude>0.08
    local horizontal=Vector3.new(root.AssemblyLinearVelocity.X,0,root.AssemblyLinearVelocity.Z).Magnitude
    local weight=player:GetAttribute("EclipseCarryWeight") or 0
    local stamina=player:GetAttribute("EclipseStamina") or 100
    local climb=humanoid:GetAttribute("EclipseClimbing")==true
    local airborne=humanoid.FloorMaterial==Enum.Material.Air
    local running=sprinting and moving and stamina>2
    local fatigue=math.clamp(weight/28,0,0.42)
    local phase=t*(running and 13 or 8.5)
    local wave=math.sin(phase)
    local breathe=math.sin(t*1.55+seed)*0.018
    local blend=math.clamp(dt*15,0,1)

    local rootPose=CFrame.identity
    local waist=CFrame.Angles(breathe,0,0)
    local neck=CFrame.Angles(-breathe*0.5,0,0)
    local rArm=CFrame.identity
    local lArm=CFrame.identity
    local rElbow=CFrame.identity
    local lElbow=CFrame.identity
    local rWrist=CFrame.identity
    local lWrist=CFrame.identity
    local rHip=CFrame.identity
    local lHip=CFrame.identity
    local rKnee=CFrame.identity
    local lKnee=CFrame.identity

    -- Archetype-specific ready stances. The sword remains posed even while still.
    if weaponDrawn then
        if weaponType=="Heavy" then
            rArm=CFrame.Angles(math.rad(-48),math.rad(8),math.rad(34))
            lArm=CFrame.Angles(math.rad(-38),math.rad(-12),math.rad(-25))
            rElbow=CFrame.Angles(math.rad(-48),0,0);lElbow=CFrame.Angles(math.rad(-55),0,0)
            waist*=CFrame.Angles(math.rad(5),math.rad(-7),0)
        elseif weaponType=="Dual" then
            rArm=CFrame.Angles(math.rad(-34),math.rad(8),math.rad(24))
            lArm=CFrame.Angles(math.rad(-35),math.rad(-8),math.rad(-24))
            rElbow=CFrame.Angles(math.rad(-24),0,0);lElbow=CFrame.Angles(math.rad(-24),0,0)
            waist*=CFrame.Angles(0,math.rad(-6),0)
        elseif weaponType=="Spear" then
            rArm=CFrame.Angles(math.rad(-48),math.rad(15),math.rad(16))
            lArm=CFrame.Angles(math.rad(-68),math.rad(-15),math.rad(-14))
            rElbow=CFrame.Angles(math.rad(-25),0,0);lElbow=CFrame.Angles(math.rad(-35),0,0)
        elseif weaponType=="Sword" or weaponType=="Light" or weaponType=="Katana" then
            rArm=CFrame.Angles(math.rad(-30),math.rad(5),math.rad(20))
            lArm=CFrame.Angles(math.rad(-8),math.rad(-8),math.rad(-8))
            rElbow=CFrame.Angles(math.rad(-25),0,0)
            waist*=CFrame.Angles(0,math.rad(-5),0)
        elseif weaponType=="Bow" or weaponType=="Crossbow" then
            rArm=CFrame.Angles(math.rad(-22),math.rad(10),math.rad(30))
            lArm=CFrame.Angles(math.rad(-58),math.rad(-8),math.rad(-28))
            rElbow=CFrame.Angles(math.rad(-42),0,0);lElbow=CFrame.Angles(math.rad(-24),0,0)
        elseif weaponType=="Staff" or weaponType=="FishingRod" or weaponType=="Spear" or weaponType=="Lance" then
            rArm=CFrame.Angles(math.rad(-48),math.rad(12),math.rad(24))
            lArm=CFrame.Angles(math.rad(-42),math.rad(-12),math.rad(-24))
            rElbow=CFrame.Angles(math.rad(-34),0,0);lElbow=CFrame.Angles(math.rad(-34),0,0)
        elseif weaponType=="Shield" then
            rArm=CFrame.Angles(math.rad(-22),math.rad(5),math.rad(18))
            lArm=CFrame.Angles(math.rad(-54),math.rad(-8),math.rad(-34))
            rElbow=CFrame.Angles(math.rad(-28),0,0);lElbow=CFrame.Angles(math.rad(-48),0,0)
        elseif weaponType=="Grimoire" then
            rArm=CFrame.Angles(math.rad(-38),math.rad(8),math.rad(30))
            lArm=CFrame.Angles(math.rad(-52),math.rad(-8),math.rad(-28))
            rElbow=CFrame.Angles(math.rad(-32),0,0);lElbow=CFrame.Angles(math.rad(-42),0,0)
        elseif weaponType=="Dagger" or weaponType=="Whip" or weaponType=="Sickle" then
            rArm=CFrame.Angles(math.rad(-28),math.rad(8),math.rad(26))
            lArm=CFrame.Angles(math.rad(-10),math.rad(-8),math.rad(-12))
            rElbow=CFrame.Angles(math.rad(-38),0,0)
        elseif weaponType=="Axe" or weaponType=="Hammer" or weaponType=="Pickaxe"
            or weaponType=="Greatsword" or weaponType=="Scythe" or weaponType=="Mace" or weaponType=="Heavy" then
            rArm=CFrame.Angles(math.rad(-48),math.rad(8),math.rad(34))
            lArm=CFrame.Angles(math.rad(-38),math.rad(-12),math.rad(-25))
            rElbow=CFrame.Angles(math.rad(-48),0,0);lElbow=CFrame.Angles(math.rad(-55),0,0)
            waist*=CFrame.Angles(math.rad(5),math.rad(-7),0)
        elseif weaponType=="Dual" or weaponType=="Claws" then
            rArm=CFrame.Angles(math.rad(-34),math.rad(8),math.rad(24))
            lArm=CFrame.Angles(math.rad(-35),math.rad(-8),math.rad(-24))
            rElbow=CFrame.Angles(math.rad(-24),0,0);lElbow=CFrame.Angles(math.rad(-24),0,0)
        end
    else
        rArm=CFrame.Angles(math.rad(-7),0,math.rad(8))
        lArm=CFrame.Angles(math.rad(-7),0,math.rad(-8))
    end
    -- Each rare combat lineage has its own unmistakable idle silhouette.
    if activeCombatStyle=="Aurelia" then
        rArm=CFrame.Angles(math.rad(-72),math.rad(5),math.rad(12))
        lArm=CFrame.Angles(math.rad(-18),math.rad(-12),math.rad(-32))
        rElbow=CFrame.Angles(math.rad(-18),0,0);lElbow=CFrame.Angles(math.rad(-28),0,0)
        waist*=CFrame.Angles(math.rad(-4),math.rad(-8),0)
    elseif activeCombatStyle=="Elyon" then
        rArm=CFrame.Angles(math.rad(-34),math.rad(20),math.rad(42))
        lArm=CFrame.Angles(math.rad(-34),math.rad(-20),math.rad(-42))
        rElbow=CFrame.Angles(math.rad(-18),0,0);lElbow=CFrame.Angles(math.rad(-18),0,0)
        waist*=CFrame.Angles(0,math.rad(8),0)
    elseif activeCombatStyle=="DemonKingBlood" then
        rArm=CFrame.Angles(math.rad(-74),math.rad(4),math.rad(42))
        lArm=CFrame.Angles(math.rad(-52),math.rad(-10),math.rad(-34))
        rElbow=CFrame.Angles(math.rad(-48),0,0);lElbow=CFrame.Angles(math.rad(-36),0,0)
        waist*=CFrame.Angles(math.rad(8),math.rad(-9),0)
    elseif activeCombatStyle=="Hellflame" then
        rArm=CFrame.Angles(math.rad(-28),0,math.rad(58))
        lArm=CFrame.Angles(math.rad(-28),0,math.rad(-58))
        rElbow=CFrame.Angles(math.rad(-55),0,0);lElbow=CFrame.Angles(math.rad(-55),0,0)
        waist*=CFrame.Angles(math.rad(4),0,0)
    elseif activeCombatStyle=="AbyssDevourer" then
        rArm=CFrame.Angles(math.rad(-18),math.rad(8),math.rad(50))
        lArm=CFrame.Angles(math.rad(-18),math.rad(-8),math.rad(-50))
        rElbow=CFrame.Angles(math.rad(-42),0,0);lElbow=CFrame.Angles(math.rad(-42),0,0)
        waist*=CFrame.Angles(math.rad(6),0,0)
    elseif activeCombatStyle=="NightmareBorn" then
        rArm=CFrame.Angles(math.rad(-30),math.rad(18),math.rad(62))
        lArm=CFrame.Angles(math.rad(-30),math.rad(-18),math.rad(-62))
        rElbow=CFrame.Angles(math.rad(-25),0,0);lElbow=CFrame.Angles(math.rad(-25),0,0)
        waist*=CFrame.Angles(0,math.rad(-12),0)
    elseif activeCombatStyle=="DreadSeraph" then
        rArm=CFrame.Angles(math.rad(-65),math.rad(14),math.rad(28))
        lArm=CFrame.Angles(math.rad(-12),math.rad(-12),math.rad(-50))
        rElbow=CFrame.Angles(math.rad(-40),0,0);lElbow=CFrame.Angles(math.rad(-18),0,0)
        waist*=CFrame.Angles(math.rad(4),math.rad(10),0)
    end

    if humanoid.SeatPart then
        -- Rider pose only. The mount's own Animator owns its gait and body motion.
        -- Optional attributes on the mount Model or Seat adapt the rider to each creature.
        local seat=humanoid.SeatPart
        local mount=seat:FindFirstAncestorOfClass("Model")
        local mountRoot=(mount and (mount.PrimaryPart or mount:FindFirstChild("HumanoidRootPart"))) or seat
        local angularY=mountRoot.AssemblyAngularVelocity.Y
        local turn=math.clamp(angularY*0.22,-1,1)
        local verticalSpeed=mountRoot.AssemblyLinearVelocity.Y
        local function mountNumber(attribute:string,default:number)
            local value=seat:GetAttribute(attribute)
            if typeof(value)~="number" and mount then value=mount:GetAttribute(attribute) end
            return typeof(value)=="number" and value or default
        end
        local legSpread=math.rad(math.clamp(mountNumber("EclipseRiderLegSpread",24),0,48))
        local leanScale=math.clamp(mountNumber("EclipseRiderLeanScale",1),0,2)
        local pitch=math.clamp(-verticalSpeed*0.45,-12,12)
        -- The rider's pelvis stays seated; legs open around the actual mount width.
        rHip=CFrame.Angles(math.rad(-68),0,legSpread)
        lHip=CFrame.Angles(math.rad(-68),0,-legSpread)
        rKnee=CFrame.Angles(math.rad(12),0,0);lKnee=CFrame.Angles(math.rad(12),0,0)
        waist=CFrame.Angles(math.rad(-4+pitch*0.35),0,math.rad(-turn*13*leanScale))
        neck=CFrame.Angles(math.rad(-pitch*0.2),math.rad(-turn*5),math.rad(turn*3))
        if not weaponDrawn then
            -- No weapon: hands reach naturally for reins, a handle, or the mount's grip points.
            local hasReins=mountNumber("EclipseHasReins",1)>0
            local armPitch=hasReins and -58 or -42
            rArm=CFrame.Angles(math.rad(armPitch),0,math.rad(8))
            lArm=CFrame.Angles(math.rad(armPitch),0,math.rad(-8))
            rElbow=CFrame.Angles(math.rad(-34),0,0);lElbow=CFrame.Angles(math.rad(-34),0,0)
        elseif weaponType=="Bow" or weaponType=="Crossbow" or weaponType=="Staff"
            or weaponType=="Spear" or weaponType=="Lance" or weaponType=="Heavy"
            or weaponType=="Axe" or weaponType=="Hammer" or weaponType=="Greatsword"
            or weaponType=="Scythe" or weaponType=="Mace" then
            -- Two-handed weapons retain their family-specific two-hand pose while mounted.
            -- Do not replace either arm with a generic riding pose.
        else
            -- One-handed weapons remain in the weapon hand; the free hand stabilizes the rider.
            lArm=CFrame.Angles(math.rad(-58),0,math.rad(-8))
            lElbow=CFrame.Angles(math.rad(-34),0,0)
        end
        -- A sharp turn makes the rider brace and look into the turn without rotating
        -- the arms out of their weapon-specific grip.
        rArm*=CFrame.Angles(0,math.rad(turn*4),math.rad(turn*3))
        lArm*=CFrame.Angles(0,math.rad(turn*4),math.rad(turn*3))
    elseif character:GetAttribute("EclipsePlanting")==true then
        -- Profession action: crouched, careful hand placement with a small digging rhythm.
        local plantWave=math.sin(t*5.2)
        rootPose=CFrame.new(0,-0.08,0)
        waist=CFrame.Angles(math.rad(24+plantWave*3),0,0)
        neck=CFrame.Angles(math.rad(-12),0,0)
        rArm=CFrame.Angles(math.rad(-72+plantWave*8),0,math.rad(18))
        lArm=CFrame.Angles(math.rad(-68-plantWave*8),0,math.rad(-18))
        rElbow=CFrame.Angles(math.rad(-52),0,0);lElbow=CFrame.Angles(math.rad(-48),0,0)
        rHip=CFrame.Angles(math.rad(-24),0,0);lHip=CFrame.Angles(math.rad(-24),0,0)
        rKnee=CFrame.Angles(math.rad(28),0,0);lKnee=CFrame.Angles(math.rad(28),0,0)
    elseif character:GetAttribute("EclipseDashActive")==true then
        local dashWave=math.sin(t*32)
        rootPose=CFrame.Angles(math.rad(-9),0,0)
        waist=CFrame.Angles(math.rad(-22),0,math.rad(dashWave*2))
        neck=CFrame.Angles(math.rad(12),0,0)
        rArm=CFrame.Angles(math.rad(-118),0,math.rad(18));lArm=CFrame.Angles(math.rad(-118),0,math.rad(-18))
        rElbow=CFrame.Angles(math.rad(-22),0,0);lElbow=CFrame.Angles(math.rad(-22),0,0)
        rHip=CFrame.Angles(math.rad(38+dashWave*4),0,0);lHip=CFrame.Angles(math.rad(-24-dashWave*4),0,0)
        rKnee=CFrame.Angles(math.rad(-38),0,0);lKnee=CFrame.Angles(math.rad(-24),0,0)
    elseif player:GetAttribute("EclipseGliding")==true then
        rArm=CFrame.Angles(math.rad(-18),0,math.rad(78))
        lArm=CFrame.Angles(math.rad(-18),0,math.rad(-78))
        rElbow=CFrame.Angles(math.rad(-8),0,0);lElbow=CFrame.Angles(math.rad(-8),0,0)
        waist=CFrame.Angles(math.rad(-8),0,0)
        rHip=CFrame.Angles(math.rad(8),0,0);lHip=CFrame.Angles(math.rad(8),0,0)
    elseif climb then
        local climbWave=math.sin(t*5.5)
        local heavyClimb=weaponDrawn and (weaponType=="Heavy" or weaponType=="Axe" or weaponType=="Hammer")
        local climbFatigue=heavyClimb and 1.55 or (weaponDrawn and 1.16 or 1)
        -- Alternating hand-over-hand climbing; heavy weapons pull the torso down
        -- and leave the weapon arm lower, as if its weight is dragging on the wall.
        rArm=CFrame.Angles(math.rad(-105+climbWave*24),0,math.rad(12))
        lArm=CFrame.Angles(math.rad(-105-climbWave*24),0,math.rad(-12))
        rElbow=CFrame.Angles(math.rad(-28),0,0);lElbow=CFrame.Angles(math.rad(-28),0,0)
        if weaponDrawn and (weaponType=="Sword" or weaponType=="Dagger" or weaponType=="Dual") then
            rArm=CFrame.Angles(math.rad(-76+climbWave*15),math.rad(8),math.rad(34))
            rElbow=CFrame.Angles(math.rad(-48),0,0)
            lArm=CFrame.Angles(math.rad(-112-climbWave*20),0,math.rad(-10))
        elseif heavyClimb then
            rArm=CFrame.Angles(math.rad(-54+climbWave*10),math.rad(12),math.rad(46))
            rElbow=CFrame.Angles(math.rad(-70),0,0)
            lArm=CFrame.Angles(math.rad(-92-climbWave*12),0,math.rad(-18))
            waist=CFrame.Angles(math.rad(-22*climbFatigue),math.rad(-5),0)
        end
        rHip=CFrame.Angles(math.rad(climbWave*17),0,0);lHip=CFrame.Angles(math.rad(-climbWave*17),0,0)
        if not heavyClimb then waist=CFrame.Angles(math.rad(-15),0,0) end
    elseif airborne and character:GetAttribute("EclipseClimbFailure")==true then
        -- Exhaustion: reach toward the wall, lose grip, then tumble away.
        rootPose=CFrame.Angles(math.rad(28),0,0)
        waist=CFrame.Angles(math.rad(32),0,math.rad(7))
        neck=CFrame.Angles(math.rad(-18),0,0)
        rArm=CFrame.Angles(math.rad(-148),0,math.rad(34))
        lArm=CFrame.Angles(math.rad(-118),0,math.rad(-42))
        rElbow=CFrame.Angles(math.rad(-18),0,0);lElbow=CFrame.Angles(math.rad(-24),0,0)
        rHip=CFrame.Angles(math.rad(34),0,0);lHip=CFrame.Angles(math.rad(-24),0,0)
        rKnee=CFrame.Angles(math.rad(-34),0,0);lKnee=CFrame.Angles(math.rad(-18),0,0)
    elseif airborne and character:GetAttribute("EclipseRecoverySuccess")==true then
        -- Recovery wall-catch / launch silhouette while the server-authorized impulse plays.
        rootPose=CFrame.Angles(math.rad(-12),0,0)
        waist=CFrame.Angles(math.rad(-24),0,0)
        neck=CFrame.Angles(math.rad(12),0,0)
        rArm=CFrame.Angles(math.rad(-132),math.rad(8),math.rad(28))
        lArm=CFrame.Angles(math.rad(-132),math.rad(-8),math.rad(-28))
        rElbow=CFrame.Angles(math.rad(-32),0,0);lElbow=CFrame.Angles(math.rad(-32),0,0)
        rHip=CFrame.Angles(math.rad(-42),0,math.rad(8));lHip=CFrame.Angles(math.rad(-42),0,math.rad(-8))
        rKnee=CFrame.Angles(math.rad(-52),0,0);lKnee=CFrame.Angles(math.rad(-52),0,0)
    elseif airborne and character:GetAttribute("EclipseMeteorFalling")==true then
        -- Full meteor dive: torso leads the fall, arms sweep back and legs trail behind.
        rootPose=CFrame.Angles(math.rad(-18),0,0)
        waist=CFrame.Angles(math.rad(-32),0,0)
        neck=CFrame.Angles(math.rad(18),0,0)
        rArm=CFrame.Angles(math.rad(-138),0,math.rad(24))
        lArm=CFrame.Angles(math.rad(-138),0,math.rad(-24))
        rElbow=CFrame.Angles(math.rad(-18),0,0);lElbow=CFrame.Angles(math.rad(-18),0,0)
        rHip=CFrame.Angles(math.rad(32),0,math.rad(4));lHip=CFrame.Angles(math.rad(32),0,math.rad(-4))
        rKnee=CFrame.Angles(math.rad(-20),0,0);lKnee=CFrame.Angles(math.rad(-20),0,0)
    elseif airborne then
        local falling=root.AssemblyLinearVelocity.Y<0
        rArm*=CFrame.Angles(math.rad(falling and -30 or -48),0,math.rad(12))
        lArm*=CFrame.Angles(math.rad(falling and -30 or -48),0,math.rad(-12))
        rHip=CFrame.Angles(math.rad(-22),0,0);lHip=CFrame.Angles(math.rad(22),0,0)
        waist*=CFrame.Angles(math.rad(-10),0,0)
    elseif t<landingUntil then
        local landAlpha=(landingUntil-t)/0.28
        rootPose=CFrame.new(0,-0.22*landAlpha,0)
        waist*=CFrame.Angles(math.rad(16*landAlpha),0,0)
        rKnee=CFrame.Angles(math.rad(-24*landAlpha),0,0)
        lKnee=CFrame.Angles(math.rad(-24*landAlpha),0,0)
    elseif moving then
        local stride=(running and 1 or 0.64)*(1-fatigue*0.45)
        rHip=CFrame.Angles(wave*math.rad(28)*stride,0,0)
        lHip=CFrame.Angles(-wave*math.rad(28)*stride,0,0)
        rKnee=CFrame.Angles(math.max(0,-wave)*math.rad(30)*stride,0,0)
        lKnee=CFrame.Angles(math.max(0,wave)*math.rad(30)*stride,0,0)
        waist*=CFrame.Angles(math.rad(math.abs(wave)*(running and 5 or 2)),math.rad(wave*2),0)
        if not weaponDrawn then
            rArm=CFrame.Angles(-wave*math.rad(23)*stride,0,math.rad(6))
            lArm=CFrame.Angles(wave*math.rad(23)*stride,0,math.rad(-6))
        elseif weaponType=="Heavy" then
            rArm*=CFrame.Angles(-wave*math.rad(5),0,math.rad(wave*2))
            lArm*=CFrame.Angles(wave*math.rad(4),0,0)
            rootPose=CFrame.new(0,math.abs(wave)*-0.035,0)
        elseif weaponType=="Dual" then
            rArm*=CFrame.Angles(-wave*math.rad(17),0,math.rad(5))
            lArm*=CFrame.Angles(wave*math.rad(17),0,math.rad(-5))
        else
            rArm*=CFrame.Angles(-wave*math.rad(9),0,0)
            lArm*=CFrame.Angles(wave*math.rad(7),0,0)
        end
    end

    -- Short anticipation / strike / recovery arcs. Each weapon class has different weight.
    local elapsed=t-attackStarted
    if attackKind~="" and elapsed<attackDuration and not climb then
        local p=math.clamp(elapsed/attackDuration,0,1)
        local anticipation=math.clamp(p/0.24,0,1)
        local recovery=math.clamp((1-p)/0.32,0,1)
        local hit=math.sin(math.clamp((p-0.24)/0.48,0,1)*math.pi)
        if attackKind=="Equip" then
            rArm*=CFrame.Angles(math.rad(-50*(1-p)),0,math.rad(22*(1-p)))
        elseif attackKind=="Unequip" then
            rArm*=CFrame.Angles(math.rad(28*p),0,math.rad(-18*p))
        elseif attackKind=="Dodge" then
            rootPose*=CFrame.new(0,-0.14,0);waist*=CFrame.Angles(math.rad(-26),0,math.rad(18))
        elseif attackKind=="StyleSkill" then
            if activeCombatStyle=="Aurelia" then
                rArm*=CFrame.Angles(math.rad(-112*anticipation+145*hit),0,math.rad(52*recovery))
                lArm*=CFrame.Angles(math.rad(-62*anticipation+76*hit),0,math.rad(-24))
                waist*=CFrame.Angles(math.rad(28*hit),math.rad(-18*hit),0)
            elseif activeCombatStyle=="Elyon" then
                rArm*=CFrame.Angles(math.rad(-75*anticipation-85*hit),math.rad(28*hit),math.rad(65*hit))
                lArm*=CFrame.Angles(math.rad(-75*anticipation-85*hit),math.rad(-28*hit),math.rad(-65*hit))
                waist*=CFrame.Angles(0,math.rad(26*hit),0)
            elseif activeCombatStyle=="DemonKingBlood" then
                rArm*=CFrame.Angles(math.rad(-125*anticipation+155*hit),0,math.rad(90*hit))
                lArm*=CFrame.Angles(math.rad(-70*anticipation+80*hit),0,math.rad(-55*hit))
                rootPose*=CFrame.new(0,-0.2*hit,0)
            elseif activeCombatStyle=="Hellflame" then
                rArm*=CFrame.Angles(math.rad(-45*anticipation-105*hit),0,math.rad(35*hit))
                lArm*=CFrame.Angles(math.rad(-45*anticipation-105*hit),0,math.rad(-35*hit))
                waist*=CFrame.Angles(math.rad(-18*hit),0,0)
            elseif activeCombatStyle=="AbyssDevourer" then
                rArm*=CFrame.Angles(math.rad(-40*anticipation-95*hit),0,math.rad(75*hit))
                lArm*=CFrame.Angles(math.rad(-40*anticipation-95*hit),0,math.rad(-75*hit))
                waist*=CFrame.Angles(0,math.rad(-30*hit),0)
            elseif activeCombatStyle=="NightmareBorn" then
                rootPose*=CFrame.new(0,0,math.sin(p*math.pi)*-0.35)
                rArm*=CFrame.Angles(math.rad(-35*anticipation-115*hit),math.rad(35*hit),math.rad(70*hit))
                lArm*=CFrame.Angles(math.rad(-35*anticipation-115*hit),math.rad(-35*hit),math.rad(-70*hit))
                waist*=CFrame.Angles(0,math.rad(45*hit),0)
            elseif activeCombatStyle=="DreadSeraph" then
                rArm*=CFrame.Angles(math.rad(-140*anticipation+155*hit),0,math.rad(88*hit))
                lArm*=CFrame.Angles(math.rad(-25*anticipation-65*hit),0,math.rad(-58*hit))
                waist*=CFrame.Angles(math.rad(15*hit),math.rad(-34*hit),0)
            end
        elseif attackKind=="Heavy" then
            rArm*=CFrame.Angles(math.rad(-85*anticipation+110*hit),0,math.rad(72*recovery))
            lArm*=CFrame.Angles(math.rad(-40*anticipation+55*hit),0,math.rad(-28*recovery))
            waist*=CFrame.Angles(math.rad(20*hit),math.rad(-22*hit),0)
        elseif not weaponDrawn then
            local punchSide=(combo%2==0) and -1 or 1
            local punch=math.rad(82*hit)
            if punchSide>0 then
                rArm*=CFrame.Angles(math.rad(-18*anticipation-punch),0,math.rad(8*hit))
                rElbow*=CFrame.Angles(math.rad(-12+28*hit),0,0)
                lArm*=CFrame.Angles(math.rad(-8*anticipation),0,math.rad(-8))
            else
                lArm*=CFrame.Angles(math.rad(-18*anticipation-punch),0,math.rad(-8*hit))
                lElbow*=CFrame.Angles(math.rad(-12+28*hit),0,0)
                rArm*=CFrame.Angles(math.rad(-8*anticipation),0,math.rad(8))
            end
            waist*=CFrame.Angles(math.rad(5*hit),math.rad(-14*punchSide*hit),0)
        elseif weaponType=="Spear" then
            rArm*=CFrame.Angles(math.rad(-28*anticipation-82*hit),math.rad(4*hit),math.rad(6*hit))
            lArm*=CFrame.Angles(math.rad(-30*anticipation-52*hit),0,math.rad(-5*hit))
            rElbow*=CFrame.Angles(math.rad(-24+48*hit),0,0)
            waist*=CFrame.Angles(math.rad(8*hit),math.rad(-9*hit),0)
        else
            local side=(math.floor(elapsed*11)%2==0) and 1 or -1
            local swing=weaponType=="Dual" and 82 or 68
            rArm*=CFrame.Angles(math.rad(-28*anticipation- swing*hit),math.rad(22*side*hit),math.rad(50*side*hit))
            if weaponType=="Dual" then lArm*=CFrame.Angles(math.rad(-22*anticipation-65*hit),math.rad(-22*side*hit),math.rad(-44*side*hit)) end
            waist*=CFrame.Angles(math.rad(8*hit),math.rad(-25*side*hit),0)
        end
    end

    apply("Root",rootPose,blend);apply("Waist",waist,blend);apply("Neck",neck,blend)
    apply("RightShoulder",rArm,blend);apply("LeftShoulder",lArm,blend)
    apply("RightElbow",rElbow,blend);apply("LeftElbow",lElbow,blend)
    apply("RightWrist",rWrist,blend);apply("LeftWrist",lWrist,blend)
    apply("RightHip",rHip,blend);apply("LeftHip",lHip,blend)
    apply("RightKnee",rKnee,blend);apply("LeftKnee",lKnee,blend)

    if humanoid then
        local base=16
        if weaponDrawn and weaponType=="Heavy" then base-=1.4 end
        local agility=player:GetAttribute("EclipseAgility") or 0
        local agilityBonus=math.clamp(agility,0,100)*0.035
        humanoid.WalkSpeed=math.max(8,base+agilityBonus-weight*0.12+(running and 7 or 0)-fatigue*5)
    end
end)

local combat=ReplicatedStorage:FindFirstChild("EclipseCombat")
local feedback=combat and combat:FindFirstChild("Feedback")
if feedback and feedback:IsA("RemoteEvent") then
    feedback.OnClientEvent:Connect(function(kind,a,b)
        if kind=="Attack" then
            combo=typeof(b)=="number" and b or (combo+1)
            attackKind=tostring(a);attackStarted=os.clock();attackDuration=attackKind=="Heavy" and 0.84 or 0.54
        elseif kind=="Dodge" then
            attackKind="Dodge";attackStarted=os.clock();attackDuration=0.36
        elseif kind=="Skill" then
            attackKind="Heavy";attackStarted=os.clock();attackDuration=0.9
        elseif kind=="StyleSkill" then
            attackKind="StyleSkill";attackStarted=os.clock();attackDuration=0.95
        end
    end)
end
local function setSprint(value:boolean)
    if sprinting==value then return end
    sprinting=value
    traversal:FireServer("Sprint",value)
end
UserInputService.InputBegan:Connect(function(input,processed)
    if not processed and input.KeyCode==Enum.KeyCode.LeftShift then setSprint(true) end
end)
UserInputService.InputEnded:Connect(function(input)
    if input.KeyCode==Enum.KeyCode.LeftShift then setSprint(false) end
end)
if UserInputService.TouchEnabled then
    local gui=Instance.new("ScreenGui");gui.Name="EclipseMovementControls";gui.ResetOnSpawn=false;gui.DisplayOrder=34;gui.Parent=player:WaitForChild("PlayerGui")
    local run=Instance.new("TextButton");run.Name="Sprint";run.Size=UDim2.fromOffset(64,64);run.Position=UDim2.new(1,-86,1,-120)
    run.BackgroundColor3=Color3.fromRGB(44,35,64);run.Text="CORRER";run.TextColor3=Color3.new(1,1,1);run.TextSize=11;run.Font=Enum.Font.GothamBold;run.Parent=gui
    local c=Instance.new("UICorner");c.CornerRadius=UDim.new(1,0);c.Parent=run
    run.InputBegan:Connect(function(input) if input.UserInputType==Enum.UserInputType.Touch or input.UserInputType==Enum.UserInputType.MouseButton1 then setSprint(true) end end)
    run.InputEnded:Connect(function(input) if input.UserInputType==Enum.UserInputType.Touch or input.UserInputType==Enum.UserInputType.MouseButton1 then setSprint(false) end end)
end
if player.Character then task.spawn(bind,player.Character) end
player.CharacterAdded:Connect(bind)
