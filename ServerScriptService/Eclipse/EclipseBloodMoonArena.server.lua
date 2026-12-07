--!strict
-- ECLIPSE | Private Blood Moon story arena and Kael, the Last Promise.
local Players=game:GetService("Players")
local ReplicatedStorage=game:GetService("ReplicatedStorage")
local Workspace=game:GetService("Workspace")
local ARENA_OFFSET=Vector3.new(10000,0,0)
local Lighting=game:GetService("Lighting")
local CollectionService=game:GetService("CollectionService")
local TeleportService=game:GetService("TeleportService")
local noticeFolder=ReplicatedStorage:WaitForChild("EclipseEvents",30)
if not noticeFolder then return end
local notice=noticeFolder:WaitForChild("Notice") :: RemoteEvent
local function getTeleportData(player:Player)
    local ok,result=pcall(function() return player:GetJoinData().TeleportData end)
    return ok and typeof(result)=="table" and result or nil
end
local player:Player?
local data
for _,p in ipairs(Players:GetPlayers()) do
    local candidate=getTeleportData(p)
    if candidate and candidate.EclipseBloodMoonArena==true then player=p;data=candidate;break end
end
if not player then
    local connection
    connection=Players.PlayerAdded:Connect(function(p)
        local candidate=getTeleportData(p)
        if candidate and candidate.EclipseBloodMoonArena==true then player=p;data=candidate;if connection then connection:Disconnect() end end
    end)
    local started=os.clock()
    while not player and os.clock()-started<18 do task.wait(0.2) end
    if connection then connection:Disconnect() end
end
if not player or not data or Workspace:FindFirstChild("EclipseBloodMoonArena") then return end
Workspace:SetAttribute("EclipsePrivateInstance",true)
local arena=Instance.new("Folder");arena.Name="EclipseBloodMoonArena";arena.Parent=Workspace
arena:SetAttribute("StoryId","KaelTheLastPromise");arena:SetAttribute("ArenaReady",false)
Lighting.ClockTime=0;Lighting.Brightness=1.2;Lighting.Ambient=Color3.fromRGB(48,29,55)
Lighting.OutdoorAmbient=Color3.fromRGB(38,21,42);Lighting.FogColor=Color3.fromRGB(65,27,47);Lighting.FogStart=35;Lighting.FogEnd=520
local cc=Instance.new("ColorCorrectionEffect");cc.Name="BloodMoonArenaGrade";cc.TintColor=Color3.fromRGB(255,156,177)
cc.Contrast=0.28;cc.Saturation=-0.2;cc.Brightness=-0.08;cc.Parent=Lighting
local bloom=Instance.new("BloomEffect");bloom.Name="BloodMoonArenaBloom";bloom.Intensity=1.1;bloom.Size=44;bloom.Threshold=0.85;bloom.Parent=Lighting
local function part(name:string,size:Vector3,cf:CFrame,color:Color3,material:Enum.Material)
    local p=Instance.new("Part");p.Name=name;p.Size=size;p.CFrame=cf+ARENA_OFFSET;p.Color=color;p.Material=material
    p.Anchored=true;p.TopSurface=Enum.SurfaceType.Smooth;p.BottomSurface=Enum.SurfaceType.Smooth
    p.Parent=arena;return p
end
local floor=part("BrokenMoonFloor",Vector3.new(260,10,260),CFrame.new(0,-7,0),Color3.fromRGB(35,31,43),Enum.Material.Slate)
floor.Shape=Enum.PartType.Cylinder
for i=1,24 do
    local angle=i*math.pi/12
    local radius=112
    local p=part("RuinedObelisk",Vector3.new(4,math.random(20,42),4),CFrame.new(math.cos(angle)*radius,math.random(10,19),math.sin(angle)*radius),Color3.fromRGB(63,39,56),Enum.Material.Rock)
    local rune=part("CrimsonRune",Vector3.new(0.35,4,0.35),p.CFrame*CFrame.new(0,0,2.2),Color3.fromRGB(191,45,78),Enum.Material.Neon)
    rune.CanCollide=false
