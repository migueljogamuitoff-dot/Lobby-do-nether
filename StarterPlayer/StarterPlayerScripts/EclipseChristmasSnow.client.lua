--!strict
-- ECLIPSE | Low-cost mobile snowfall overlay for the Christmas season.
local Players=game:GetService("Players")
local ReplicatedStorage=game:GetService("ReplicatedStorage")
local TweenService=game:GetService("TweenService")
local RunService=game:GetService("RunService")
local Workspace=game:GetService("Workspace")
local player=Players.LocalPlayer
local gui=Instance.new("ScreenGui");gui.Name="EclipseChristmasSnow";gui.ResetOnSpawn=false
gui.IgnoreGuiInset=true;gui.DisplayOrder=2;gui.Enabled=false;gui.Parent=player:WaitForChild("PlayerGui")
local flakes={}
local active=false
local function randomize(flake:TextLabel,initial:boolean)
    local x=math.random(0,1000)/1000
    local y=initial and math.random(-120,1000)/1000 or -0.08
    local size=math.random(9,19)
    flake.Text=math.random(1,4)==1 and "✧" or "❄"
    flake.TextSize=size;flake.TextTransparency=math.random(15,45)/100
    flake.Position=UDim2.fromScale(x,y)
    flake.Rotation=math.random(-40,40)
end
local function runFlake(flake:TextLabel)
    if not active or not flake.Parent then return end
    randomize(flake,true)
    local duration=math.random(55,120)/10
    local targetX=math.clamp(flake.Position.X.Scale+math.random(-120,120)/1000,0,1)
    local tween=TweenService:Create(flake,TweenInfo.new(duration,Enum.EasingStyle.Linear),{
        Position=UDim2.fromScale(targetX,1.12),Rotation=flake.Rotation+math.random(120,360),
    })
    tween:Play()
    tween.Completed:Once(function()
        if active and flake.Parent then runFlake(flake) end
    end)
end
for i=1,30 do
    local flake=Instance.new("TextLabel");flake.Name="Snowflake"..i
    flake.Size=UDim2.fromOffset(26,26);flake.BackgroundTransparency=1
    flake.TextColor3=Color3.fromRGB(239,248,255);flake.Font=Enum.Font.GothamBold
    flake.TextStrokeTransparency=0.7;flake.Parent=gui
    table.insert(flakes,flake)
end
local function setActive(value:boolean)
    if active==value then return end
    active=value
    gui.Enabled=value
    if value then
        for _,flake in ipairs(flakes) do task.spawn(runFlake,flake) end
    end
end
local previous=false
local elapsed=0
RunService.Heartbeat:Connect(function(dt)
    elapsed+=dt
    if elapsed<1 then return end
    elapsed=0
    local current=Workspace:GetAttribute("EclipseChristmasSeasonActive")==true
    if current~=previous then previous=current;setActive(current) end
end)
setActive(Workspace:GetAttribute("EclipseChristmasSeasonActive")==true)
