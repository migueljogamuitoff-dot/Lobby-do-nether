--!strict
-- ECLIPSE | Touch controls for mounts with wings.
local Players=game:GetService("Players")
local ReplicatedStorage=game:GetService("ReplicatedStorage")
local CollectionService=game:GetService("CollectionService")
local UserInputService=game:GetService("UserInputService")
local player=Players.LocalPlayer
local action=ReplicatedStorage:WaitForChild("EclipseAdventure"):WaitForChild("MountAction") :: RemoteEvent
local gui=Instance.new("ScreenGui");gui.Name="EclipseMountFlightControls";gui.ResetOnSpawn=false;gui.DisplayOrder=37;gui.Parent=player:WaitForChild("PlayerGui")
local function round(x:Instance)
    local c=Instance.new("UICorner");c.CornerRadius=UDim.new(0,11);c.Parent=x
end
local panel=Instance.new("Frame");panel.Size=UDim2.fromOffset(166,120);panel.Position=UDim2.new(1,-178,0.44,0)
panel.BackgroundColor3=Color3.fromRGB(21,19,32);panel.Visible=false;panel.Parent=gui;round(panel)
local wings=Instance.new("TextButton");wings.Size=UDim2.new(1,-12,0,38);wings.Position=UDim2.fromOffset(6,6)
wings.BackgroundColor3=Color3.fromRGB(80,54,111);wings.Text="ABRIR / FECHAR ASAS"
wings.TextColor3=Color3.new(1,1,1);wings.Font=Enum.Font.GothamBlack;wings.TextSize=10;wings.Parent=panel;round(wings)
local up=Instance.new("TextButton");up.Size=UDim2.new(0.47,0,0,54);up.Position=UDim2.new(0.04,0,0,54)
up.BackgroundColor3=Color3.fromRGB(61,87,125);up.Text="▲ SUBIR";up.TextColor3=Color3.new(1,1,1)
up.Font=Enum.Font.GothamBold;up.TextSize=10;up.Parent=panel;round(up)
local down=Instance.new("TextButton");down.Size=UDim2.new(0.47,0,0,54);down.Position=UDim2.new(0.5,0,0,54)
down.BackgroundColor3=Color3.fromRGB(61,87,125);down.Text="▼ DESCER";down.TextColor3=Color3.new(1,1,1)
down.Font=Enum.Font.GothamBold;down.TextSize=10;down.Parent=panel;round(down)
local activeModel:Model?
local function update(model:Model?)
    activeModel=model
    local visible=model~=nil and model:GetAttribute("EclipseFlyingMount")==true
    panel.Visible=visible
end
local function inspect(model:Instance)
    if model:IsA("Model") and CollectionService:HasTag(model,"EclipseMount") and model:GetAttribute("OwnerUserId")==player.UserId then
        update(model)
        model.AncestryChanged:Connect(function(_,parent) if not parent and activeModel==model then update(nil) end end)
    end
end
for _,item in ipairs(CollectionService:GetTagged("EclipseMount")) do inspect(item) end
CollectionService:GetInstanceAddedSignal("EclipseMount"):Connect(inspect)
wings.Activated:Connect(function() if activeModel then action:FireServer("MountWings") end end)
local function hold(button:TextButton,value:number)
    button.InputBegan:Connect(function(input)
        if input.UserInputType==Enum.UserInputType.Touch or input.UserInputType==Enum.UserInputType.MouseButton1 then
            if activeModel then action:FireServer("MountVertical",value) end
        end
    end)
    button.InputEnded:Connect(function(input)
        if input.UserInputType==Enum.UserInputType.Touch or input.UserInputType==Enum.UserInputType.MouseButton1 then
            action:FireServer("MountVertical",0)
        end
    end)
end
hold(up,1);hold(down,-1)
UserInputService.InputEnded:Connect(function(input)
    if input.KeyCode==Enum.KeyCode.Space or input.KeyCode==Enum.KeyCode.LeftControl then action:FireServer("MountVertical",0) end
end)