end
local central=part("OathStone",Vector3.new(36,4,36),CFrame.new(0,0,0),Color3.fromRGB(59,39,55),Enum.Material.Basalt)
central.Shape=Enum.PartType.Cylinder
local circle=part("BloodOathCircle",Vector3.new(0.5,64,64),CFrame.new(0,2.3,0)*CFrame.Angles(0,0,math.rad(90)),Color3.fromRGB(179,34,70),Enum.Material.Neon)
circle.Shape=Enum.PartType.Cylinder;circle.Transparency=0.55;circle.CanCollide=false
local spawn=part("PlayerArrival",Vector3.new(12,1,12),CFrame.new(0,3,-84),Color3.fromRGB(110,179,219),Enum.Material.Neon)
spawn.Transparency=1;spawn.CanCollide=false
local returnStone=part("ReturnStone",Vector3.new(11,2,11),CFrame.new(0,3,92),Color3.fromRGB(120,184,220),Enum.Material.Neon)
local exitPrompt=Instance.new("ProximityPrompt");exitPrompt.ActionText="Voltar ao mundo";exitPrompt.ObjectText="Portal de Retorno"
exitPrompt.HoldDuration=1.5;exitPrompt.MaxActivationDistance=14;exitPrompt.Parent=returnStone
exitPrompt.Triggered:Connect(function(p)
    if p~=player then return end
    local ok,err=pcall(function() TeleportService:TeleportAsync(game.PlaceId,{p}) end)
    if not ok then warn("[ECLIPSE] Blood Moon return failed: "..tostring(err)) end
end)
local desc=Instance.new("HumanoidDescription")
desc.HeadColor=Color3.fromRGB(174,158,165);desc.TorsoColor=Color3.fromRGB(65,39,58)
desc.LeftArmColor=Color3.fromRGB(65,39,58);desc.RightArmColor=Color3.fromRGB(65,39,58)
desc.LeftLegColor=Color3.fromRGB(35,30,43);desc.RightLegColor=Color3.fromRGB(35,30,43)
desc.BodyTypeScale=0.45;desc.ProportionScale=0.35
local ok,boss=pcall(function() return Players:CreateHumanoidModelFromDescriptionAsync(desc,Enum.HumanoidRigType.R15) end)
if not ok or not boss or not boss:IsA("Model") then warn("[ECLIPSE] Could not build Blood Moon boss.");return end
boss.Name="Kael • O Último Juramento";boss.Parent=arena;CollectionService:AddTag(boss,"EclipseVFX");boss:PivotTo(CFrame.new(0,6,5)+ARENA_OFFSET)
boss:SetAttribute("MonsterId","RuinKnight");boss:SetAttribute("MaxHealth",1850000)
boss:SetAttribute("Damage",950);boss:SetAttribute("Speed",19);boss:SetAttribute("XPReward",75000)
boss:SetAttribute("AttackDelay",1.35);boss:SetAttribute("EclipseBloodMoonBoss",true);boss:SetAttribute("EclipseBossMaterial","BloodOathShard")
local humanoid=boss:FindFirstChildOfClass("Humanoid")
local root=boss:FindFirstChild("HumanoidRootPart") :: BasePart?
local head=boss:FindFirstChild("Head") :: BasePart?
if not humanoid or not root or not head then boss:Destroy();return end
humanoid.DisplayName="KAEL • O ÚLTIMO JURAMENTO"
humanoid.MaxHealth=1850000;humanoid.Health=humanoid.MaxHealth
for _,descendant in ipairs(boss:GetDescendants()) do
    if descendant:IsA("BasePart") then descendant.Color=Color3.fromRGB(71,44,62);descendant.Material=Enum.Material.Slate end
end
local function makeBossPart(name:string,size:Vector3,cf:CFrame,color:Color3,material:Enum.Material)
    local p=Instance.new("Part");p.Name=name;p.Size=size;p.CFrame=cf;p.Color=color;p.Material=material
    p.Anchored=false;p.CanCollide=false;p.CanTouch=false;p.Massless=true;p.Parent=boss;return p
end
local armor=makeBossPart("SpectralChestplate",Vector3.new(3.1,3.5,1.0),root.CFrame*CFrame.new(0,0.2,-0.9),Color3.fromRGB(79,45,66),Enum.Material.Metal)
local mantle=makeBossPart("OathMantle",Vector3.new(4.2,3.5,0.25),root.CFrame*CFrame.new(0,-0.25,1.0),Color3.fromRGB(38,30,45),Enum.Material.Fabric)
local function weld(a:BasePart,b:BasePart)
    local w=Instance.new("WeldConstraint");w.Part0=a;w.Part1=b;w.Parent=b
