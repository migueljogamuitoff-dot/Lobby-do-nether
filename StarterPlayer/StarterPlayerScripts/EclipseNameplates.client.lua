--!strict
-- ECLIPSE | Replicated overhead labels for clan, family, kingdom rank and creator-assigned staff tags.
local Players=game:GetService("Players")
local ReplicatedStorage=game:GetService("ReplicatedStorage")
local Dynasty=require(ReplicatedStorage:WaitForChild("Shared"):WaitForChild("EclipseDynastyCatalog"))
local function findName(category:string,id:string?)
    if not id then return nil end
    local groups=(Dynasty :: any)[category]
    if not groups then return nil end
    for _,tier in pairs(groups) do
        for _,entry in ipairs(tier) do if entry.Id==id then return entry.Name end end
    end
    return nil
end
local function apply(player:Player,character:Model)
    local head=character:WaitForChild("Head",10) :: BasePart?
    if not head then return end
    local old=head:FindFirstChild("EclipseNameplate");if old then old:Destroy() end
    local gui=Instance.new("BillboardGui");gui.Name="EclipseNameplate"
    gui.Size=UDim2.fromOffset(240,62);gui.StudsOffset=Vector3.new(0,3.2,0)
    gui.AlwaysOnTop=true;gui.MaxDistance=90;gui.Parent=head
    local top=Instance.new("TextLabel");top.Name="ClanAndRole";top.Size=UDim2.new(1,0,0,18)
    top.Position=UDim2.fromOffset(0,0);top.BackgroundTransparency=1
    top.TextColor3=Color3.fromRGB(221,197,255);top.TextStrokeTransparency=0.35
    top.Font=Enum.Font.GothamBold;top.TextSize=10;top.Parent=gui
    local name=Instance.new("TextLabel");name.Name="PlayerName";name.Size=UDim2.new(1,0,0,22)
    name.Position=UDim2.fromOffset(0,17);name.BackgroundTransparency=1
    name.TextColor3=Color3.fromRGB(250,245,255);name.TextStrokeTransparency=0.25
    name.Font=Enum.Font.GothamBlack;name.TextSize=14;name.Parent=gui
    local bottom=Instance.new("TextLabel");bottom.Name="FamilyAndKingdom";bottom.Size=UDim2.new(1,0,0,16)
    bottom.Position=UDim2.fromOffset(0,39);bottom.BackgroundTransparency=1
    bottom.TextColor3=Color3.fromRGB(205,198,220);bottom.TextStrokeTransparency=0.4
    bottom.Font=Enum.Font.GothamMedium;bottom.TextSize=9;bottom.Parent=gui
    local function update()
        if not player.Parent or not character.Parent then return end
        local clan=findName("Clans",player:GetAttribute("EclipseClanVariant"))
        local family=findName("Families",player:GetAttribute("EclipseFamily"))
        if player==Players.LocalPlayer and player:GetAttribute("EclipseOwner")==true then
            clan=Dynasty.OwnerOnly.Clan.Name
            family=Dynasty.OwnerOnly.Family.Name
        end
        local title=player:GetAttribute("EclipseTitle") or player:GetAttribute("EclipseAdminTag")
        local kingdomRole=player:GetAttribute("EclipseKingdomRole")
        local role=typeof(title)=="string" and title or (typeof(kingdomRole)=="string" and kingdomRole~="Cidadão" and kingdomRole or "")
        top.Text=(clan or "")..(clan and role~="" and "  •  " or "")..role
        name.Text=player.DisplayName
        bottom.Text=(family or "")..((family and kingdomRole and kingdomRole~="Sem reino") and "  •  " or "")..
            ((kingdomRole and kingdomRole~="Sem reino") and tostring(player:GetAttribute("EclipseKingdom") or "") or "")
        top.TextColor3=player:GetAttribute("EclipseOwner")==true and Color3.fromRGB(255,220,123) or Color3.fromRGB(221,197,255)
        name.TextColor3=player:GetAttribute("EclipseOwner")==true and Color3.fromRGB(255,245,210) or Color3.fromRGB(250,245,255)
    end
    for _,attribute in ipairs({"EclipseClanVariant","EclipseFamily","EclipseTitle","EclipseAdminTag","EclipseKingdomRole","EclipseKingdom","EclipseOwner"}) do
        player:GetAttributeChangedSignal(attribute):Connect(update)
    end
    player:GetPropertyChangedSignal("DisplayName"):Connect(update)
    update()
end
local function hook(player:Player)
    player.CharacterAdded:Connect(function(character) task.wait(0.6);apply(player,character) end)
    if player.Character then task.spawn(apply,player,player.Character) end
end
for _,player in ipairs(Players:GetPlayers()) do hook(player) end
Players.PlayerAdded:Connect(hook)
