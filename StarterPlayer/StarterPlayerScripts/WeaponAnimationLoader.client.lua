--!strict
-- ECLIPSE | Authored animation clips with procedural fallback.
local Players=game:GetService("Players")
local ReplicatedStorage=game:GetService("ReplicatedStorage")
local RunService=game:GetService("RunService")
local player=Players.LocalPlayer
local combatFolder=ReplicatedStorage:WaitForChild("EclipseCombat")
local combatFeedback=combatFolder:WaitForChild("Feedback") :: RemoteEvent
local Manifest=require(ReplicatedStorage:WaitForChild("Shared"):WaitForChild("AnimationManifest"))
local tracks:{[string]:AnimationTrack}={}
local currentSet=""
local currentTrack:AnimationTrack?
local character:Model?
local humanoid:Humanoid?
local weaponSet="Fists"
local landUntil=0
local authoredReady=false
local function stopAll(fade:number)
    for _,track in pairs(tracks) do if track.IsPlaying then track:Stop(fade) end end
    currentTrack=nil
end
local function loadSet(model:Model,setName:string)
    local hum=model:WaitForChild("Humanoid") :: Humanoid
    local animator=hum:FindFirstChildOfClass("Animator") or Instance.new("Animator")
    animator.Parent=hum
    stopAll(0.12);table.clear(tracks);currentSet=setName
    local definitions=Manifest[setName]
    if typeof(definitions)~="table" then authoredReady=false;hum:SetAttribute("EclipseUseAuthoredAnimation",false);return end
    local loadedLocomotion={Idle=false,Walk=false,Run=false}
    for name,id in pairs(definitions) do
        if typeof(id)=="string" and id~="" then
            local animation=Instance.new("Animation")
            animation.Name="Eclipse_"..setName.."_"..name
            animation.AnimationId=id:match("^rbxassetid://") and id or ("rbxassetid://"..id)
            local ok,track=pcall(function() return animator:LoadAnimation(animation) end)
            if ok and track then
                local movement=name=="Idle" or name=="Walk" or name=="Run" or name=="Sprint"
                    or name=="Jump" or name=="Fall" or name=="Land" or name:match("^Climb")~=nil or name:match("^Mount")~=nil
                track.Priority=movement and (name=="Idle" and Enum.AnimationPriority.Idle or Enum.AnimationPriority.Movement) or Enum.AnimationPriority.Action
                track.Looped=name=="Idle" or name=="Walk" or name=="Run" or name=="Sprint"
                    or name=="ClimbIdle" or name=="MountIdle" or name=="MountWalk" or name=="MountRun"
                tracks[name]=track
                if loadedLocomotion[name]~=nil then loadedLocomotion[name]=true end
            end
        end
    end
    authoredReady=loadedLocomotion.Idle and loadedLocomotion.Walk and loadedLocomotion.Run
    hum:SetAttribute("EclipseUseAuthoredAnimation",authoredReady)
end
local function play(name:string,fade:number?)
    local track=tracks[name]
    if not track then return false end
    if currentTrack==track and track.IsPlaying then return true end
    if currentTrack and currentTrack~=track and currentTrack.IsPlaying then currentTrack:Stop(fade or 0.1) end
    track:Play(fade or 0.12);currentTrack=track
    return true
end
local function playAction(name:string,fade:number?)
    local track=tracks[name]
    if not track then return false end
    if track.IsPlaying then track:Stop(0.04) end
    track:Play(fade or 0.06)
    return true
end
local function updateSet()
    if not character then return end
    local tool=character:FindFirstChildOfClass("Tool")
    local kind=tool and (tool:GetAttribute("EclipseWeaponSet") or tool:GetAttribute("EclipseWeaponType") or tool:GetAttribute("WeaponType"))
    weaponSet=typeof(kind)=="string" and kind or "Fists"
    local aliases={Daggers="Dual",Katana="Sword",Greatsword="Heavy",Scythe="Heavy",Mace="Heavy",Claws="Dual",Lance="Spear",Crossbow="Bow",FishingRod="Staff",Hoe="Pickaxe",Sickle="Dual"}
    weaponSet=aliases[weaponSet] or weaponSet
    if weaponSet~=currentSet then loadSet(character,weaponSet) end
end
local function bind(model:Model)
    character=model;humanoid=model:WaitForChild("Humanoid") :: Humanoid
    currentSet=""
    updateSet()
    humanoid.StateChanged:Connect(function(_,newState)
        if newState==Enum.HumanoidStateType.Landed then landUntil=os.clock()+0.24;play("Land") end
    end)
    model.ChildAdded:Connect(function(child)
        if child:IsA("Tool") then task.defer(function() updateSet();playAction("Equip") end) end
    end)
    model.ChildRemoved:Connect(function(child)
        if child:IsA("Tool") then
            playAction("Unequip")
            task.delay(0.72,function()
                if character==model and model.Parent then updateSet() end
            end)
        end
    end)
end
combatFeedback.OnClientEvent:Connect(function(kind,a,b)
    if kind=="Attack" then
        if a=="Heavy" then playAction("Heavy")
        else playAction("Light"..tostring(math.clamp(tonumber(b) or 1,1,4))) end
    elseif kind=="Dodge" then playAction("Dodge")
    elseif kind=="Skill" then playAction("Skill"..tostring(math.clamp(tonumber(a) or 1,1,3)))
    elseif kind=="Block" and a==true then playAction("Block")
    elseif kind=="StyleSkill" then playAction("Cast") end
end)
RunService.Heartbeat:Connect(function()
    if not character or not humanoid or not character.Parent or not humanoid.Parent then return end
    local root=character:FindFirstChild("HumanoidRootPart") :: BasePart?
    local speed=root and Vector3.new(root.AssemblyLinearVelocity.X,0,root.AssemblyLinearVelocity.Z).Magnitude or 0
    if humanoid.SeatPart then
        -- Mounted movement belongs to the mount. The rider uses the procedural
        -- seat/weapon/turn controller instead of a fake walking or running cycle.
        if currentTrack and currentTrack.IsPlaying then currentTrack:Stop(0.12) end
        currentTrack=nil
        humanoid:SetAttribute("EclipseUseAuthoredAnimation",false)
        return
    elseif humanoid:GetAttribute("EclipseUseAuthoredAnimation")~=authoredReady then
        humanoid:SetAttribute("EclipseUseAuthoredAnimation",authoredReady)
    end
    if humanoid:GetAttribute("EclipseClimbing")==true then
        local heavy=weaponSet=="Heavy" or weaponSet=="Axe" or weaponSet=="Hammer"
        if heavy then play("ClimbHeavy") elseif speed>0.8 then play("ClimbUp") else play("ClimbIdle") end
    elseif humanoid.SeatPart then
        if speed>13 then play("MountRun") elseif speed>1.2 then play("MountWalk") else play("MountIdle") end
    elseif character:GetAttribute("EclipsePlanting")==true then
        play("PlantDig")
    elseif humanoid:GetState()==Enum.HumanoidStateType.Jumping then
        play("Jump")
    elseif os.clock()<landUntil then
        play("Land")
    elseif humanoid.FloorMaterial==Enum.Material.Air and root and root.AssemblyLinearVelocity.Y< -2 then
        play("Fall")
    elseif speed>18 then
        if not play("Sprint") then play("Run") end
    elseif speed>1.2 then
        play("Walk")
    else
        play("Idle")
    end
end)
if player.Character then task.spawn(bind,player.Character) end
player.CharacterAdded:Connect(bind)
-- Published IDs are optional; empty slots leave the procedural controller in charge.