end
weld(root,armor);weld(root,mantle)
for side=-1,1,2 do
    local eye=makeBossPart("SoulEye",Vector3.new(0.16,0.16,0.12),head.CFrame*CFrame.new(side*0.24,0.05,-0.52),Color3.fromRGB(255,72,93),Enum.Material.Neon)
    weld(head,eye)
end
local blade=makeBossPart("OathBlade",Vector3.new(0.28,6.8,0.35),root.CFrame*CFrame.new(1.9,-0.2,-0.2)*CFrame.Angles(0,0,math.rad(16)),Color3.fromRGB(160,49,78),Enum.Material.Neon)
weld(root,blade)
local aura=Instance.new("PointLight");aura.Name="KaelSoulLight";aura.Color=Color3.fromRGB(255,65,93);aura.Range=30;aura.Brightness=2.4;aura.Parent=head
local fire=Instance.new("Fire");fire.Name="OathFlame";fire.Color=Color3.fromRGB(191,47,82);fire.SecondaryColor=Color3.fromRGB(91,142,186)
fire.Size=7;fire.Heat=4;fire.Parent=root
local label=Instance.new("BillboardGui");label.Size=UDim2.fromOffset(360,62);label.StudsOffset=Vector3.new(0,4.5,0);label.AlwaysOnTop=true;label.Parent=head
local labelText=Instance.new("TextLabel");labelText.Size=UDim2.fromScale(1,1);labelText.BackgroundTransparency=1
labelText.Text="KAEL • O ÚLTIMO JURAMENTO\nGUARDIÃO LV. 1800"
labelText.TextColor3=Color3.fromRGB(255,132,157);labelText.TextStrokeTransparency=0.18
labelText.Font=Enum.Font.GothamBlack;labelText.TextSize=14;labelText.Parent=label
CollectionService:AddTag(boss,"EclipseMonster");CollectionService:AddTag(boss,"EclipseBoss")
CollectionService:AddTag(boss,"EclipseBloodMoonBoss")
local phase=1
humanoid.HealthChanged:Connect(function(health)
    if health<=humanoid.MaxHealth*0.35 and phase<3 then
        phase=3;boss:SetAttribute("BossPhase",3);boss:SetAttribute("Damage",1550);boss:SetAttribute("Speed",28)
        humanoid.WalkSpeed=28;labelText.Text="KAEL • A PROMESSA DESFEITA\nFASE III"
        aura.Brightness=4;aura.Range=50;fire.Size=13;fire.Heat=10
        notice:FireClient(player,"Kael: “Eu ouvi você, Mira... eu tentei voltar...”")
    elseif health<=humanoid.MaxHealth*0.7 and phase<2 then
        phase=2;boss:SetAttribute("BossPhase",2);boss:SetAttribute("Damage",1200);boss:SetAttribute("Speed",23)
        humanoid.WalkSpeed=23;labelText.Text="KAEL • O JURAMENTO PARTIDO\nFASE II"
        aura.Brightness=3;aura.Range=40;fire.Size=10
        notice:FireClient(player,"Kael: “A vila caiu. Eu fiquei. Não posso deixar a maldição sair daqui.”")
    end
end)
local function bossAreaAttack()
    local telegraph=part("OathTelegraph",Vector3.new(0.35,42,42),(CFrame.new(root.Position-Vector3.new(0,2,0))-ARENA_OFFSET)*CFrame.Angles(0,0,math.rad(90)),Color3.fromRGB(235,54,91),Enum.Material.Neon)
    telegraph.Shape=Enum.PartType.Cylinder;telegraph.Transparency=0.72;telegraph.CanCollide=false
    task.wait(2.1)
    if boss.Parent and humanoid.Health>0 then
        local center=root.Position
        for _,p in ipairs(Players:GetPlayers()) do
            local char=p.Character;local pr=char and char:FindFirstChild("HumanoidRootPart") :: BasePart?
            local ph=char and char:FindFirstChildOfClass("Humanoid")
            if pr and ph and (pr.Position-center).Magnitude<24 then
                local damage=phase==3 and 520 or phase==2 and 380 or 250
                local parryUntil=char:GetAttribute("EclipseParryUntil") or 0
                local towardBoss=center-pr.Position
                local parried=parryUntil>os.clock() and towardBoss.Magnitude>0 and pr.CFrame.LookVector:Dot(towardBoss.Unit)>0.05
                if parried then
                    char:SetAttribute("EclipseParryUntil",0)
                    humanoid:TakeDamage(damage*1.35);boss:SetAttribute("LastDamagerUserId",p.UserId);boss:SetAttribute("EclipseStunnedUntil",os.clock()+1.25)
                    local classCombat=game:GetService("ReplicatedStorage"):FindFirstChild("EclipseClassCombat")
                    local classFeedback=classCombat and classCombat:FindFirstChild("Feedback")
                    if classFeedback and classFeedback:IsA("RemoteEvent") then classFeedback:FireClient(p,"ParrySuccess") end
                else
                    if char:GetAttribute("EclipseBlocking")==true then damage*=char:GetAttribute("EclipseShieldRaised")==true and 0.12 or 0.32 end
                    damage*=math.clamp(p:GetAttribute("EclipseClassDefenseMultiplier") or 1,0.35,1.5)
                    damage*=1-math.clamp((char:GetAttribute("EclipseDefense") or 0)/85,0,0.48)
                    ph:TakeDamage(damage)
                end
            end
        end
    end
    telegraph:Destroy()
