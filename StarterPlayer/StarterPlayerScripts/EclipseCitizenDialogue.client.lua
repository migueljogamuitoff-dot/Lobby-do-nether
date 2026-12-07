--!strict
-- ECLIPSE | Citizen conversation overlay for NPC daily-life interactions.
local Players=game:GetService("Players")
local ReplicatedStorage=game:GetService("ReplicatedStorage")
local TextChatService=game:GetService("TextChatService")
local player=Players.LocalPlayer
local social=ReplicatedStorage:WaitForChild("EclipseSocial",30)
if not social then return end
local remote=social:WaitForChild("CitizenDialogue",20)
if not remote or not remote:IsA("RemoteEvent") then return end
local gui=Instance.new("ScreenGui");gui.Name="EclipseCitizenDialogue";gui.ResetOnSpawn=false;gui.DisplayOrder=90
gui.Parent=player:WaitForChild("PlayerGui")
local panel=Instance.new("Frame");panel.Name="Dialogue";panel.Size=UDim2.new(0.84,0,0,112)
panel.Position=UDim2.new(0.08,0,0.68,0);panel.BackgroundColor3=Color3.fromRGB(24,21,35)
panel.Visible=false;panel.Parent=gui
local corner=Instance.new("UICorner");corner.CornerRadius=UDim.new(0,14);corner.Parent=panel
local stroke=Instance.new("UIStroke");stroke.Color=Color3.fromRGB(161,130,204);stroke.Transparency=0.35;stroke.Parent=panel
local name=Instance.new("TextLabel");name.Size=UDim2.new(1,-56,0,24);name.Position=UDim2.fromOffset(12,7)
name.BackgroundTransparency=1;name.TextColor3=Color3.fromRGB(255,221,165)
name.Font=Enum.Font.GothamBlack;name.TextSize=12;name.TextXAlignment=Enum.TextXAlignment.Left;name.Parent=panel
local close=Instance.new("TextButton");close.Size=UDim2.fromOffset(30,28);close.Position=UDim2.new(1,-38,0,5)
close.BackgroundColor3=Color3.fromRGB(77,49,82);close.Text="×";close.TextColor3=Color3.new(1,1,1)
close.TextSize=18;close.Parent=panel
local closeCorner=Instance.new("UICorner");closeCorner.CornerRadius=UDim.new(0,8);closeCorner.Parent=close
local text=Instance.new("TextLabel");text.Size=UDim2.new(1,-24,1,-43);text.Position=UDim2.fromOffset(12,34)
text.BackgroundTransparency=1;text.TextColor3=Color3.fromRGB(239,231,249);text.TextWrapped=true
text.TextXAlignment=Enum.TextXAlignment.Left;text.TextYAlignment=Enum.TextYAlignment.Top
text.Font=Enum.Font.Gotham;text.TextSize=12;text.Parent=panel
close.Activated:Connect(function() panel.Visible=false end)
remote.OnClientEvent:Connect(function(npcName:string,line:string,realm:string)
    name.Text=tostring(npcName).." • "..tostring(realm)
    text.Text=tostring(line)
    panel.Visible=true
    pcall(function()
        local channels=TextChatService:FindFirstChild("TextChannels")
        local general=channels and channels:FindFirstChild("RBXGeneral")
        if general and general:IsA("TextChannel") then general:DisplaySystemMessage("["..tostring(npcName).."] "..tostring(line)) end
    end)
end)
