--!strict
-- ECLIPSE — R15 procedural animation pack generator
-- Run from the Rustudio/Roblox Studio Command Bar (Edit mode).
-- Generates one weapon family per run to keep mobile memory usage controlled.
-- Uses the same Keyframe parenting method as the proven GLITCH VIRUS generator.
-- Output: ServerStorage/PacoteEclipse/<SET>/<CLIP>
-- 516 timeline samples across 9 seconds; keyframes are emitted every 6 samples
-- and Roblox interpolates between them (87 keys/clip, not 516 heavy Pose trees).

local ServerStorage = game:GetService("ServerStorage")

local SELECTED_SET = "Sword" -- Change to any set listed below, then run again.
local REPLACE_EXISTING = true
local DURATION = 9
local SAMPLE_COUNT = 516
local KEY_STEP = 6

local SETS = {
    "Fists","Sword","Light","Heavy","Dual","Bow","Staff","Shield","Dagger",
    "Spear","Grimoire","Pickaxe","Axe","Hammer","Whip","Tool","Katana",
    "Greatsword","Scythe","Crossbow","Mace","Claws","Lance","FishingRod","Hoe","Sickle",
}

local SLOTS = {
    "Idle","Walk","Run","Sprint","Equip","Unequip","Jump","Fall","Land",
    "ClimbIdle","ClimbUp","ClimbFast","ClimbHeavy","ClimbFail",
    "MountIdle","MountWalk","MountRun","MountJump","MountFall",
    "PlantIdle","PlantDig","PlantWater","PlantHarvest",
    "Light1","Light2","Light3","Light4","Heavy","Block","Parry","Dodge",
    "Skill1","Skill2","Skill3","Cast","Aim","Shoot",
    "WallCatch","WallKick","FlashStep1","FlashStep2","FlashStep3","RecoveryLand",
}

local LOOPED = {
    Idle=true, Walk=true, Run=true, Sprint=true, Fall=true,
    ClimbIdle=true, ClimbUp=true, ClimbFast=true, ClimbHeavy=true,
    MountIdle=true, MountWalk=true, MountRun=true, PlantIdle=true, Aim=true, Block=true,
}

local RAD = math.rad
local SIN = math.sin
local COS = math.cos
local PI2 = math.pi * 2
local function cf(x,y,z,rx,ry,rz)
    return CFrame.new(x or 0,y or 0,z or 0) * CFrame.Angles(RAD(rx or 0),RAD(ry or 0),RAD(rz or 0))
end
local function clamp(v,a,b) return math.max(a,math.min(b,v)) end

local function weaponProfile(name)
    local p = {weight=1, reach=1, asym=0, guard=0, ranged=false, twoHand=false}
    if name=="Fists" or name=="Claws" then p.reach=0.65; p.asym=0.15
    elseif name=="Dagger" or name=="Light" or name=="Sickle" then p.weight=0.72; p.reach=0.78; p.asym=0.35
    elseif name=="Dual" then p.weight=0.82; p.reach=0.82; p.asym=0.65
    elseif name=="Bow" or name=="Crossbow" then p.weight=0.9; p.reach=1.1; p.ranged=true; p.twoHand=true
    elseif name=="Staff" or name=="Spear" or name=="Lance" or name=="Whip" then p.weight=1.05; p.reach=1.35; p.twoHand=true
    elseif name=="Greatsword" or name=="Heavy" or name=="Axe" or name=="Hammer" or name=="Mace" or name=="Scythe" or name=="Pickaxe" then p.weight=1.55; p.reach=1.25; p.twoHand=true
    elseif name=="Shield" then p.weight=1.2; p.guard=1
    elseif name=="Grimoire" then p.weight=0.75; p.ranged=true
    elseif name=="FishingRod" or name=="Hoe" or name=="Tool" then p.weight=0.9; p.reach=1
    elseif name=="Katana" then p.weight=0.95; p.reach=1.2
    end
    return p
end

