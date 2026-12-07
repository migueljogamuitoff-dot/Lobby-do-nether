--!strict
-- ECLIPSE | Mount growth and care HUD, mobile-first.
local Players=game:GetService("Players")
local ReplicatedStorage=game:GetService("ReplicatedStorage")
local CollectionService=game:GetService("CollectionService")
local player=Players.LocalPlayer
local mountAction=ReplicatedStorage:WaitForChild("EclipseAdventure"):WaitForChild("MountAction") :: RemoteEvent
local gui=Instance.new("ScreenGui");gui.Name="EclipseMountCareHUD";gui.ResetOnSpawn=false;gui.DisplayOrder=36;gui.Parent=player:WaitForChild("PlayerGui")
local panel=Instance.new("Frame");panel.Size=UDim2.fromOffset(210,112);panel.Position=UDim2.new(0,12,1,-250)
panel.BackgroundColor3=Color3.fromRGB(22,19,33);panel.Visible=false;panel.Parent=gui
local corner=Instance.new("UICorner");corner.CornerRadius=UDim.new(0,12);corner.Parent=panel
local info=Instance.new("TextLabel");info.Size=UDim2.new(1,-12,0,42);info.Position=UDim2.fromOffset(6,5)
info.BackgroundTransparency=1;info.Text="MONTARIA";info.TextColor3=Color3.fromRGB(255,220,173)
info.Font=Enum.Font.GothamBlack;info.TextSize=11;info.TextWrapped=true;info.Parent=panel
local foods=Instance.new("Frame");foods.Size=UDim2.new(1,-12,0,52);foods.Position=UDim2.fromOffset(6,52)
foods.BackgroundTransparency=1;foods.Parent=panel
local layout=Instance.new("UIListLayout");layout.FillDirection=Enum.FillDirection.Horizontal;layout.Padding=UDim.new(0,4);layout.Parent=foods
local function feedButton(title:string,item:string)
    local b=Instance.new("TextButton");b.Size=UDim2.new(1/3,-3,1,0)
    b.BackgroundColor3=Color3.fromRGB(77,53,96);b.Text=title;b.TextColor3=Color3.new(1,1,1)
    b.TextSize=10;b.Font=Enum.Font.GothamBold;b.Parent=foods
    local c=Instance.new("UICorner");c.CornerRadius=UDim.new(0,8);c.Parent=b
    b.Activated:Connect(function() mountAction:FireServer("FeedMount",item) end)
end
feedButton("CENOURA","Carrot")
feedButton("CARNE","RawMeat")
feedButton("PEIXE","RiverFish")
local tracked:Model?
local function watch(model:Instance)
    if not model:IsA("Model") or not CollectionService:HasTag(model,"EclipseMount") then return end
    if model:GetAttribute("OwnerUserId")~=player.UserId then return end
    tracked=model
    panel.Visible=true
    local function update()
        if not tracked or not tracked.Parent then panel.Visible=false;return end
        local stage=tracked:GetAttribute("MountGrowthStage") or "Baby"
        local progress=tracked:GetAttribute("MountGrowthPercent") or 0
        local rarity=tracked:GetAttribute("MountGrowthRarity") or "Common"
        info.Text=tracked.Name.." • "..stage.."\nCrescimento "..progress.."% • "..rarity
    end
    model:GetAttributeChangedSignal("MountGrowthStage"):Connect(update)
    model:GetAttributeChangedSignal("MountGrowthPercent"):Connect(update)
    update()
    model.AncestryChanged:Connect(function(_,parent)
        if not parent and tracked==model then tracked=nil;panel.Visible=false end
    end)
end
for _,model in ipairs(CollectionService:GetTagged("EclipseMount")) do watch(model) end
CollectionService:GetInstanceAddedSignal("EclipseMount"):Connect(watch)
