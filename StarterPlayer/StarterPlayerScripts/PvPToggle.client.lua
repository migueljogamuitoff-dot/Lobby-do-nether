--!strict
-- ECLIPSE | Mutual opt-in PvP switch.
local Players=game:GetService("Players")
local ReplicatedStorage=game:GetService("ReplicatedStorage")
local player=Players.LocalPlayer
local action=ReplicatedStorage:WaitForChild("EclipseAdventure"):WaitForChild("Action") :: RemoteEvent
local gui=Instance.new("ScreenGui");gui.Name="EclipsePvPToggle";gui.ResetOnSpawn=false;gui.DisplayOrder=23;gui.Parent=player:WaitForChild("PlayerGui")
local button=Instance.new("TextButton");button.Size=UDim2.fromOffset(92,36);button.Position=UDim2.new(0,14,1,-250);button.Font=Enum.Font.GothamBold;button.TextSize=11;button.TextColor3=Color3.new(1,1,1);button.Parent=gui
local corner=Instance.new("UICorner");corner.CornerRadius=UDim.new(0,9);corner.Parent=button
local function refresh()
 local enabled=player:GetAttribute("EclipsePvPEnabled")==true
 button.Text=enabled and "PVP • ON" or "PVP • OFF"
 button.BackgroundColor3=enabled and Color3.fromRGB(137,48,63) or Color3.fromRGB(48,44,56)
end
button.Activated:Connect(function() action:FireServer("TogglePvP",player:GetAttribute("EclipsePvPEnabled")~=true) end)
player:GetAttributeChangedSignal("EclipsePvPEnabled"):Connect(refresh)
refresh()