local function clipPose(slot, t, profile, phase)
    local w = profile.weight
    local r = profile.reach
    local s = SIN(PI2*t)
    local c = COS(PI2*t)
    local fast = SIN(PI2*t*2)
    local pulse = math.max(0,SIN(math.pi*t))
    local root, waist, neck = cf(),cf(),cf()
    local ls,rs = cf(),cf()
    local le,re = cf(),cf()
    local lw,rw = cf(),cf()
    local lh,rh = cf(),cf()
    local lk,rk = cf(),cf()
    local la,ra = cf(),cf()

    if slot=="MountIdle" then
        -- Rider: left hand keeps reins; right hand controls the weapon.
        root=cf(0,0.015*s,-0.035,4+1.2*s,0.5*s,0)
        waist=cf(0,0,0,5+1.5*s,0,0)
        neck=cf(0,0,0,-3,0,0)
        ls=cf(0,0,0,-58,0,-18); le=cf(0,0,0,-42,0,0)
        rs=cf(0,0,0,-32,0,24); re=cf(0,0,0,-38,0,0)
        if profile.twoHand then
            ls=cf(0,0,0,-48,0,-24); rs=cf(0,0,0,-48,0,24)
            le=cf(0,0,0,-32,0,0); re=cf(0,0,0,-32,0,0)
        elseif profile.ranged then
            rs=cf(0,0,0,-42,0,30); re=cf(0,0,0,-50,0,0)
        end
        lh=cf(0,0,0,18,0,0); rh=cf(0,0,0,18,0,0)
    elseif slot=="Idle" or slot=="PlantIdle" then
        root=cf(0,0.025* s,0,1.2*s,0.8*s,0)
        waist=cf(0,0,0,2*s,1.5*s,1.2*s)
        neck=cf(0,0,0,-1.5*s,0.8*s,0)
        ls=cf(0,0,0, -5,0,-8-3*s)
        rs=cf(0,0,0, -5,0,8+3*s)
        le=cf(0,0,0,-12,0,0); re=cf(0,0,0,-12,0,0)
        if profile.twoHand then
            rs=cf(0,0,0,-20,0,18); ls=cf(0,0,0,-18,0,-18)
        elseif profile.ranged then
            rs=cf(0,0,0,-12,0,25); ls=cf(0,0,0,-8,0,-12)
        end
    elseif slot=="MountWalk" or slot=="MountRun" then
        local a=PI2*t
        local stride=slot=="MountRun" and 16 or 9
        root=cf(0,0.025*math.abs(SIN(a)),-0.025,3*SIN(a),0,0)
        waist=cf(0,0,0,5+2*SIN(a),0,0)
        ls=cf(0,0,0,-58+2*SIN(a),0,-18); le=cf(0,0,0,-42,0,0)
        rs=cf(0,0,0,-32+2*SIN(a),0,24); re=cf(0,0,0,-38,0,0)
        if profile.twoHand then
            ls=cf(0,0,0,-48,0,-24); rs=cf(0,0,0,-48,0,24)
            le=cf(0,0,0,-32,0,0); re=cf(0,0,0,-32,0,0)
        end
        lh=cf(0,0,0,stride*SIN(a),0,0); rh=cf(0,0,0,stride*SIN(a+math.pi),0,0)
    elseif slot=="Walk" or slot=="ClimbUp" then
        local a=PI2*t
        root=cf(0,0.04*math.abs(SIN(a)),0,3*SIN(a),0,0)
        waist=cf(0,0,0,2*SIN(a),0,2*SIN(a))
        ls=cf(0,0,0,18*SIN(a+math.pi),0,-8)
        rs=cf(0,0,0,18*SIN(a),0,8)
        lh=cf(0,0,0,28*SIN(a),0,0); rh=cf(0,0,0,28*SIN(a+math.pi),0,0)
        lk=cf(0,0,0,math.max(0,-32*SIN(a)),0,0); rk=cf(0,0,0,math.max(0,-32*SIN(a+math.pi)),0,0)
        if slot=="ClimbUp" then
            root=cf(0,0,0,12,0,0); ls=cf(0,0,0,-105,0,-18); rs=cf(0,0,0,-105,0,18)
            lh=cf(0,0,0,35,0,0); rh=cf(0,0,0,35,0,0)
        end
    elseif slot=="Run" or slot=="Sprint" or slot=="ClimbFast" then
        local a=PI2*t
        local amp=slot=="Sprint" and 38 or 31
        root=cf(0,0.08*math.abs(SIN(a)),0,8*SIN(a),0,0)
        waist=cf(0,0,0,5*SIN(a),0,3*SIN(a))
        ls=cf(0,0,0,amp*SIN(a+math.pi),0,-12)
        rs=cf(0,0,0,amp*SIN(a),0,12)
        lh=cf(0,0,0,42*SIN(a),0,0); rh=cf(0,0,0,42*SIN(a+math.pi),0,0)
        lk=cf(0,0,0,math.max(0,-48*SIN(a)),0,0); rk=cf(0,0,0,math.max(0,-48*SIN(a+math.pi)),0,0)
        if slot=="ClimbFast" then ls=cf(0,0,0,-120,0,-20); rs=cf(0,0,0,-120,0,20) end
    elseif slot=="Jump" or slot=="MountJump" then
        root=cf(0,0.12*pulse,0,-12*pulse,0,0)
        ls=cf(0,0,0,-65*pulse,0,-25); rs=cf(0,0,0,-65*pulse,0,25)
        lh=cf(0,0,0,25*pulse,0,0); rh=cf(0,0,0,25*pulse,0,0)
        lk=cf(0,0,0,-35*pulse,0,0); rk=cf(0,0,0,-35*pulse,0,0)
    elseif slot=="Fall" or slot=="MountFall" then
        root=cf(0,0,0,18,0,0); waist=cf(0,0,0,-8,0,0)
        ls=cf(0,0,0,-78,0,-35); rs=cf(0,0,0,-78,0,35)
        lh=cf(0,0,0,18,0,0); rh=cf(0,0,0,18,0,0)
    elseif slot=="Land" or slot=="RecoveryLand" then
        root=cf(0,-0.12*pulse,0,28*pulse,0,0)
        waist=cf(0,0,0,-12*pulse,0,0)
        ls=cf(0,0,0,-25*pulse,0,-28); rs=cf(0,0,0,-25*pulse,0,28)
        lh=cf(0,0,0,-35*pulse,0,0); rh=cf(0,0,0,-35*pulse,0,0)
        lk=cf(0,0,0,58*pulse,0,0); rk=cf(0,0,0,58*pulse,0,0)
    elseif slot=="Equip" or slot=="Unequip" then
        local sign=slot=="Equip" and 1 or -1
        root=cf(0,0,0,0,sign*8*pulse,0)
        rs=cf(0,0,0,-75*pulse,0,sign*28*pulse)
        re=cf(0,0,0,-70*pulse,0,0)
        rw=cf(0,0,0,0,0,sign*18*pulse)
        if profile.twoHand then ls=cf(0,0,0,-45*pulse,0,-25*pulse) end
    elseif slot=="ClimbIdle" or slot=="ClimbHeavy" or slot=="ClimbFail" then
        root=cf(0,0,0,8,0,0)
        ls=cf(0,0,0,-100,0,-20); rs=cf(0,0,0,-100,0,20)
        lh=cf(0,0,0,28,0,0); rh=cf(0,0,0,28,0,0)
        if slot=="ClimbHeavy" or w>1.3 then rs=cf(0,0,0,-48,0,45); rw=cf(0,0,0,0,0,30) end
        if slot=="ClimbFail" then root=cf(0,0,0,38,0,0); ls=cf(0,0,0,35,0,-65); rs=cf(0,0,0,35,0,65) end
    elseif slot=="MountWalk" or slot=="MountRun" then
        rs=cf(0,0,0,-30,0,25); ls=cf(0,0,0,-30,0,-25)
    elseif slot=="Block" or slot=="Parry" then
        local k=slot=="Parry" and pulse or 1
        root=cf(0,0,0,0,-10*k,0); waist=cf(0,0,0,-8*k,0,0)
        ls=cf(0,0,0,-85*k,0,-35*k); rs=cf(0,0,0,-70*k,0,45*k)
        le=cf(0,0,0,-40*k,0,0); re=cf(0,0,0,-45*k,0,0)
    elseif slot=="Dodge" or slot=="WallKick" or slot=="FlashStep1" or slot=="FlashStep2" or slot=="FlashStep3" then
        local dir=slot=="FlashStep2" and -1 or 1
        root=cf(0,0.06*pulse,-0.2*pulse, -12*pulse,dir*18*pulse,dir*18*pulse)
        waist=cf(0,0,0,8*pulse,dir*22*pulse,0)
        ls=cf(0,0,0,-45*pulse,0,-35); rs=cf(0,0,0,-45*pulse,0,35)
        lh=cf(0,0,0,30*pulse,0,0); rh=cf(0,0,0,30*pulse,0,0)
    elseif slot=="Aim" or slot=="Shoot" then
        ls=cf(0,0,0,-78,0,-28); rs=cf(0,0,0,-82,0,32)
        le=cf(0,0,0,-55,0,0); re=cf(0,0,0,-35,0,0)
        if slot=="Shoot" then rs=cf(0,0,0,-95*pulse,0,35); re=cf(0,0,0,-65*pulse,0,0) end
    elseif slot=="Cast" or slot=="Skill1" or slot=="Skill2" or slot=="Skill3" then
        local n=slot=="Skill1" and 1 or (slot=="Skill2" and 2 or (slot=="Skill3" and 3 or 0))
        root=cf(0,0,0,-8*pulse,12*n*pulse,0)
        waist=cf(0,0,0,-12*pulse,18*n*pulse,0)
        ls=cf(0,0,0,-85*pulse,0,-38*pulse); rs=cf(0,0,0,-95*pulse,0,38*pulse)
        le=cf(0,0,0,-45*pulse,0,0); re=cf(0,0,0,-45*pulse,0,0)
    elseif slot=="Light1" or slot=="Light2" or slot=="Light3" or slot=="Light4" or slot=="Heavy" then
        local n=slot=="Light1" and 1 or slot=="Light2" and 2 or slot=="Light3" and 3 or slot=="Light4" and 4 or 5
        local wind=clamp(t*3,0,1)
        local strike=math.max(0,SIN(math.pi*clamp((t-0.25)*2,0,1)))
        local recover=clamp((t-0.65)*3,0,1)
        local side=(n%2==0) and -1 or 1
        local power=slot=="Heavy" and 1.65 or 1
        root=cf(0,0,-0.08*strike*power, -8*wind+18*strike*power,side*25*strike,side*12*strike)
        waist=cf(0,0,0,-5*wind+12*strike*power,side*40*strike,side*18*strike)
        rs=cf(0,0,0,-35*wind-65*strike*power,0,side*65*strike)
        re=cf(0,0,0,-25*wind-35*strike,0,0)
        rw=cf(0,0,0,0,0,side*18*strike)
        ls=cf(0,0,0,-20*wind,0,-side*25*strike)
        if profile.twoHand then ls=cf(0,0,0,-40*wind-30*strike,0,-side*35*strike) end
        lh=cf(0,0,0,-8*strike,0,0); rh=cf(0,0,0,8*strike,0,0)
    elseif slot=="PlantDig" or slot=="PlantWater" or slot=="PlantHarvest" then
        root=cf(0,-0.1*pulse,0,25*pulse,0,0)
        ls=cf(0,0,0,-65*pulse,0,-22); rs=cf(0,0,0,-75*pulse,0,22)
        le=cf(0,0,0,-40*pulse,0,0); re=cf(0,0,0,-40*pulse,0,0)
    elseif slot=="WallCatch" then
        root=cf(0,0,0,-20*pulse,0,0); ls=cf(0,0,0,-125*pulse,0,-28); rs=cf(0,0,0,-125*pulse,0,28)
    end

    -- Weapon silhouette offsets keep the families visually distinct.
    if profile.asym~=0 then
        rs=rs*cf(0,0,0,0,0,profile.asym*10)
        rw=rw*cf(0,0,0,0,0,profile.asym*14)
    end
    if profile.guard>0 and (slot=="Idle" or slot=="Walk" or slot=="Run") then
        ls=ls*cf(0,0,0,-8,0,-12)
    end

    -- Lower the idle weapon arm for unarmed, and keep two-handed grips aligned.
    if profile.twoHand and (slot=="Idle" or slot=="Walk" or slot=="Run" or slot=="Sprint") then
        ls=cf(0,0,0,-24,0,-22); rs=cf(0,0,0,-28,0,22)
        le=cf(0,0,0,-28,0,0); re=cf(0,0,0,-28,0,0)
    end

    return {
        Root=root, Waist=waist, Neck=neck,
        LeftShoulder=ls, RightShoulder=rs,
        LeftElbow=le, RightElbow=re, LeftWrist=lw, RightWrist=rw,
        LeftHip=lh, RightHip=rh, LeftKnee=lk, RightKnee=rk,
        LeftAnkle=la, RightAnkle=ra,
    }
