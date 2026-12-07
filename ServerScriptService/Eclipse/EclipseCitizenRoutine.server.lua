--!strict
-- ECLIPSE | Citizen life simulation: work shifts, meals, tavern social time, sleep and caravans.
local Players=game:GetService("Players")
local ReplicatedStorage=game:GetService("ReplicatedStorage")
local Workspace=game:GetService("Workspace")
local PathfindingService=game:GetService("PathfindingService")
local Lighting=game:GetService("Lighting")
local CollectionService=game:GetService("CollectionService")
local Catalog=require(ReplicatedStorage:WaitForChild("Shared"):WaitForChild("EclipseDynastyCatalog"))
local civilizations=Workspace:WaitForChild("EclipseCivilizations",120)
if not civilizations then warn("[ECLIPSE] Citizen routine: civilization map unavailable.");return end
local generatedWorld=Workspace:WaitForChild("EclipseGeneratedWorld",120)
if not generatedWorld then warn("[ECLIPSE] Citizen routine: generated world unavailable.");return end
local waitStarted=os.clock()
while generatedWorld.Parent and generatedWorld:GetAttribute("CivilizationsReady")~=true and os.clock()-waitStarted<120 do task.wait(0.2) end
if generatedWorld:GetAttribute("CivilizationsReady")~=true then warn("[ECLIPSE] Citizen routine: capital markers were not completed.");return end
local markers=civilizations:WaitForChild("RoutineMarkers")
local folder=Workspace:FindFirstChild("EclipseCitizens") or Instance.new("Folder")
folder.Name="EclipseCitizens";folder.Parent=Workspace
local social=ReplicatedStorage:FindFirstChild("EclipseSocial") or Instance.new("Folder")
social.Name="EclipseSocial";social.Parent=ReplicatedStorage
local dialogue=social:FindFirstChild("CitizenDialogue") or Instance.new("RemoteEvent")
dialogue.Name="CitizenDialogue";dialogue.Parent=social
local names={"Alden","Mira","Tomas","Elira","Bram","Nessa","Corin","Lyra","Oren","Sella","Darin","Veya","Rurik","Iris","Kael","Maren"}
local jobs={"Ferreiro","Agricultor","Mercador","Guarda","Padeiro"}
local palette={
    {Head=Color3.fromRGB(205,167,136),Cloth=Color3.fromRGB(75,86,103)},
    {Head=Color3.fromRGB(149,108,88),Cloth=Color3.fromRGB(77,99,77)},
    {Head=Color3.fromRGB(227,189,151),Cloth=Color3.fromRGB(97,66,103)},
    {Head=Color3.fromRGB(178,139,111),Cloth=Color3.fromRGB(118,73,67)},
}
local function markersFor(realm:string,kind:string)
    local found={}
    for _,marker in ipairs(markers:GetChildren()) do
        if marker:IsA("BasePart") and marker:GetAttribute("Kingdom")==realm and marker:GetAttribute("Routine")==kind then
            table.insert(found,marker)
        end
    end
    return found
