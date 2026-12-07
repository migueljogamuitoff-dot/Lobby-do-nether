--!strict
-- ECLIPSE | Mobile and keyboard controls for wing flight.
local Players=game:GetService("Players")
local ReplicatedStorage=game:GetService("ReplicatedStorage")
local UserInputService=game:GetService("UserInputService")
local player=Players.LocalPlayer
local folder=ReplicatedStorage:WaitForChild("EclipseDynasty")
local action=folder:WaitForChild("FlightAction") :: RemoteEvent
local state=folder:WaitForChild("FlightState") :: RemoteEvent
local gui=Instance.new("ScreenGui");gui.Name="EclipseFlightControls";gui.ResetOnSpawn=false;gui.DisplayOrder=35;gui.Parent=player:WaitForChild("PlayerGui")
local function round(x:Instance,r:number)
    local corner=Instance.new("UICorner");corner.CornerRadius=UDim.new(0,r);corner.Parent=x
end
local toggle=Instance.new("TextButton");toggle.Size=UDim2.fromOffset(88,48);toggle.Position=UDim2.new(1,-102,0.58,0)
toggle.BackgroundColor3=Color3.fromRGB(70,52,104);toggle.Text="✦ VOAR";toggle.TextColor3=Color3.new(1,1,1)
toggle.Font=Enum.Font.GothamBlack;toggle.TextSize=14;toggle.Visible=false;toggle.Parent=gui;round(toggle,13)
local up=Instance.new("TextButton");up.Size=UDim2.fromOffset(54,46);up.Position=UDim2.new(1,-164,0.48,0)
up.BackgroundColor3=Color3.fromRGB(66,91,130);up.Text="▲";up.TextColor3=Color3.new(1,1,1);up.TextSize=19;up.Visible=false;up.Parent=gui;round(up,12)
local down=Instance.new("TextButton");down.Size=UDim2.fromOffset(54,46);down.Position=UDim2.new(1,-164,0.66,0)
down.BackgroundColor3=Color3.fromRGB(66,91,130);down.Text="▼";down.TextColor3=Color3.new(1,1,1);down.TextSize=19;down.Visible=false;down.Parent=gui;round(down,12)
local flying=false
local function updateVisibility()
    toggle.Visible=player:GetAttribute("EclipseCanFly")==true
    up.Visible=flying and UserInputService.TouchEnabled
    down.Visible=flying and UserInputService.TouchEnabled
    toggle.Text=flying and "FECHAR ASAS" or "✦ VOAR"
end
toggle.Activated:Connect(function() action:FireServer("Toggle") end)
local function bindHold(button:TextButton,value:number)
    button.InputBegan:Connect(function(input)
        if input.UserInputType==Enum.UserInputType.Touch or input.UserInputType==Enum.UserInputType.MouseButton1 then action:FireServer("Vertical",value) end
    end)
    button.InputEnded:Connect(function(input)
        if input.UserInputType==Enum.UserInputType.Touch or input.UserInputType==Enum.UserInputType.MouseButton1 then action:FireServer("Vertical",0) end
    end)
end
bindHold(up,1);bindHold(down,-1)
UserInputService.InputBegan:Connect(function(input,processed)
    if processed or not flying then return end
    if input.KeyCode==Enum.KeyCode.Space then action:FireServer("Vertical",1)
    elseif input.KeyCode==Enum.KeyCode.LeftControl then action:FireServer("Vertical",-1) end
end)
UserInputService.InputEnded:Connect(function(input)
    if not flying then return end
    if input.KeyCode==Enum.KeyCode.Space or input.KeyCode==Enum.KeyCode.LeftControl then action:FireServer("Vertical",0) end
end)
state.OnClientEvent:Connect(function(on,message)
    flying=on==true;updateVisibility()
    if typeof(message)=="string" and message~="" then
        local toast=Instance.new("TextLabel");toast.Size=UDim2.new(0.82,0,0,40);toast.Position=UDim2.new(0.09,0,0.12,0)
        toast.BackgroundColor3=Color3.fromRGB(29,24,43);toast.TextColor3=Color3.fromRGB(245,235,255)
        toast.Text=message;toast.TextWrapped=true;toast.Font=Enum.Font.GothamSemibold;toast.TextSize=12;toast.Parent=gui;round(toast,10)
        task.delay(3,function() if toast.Parent then toast:Destroy() end end)
    end
end)
player:GetAttributeChangedSignal("EclipseCanFly"):Connect(updateVisibility)
player:GetAttributeChangedSignal("EclipseDynastyFlying"):Connect(function()
    flying=player:GetAttribute("EclipseDynastyFlying")==true;updateVisibility()
end)
updateVisibility()