end

local function makePose(name, transform, parent, weight)
    local p=Instance.new("Pose")
    p.Name=name
    p.CFrame=transform
    p.Weight=weight == nil and 1 or weight
    p.Parent=parent
    return p
end

local function buildKeyframe(slot, time, profile, phase)
    local k=Instance.new("Keyframe")
    k.Name=slot
    k.Time=time
    local data=clipPose(slot,phase,profile,phase)
    local root=makePose("HumanoidRootPart",CFrame.new(),k,0)
    -- R15 Pose.Name must match BasePart names, following the Motor6D hierarchy.
    local lower=makePose("LowerTorso",data.Root,root,1)
    local upper=makePose("UpperTorso",data.Waist,lower,1)
    makePose("Head",data.Neck,upper,1)
    local lUpperArm=makePose("LeftUpperArm",data.LeftShoulder,upper,1)
    local lLowerArm=makePose("LeftLowerArm",data.LeftElbow,lUpperArm,1)
    makePose("LeftHand",data.LeftWrist,lLowerArm,1)
    local rUpperArm=makePose("RightUpperArm",data.RightShoulder,upper,1)
    local rLowerArm=makePose("RightLowerArm",data.RightElbow,rUpperArm,1)
    makePose("RightHand",data.RightWrist,rLowerArm,1)
    local lUpperLeg=makePose("LeftUpperLeg",data.LeftHip,lower,1)
    local lLowerLeg=makePose("LeftLowerLeg",data.LeftKnee,lUpperLeg,1)
    makePose("LeftFoot",data.LeftAnkle,lLowerLeg,1)
    local rUpperLeg=makePose("RightUpperLeg",data.RightHip,lower,1)
    local rLowerLeg=makePose("RightLowerLeg",data.RightKnee,rUpperLeg,1)
    makePose("RightFoot",data.RightAnkle,rLowerLeg,1)
    return k
