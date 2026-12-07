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
local shopForNPC={ScholarIven="General",CaptainMira="Blacksmith",SecretMerchant="Secret"}
local npcForShop={General="ScholarIven",Blacksmith="CaptainMira",Secret="SecretMerchant"}
local function groundPosition(position:Vector3)
    local hit=Workspace:Raycast(position+Vector3.new(0,90,0),Vector3.new(0,-240,0))
    return hit and hit.Position or position
end
local function createNPC(id:string,definition:any)
    local model=Instance.new("Model");model.Name=id;model.Parent=NPCFolder
    local base=Instance.new("Part");base.Name="HumanoidRootPart";base.Size=Vector3.new(2,2,1)
    base.Position=groundPosition(definition.Position)+Vector3.new(0,3,0)
    base.Anchored=true;base.CanCollide=false;base.Transparency=1;base.Parent=model
    model.PrimaryPart=base
    local torso=Instance.new("Part");torso.Name="Body";torso.Size=Vector3.new(2.2,3.1,1.2)
    torso.Position=base.Position+Vector3.new(0,1.5,0);torso.Color=definition.Color;torso.Material=Enum.Material.Fabric
    torso.Anchored=true;torso.Parent=model
    local head=Instance.new("Part");head.Name="Head";head.Shape=Enum.PartType.Ball;head.Size=Vector3.new(1.45,1.45,1.45)
    head.Position=torso.Position+Vector3.new(0,2.15,0);head.Color=Color3.fromRGB(205,174,148)
    head.Anchored=true;head.Parent=model
    local cape=Instance.new("Part");cape.Name="Mantle";cape.Size=Vector3.new(2.4,2.8,0.25)
    cape.Position=torso.Position+Vector3.new(0,-0.05,0.7);cape.Color=Color3.fromRGB(35,30,46)
    cape.Material=Enum.Material.Fabric;cape.Anchored=true;cape.Parent=model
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
