--!strict
-- ECLIPSE | Dash afterimage, particles and optional authorized SFX.
local Players=game:GetService("Players")
local ReplicatedStorage=game:GetService("ReplicatedStorage")
local Debris=game:GetService("Debris")
local player=Players.LocalPlayer
local feedback=ReplicatedStorage:WaitForChild("EclipseCombat"):WaitForChild("Feedback") :: RemoteEvent
local audio=require(ReplicatedStorage:WaitForChild("Shared"):WaitForChild("AudioManifest"))
local last=0
local function dash()
 if os.clock()-last<0.15 then return end;last=os.clock()
 local char=player.Character;local root=char and char:FindFirstChild("HumanoidRootPart") :: BasePart?
 if not root then return end
 local a0=Instance.new("Attachment");a0.Position=Vector3.new(0,0.8,0.6);a0.Parent=root
 local a1=Instance.new("Attachment");a1.Position=Vector3.new(0,-0.8,0.6);a1.Parent=root
 local trail=Instance.new("Trail");trail.Attachment0=a0;trail.Attachment1=a1;trail.Lifetime=0.22;trail.MinLength=0.1
 trail.Color=ColorSequence.new(Color3.fromRGB(173,119,255),Color3.fromRGB(89,203,255));trail.Transparency=NumberSequence.new({NumberSequenceKeypoint.new(0,0.15),NumberSequenceKeypoint.new(1,1)})
 trail.WidthScale=NumberSequence.new({NumberSequenceKeypoint.new(0,1.1),NumberSequenceKeypoint.new(1,0)});trail.LightEmission=0.8;trail.Parent=root
 local emitter=Instance.new("ParticleEmitter");emitter.Texture="rbxasset://textures/particles/sparkles_main.dds";emitter.Color=ColorSequence.new(Color3.fromRGB(173,119,255),Color3.fromRGB(110,214,255))
 emitter.Lifetime=NumberRange.new(0.18,0.32);emitter.Speed=NumberRange.new(2,7);emitter.SpreadAngle=Vector2.new(35,35);emitter.Rate=0;emitter.Size=NumberSequence.new({NumberSequenceKeypoint.new(0,0.32),NumberSequenceKeypoint.new(1,0)})
 emitter.Parent=root;emitter:Emit(18)
 if typeof(audio.Dodge)=="string" and audio.Dodge~="" then local sound=Instance.new("Sound");sound.SoundId=audio.Dodge;sound.Volume=0.55;sound.Parent=root;sound:Play();Debris:AddItem(sound,2) end
 Debris:AddItem(trail,0.38);Debris:AddItem(a0,0.4);Debris:AddItem(a1,0.4);Debris:AddItem(emitter,0.4)
end
feedback.OnClientEvent:Connect(function(kind) if kind=="Dash" then dash() end end)
