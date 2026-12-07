--!strict
-- ECLIPSE | World-space status toggle. The panel itself is a server-created BillboardGui.
local Players=game:GetService("Players")
local ReplicatedStorage=game:GetService("ReplicatedStorage")
local player=Players.LocalPlayer
local action=ReplicatedStorage:WaitForChild("EclipseAdventure"):WaitForChild("Action") :: RemoteEvent
local gui=Instance.new("ScreenGui");gui.Name="EclipseWorldStatusToggle";gui.ResetOnSpawn=false;gui.DisplayOrder=24;gui.Parent=player:WaitForChild("PlayerGui")
local button=Instance.new("TextButton");button.Name="StatusToggle";button.Size=UDim2.fromOffset(92,38);button.Position=UDim2.new(0,14,1,-112)
button.BackgroundColor3=Color3.fromRGB(49,35,72);button.Text="✦ STATUS";button.TextColor3=Color3.fromRGB(245,235,255);button.Font=Enum.Font.GothamBold;button.TextSize=12;button.Parent=gui
local corner=Instance.new("UICorner");corner.CornerRadius=UDim.new(0,10);corner.Parent=button
local stroke=Instance.new("UIStroke");stroke.Color=Color3.fromRGB(156,118,202);stroke.Parent=button
local function refresh()
 local open=player.Character and player.Character:GetAttribute("EclipseStatusOpen")==true
 button.Text=open and "FECHAR" or "✦ STATUS"
 button.BackgroundColor3=open and Color3.fromRGB(95,61,118) or Color3.fromRGB(49,35,72)
end
button.Activated:Connect(function()
 local open=player.Character and player.Character:GetAttribute("EclipseStatusOpen")==true
 action:FireServer("ToggleWorldStatus",not open)
 task.delay(0.15,refresh)
end)
local function bind(char:Model)
 char:GetAttributeChangedSignal("EclipseStatusOpen"):Connect(refresh)
 refresh()
end
if player.Character then bind(player.Character) end
player.CharacterAdded:Connect(bind)
