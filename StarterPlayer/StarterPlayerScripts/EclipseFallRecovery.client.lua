--!strict
-- ECLIPSE | Mobile/keyboard wall-catch and flash-step recovery QTE.
local Players=game:GetService("Players")
local ReplicatedStorage=game:GetService("ReplicatedStorage")
local UserInputService=game:GetService("UserInputService")
local TweenService=game:GetService("TweenService")
local player=Players.LocalPlayer
local remote=ReplicatedStorage:WaitForChild("EclipseTraversal"):WaitForChild("Recovery") :: RemoteEvent
local gui=Instance.new("ScreenGui");gui.Name="EclipseFallRecovery";gui.ResetOnSpawn=false;gui.DisplayOrder=90;gui.Enabled=false;gui.Parent=player:WaitForChild("PlayerGui")
local panel=Instance.new("Frame");panel.AnchorPoint=Vector2.new(0.5,0.5);panel.Position=UDim2.fromScale(0.5,0.72)
panel.Size=UDim2.fromOffset(300,126);panel.BackgroundColor3=Color3.fromRGB(17,14,26);panel.BackgroundTransparency=0.08;panel.Parent=gui
local corner=Instance.new("UICorner");corner.CornerRadius=UDim.new(0,16);corner.Parent=panel
local stroke=Instance.new("UIStroke");stroke.Color=Color3.fromRGB(167,111,255);stroke.Thickness=1.5;stroke.Parent=panel
local title=Instance.new("TextLabel");title.BackgroundTransparency=1;title.Size=UDim2.new(1,0,0,34);title.Font=Enum.Font.GothamBlack
title.Text="AGARRE DE EMERGÊNCIA";title.TextColor3=Color3.fromRGB(238,226,255);title.TextSize=15;title.Parent=panel
local hint=Instance.new("TextLabel");hint.BackgroundTransparency=1;hint.Position=UDim2.fromOffset(0,30);hint.Size=UDim2.new(1,0,0,24)
hint.Font=Enum.Font.Gotham;hint.Text="Repita a sequência antes de atingir o chão";hint.TextColor3=Color3.fromRGB(190,180,205);hint.TextSize=10;hint.Parent=panel
local row=Instance.new("Frame");row.BackgroundTransparency=1;row.Position=UDim2.fromOffset(10,61);row.Size=UDim2.new(1,-20,0,52);row.Parent=panel
local layout=Instance.new("UIListLayout");layout.FillDirection=Enum.FillDirection.Horizontal;layout.HorizontalAlignment=Enum.HorizontalAlignment.Center;layout.Padding=UDim.new(0,8);layout.Parent=row
local labels={Up="↑",Down="↓",Left="←",Right="→"}
local buttons={}
local sequence={};local token="";local active=false
local function press(key:string)
    if not active then return end
    remote:FireServer("Input",key,token)
end
for _,key in ipairs({"Up","Left","Down","Right"}) do
    local b=Instance.new("TextButton");b.Name=key;b.Size=UDim2.fromOffset(56,48);b.BackgroundColor3=Color3.fromRGB(53,39,76)
    b.Text=labels[key];b.TextColor3=Color3.new(1,1,1);b.TextSize=24;b.Font=Enum.Font.GothamBlack;b.Parent=row
    local c=Instance.new("UICorner");c.CornerRadius=UDim.new(0,10);c.Parent=b
    b.Activated:Connect(function() press(key) end);buttons[key]=b
end
local keyMap={[Enum.KeyCode.Up]="Up",[Enum.KeyCode.W]="Up",[Enum.KeyCode.Down]="Down",[Enum.KeyCode.S]="Down",
    [Enum.KeyCode.Left]="Left",[Enum.KeyCode.A]="Left",[Enum.KeyCode.Right]="Right",[Enum.KeyCode.D]="Right"}
UserInputService.InputBegan:Connect(function(input,processed)
    if processed then return end
    local key=keyMap[input.KeyCode];if key then press(key) end
end)
local function flashSuccess()
    local character=player.Character
    local root=character and character:FindFirstChild("HumanoidRootPart") :: BasePart?
    if not root then return end
    local highlight=Instance.new("Highlight");highlight.FillColor=Color3.fromRGB(164,93,255);highlight.OutlineColor=Color3.fromRGB(232,211,255)
    highlight.FillTransparency=0.2;highlight.Parent=character
    local start=root.CFrame
    for i=1,3 do
        local offset=(i%2==0 and -1 or 1)*2.5
        root.CFrame=start*CFrame.new(offset,1.2,-i*2)
        task.wait(0.045)
    end
    TweenService:Create(root,TweenInfo.new(0.16,Enum.EasingStyle.Back,Enum.EasingDirection.Out),{CFrame=start*CFrame.new(0,0,-5)}):Play()
    task.delay(0.45,function() if highlight.Parent then highlight:Destroy() end end)
end
remote.OnClientEvent:Connect(function(action,a,b,c)
    if action=="Start" then
        sequence=a;token=b;active=true;gui.Enabled=true
        title.Text="AGARRE DE EMERGÊNCIA";hint.Text="Sequência de 4 direções • rápido!"
        for i,key in ipairs(sequence) do
            local label=Instance.new("TextLabel");label.Name="Hint"..i;label.BackgroundTransparency=1;label.Size=UDim2.fromOffset(22,18)
            label.Position=UDim2.fromOffset(70+(i-1)*42,42);label.Font=Enum.Font.GothamBold;label.Text=labels[key]
            label.TextColor3=Color3.fromRGB(211,180,255);label.TextSize=14;label.Parent=panel
        end
    elseif action=="Progress" then
        hint.Text="PERFEITO! "..tostring(a).."/4"
    elseif action=="End" then
        active=false;gui.Enabled=false
        for _,v in ipairs(panel:GetChildren()) do if v.Name:match("^Hint") then v:Destroy() end end
        if a==true then task.spawn(flashSuccess) end
    end
end)
