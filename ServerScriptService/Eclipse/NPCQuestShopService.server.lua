--!strict
-- ECLIPSE | NPC interactions, main quest chain, secret merchant and gold shops.
local Players=game:GetService("Players")
local ReplicatedStorage=game:GetService("ReplicatedStorage")
local Workspace=game:GetService("Workspace")
local Catalog=require(ReplicatedStorage:WaitForChild("Shared"):WaitForChild("EclipseCatalog"))
local generatedWorld=Workspace:WaitForChild("EclipseGeneratedWorld",120)
if not generatedWorld then
    warn("[ECLIPSE] NPC service aborted: generated world folder was not created.")
    return
end
local waitStarted=os.clock()
while generatedWorld.Parent and generatedWorld:GetAttribute("WorldReady")~=true and os.clock()-waitStarted<120 do
    task.wait(0.2)
end
if generatedWorld:GetAttribute("WorldReady")~=true then
    warn("[ECLIPSE] NPC service aborted: world generation did not finish.")
    return
end
local folder=ReplicatedStorage:FindFirstChild("EclipseAdventure") or Instance.new("Folder")
folder.Name="EclipseAdventure";folder.Parent=ReplicatedStorage
local function remote(name:string,className:string)
    local r=folder:FindFirstChild(name) or Instance.new(className);r.Name=name;r.Parent=folder;return r
end
local ShopOpen=remote("ShopOpen","RemoteEvent") :: RemoteEvent
local ShopBuy=remote("ShopBuy","RemoteEvent") :: RemoteEvent
local QuestNotice=remote("QuestNotice","RemoteEvent") :: RemoteEvent
local NPCFolder=Workspace:FindFirstChild("EclipseNPCs") or Instance.new("Folder")
NPCFolder.Name="EclipseNPCs";NPCFolder.Parent=Workspace

local questOrder={"Tutorial_01","Tutorial_02","Main_01","Main_02","Main_03"}
local shopForNPC={ScholarIven="General",CaptainMira="Blacksmith",SecretMerchant="Secret",PotionVendor="Potions"}
local npcForShop={General="ScholarIven",Blacksmith="CaptainMira",Secret="SecretMerchant",Potions="PotionVendor"}
local function groundPosition(position:Vector3)
    local hit=Workspace:Raycast(position+Vector3.new(0,90,0),Vector3.new(0,-240,0))
    return hit and hit.Position or position