end
local function pickMarker(realm:string,kind:string,index:number?)
    local found=markersFor(realm,kind)
    if #found==0 then return nil end
    local chosen=((index or math.random(1,#found))-1)%#found+1
    return found[chosen]
end
local function goTo(model:Model,humanoid:Humanoid,root:BasePart,destination:BasePart)
    if not destination.Parent or not model.Parent then return end
    local path=PathfindingService:CreatePath({AgentRadius=2,AgentHeight=5,AgentCanJump=true,WaypointSpacing=8})
    local success=pcall(function() path:ComputeAsync(root.Position,destination.Position) end)
    if success and path.Status==Enum.PathStatus.Success then
        for _,waypoint in ipairs(path:GetWaypoints()) do
            if not model.Parent or humanoid.Health<=0 then return end
            if waypoint.Action==Enum.PathWaypointAction.Jump then humanoid.Jump=true end
            humanoid:MoveTo(waypoint.Position)
            local reached=humanoid.MoveToFinished:Wait()
            if not reached then break end
        end
    else
        humanoid:MoveTo(destination.Position)
    end
end
local function makeCitizen(realm:string,index:number,job:string,traveler:boolean?)
    local colors=palette[(index-1)%#palette+1]
    local description=Instance.new("HumanoidDescription")
    description.HeadColor=colors.Head;description.TorsoColor=colors.Cloth
    description.LeftArmColor=colors.Head;description.RightArmColor=colors.Head
    description.LeftLegColor=Color3.fromRGB(55,49,57);description.RightLegColor=Color3.fromRGB(55,49,57)
    description.HeightScale=0.93+((index%3)*0.035);description.WidthScale=0.95;description.DepthScale=0.95
    local ok,model=pcall(function() return Players:CreateHumanoidModelFromDescriptionAsync(description,Enum.HumanoidRigType.R15) end)
    if not ok or not model or not model:IsA("Model") then warn("[ECLIPSE] NPC rig creation failed: "..tostring(model));return nil end
    model.Name=names[(index-1)%#names+1].."_"..realm
    model.Parent=folder
    local root=model:FindFirstChild("HumanoidRootPart") :: BasePart?
    local head=model:FindFirstChild("Head") :: BasePart?
    local humanoid=model:FindFirstChildOfClass("Humanoid")
    local home=pickMarker(realm,"Home",index)
    if not root or not head or not humanoid or not home then model:Destroy();return nil end
    model:PivotTo(CFrame.new(home.Position+Vector3.new(0,3,0)))
    humanoid.DisplayName=names[(index-1)%#names+1]
    humanoid.DisplayDistanceType=Enum.HumanoidDisplayDistanceType.None
    humanoid.WalkSpeed=traveler and 12 or (9+(index%3));humanoid.JumpPower=35
    model:SetAttribute("EclipseCitizen",true);model:SetAttribute("EclipseKingdom",realm)
    model:SetAttribute("EclipseJob",job);model:SetAttribute("EclipseTraveler",traveler==true)
    CollectionService:AddTag(model,"EclipseCitizen")
    local tag=Instance.new("BillboardGui");tag.Name="CitizenName";tag.Size=UDim2.fromOffset(180,40)
    tag.StudsOffset=Vector3.new(0,3,0);tag.AlwaysOnTop=true;tag.MaxDistance=90;tag.Parent=head
    local label=Instance.new("TextLabel");label.Size=UDim2.fromScale(1,1);label.BackgroundTransparency=1
    label.Text=names[(index-1)%#names+1].." • "..job;label.TextColor3=Catalog.Kingdoms[realm].Color
    label.TextStrokeTransparency=0.4;label.Font=Enum.Font.GothamSemibold;label.TextSize=11;label.Parent=tag
    local prompt=Instance.new("ProximityPrompt");prompt.ActionText="Conversar";prompt.ObjectText=job
    prompt.HoldDuration=0.2;prompt.MaxActivationDistance=10;prompt.RequiresLineOfSight=false;prompt.Parent=head
    local lines={
        Ferreiro="A forja não pode parar. Minério bom vira lâmina que salva vidas.",
        Agricultor="O reino vive da colheita. Vou cuidar das plantações até o sol cair.",
        Mercador="As caravanas levam notícias e mercadorias de uma cidade para outra.",
        Guarda="As muralhas protegem a cidade, mas a estrada além delas é perigosa.",
        Padeiro="A fornada está pronta. Primeiro alimentamos o povo, depois voltamos ao trabalho.",
    }
    prompt.Triggered:Connect(function(player)
        dialogue:FireClient(player,humanoid.DisplayName,lines[job] or "Que os caminhos estejam seguros.",realm)
    end)
    if traveler then
        task.spawn(function()
            local realmIds={"Emberfall","Luminara","Noxvale","Sylvaris"}
            local current=table.find(realmIds,realm) or 1
            while model.Parent and humanoid.Health>0 do
                current=current%#realmIds+1
                local destination=pickMarker(realmIds[current],"Market")
                if destination then
                    model:SetAttribute("EclipseTravelDestination",realmIds[current])
                    goTo(model,humanoid,root,destination)
                    task.wait(math.random(35,60))
                end
            end
        end)
    else
        task.spawn(function()
            local lastDestination=""
            while model.Parent and humanoid.Health>0 do
                local hour=Lighting.ClockTime
                local kind,indexToUse
                if hour>=6 and hour<11.5 then
                    kind=job=="Mercador" and "Market" or job=="Guarda" and "Castle" or "Work"
                    indexToUse=index
                elseif hour>=11.5 and hour<13.1 then
                    kind="Tavern";indexToUse=1
                elseif hour>=13.1 and hour<18 then
                    kind=job=="Mercador" and "Market" or job=="Guarda" and "Castle" or "Work"
                    indexToUse=index
                elseif hour>=18 and hour<22.2 then
                    kind="Tavern";indexToUse=1
                else
                    kind="Home";indexToUse=index
                end
                local destination=pickMarker(realm,kind,indexToUse)
                if destination and (destination.Position-root.Position).Magnitude>8 then
                    lastDestination=kind
                    model:SetAttribute("EclipseRoutine",kind)
                    goTo(model,humanoid,root,destination)
                end
                task.wait(math.random(16,26))
            end
        end)
    end
    return model
end
for realm in pairs(Catalog.Kingdoms) do
    for index=1,5 do
        makeCitizen(realm,index,jobs[(index-1)%#jobs+1],false)
        task.wait(0.12)
    end
end
-- Travelling merchants are real citizens: they move between the four kingdom markets.
for index,realm in ipairs({"Emberfall","Luminara","Noxvale","Sylvaris"}) do
    makeCitizen(realm,20+index,"Mercador",true)
    task.wait(0.15)
end
print("[ECLIPSE] Civilian routines active: work, meals, tavern, sleep and travelling merchants.")
