loadstring([=[

local ServerStorage = game:GetService("ServerStorage")

local GENERATE_ALL = true
local SELECTED_SET = "Sword"
local REPLACE_EXISTING = true
local DURATION = 9
local SAMPLE_COUNT = 516
local KEY_STEP = 12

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
    local index=table.find(SETS,name) or 1
    local p = {weight=1, reach=1, asym=0, guard=0, ranged=false, twoHand=false, familyIndex=index, style=((index-1)%7)+1, name=name}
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
    local w=profile.weight
    local r=profile.reach
    local style=profile.style
    local cycle=math.sin(PI2*t)
    local cycle2=math.sin(PI2*t*2)
    local pulse=math.sin(math.pi*t)
    local lift=math.max(0,pulse)
    local anticipation=clamp(t/0.28,0,1)
    local strike=math.sin(math.pi*clamp((t-0.22)/0.5,0,1))
    local recovery=clamp((t-0.72)/0.28,0,1)
    local side=(style%2==0) and -1 or 1
    local root,waist,neck=cf(),cf(),cf()
    local ls,rs,le,re,lw,rw=cf(),cf(),cf(),cf(),cf(),cf()
    local lh,rh,lk,rk,la,ra=cf(),cf(),cf(),cf(),cf(),cf()
    local name=profile.name
    local heavy=profile.twoHand and w>=1.2
    local isBlade=name=="Sword" or name=="Katana" or name=="Dagger" or name=="Light" or name=="Sickle"
    local isHeavy=name=="Greatsword" or name=="Heavy" or name=="Axe" or name=="Hammer" or name=="Mace" or name=="Scythe" or name=="Pickaxe"
    local isPole=name=="Spear" or name=="Lance" or name=="Staff"
    local isRanged=name=="Bow" or name=="Crossbow"
    local isMagic=name=="Grimoire"
    local isDual=name=="Dual" or name=="Claws"

    if slot=="Idle" or slot=="PlantIdle" then
        root=cf(0,0.018*cycle,0,1.1*cycle,0.7*cycle,0)
        waist=cf(0,0,0,1.5*cycle,1.2*cycle,0.8*cycle)
        neck=cf(0,0,0,-1.2*cycle,0.5*cycle,0)
        if isBlade then
            rs=cf(0,0,0,-17+2*cycle,0,24)
            re=cf(0,0,0,-38,0,0)
            ls=cf(0,0,0,-4,0,-13)
        elseif isDual then
            ls=cf(0,0,0,-18+2*cycle,0,-23)
            rs=cf(0,0,0,-18-2*cycle,0,23)
            le=cf(0,0,0,-30,0,0); re=cf(0,0,0,-30,0,0)
        elseif isHeavy then
            root=cf(0,-0.018,0,3+cycle,0,0)
            ls=cf(0,0,0,-28,0,-27); rs=cf(0,0,0,-34,0,29)
            le=cf(0,0,0,-34,0,0); re=cf(0,0,0,-36,0,0)
        elseif isPole then
            ls=cf(0,0,0,-26,0,-22); rs=cf(0,0,0,-38,0,24)
            le=cf(0,0,0,-18,0,0); re=cf(0,0,0,-22,0,0)
            waist=waist*cf(0,0,0,0,8,0)
        elseif isRanged then
            ls=cf(0,0,0,-15,0,-23); rs=cf(0,0,0,-22,0,29)
            le=cf(0,0,0,-18,0,0); re=cf(0,0,0,-24,0,0)
        elseif name=="Shield" then
            ls=cf(0,0,0,-52,0,-34); le=cf(0,0,0,-44,0,0)
            rs=cf(0,0,0,-8,0,12)
        elseif isMagic then
            ls=cf(0,0,0,-30,0,-31); rs=cf(0,0,0,-24,0,28)
            le=cf(0,0,0,-24,0,0); re=cf(0,0,0,-18,0,0)
        elseif name=="Whip" then
            rs=cf(0,0,0,-22,0,38); re=cf(0,0,0,-22,0,0)
            ls=cf(0,0,0,-7,0,-10)
        elseif name=="FishingRod" then
            rs=cf(0,0,0,-34,0,28); re=cf(0,0,0,-42,0,0)
            ls=cf(0,0,0,-8,0,-12)
        else
            ls=cf(0,0,0,-8,0,-10); rs=cf(0,0,0,-12,0,12)
        end
        if slot=="PlantIdle" then
            root=cf(0,-0.08,0,12,0,0)
            ls=cf(0,0,0,-42,0,-18); rs=cf(0,0,0,-48,0,18)
        end
    elseif slot=="Walk" or slot=="Run" or slot=="Sprint" then
        local amp=slot=="Walk" and 24 or slot=="Run" and 38 or 48
        local bounce=slot=="Walk" and 0.035 or 0.075
        root=cf(0,bounce*math.abs(cycle),0,(slot=="Walk" and 3 or 7)*cycle,0,0)
        waist=cf(0,0,0,3*cycle,2*cycle,2*cycle)
        lh=cf(0,0,0,amp*cycle,0,0); rh=cf(0,0,0,amp*math.sin(PI2*t+math.pi),0,0)
        lk=cf(0,0,0,math.max(0,slot=="Walk" and 25 or 40)*math.sin(PI2*t+math.pi),0,0)
        rk=cf(0,0,0,math.max(0,slot=="Walk" and 25 or 40)*math.sin(PI2*t),0,0)
        ls=cf(0,0,0,amp*math.sin(PI2*t+math.pi),0,-8)
        rs=cf(0,0,0,amp*cycle,0,8)
        if isBlade then
            rs=cf(0,0,0,-18+10*cycle,0,22)
            re=cf(0,0,0,-38,0,0)
            ls=cf(0,0,0,-4+amp*0.25*math.sin(PI2*t+math.pi),0,-14)
        elseif isDual then
            ls=cf(0,0,0,-22+9*cycle,0,-24)
            rs=cf(0,0,0,-22-9*cycle,0,24)
            le=cf(0,0,0,-30,0,0); re=cf(0,0,0,-30,0,0)
        elseif isHeavy then
            root=cf(0,bounce*math.abs(cycle),0,10*cycle,0,0)
            waist=cf(0,0,0,7*cycle,5*cycle,0)
            ls=cf(0,0,0,-32+8*cycle,0,-30)
            rs=cf(0,0,0,-38-8*cycle,0,32)
            le=cf(0,0,0,-38,0,0); re=cf(0,0,0,-40,0,0)
        elseif isPole then
            ls=cf(0,0,0,-30+7*cycle,0,-24)
            rs=cf(0,0,0,-42-7*cycle,0,26)
            waist=waist*cf(0,0,0,0,10,0)
        elseif isRanged then
            ls=cf(0,0,0,-18+6*cycle,0,-25)
            rs=cf(0,0,0,-26-6*cycle,0,30)
        elseif name=="Shield" then
            ls=cf(0,0,0,-58+4*cycle,0,-36)
            rs=cf(0,0,0,-8+amp*0.2*cycle,0,12)
            le=cf(0,0,0,-46,0,0)
        elseif isMagic then
            ls=cf(0,0,0,-35+8*cycle,0,-34)
            rs=cf(0,0,0,-28-8*cycle,0,31)
            waist=waist*cf(0,0,0,-3,8,0)
        elseif name=="Whip" then
            rs=cf(0,0,0,-20+14*cycle,0,38+8*cycle)
            rw=cf(0,0,0,0,0,18*cycle)
        end
    elseif slot=="Jump" or slot=="MountJump" then
        root=cf(0,0.1*lift,0,-16*lift,0,0)
        waist=cf(0,0,0,-5*lift,0,0)
        ls=cf(0,0,0,-68*lift,0,-26); rs=cf(0,0,0,-68*lift,0,26)
        lh=cf(0,0,0,28*lift,0,0); rh=cf(0,0,0,28*lift,0,0)
        lk=cf(0,0,0,-38*lift,0,0); rk=cf(0,0,0,-38*lift,0,0)
        if isHeavy then
            ls=cf(0,0,0,-48*lift,0,-35); rs=cf(0,0,0,-52*lift,0,38)
        end
    elseif slot=="Fall" or slot=="MountFall" then
        root=cf(0,0,0,22,0,0); waist=cf(0,0,0,-12,0,0)
        ls=cf(0,0,0,-88,0,-42); rs=cf(0,0,0,-88,0,42)
        lh=cf(0,0,0,24,0,0); rh=cf(0,0,0,24,0,0)
        lk=cf(0,0,0,18,0,0); rk=cf(0,0,0,18,0,0)
        if isHeavy then
            rs=cf(0,0,0,-45,0,50); re=cf(0,0,0,-20,0,0)
        end
    elseif slot=="Land" or slot=="RecoveryLand" then
        root=cf(0,-0.16*lift,0,34*lift,0,0)
        waist=cf(0,0,0,-16*lift,0,0)
        ls=cf(0,0,0,-34*lift,0,-34); rs=cf(0,0,0,-34*lift,0,34)
        lh=cf(0,0,0,-38*lift,0,0); rh=cf(0,0,0,-38*lift,0,0)
        lk=cf(0,0,0,62*lift,0,0); rk=cf(0,0,0,62*lift,0,0)
        if slot=="RecoveryLand" then
            root=root*cf(0,0,-0.12*lift,8*lift,side*12*lift,0)
            ls=ls*cf(0,0,0,-12,0,-20); rs=rs*cf(0,0,0,-12,0,20)
        end
    elseif slot=="Equip" or slot=="Unequip" then
        local p=slot=="Equip" and lift or (1-lift)
        root=cf(0,0,0,0,side*10*p,0)
        waist=cf(0,0,0,-6*p,-side*14*p,0)
        if isHeavy then
            ls=cf(0,0,0,-42*p,0,-38*p); rs=cf(0,0,0,-68*p,0,42*p)
            le=cf(0,0,0,-48*p,0,0); re=cf(0,0,0,-62*p,0,0)
        elseif isRanged then
            ls=cf(0,0,0,-38*p,0,-28*p); rs=cf(0,0,0,-96*p,0,34*p)
            le=cf(0,0,0,-38*p,0,0); re=cf(0,0,0,-64*p,0,0)
        elseif isPole then
            ls=cf(0,0,0,-66*p,0,-24*p); rs=cf(0,0,0,-88*p,0,30*p)
            le=cf(0,0,0,-36*p,0,0); re=cf(0,0,0,-44*p,0,0)
        elseif isDual then
            ls=cf(0,0,0,-92*p,0,-34*p); rs=cf(0,0,0,-92*p,0,34*p)
            le=cf(0,0,0,-32*p,0,0); re=cf(0,0,0,-32*p,0,0)
        elseif isMagic then
            ls=cf(0,0,0,-52*p,0,-38*p); rs=cf(0,0,0,-58*p,0,42*p)
        else
            rs=cf(0,0,0,-108*p,0,34*p)
            re=cf(0,0,0,-72*p,0,0)
            rw=cf(0,0,0,0,0,18*p)
        end
    elseif slot=="ClimbIdle" or slot=="ClimbUp" or slot=="ClimbFast" or slot=="ClimbHeavy" or slot=="ClimbFail" then
        local climbing=slot~="ClimbFail"
        local movement=(slot=="ClimbFast" and 1.35) or (slot=="ClimbUp" and 1) or 0.3
        root=cf(0,0,0,10,0,0)
        waist=cf(0,0,0,-5,0,0)
        ls=cf(0,0,0,-105+18*movement*cycle,0,-22)
        rs=cf(0,0,0,-105-18*movement*cycle,0,22)
        lh=cf(0,0,0,24*movement*cycle,0,0)
        rh=cf(0,0,0,24*movement*math.sin(PI2*t+math.pi),0,0)
        if isBlade then
            rs=cf(0,0,0,-42,0,42)
            re=cf(0,0,0,-20,0,0)
            ls=cf(0,0,0,-112+18*movement*cycle,0,-20)
        elseif isHeavy then
            rs=cf(0,0,0,-34,0,48)
            re=cf(0,0,0,-24,0,0)
            ls=cf(0,0,0,-88+12*movement*cycle,0,-20)
            root=cf(0,0,-0.06,16,0,0)
        elseif isRanged or isPole then
            ls=cf(0,0,0,-92+14*movement*cycle,0,-28)
            rs=cf(0,0,0,-92-14*movement*cycle,0,28)
        end
        if slot=="ClimbFail" then
            root=cf(0,-0.08,0,48,0,0)
            ls=cf(0,0,0,32,0,-72); rs=cf(0,0,0,38,0,78)
            lh=cf(0,0,0,36,0,0); rh=cf(0,0,0,36,0,0)
        end
    elseif slot=="MountIdle" or slot=="MountWalk" or slot=="MountRun" then
        local gait=slot=="MountIdle" and 0 or slot=="MountWalk" and 8 or 16
        root=cf(0,0.02*math.abs(cycle),-0.035,4+gait*0.15*cycle,0.5*cycle,0)
        waist=cf(0,0,0,5+2*cycle,0,0)
        ls=cf(0,0,0,-58+gait*0.12*cycle,0,-18)
        rs=cf(0,0,0,-34-gait*0.1*cycle,0,24)
        le=cf(0,0,0,-42,0,0); re=cf(0,0,0,-38,0,0)
        lh=cf(0,0,0,gait*cycle,0,0); rh=cf(0,0,0,gait*math.sin(PI2*t+math.pi),0,0)
        if isBlade or isDual then
            rs=cf(0,0,0,-42,0,28); re=cf(0,0,0,-38,0,0)
            ls=cf(0,0,0,-58,0,-18)
        elseif isHeavy then
            ls=cf(0,0,0,-48,0,-22); rs=cf(0,0,0,-48,0,22)
            le=cf(0,0,0,-34,0,0); re=cf(0,0,0,-34,0,0)
        elseif isRanged then
            ls=cf(0,0,0,-50,0,-24); rs=cf(0,0,0,-40,0,30)
        end
    elseif slot=="Block" or slot=="Parry" then
        local p=slot=="Block" and 1 or lift
        root=cf(0,0,-0.05*p,4*p,-side*8*p,0)
        waist=cf(0,0,0,-10*p,-side*12*p,0)
        if name=="Shield" then
            ls=cf(0,0,0,-100*p,0,-48*p); le=cf(0,0,0,-48*p,0,0)
            rs=cf(0,0,0,-34*p,0,28*p)
        elseif isHeavy then
            ls=cf(0,0,0,-70*p,0,-35*p); rs=cf(0,0,0,-76*p,0,42*p)
            le=cf(0,0,0,-38*p,0,0); re=cf(0,0,0,-42*p,0,0)
        else
            ls=cf(0,0,0,-84*p,0,-38*p); rs=cf(0,0,0,-74*p,0,42*p)
            le=cf(0,0,0,-40*p,0,0); re=cf(0,0,0,-42*p,0,0)
        end
    elseif slot=="Dodge" or slot=="WallKick" or slot=="FlashStep1" or slot=="FlashStep2" or slot=="FlashStep3" then
        local direction=slot=="FlashStep2" and -1 or 1
        local strength=slot=="Dodge" and 1 or slot=="WallKick" and 1.25 or 1.5
        root=cf(0,0.08*lift,-0.28*lift*strength,-16*lift,direction*24*lift,direction*18*lift)
        waist=cf(0,0,0,12*lift,direction*30*lift,0)
        ls=cf(0,0,0,-52*lift,0,-42); rs=cf(0,0,0,-52*lift,0,42)
        lh=cf(0,0,0,34*lift,0,0); rh=cf(0,0,0,-28*lift,0,0)
        if slot=="FlashStep3" then
            root=cf(0,-0.08*lift,-0.1*lift,26*lift,0,0)
            ls=cf(0,0,0,-28*lift,0,-58); rs=cf(0,0,0,-28*lift,0,58)
        end
    elseif slot=="Aim" or slot=="Shoot" then
        if isRanged then
            ls=cf(0,0,0,-88,0,-34); rs=cf(0,0,0,-92,0,38)
            le=cf(0,0,0,-56,0,0); re=cf(0,0,0,-38,0,0)
            waist=cf(0,0,0,-3,side*8,0)
        elseif isMagic then
            ls=cf(0,0,0,-58,0,-42); rs=cf(0,0,0,-82,0,48)
            le=cf(0,0,0,-28,0,0); re=cf(0,0,0,-34,0,0)
        else
            rs=cf(0,0,0,-70,0,34); re=cf(0,0,0,-38,0,0)
            ls=cf(0,0,0,-30,0,-24)
        end
        if slot=="Shoot" then
            root=cf(0,0,-0.08*lift,-8*lift,0,0)
            rs=rs*cf(0,0,0,-18*lift,0,0)
            rw=cf(0,0,0,0,0,8*lift)
        end
    elseif slot=="Cast" or slot=="Skill1" or slot=="Skill2" or slot=="Skill3" then
        local skill=slot=="Skill1" and 1 or slot=="Skill2" and 2 or slot=="Skill3" and 3 or 0
        local spread=skill==1 and 1 or skill==2 and -1 or skill==3 and 1.4 or 1
        root=cf(0,0.025*lift,-0.04*lift,-12*lift,side*18*lift*spread,0)
        waist=cf(0,0,0,-18*lift,side*24*lift*spread,0)
        if isMagic or name=="Staff" then
            ls=cf(0,0,0,-98*lift,0,-48*lift); rs=cf(0,0,0,-105*lift,0,52*lift)
            le=cf(0,0,0,-42*lift,0,0); re=cf(0,0,0,-46*lift,0,0)
        elseif isRanged then
            ls=cf(0,0,0,-72*lift,0,-34); rs=cf(0,0,0,-84*lift,0,38)
        else
            ls=cf(0,0,0,-64*lift,0,-38*spread); rs=cf(0,0,0,-88*lift,0,42*spread)
        end
    elseif slot=="Light1" or slot=="Light2" or slot=="Light3" or slot=="Light4" or slot=="Heavy" then
        local combo=slot=="Light1" and 1 or slot=="Light2" and 2 or slot=="Light3" and 3 or slot=="Light4" and 4 or 5
        local direction=(combo==2 or combo==4) and -1 or 1
        local power=slot=="Heavy" and 1.55 or 1
        local wind=clamp(t/0.25,0,1)
        local hit=math.max(0,math.sin(math.pi*clamp((t-0.24)/0.48,0,1)))
        local returnPose=clamp((t-0.72)/0.28,0,1)
        if isRanged then
            ls=cf(0,0,0,-82-8*hit,0,-34)
            rs=cf(0,0,0,-96+18*hit,0,40)
            re=cf(0,0,0,-62-20*hit,0,0)
            root=cf(0,0,-0.04*hit,-4*hit,0,0)
        elseif isPole then
            root=cf(0,0,-0.16*hit,-8*hit,0,0)
            waist=cf(0,0,0,-8*hit,direction*12*hit,0)
            ls=cf(0,0,0,-62-22*hit,0,-26)
            rs=cf(0,0,0,-72-34*hit,0,32)
            le=cf(0,0,0,-34,0,0); re=cf(0,0,0,-26-24*hit,0,0)
        elseif isHeavy then
            root=cf(0,-0.08*hit,-0.18*hit,24*hit*power,direction*14*hit,0)
            waist=cf(0,0,0,22*hit*power,direction*34*hit,0)
            ls=cf(0,0,0,-82-34*hit*power,0,-48)
            rs=cf(0,0,0,-88-52*hit*power,0,54)
            le=cf(0,0,0,-48,0,0); re=cf(0,0,0,-62-18*hit,0,0)
        elseif name=="Whip" then
            root=cf(0,0,-0.06*hit,-10*hit,direction*24*hit,direction*16*hit)
            waist=cf(0,0,0,-12*hit,direction*52*hit,direction*18*hit)
            rs=cf(0,0,0,-28-94*hit,0,direction*86*hit)
            re=cf(0,0,0,-22-48*hit,0,0)
            rw=cf(0,0,0,0,0,direction*42*hit)
            ls=cf(0,0,0,-24-26*hit,0,-direction*24)
        elseif name=="Shield" then
            root=cf(0,0,-0.18*hit,18*hit,0,0)
            ls=cf(0,0,0,-98-24*hit,0,-48)
            rs=cf(0,0,0,-34-58*hit,0,34)
            le=cf(0,0,0,-48,0,0)
        elseif isMagic then
            root=cf(0,0,0,-12*hit,side*18*hit,0)
            waist=cf(0,0,0,-18*hit,side*26*hit,0)
            ls=cf(0,0,0,-92-16*hit,0,-52)
            rs=cf(0,0,0,-104-22*hit,0,56)
            le=cf(0,0,0,-42,0,0); re=cf(0,0,0,-44,0,0)
        elseif isDual then
            root=cf(0,0,-0.08*hit,-12*hit,direction*18*hit,0)
            waist=cf(0,0,0,-8*hit,direction*32*hit,0)
            ls=cf(0,0,0,-30-82*hit,0,-direction*58)
            rs=cf(0,0,0,-30-92*hit,0,direction*62)
            le=cf(0,0,0,-38-28*hit,0,0); re=cf(0,0,0,-38-32*hit,0,0)
        elseif isBlade then
            root=cf(0,0,-0.1*hit,-12*hit,direction*22*hit,direction*10*hit)
            waist=cf(0,0,0,-8*hit,direction*(34+combo*3)*hit,direction*12*hit)
            rs=cf(0,0,0,-34-76*hit,0,direction*(58+combo*3)*hit)
            re=cf(0,0,0,-28-42*hit,0,0)
            rw=cf(0,0,0,0,0,direction*24*hit)
            ls=cf(0,0,0,-22-24*hit,0,-direction*28)
        else
            root=cf(0,0,-0.1*hit,-14*hit,direction*18*hit,0)
            waist=cf(0,0,0,-8*hit,direction*30*hit,0)
            rs=cf(0,0,0,-28-86*hit,0,direction*54*hit)
            re=cf(0,0,0,-24-48*hit,0,0)
            ls=cf(0,0,0,-24-28*hit,0,-direction*28)
        end
        if slot=="Heavy" then
            root=root*cf(0,-0.08*hit,0,12*hit,0,0)
            waist=waist*cf(0,0,0,12*hit,0,0)
        end
    elseif slot=="PlantDig" or slot=="PlantWater" or slot=="PlantHarvest" then
        root=cf(0,-0.12*lift,0,28*lift,0,0)
        waist=cf(0,0,0,-10*lift,0,0)
        if slot=="PlantDig" then
            rs=cf(0,0,0,-82*lift,0,22); re=cf(0,0,0,-58*lift,0,0)
            ls=cf(0,0,0,-52*lift,0,-20)
        elseif slot=="PlantWater" then
            rs=cf(0,0,0,-62*lift,0,32); ls=cf(0,0,0,-68*lift,0,-30)
            re=cf(0,0,0,-32*lift,0,0); le=cf(0,0,0,-32*lift,0,0)
        else
            rs=cf(0,0,0,-92*lift,0,34); re=cf(0,0,0,-42*lift,0,0)
            ls=cf(0,0,0,-38*lift,0,-24)
        end
        lh=cf(0,0,0,18*lift,0,0); rh=cf(0,0,0,18*lift,0,0)
        lk=cf(0,0,0,32*lift,0,0); rk=cf(0,0,0,32*lift,0,0)
    elseif slot=="WallCatch" then
        root=cf(0,0,-0.12*lift,-24*lift,0,0)
        ls=cf(0,0,0,-132*lift,0,-34); rs=cf(0,0,0,-132*lift,0,34)
        le=cf(0,0,0,-24*lift,0,0); re=cf(0,0,0,-24*lift,0,0)
        lh=cf(0,0,0,24*lift,0,0); rh=cf(0,0,0,24*lift,0,0)
    end

    if profile.guard>0 and (slot=="Idle" or slot=="Walk" or slot=="Run") then
        ls=ls*cf(0,0,0,-10,0,-12)
    end
    return {
        Root=root,Waist=waist,Neck=neck,
        LeftShoulder=ls,RightShoulder=rs,
        LeftElbow=le,RightElbow=re,LeftWrist=lw,RightWrist=rw,
        LeftHip=lh,RightHip=rh,LeftKnee=lk,RightKnee=rk,
        LeftAnkle=la,RightAnkle=ra,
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
    local root=makePose("HumanoidRootPart",CFrame.new(),k,1)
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


local rootFolder=ServerStorage:FindFirstChild("PacoteEclipse")
if not rootFolder then
    rootFolder=Instance.new("Folder")
    rootFolder.Name="PacoteEclipse"
    rootFolder.Parent=ServerStorage
end


local function clipDuration(slot)
    if slot=="Idle" or slot=="PlantIdle" then return 4.4 end
    if slot=="Walk" or slot=="ClimbUp" or slot=="ClimbFast" or slot=="MountWalk" then return 1.2 end
    if slot=="Run" or slot=="Sprint" or slot=="MountRun" then return 0.82 end
    if slot=="Fall" or slot=="MountFall" or slot=="ClimbIdle" or slot=="ClimbHeavy" then return 1.4 end
    if slot=="Equip" or slot=="Unequip" then return 0.85 end
    if slot=="Jump" or slot=="MountJump" or slot=="Land" or slot=="RecoveryLand" then return 0.72 end
    if slot=="Light1" or slot=="Light2" or slot=="Light3" or slot=="Light4" then return 0.62 end
    if slot=="Heavy" then return 1.05 end
    if slot=="Block" or slot=="Aim" or slot=="MountIdle" then return 1.6 end
    if slot=="ClimbFail" or slot=="WallCatch" or slot=="WallKick" then return 0.65 end
    if slot=="FlashStep1" or slot=="FlashStep2" or slot=="FlashStep3" then return 0.42 end
    if slot=="PlantDig" or slot=="PlantWater" or slot=="PlantHarvest" then return 1.25 end
    if slot=="Shoot" or slot=="Parry" or slot=="Dodge" then return 0.5 end
    return 0.9
end

local function generateSet(setName)
    local setFolder=rootFolder:FindFirstChild(setName)
    if setFolder and REPLACE_EXISTING then
        setFolder:Destroy()
        setFolder=nil
    end
    if not setFolder then
        setFolder=Instance.new("Folder")
        setFolder.Name=setName
        setFolder.Parent=rootFolder
    end
    local profile=weaponProfile(setName)
    local made=0
    for _,slot in ipairs(SLOTS) do
        local seq=Instance.new("KeyframeSequence")
        seq.Name=setName.."_"..slot
        seq.Loop=LOOPED[slot] or false
        local duration=clipDuration(slot)
        local frame=0
        while frame<SAMPLE_COUNT do
            local t=frame/(SAMPLE_COUNT-1)
            local keyframe=buildKeyframe(slot,t*duration,profile,t)
            keyframe.Parent=seq
            frame = frame + KEY_STEP
        end
        if (SAMPLE_COUNT-1)%KEY_STEP~=0 then
            local keyframe=buildKeyframe(slot,duration,profile,1)
            keyframe.Parent=seq
        end
        seq.Parent=setFolder
        made = made + 1
    end
    local actual=#setFolder:GetChildren()
    assert(actual==#SLOTS,"Falha em "..setName..": "..actual.." de "..#SLOTS)
    print("ECLIPSE: "..setName.." - "..made.." animações")
end

print("ECLIPSE: iniciando geração")
print("Famílias: "..#SETS.." | animações por família: "..#SLOTS)
if GENERATE_ALL then
    for _,setName in ipairs(SETS) do
        generateSet(setName)
    end
else
    assert(table.find(SETS,SELECTED_SET),"Família inválida: "..tostring(SELECTED_SET))
    generateSet(SELECTED_SET)
end
local total=0
for _,setName in ipairs(SETS) do
    local f=rootFolder:FindFirstChild(setName)
    if f then total = total + #f:GetChildren() end
end
assert(total==#SETS*#SLOTS,"Pacote incompleto: "..total.." animações")
print("ECLIPSE FINALIZADO: "..total.." animações")
print("Local: "..rootFolder:GetFullName())
print("Duração e coreografia ajustadas por tipo de movimento e família.")

]=])()
