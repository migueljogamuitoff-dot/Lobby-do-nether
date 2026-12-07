--!strict
-- ECLIPSE | Server-authoritative dangerous-fall recovery minigame.
local Players=game:GetService("Players")
local ReplicatedStorage=game:GetService("ReplicatedStorage")
local folder=ReplicatedStorage:FindFirstChild("EclipseTraversal") or Instance.new("Folder")
folder.Name="EclipseTraversal";folder.Parent=ReplicatedStorage
local remote=folder:FindFirstChild("Recovery") or Instance.new("RemoteEvent")
remote.Name="Recovery";remote.Parent=folder
local rng=Random.new()
local states:{[Player]:any}={}
local keys={"Up","Down","Left","Right"}
local function bind(player:Player,character:Model)
    local humanoid=character:WaitForChild("Humanoid") :: Humanoid
    local root=character:WaitForChild("HumanoidRootPart") :: BasePart
    local state={fallY=nil,fallStarted=0,challenge=nil,success=false,attempted=false}
    states[player]=state
    humanoid.StateChanged:Connect(function(_,newState)
        if newState==Enum.HumanoidStateType.Freefall then
            state.fallY=root.Position.Y;state.fallStarted=os.clock();state.challenge=nil;state.success=false;state.attempted=false
        elseif newState==Enum.HumanoidStateType.Landed or newState==Enum.HumanoidStateType.Running then
            if state.fallY then
                local drop=math.max(0,state.fallY-root.Position.Y)
                if drop>22 and humanoid.Health>0 then
                    local damage=math.max(0,(drop-18)*0.72)
                    if state.success then damage*=0.28 end
                    if damage>0 then humanoid:TakeDamage(damage) end
                end
            end
            state.fallY=nil;state.challenge=nil;state.success=false
            character:SetAttribute("EclipseRecoverySuccess",false)
        end
    end)
    task.spawn(function()
        while character.Parent and humanoid.Health>0 do
            task.wait(0.08)
            if state.fallY and not state.challenge and not state.success and not state.attempted
                and os.clock()-state.fallStarted>0.42
                and root.AssemblyLinearVelocity.Y < -55
                and state.fallY-root.Position.Y>18
                and not humanoid.SeatPart then
                local sequence={}
                for i=1,4 do sequence[i]=keys[rng:NextInteger(1,#keys)] end
                local token=tostring(rng:NextInteger(100000,999999)).."-"..tostring(math.floor(os.clock()*1000))
                state.attempted=true\n                state.challenge={sequence=sequence,index=1,token=token,expires=os.clock()+2.15}
                remote:FireClient(player,"Start",sequence,token,2.15)
            end
            if state.challenge and os.clock()>state.challenge.expires then
                state.challenge=nil
                remote:FireClient(player,"End",false)
            end
        end
    end)
end
remote.OnServerEvent:Connect(function(player,action,key,token)
    local state=states[player]
    local character=player.Character
    local humanoid=character and character:FindFirstChildOfClass("Humanoid")
    local root=character and character:FindFirstChild("HumanoidRootPart") :: BasePart?
    if action~="Input" or not state or not state.challenge or not humanoid or not root then return end
    local challenge=state.challenge
    if token~=challenge.token or os.clock()>challenge.expires or humanoid.FloorMaterial~=Enum.Material.Air then return end
    if key~=challenge.sequence[challenge.index] then
        state.challenge=nil;remote:FireClient(player,"End",false);return
    end
    challenge.index+=1
    if challenge.index>#challenge.sequence then
        state.challenge=nil;state.success=true
        character:SetAttribute("EclipseRecoverySuccess",true)
        root.AssemblyLinearVelocity=root.CFrame.LookVector*42+Vector3.new(0,34,0)
        remote:FireClient(player,"End",true)
    else
        remote:FireClient(player,"Progress",challenge.index-1)
    end
end)
Players.PlayerAdded:Connect(function(player)
    player.CharacterAdded:Connect(function(character) bind(player,character) end)
    if player.Character then task.spawn(bind,player,player.Character) end
end)
Players.PlayerRemoving:Connect(function(player) states[player]=nil end)
print("[ECLIPSE] Fall recovery challenge ready.")
