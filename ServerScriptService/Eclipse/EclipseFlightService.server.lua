--!strict
-- ECLIPSE | Server-owned wing flight for Arcanjo bloodlines, the top demon and the creator.
local Players=game:GetService("Players")
local ReplicatedStorage=game:GetService("ReplicatedStorage")
local RunService=game:GetService("RunService")
local folder=ReplicatedStorage:WaitForChild("EclipseDynasty")
local action=folder:FindFirstChild("FlightAction") or Instance.new("RemoteEvent")
action.Name="FlightAction";action.Parent=folder
local state=folder:FindFirstChild("FlightState") or Instance.new("RemoteEvent")
state.Name="FlightState";state.Parent=folder
local active:{[number]:{Attachment:Attachment,Force:VectorForce,Velocity:LinearVelocity,Vertical:number,Humanoid:Humanoid,Root:BasePart}}={}
local function stop(player:Player,reason:string?)
    local data=active[player.UserId];if not data then return end
    active[player.UserId]=nil
    if data.Force.Parent then data.Force:Destroy() end
    if data.Velocity.Parent then data.Velocity:Destroy() end
    if data.Attachment.Parent then data.Attachment:Destroy() end
    player:SetAttribute("EclipseDynastyFlying",false)
    state:FireClient(player,false,reason or "")
end
local function start(player:Player)
    if player:GetAttribute("EclipseCanFly")~=true then state:FireClient(player,false,"Sua linhagem ainda não despertou asas.");return end
    if active[player.UserId] then stop(player,"Voo encerrado.");return end
    local character=player.Character
    local humanoid=character and character:FindFirstChildOfClass("Humanoid")
    local root=character and character:FindFirstChild("HumanoidRootPart") :: BasePart?
    if not character or not humanoid or humanoid.Health<=0 or not root or humanoid.FloorMaterial~=Enum.Material.Air then
        state:FireClient(player,false,"Salte ou caia de um lugar alto para abrir as asas.");return
    end
    local attachment=Instance.new("Attachment");attachment.Name="EclipseFlightAttachment";attachment.Parent=root
    local force=Instance.new("VectorForce");force.Name="EclipseFlightLift";force.Attachment0=attachment
    force.RelativeTo=Enum.ActuatorRelativeTo.World;force.ApplyAtCenterOfMass=true
    force.Force=Vector3.new(0,root.AssemblyMass*workspace.Gravity,0);force.Parent=root
    local velocity=Instance.new("LinearVelocity");velocity.Name="EclipseFlightVelocity";velocity.Attachment0=attachment
    velocity.RelativeTo=Enum.ActuatorRelativeTo.World;velocity.MaxForce=math.huge;velocity.VectorVelocity=Vector3.new(0,0,0);velocity.Parent=root
    active[player.UserId]={Attachment=attachment,Force=force,Velocity=velocity,Vertical=0,Humanoid=humanoid,Root=root}
    player:SetAttribute("EclipseDynastyFlying",true)
    state:FireClient(player,true,"Asas abertas. Use os controles para subir e descer.")
end
action.OnServerEvent:Connect(function(player:Player,kind:string,value:any)
    if kind=="Toggle" then start(player)
    elseif kind=="Vertical" then
        local d=active[player.UserId]
        if d and typeof(value)=="number" then d.Vertical=math.clamp(value,-1,1) end
    end
end)
RunService.Heartbeat:Connect(function(dt)
    for userId,d in pairs(active) do
        local player=Players:GetPlayerByUserId(userId)
        if not player or not player.Parent or not d.Root.Parent or d.Humanoid.Health<=0 then
            if player then stop(player,"Voo interrompido.") else
                if d.Force.Parent then d.Force:Destroy() end
                if d.Velocity.Parent then d.Velocity:Destroy() end
                if d.Attachment.Parent then d.Attachment:Destroy() end
                active[userId]=nil
            end
        else
            local stamina=player:GetAttribute("EclipseStamina") or 0
            stamina=math.max(0,stamina-10*dt);player:SetAttribute("EclipseStamina",stamina)
            if stamina<=0 then stop(player,"Seu fôlego acabou. As asas se fecharam.");continue end
            local direction=d.Humanoid.MoveDirection
            local horizontal=Vector3.new(direction.X,0,direction.Z)
            local speed=player:GetAttribute("EclipseOwner")==true and 95 or 54
            local vertical=d.Vertical*42
            d.Velocity.VectorVelocity=horizontal*speed+Vector3.new(0,vertical,0)
            d.Force.Force=Vector3.new(0,d.Root.AssemblyMass*workspace.Gravity,0)
            if d.Humanoid.FloorMaterial~=Enum.Material.Air and math.abs(d.Vertical)<0.2 then
                stop(player,"Você pousou.")
            end
        end
    end
end)
Players.PlayerRemoving:Connect(function(player) stop(player,"") end)
print("[ECLIPSE] Divine and demonic flight controls initialized.")