end

assert(table.find(SETS,SELECTED_SET), "SELECTED_SET inválido: "..tostring(SELECTED_SET))
local rootFolder=ServerStorage:FindFirstChild("PacoteEclipse") or Instance.new("Folder")
rootFolder.Name="PacoteEclipse"
rootFolder.Parent=ServerStorage
local setFolder=rootFolder:FindFirstChild(SELECTED_SET)
if setFolder and REPLACE_EXISTING then setFolder:Destroy(); setFolder=nil end
if not setFolder then setFolder=Instance.new("Folder"); setFolder.Name=SELECTED_SET; setFolder.Parent=rootFolder end

local profile=weaponProfile(SELECTED_SET)
local made=0
for _,slot in ipairs(SLOTS) do
    local seq=Instance.new("KeyframeSequence")
    seq.Name=SELECTED_SET.."_"..slot
    seq.Loop=LOOPED[slot] or false
    local frame=0
    while frame<SAMPLE_COUNT do
        local t=frame/(SAMPLE_COUNT-1)
        local keyframe = buildKeyframe(slot,t*DURATION,profile,t)
        keyframe.Parent = seq
        frame+=KEY_STEP
    end
    if (SAMPLE_COUNT-1)%KEY_STEP~=0 then
        local t=1
        local keyframe = buildKeyframe(slot,DURATION,profile,t)
        keyframe.Parent = seq
    end
    seq.Parent=setFolder
    made+=1
end

local verifyFolder=ServerStorage:FindFirstChild("PacoteEclipse")
local verifySet=verifyFolder and verifyFolder:FindFirstChild(SELECTED_SET)
local actual=verifySet and #verifySet:GetChildren() or 0
assert(verifySet and actual==#SLOTS,
    "GERAÇÃO INCOMPLETA: esperava "..#SLOTS.." clipes, encontrei "..actual)
print("ECLIPSE OK: "..made.." animações criadas para "..SELECTED_SET)
print("Local: "..verifySet:GetFullName())
print("Keyframes por clipe: aproximadamente "..math.ceil(SAMPLE_COUNT/KEY_STEP).."; duração: "..DURATION.."s.")
print("Poses organizadas com nomes e hierarquia oficiais das partes R15.")
print("Famílias disponíveis: "..table.concat(SETS, ", "))
print("Para gerar tudo sem sobrecarregar o celular, execute uma família por vez.")
