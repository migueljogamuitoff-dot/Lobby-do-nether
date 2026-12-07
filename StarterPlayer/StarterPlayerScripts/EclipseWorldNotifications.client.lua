--!strict
-- ECLIPSE | Centralized world notifications, mirrored into the in-game chat when available.
local Players=game:GetService("Players")
local ReplicatedStorage=game:GetService("ReplicatedStorage")
local TextChatService=game:GetService("TextChatService")
local player=Players.LocalPlayer
local gui=Instance.new("ScreenGui");gui.Name="EclipseWorldNotifications";gui.ResetOnSpawn=false;gui.DisplayOrder=100;gui.Parent=player:WaitForChild("PlayerGui")
local stack=Instance.new("Frame");stack.Name="ToastStack";stack.Size=UDim2.new(0.86,0,0,230);stack.Position=UDim2.new(0.07,0,0.08,0)
stack.BackgroundTransparency=1;stack.Parent=gui
local layout=Instance.new("UIListLayout");layout.Padding=UDim.new(0,6);layout.HorizontalAlignment=Enum.HorizontalAlignment.Center
layout.VerticalAlignment=Enum.VerticalAlignment.Top;layout.Parent=stack
local function notify(message:string)
    if message=="" then return end
    pcall(function()
        local channels=TextChatService:FindFirstChild("TextChannels")
        local general=channels and channels:FindFirstChild("RBXGeneral")
        if general and general:IsA("TextChannel") then general:DisplaySystemMessage("✦ ECLIPSE • "..message) end
    end)
    local frame=Instance.new("Frame");frame.Size=UDim2.new(1,0,0,46)
    frame.BackgroundColor3=Color3.fromRGB(24,21,35);frame.BackgroundTransparency=0.08;frame.Parent=stack
    local corner=Instance.new("UICorner");corner.CornerRadius=UDim.new(0,10);corner.Parent=frame
    local stroke=Instance.new("UIStroke");stroke.Color=Color3.fromRGB(164,132,214);stroke.Transparency=0.55;stroke.Parent=frame
    local text=Instance.new("TextLabel");text.Size=UDim2.new(1,-18,1,-6);text.Position=UDim2.fromOffset(9,3)
    text.BackgroundTransparency=1;text.Text=message;text.TextWrapped=true;text.TextColor3=Color3.fromRGB(247,239,255)
    text.Font=Enum.Font.GothamSemibold;text.TextSize=12;text.Parent=frame
    task.delay(6,function() if frame.Parent then frame:Destroy() end end)
end
local function listen(folderName:string,eventName:string)
    local folder=ReplicatedStorage:WaitForChild(folderName,30)
    local remote=folder and folder:WaitForChild(eventName,15)
    if remote and remote:IsA("RemoteEvent") then
        remote.OnClientEvent:Connect(function(message,...)
            if typeof(message)=="string" then notify(message)
            elseif typeof(message)=="table" and typeof(message.Message)=="string" then notify(message.Message) end
        end)
    end
end
task.spawn(listen,"EclipseEvents","Notice")
task.spawn(listen,"EclipseDynasty","Notice")
task.spawn(listen,"EclipseKingdoms","Notice")
task.spawn(listen,"EclipseDungeons","Notice")
task.spawn(listen,"EclipseGathering","Notice")
task.spawn(listen,"EclipseAdmin","Feedback")
task.spawn(function()
    local folder=ReplicatedStorage:WaitForChild("EclipseAdventure",30)
    local remote=folder and folder:WaitForChild("MountNotice",15)
    if remote and remote:IsA("RemoteEvent") then remote.OnClientEvent:Connect(notify) end
end)
