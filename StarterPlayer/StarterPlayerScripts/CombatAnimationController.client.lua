--!strict
-- ECLIPSE | Combat input only. Character motion is owned by CustomCharacterAnimator.
local Players=game:GetService("Players")
local UserInputService=game:GetService("UserInputService")
local ReplicatedStorage=game:GetService("ReplicatedStorage")
local player=Players.LocalPlayer
local action=ReplicatedStorage:WaitForChild("EclipseCombat"):WaitForChild("Action") :: RemoteEvent
local function send(name:string,slot:number?)
    action:FireServer(name,slot)
end
local gui:ScreenGui?
local function addButton(name:string,text:string,position:UDim2,callback:()->())
    if not gui then
        gui=Instance.new("ScreenGui");gui.Name="EclipseCombatTouch";gui.ResetOnSpawn=false;gui.DisplayOrder=35;gui.Parent=player:WaitForChild("PlayerGui")
    end
    local button=Instance.new("TextButton");button.Name=name;button.Size=UDim2.fromOffset(60,60);button.Position=position
    button.BackgroundColor3=Color3.fromRGB(38,30,57);button.BackgroundTransparency=0.1
    button.Text=text;button.TextColor3=Color3.fromRGB(250,245,255);button.TextSize=12;button.Font=Enum.Font.GothamBold;button.Parent=gui
    local c=Instance.new("UICorner");c.CornerRadius=UDim.new(1,0);c.Parent=button
    local stroke=Instance.new("UIStroke");stroke.Color=Color3.fromRGB(153,112,218);stroke.Transparency=0.2;stroke.Parent=button
    button.Activated:Connect(callback)
    return button
end
if UserInputService.TouchEnabled then
    addButton("LightAttack","ATQ",UDim2.new(1,-148,1,-176),function() send("Light") end)
    addButton("HeavyAttack","FORTE",UDim2.new(1,-78,1,-245),function() send("Heavy") end)
    addButton("Dodge","ESQ",UDim2.new(1,-220,1,-105),function() send("Dodge") end)
    addButton("Skill1","H1",UDim2.new(1,-220,1,-178),function() send("Skill",1) end)
    addButton("Skill2","H2",UDim2.new(1,-148,1,-248),function() send("Skill",2) end)
    addButton("Skill3","H3",UDim2.new(1,-78,1,-315),function() send("Skill",3) end)
    local block=addButton("Block","DEF",UDim2.new(1,-220,1,-250),function() end)
    block.InputBegan:Connect(function(input)
        if input.UserInputType==Enum.UserInputType.Touch or input.UserInputType==Enum.UserInputType.MouseButton1 then send("BlockStart") end
    end)
    block.InputEnded:Connect(function(input)
        if input.UserInputType==Enum.UserInputType.Touch or input.UserInputType==Enum.UserInputType.MouseButton1 then send("BlockEnd") end
    end)
end
UserInputService.InputBegan:Connect(function(input,processed)
    if processed then return end
    if input.UserInputType==Enum.UserInputType.MouseButton1 then send("Light")
    elseif input.KeyCode==Enum.KeyCode.R then send("Heavy")
    elseif input.KeyCode==Enum.KeyCode.Q then send("Dodge")
    elseif input.KeyCode==Enum.KeyCode.F then send("BlockStart")
    elseif input.KeyCode==Enum.KeyCode.One then send("Skill",1)
    elseif input.KeyCode==Enum.KeyCode.Two then send("Skill",2)
    elseif input.KeyCode==Enum.KeyCode.Three then send("Skill",3) end
end)
UserInputService.InputEnded:Connect(function(input)
    if input.KeyCode==Enum.KeyCode.F then send("BlockEnd") end
end)