end
local function createNPC(id:string,definition:any)
    local description=Instance.new("HumanoidDescription")
    description.HeadColor=Color3.fromRGB(204,174,151)
    description.TorsoColor=definition.Color
    description.LeftArmColor=definition.Color:Lerp(Color3.fromRGB(26,24,35),0.24)
    description.RightArmColor=description.LeftArmColor
    description.LeftLegColor=Color3.fromRGB(43,40,51)
    description.RightLegColor=description.LeftLegColor
    description.HeightScale=id=="SecretMerchant" and 1.08 or 1
    description.WidthScale=1
    description.DepthScale=1
    description.HeadScale=1
    local ok,created=pcall(function()
        return Players:CreateHumanoidModelFromDescriptionAsync(description,Enum.HumanoidRigType.R15)
    end)
    if not ok or not created or not created:IsA("Model") then
        warn("[ECLIPSE] Could not create R15 NPC "..id..": "..tostring(created))
        return nil
    end

    local model=created
    model.Name=id
    model.Parent=NPCFolder
    local root=model:FindFirstChild("HumanoidRootPart") :: BasePart?
    local head=model:FindFirstChild("Head") :: BasePart?
    local torso=model:FindFirstChild("UpperTorso") :: BasePart?
    local humanoid=model:FindFirstChildOfClass("Humanoid")
    if not root or not head or not torso or not humanoid then model:Destroy();return nil end
    model.PrimaryPart=root
    local ground=groundPosition(definition.Position)
    model:PivotTo(CFrame.new(ground+Vector3.new(0,3,0)))
    humanoid.DisplayDistanceType=Enum.HumanoidDisplayDistanceType.None
    humanoid.WalkSpeed=0
    humanoid.JumpPower=0
    humanoid.AutoRotate=false
    for _,part in ipairs(model:GetDescendants()) do
        if part:IsA("BasePart") then
            part.Anchored=true
            part.CanCollide=false
            part.CanTouch=false
        elseif part:IsA("Script") or part:IsA("LocalScript") then
            part.Disabled=true
        end
    end

    local function ornament(name:string,size:Vector3,offset:CFrame,color:Color3,material:Enum.Material,shape:Enum.PartType?)
        local part=Instance.new("Part")
        part.Name=name;part.Size=size;part.CFrame=torso.CFrame*offset;part.Color=color;part.Material=material
        part.Anchored=true;part.CanCollide=false;part.CanTouch=false;part.CastShadow=true
        if shape then part.Shape=shape end
        part.Parent=model
        return part
    end
    -- A layered mantle, collar and role-specific silhouette distinguish the four residents.
    ornament("TravelMantle",Vector3.new(2.25,2.65,0.22),CFrame.new(0,-0.04,0.63),Color3.fromRGB(35,30,46),Enum.Material.Fabric)
    ornament("ShoulderCollar",Vector3.new(2.15,0.35,1.25),CFrame.new(0,0.78,0.03),definition.Color:Lerp(Color3.new(0,0,0),0.26),Enum.Material.Fabric)
    if id=="ElderRowan" then
        ornament("RowanHood",Vector3.new(1.75,0.65,1.55),CFrame.new(0,2.05,0),Color3.fromRGB(54,72,59),Enum.Material.Fabric,Enum.PartType.Ball)
        ornament("MentorStaff",Vector3.new(0.18,4.3,0.18),CFrame.new(-1.55,0.25,0),Color3.fromRGB(91,66,48),Enum.Material.Wood)
        ornament("StaffCrystal",Vector3.new(0.38,0.48,0.38),CFrame.new(-1.55,2.55,0),Color3.fromRGB(137,103,205),Enum.Material.Neon,Enum.PartType.Ball)
    elseif id=="CaptainMira" then
        ornament("CaptainShoulder",Vector3.new(0.9,0.55,0.9),CFrame.new(-0.92,0.75,0),Color3.fromRGB(143,91,94),Enum.Material.Metal,Enum.PartType.Ball)
        ornament("CaptainShoulderR",Vector3.new(0.9,0.55,0.9),CFrame.new(0.92,0.75,0),Color3.fromRGB(143,91,94),Enum.Material.Metal,Enum.PartType.Ball)
        ornament("CaptainCrest",Vector3.new(0.36,0.8,0.22),CFrame.new(0,1.42,0),Color3.fromRGB(205,160,83),Enum.Material.Metal)
    elseif id=="ScholarIven" then
        ornament("ScholarMantle",Vector3.new(2.5,2.2,0.3),CFrame.new(0,0.05,0.77),Color3.fromRGB(43,53,82),Enum.Material.Fabric)
        ornament("ScholarSigil",Vector3.new(0.4,0.52,0.14),CFrame.new(0,0.15,-0.72),Color3.fromRGB(127,169,255),Enum.Material.Neon,Enum.PartType.Ball)
        ornament("ScholarBook",Vector3.new(0.5,0.72,0.2),CFrame.new(1.05,-0.5,-0.55)*CFrame.Angles(0,0,math.rad(12)),Color3.fromRGB(76,48,88),Enum.Material.Fabric)
    else
        ornament("MerchantMask",Vector3.new(1.32,1.35,0.2),CFrame.new(0,2.05,-0.72),Color3.fromRGB(29,22,39),Enum.Material.Slate)
        ornament("MerchantEye",Vector3.new(0.76,0.1,0.08),CFrame.new(0,2.08,-0.84),Color3.fromRGB(175,93,255),Enum.Material.Neon)
        ornament("MerchantHood",Vector3.new(1.95,2.0,1.45),CFrame.new(0,2.55,0.12),Color3.fromRGB(38,29,54),Enum.Material.Fabric,Enum.PartType.Ball)
    end

    local prompt=Instance.new("ProximityPrompt")
    prompt.Name="Interact";prompt.ActionText=shopForNPC[id] and "Conversar / Comprar" or "Conversar"
    prompt.ObjectText=definition.Name;prompt.KeyboardKeyCode=Enum.KeyCode.E
    prompt.HoldDuration=0;prompt.MaxActivationDistance=13;prompt.RequiresLineOfSight=false;prompt.Parent=head
    local tag=Instance.new("BillboardGui");tag.Size=UDim2.fromOffset(220,48);tag.StudsOffset=Vector3.new(0,3.2,0)
    tag.AlwaysOnTop=true;tag.Parent=head
    local text=Instance.new("TextLabel");text.Size=UDim2.fromScale(1,1);text.BackgroundTransparency=1
    text.Text=definition.Name;text.TextColor3=Color3.fromRGB(248,230,199)
    text.TextStrokeTransparency=0.35;text.Font=Enum.Font.GothamBold;text.TextSize=14;text.Parent=tag

    prompt.Triggered:Connect(function(player)
        if id=="SecretMerchant" and player:GetAttribute("EclipseSecretMerchantUnlocked")~=true and (player:GetAttribute("EclipseLevel") or 1)<12 then
            QuestNotice:FireClient(player,"O mercador observa você em silêncio. Ainda não confia em sua jornada.")
            return
        end
        local adventure=_G.EclipseAdventureService
        local data=adventure and adventure.GetData(player)
        if id=="ElderRowan" or id=="CaptainMira" or id=="ScholarIven" then
            local started=false
            if data and not data.ActiveQuest then
                for _,questId in ipairs(questOrder) do
                    local q=Catalog.Quests[questId]
                    if q and q.NPC==id and not data.CompletedQuests[questId] then
                        started=adventure.StartQuest(player,questId)
                        if started then
                            QuestNotice:FireClient(player,"NOVA MISSÃO: "..q.Title.." — "..q.Description)
                            if q.Type=="Talk" then adventure.AdvanceQuest(player,"Talk",id,1) end
                        end
                        break
                    end
                end
            elseif data and data.ActiveQuest then
                local q=Catalog.Quests[data.ActiveQuest]
                if q and q.Type=="Talk" and q.Target==id then adventure.AdvanceQuest(player,"Talk",id,1)
                else QuestNotice:FireClient(player,"Missão ativa: "..(q and q.Title or "continue sua jornada")) end
            end
            if not started and id=="ElderRowan" then QuestNotice:FireClient(player,"O Vale está em perigo. Prepare sua lâmina e ajude Greywatch.") end
        end
        local shopId=shopForNPC[id]
        if shopId then ShopOpen:FireClient(player,shopId,Catalog.Shops[shopId]) end
    end)
    return model