end
task.spawn(function()
    local nextAttack=os.clock()+10
    while boss.Parent and humanoid.Health>0 do
        task.wait(0.35)
        if os.clock()>=nextAttack and (boss:GetAttribute("EclipseStunnedUntil") or 0)<=os.clock() then
            nextAttack=os.clock()+(phase==3 and 7 or 10)
            task.spawn(bossAreaAttack)
        end
    end
end)
humanoid.Died:Connect(function()
    local id=boss:GetAttribute("LastDamagerUserId")
    local killer=typeof(id)=="number" and Players:GetPlayerByUserId(id)
    if killer then
        local inventory=_G.EclipseProfileService
        if inventory then inventory.AddXP(killer,75000);inventory.AddGold(killer,45000);inventory.AddItem(killer,"VoidEssence",8) end
        notice:FireClient(killer,"Kael caiu de joelhos. Entre as cinzas, resta apenas o medalhão de Mira. Você libertou duas almas.")
        notice:FireAllClients(killer.Name.." libertou Kael, o Guardião da Lua Sangrenta.")
        local prize=Instance.new("Part");prize.Name="KaelMemoryRelic";prize.Size=Vector3.new(2,2,2)
        prize.Position=root.Position+Vector3.new(0,3,0);prize.Anchored=true;prize.CanCollide=false
        prize.Shape=Enum.PartType.Ball;prize.Material=Enum.Material.Neon;prize.Color=Color3.fromRGB(172,204,235);prize.Parent=arena
        local prompt=Instance.new("ProximityPrompt");prompt.ActionText="Guardar lembrança";prompt.ObjectText="Medalhão de Mira"
        prompt.MaxActivationDistance=12;prompt.Parent=prize
        prompt.Triggered:Connect(function(p)
            if p~=killer then return end
            local inventory=_G.EclipseProfileService
            if inventory then inventory.AddItem(p,"LastPromiseRelic",1) end
            prize:Destroy()
            notice:FireClient(p,"Você guardou o último elo entre Mira e Kael. A história deles não será esquecida.")
        end)
    end
end)
task.delay(2,function()
    if player and player.Parent then player:PivotTo(CFrame.new(0,8,-84)+ARENA_OFFSET) end
    notice:FireClient(player,"Mira: “Meu irmão Kael... ele era a pessoa mais gentil desta vila. Quando a praga tomou nossas casas, ele me levou até a ponte e voltou para salvar os outros. Eu o vi desaparecer na luz vermelha da lua.”")
    task.wait(8)
    notice:FireClient(player,"Mira: “Por anos, ouvi a espada dele ecoar nessa arena. Ele continua lutando, não por ódio... mas porque acredita que ainda está protegendo a todos.”")
    task.wait(8)
    notice:FireClient(player,"Derrote Kael, encerre o juramento e liberte a alma dele. Nível recomendado: 1800.")
end)
arena:SetAttribute("ArenaReady",true)
print("[ECLIPSE] Private Blood Moon story arena for Kael initialized.")
