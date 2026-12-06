--!strict
-- ECLIPSE | Authored clip loader with procedural layer as fallback.
local Players=game:GetService("Players")
local ReplicatedStorage=game:GetService("ReplicatedStorage")
local player=Players.LocalPlayer
local Manifest=require(ReplicatedStorage:WaitForChild("Shared"):WaitForChild("AnimationManifest"))
local tracks:{[string]:AnimationTrack}={}
local currentSet=""
local currentTrack:AnimationTrack?

local function stopAll(fade:number)
    for _,track in pairs(tracks) do
        if track.IsPlaying then track:Stop(fade) end
    end
end
local function loadSet(character:Model,setName:string)
    local humanoid=character:WaitForChild("Humanoid") :: Humanoid
    local animator=humanoid:FindFirstChildOfClass("Animator") or Instance.new("Animator")
    animator.Parent=humanoid
    stopAll(0.12);table.clear(tracks);currentSet=setName
    local definitions=Manifest[setName]
    if not definitions then return end
    for name,id in pairs(definitions) do
        if id~="" then
            local animation=Instance.new("Animation")
            animation.Name="Eclipse_"..setName.."_"..name
            animation.AnimationId=id:match("^rbxassetid://") and id or ("rbxassetid://"..id)
            local ok,track=pcall(function() return animator:LoadAnimation(animation) end)
            if ok and track then
                track.Priority=(name=="Idle" and Enum.AnimationPriority.Idle) or (name=="Walk" or name=="Run" or name=="Jump" or name=="Fall" or name=="Land") and Enum.AnimationPriority.Movement or Enum.AnimationPriority.Action
                track.Looped=(name=="Idle" or name=="Walk" or name=="Run")
                tracks[name]=track
            end
        end
    end
end
local function play(name:string,fade:number?)
    local track=tracks[name]
    if not track then return false end
    if currentTrack and currentTrack~=track then currentTrack:Stop(fade or 0.1) end
    track:Play(fade or 0.12)
    currentTrack=track
    return true
end
local function bind(character:Model)
    local toolName="Fists"
    local function updateSet()
        local tool=character:FindFirstChildOfClass("Tool")
        local kind=tool and tool:GetAttribute("WeaponType")
        local setName=typeof(kind)=="string" and kind or "Fists"
        if setName~=currentSet then loadSet(character,setName) end
    end
    character.ChildAdded:Connect(function(child) if child:IsA("Tool") then task.wait();updateSet();play("Equip") end end)
    character.ChildRemoved:Connect(function(child) if child:IsA("Tool") then updateSet();play("Unequip") end end)
    updateSet()
    local humanoid=character:WaitForChild("Humanoid") :: Humanoid
    humanoid.Running:Connect(function(speed)
        if speed>18 then play("Run") elseif speed>1 then play("Walk") elseif tracks.Idle then play("Idle") end
    end)
    humanoid.Jumping:Connect(function(active) if active then play("Jump") end end)
    humanoid.FreeFalling:Connect(function(active) if active then play("Fall") end end)
    humanoid.StateChanged:Connect(function(_,newState) if newState==Enum.HumanoidStateType.Landed then play("Land") end end)
end
if player.Character then task.spawn(bind,player.Character) end
player.CharacterAdded:Connect(bind)

-- This loader is ready for Animation Editor clips; blank IDs safely leave procedural animation in control.