end
for id,definition in pairs(Catalog.NPCs) do createNPC(id,definition) end

ShopBuy.OnServerEvent:Connect(function(player,shopId,itemId)
    if typeof(shopId)~="string" or typeof(itemId)~="string" then return end
    local character=player.Character
    local playerRoot=character and character:FindFirstChild("HumanoidRootPart") :: BasePart?
    local npcId=npcForShop[shopId]
    local npc=NPCFolder:FindFirstChild(npcId or "")
    local npcRoot=npc and npc:FindFirstChild("HumanoidRootPart") :: BasePart?
    if not playerRoot or not npcRoot or (playerRoot.Position-npcRoot.Position).Magnitude>18 then return end
    local shop=Catalog.Shops[shopId]
    local price=shop and shop.Items[itemId]
    if typeof(price)~="number" or price<0 then return end
    if shopId=="Secret" and player:GetAttribute("EclipseSecretMerchantUnlocked")~=true and (player:GetAttribute("EclipseLevel") or 1)<12 then return end
    local profileService=_G.EclipseProfileService
    local adventure=_G.EclipseAdventureService
    if not profileService or not adventure then return end
    local profile=profileService.GetProfile(player)
    if not profile or profile.Gold<price then QuestNotice:FireClient(player,"Ouro insuficiente.");return end
    local success=false
    if Catalog.Armors[itemId] then
        success=profileService.SpendGold(player,price) and adventure.OwnArmor(player,itemId)
        if success then QuestNotice:FireClient(player,"Armadura adquirida: "..Catalog.Armors[itemId].Name) end
    elseif Catalog.Mounts[itemId] then
        success=profileService.SpendGold(player,price) and adventure.OwnMount(player,itemId)
    elseif Catalog.Gliders[itemId] then
        success=profileService.SpendGold(player,price) and adventure.OwnGlider(player,itemId)
    else
        local item=Catalog.Items[itemId] and itemId or (Catalog.Weapons[itemId] and itemId)
        if item then success=profileService.SpendGold(player,price) and profileService.AddItem(player,item,1) end
    end
    if success then QuestNotice:FireClient(player,"Compra realizada com sucesso.")
    else QuestNotice:FireClient(player,"Não foi possível concluir a compra.") end
end)

print("[ECLIPSE] Greywatch NPCs, quests and merchants are active.")
