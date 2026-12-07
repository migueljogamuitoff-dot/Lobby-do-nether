--!strict
-- Only the owner receives this animation override. Other players keep the shared
-- weapon/family animation system, so the same fruit/class uses the same standard set.
local Players=game:GetService("Players")
local ReplicatedStorage=game:GetService("ReplicatedStorage")
local RunService=game:GetService("RunService")
local player=Players.LocalPlayer
local Config=require(ReplicatedStorage:WaitForChild("Shared"):WaitForChild("OwnerStyleConfig"))

if player.Name~=Config.OwnerUsername then return end

local tracks:{[string]:AnimationTrack}={}
local current:AnimationTrack?=nil
local humanoid:Humanoid?=nil
local animator:Animator?=nil
local connections={}

local function stopTracks()
    for _,track in pairs(tracks) do pcall(function() track:Stop(0.15);track:Destroy() end) end
    table.clear(tracks)
    current=nil
end

local function loadCharacter(character:Model)
    stopTracks()
    humanoid=character:WaitForChild("Humanoid",10) :: Humanoid?
    if not humanoid then return end
    animator=humanoid:FindFirstChildOfClass("Animator") or Instance.new("Animator",humanoid)
    for name,id in pairs(Config.AnimationIds) do
        if typeof(id)=="string" and id~="" then
            local animation=Instance.new("Animation")
            animation.Name="Owner_"..name
            animation.AnimationId=id
            local ok,track=pcall(function() return animator:LoadAnimation(animation) end)
            animation:Destroy()
            if ok and track then
                track.Priority=Enum.AnimationPriority.Action
                track.Looped=name=="Idle" or name=="Walk" or name=="Run" or name=="Sprint" or name=="CombatIdle"
                tracks[name]=track
            end
        end
    end
end

local function play(name:string)
    local track=tracks[name]
    if not track or current==track then return end
    if current and current.IsPlaying then current:Stop(0.12) end
    track:Play(0.12)
    current=track
end

local function bindCharacter(character:Model)
    loadCharacter(character)
    local hum=humanoid
    if not hum then return end
    local root=character:WaitForChild("HumanoidRootPart",10) :: BasePart?
    if not root then return end
    local elapsed=0
    local connection
    connection=RunService.Heartbeat:Connect(function(dt)
        if not character.Parent or hum.Health<=0 then
            connection:Disconnect()
            return
        end
        -- Let mount controller own the seated rider pose and let action tracks
        -- (weapon attacks/skills) finish without being overwritten by locomotion.
        if hum.SeatPart then return end
        elapsed+=dt
        if elapsed<0.08 then return end
        elapsed=0
        local speed=Vector3.new(root.AssemblyLinearVelocity.X,0,root.AssemblyLinearVelocity.Z).Magnitude
        local state=hum:GetState()
        if state==Enum.HumanoidStateType.Jumping then play("Jump")
        elseif state==Enum.HumanoidStateType.Freefall then play("Fall")
        elseif speed>20 then play("Sprint")
        elseif speed>1.5 then play("Run")
        else play("Idle") end
    end)
    table.insert(connections,connection)
end

if player.Character then task.spawn(bindCharacter,player.Character) end
player.CharacterAdded:Connect(bindCharacter)
player.CharacterRemoving:Connect(stopTracks)

-- Public cosmetic action hook for owner-only combat scripts:
-- character:SetAttribute("EclipseOwnerAction","Skill1") etc.
local function watch(character:Model)
    character:GetAttributeChangedSignal("EclipseOwnerAction"):Connect(function()
        local action=character:GetAttribute("EclipseOwnerAction")
        if typeof(action)=="string" and tracks[action] then
            play(action)
            task.delay(1.2,function()
                if character.Parent and character:GetAttribute("EclipseOwnerAction")==action then
                    character:SetAttribute("EclipseOwnerAction",nil)
                end
            end)
        end
    end)
end
if player.Character then watch(player.Character) end
player.CharacterAdded:Connect(watch)
