--!strict
-- ECLIPSE | Combat input only. Character motion is owned by CustomCharacterAnimator.
local Players=game:GetService("Players")
local UserInputService=game:GetService("UserInputService")
local ReplicatedStorage=game:GetService("ReplicatedStorage")
local player=Players.LocalPlayer
local DynastyCombat=require(ReplicatedStorage:WaitForChild("Shared"):WaitForChild("DynastyCombatConfig"))
local feedback=ReplicatedStorage:WaitForChild("EclipseCombat"):WaitForChild("Feedback") :: RemoteEvent
local action=ReplicatedStorage:WaitForChild("EclipseCombat"):WaitForChild("Action") :: RemoteEvent
local function send(name:string,slot:number?)
    action:FireServer(name,slot)
end
local gui:ScreenGui?
local baseSkillButtons:{[number]:TextButton}={}
local baseSkillIds:{[number]:string}={}
local baseCooldowns:{[number]:number}={}
local function ensureGui()
    if not gui then
        gui=Instance.new("ScreenGui");gui.Name="EclipseCombatTouch";gui.ResetOnSpawn=false
        gui.DisplayOrder=35;gui.Parent=player:WaitForChild("PlayerGui")
    end
    return gui
end
local function addButton(name:string,text:string,position:UDim2,callback:()->())
    ensureGui()
    local button=Instance.new("TextButton");button.Name=name;button.Size=UDim2.fromOffset(60,60);button.Position=position
    button.BackgroundColor3=Color3.fromRGB(38,30,57);button.BackgroundTransparency=0.1
    button.Text=text;button.TextColor3=Color3.fromRGB(250,245,255);button.TextSize=12;button.Font=Enum.Font.GothamBold;button.Parent=gui
    local c=Instance.new("UICorner");c.CornerRadius=UDim.new(1,0);c.Parent=button
    local stroke=Instance.new("UIStroke");stroke.Color=Color3.fromRGB(153,112,218);stroke.Transparency=0.2;stroke.Parent=button
    button.Activated:Connect(callback)
    return button
end
local styleButtons={}
local styleCooldowns:{[string]:number}={}
local styleFrame:Frame?
local styleToggle:TextButton?
local styleLabel:TextLabel?
local function currentStyle()
    local id=player:GetAttribute("EclipseCombatStyle")
    if typeof(id)=="string" and id~="" then return DynastyCombat.Get(id) end
    return nil
end
local function buildStyleButtons()
    local style=currentStyle()
    if not style then
        if styleToggle then styleToggle.Visible=false end
        if styleFrame then styleFrame.Visible=false end
        return
    end
    ensureGui()
    if not styleToggle then
        styleToggle=Instance.new("TextButton");styleToggle.Name="RareStyleToggle";styleToggle.Size=UDim2.fromOffset(76,44)
        styleToggle.Position=UDim2.new(0,14,1,-116);styleToggle.BackgroundColor3=Color3.fromRGB(105,45,70)
        styleToggle.Text="ESTILO ✦";styleToggle.TextColor3=Color3.new(1,1,1);styleToggle.TextSize=11
        styleToggle.Font=Enum.Font.GothamBlack;styleToggle.Parent=gui
        local round=Instance.new("UICorner");round.CornerRadius=UDim.new(0,12);round.Parent=styleToggle
        styleToggle.Activated:Connect(function() if styleFrame then styleFrame.Visible=not styleFrame.Visible end end)
    end
    styleToggle.Visible=UserInputService.TouchEnabled
    if not styleFrame then
        styleFrame=Instance.new("Frame");styleFrame.Name="RareStyleSkills";styleFrame.Size=UDim2.fromOffset(176,170)
        styleFrame.Position=UDim2.new(0,14,1,-294);styleFrame.BackgroundColor3=Color3.fromRGB(23,18,37)
        styleFrame.Visible=false;styleFrame.Parent=gui
        local round=Instance.new("UICorner");round.CornerRadius=UDim.new(0,13);round.Parent=styleFrame
        local layout=Instance.new("UIListLayout");layout.Padding=UDim.new(0,5);layout.Parent=styleFrame
        local pad=Instance.new("UIPadding");pad.PaddingTop=UDim.new(0,7);pad.PaddingLeft=UDim.new(0,7);pad.PaddingRight=UDim.new(0,7);pad.Parent=styleFrame
        styleLabel=Instance.new("TextLabel");styleLabel.Size=UDim2.new(1,0,0,22);styleLabel.BackgroundTransparency=1
        styleLabel.TextColor3=Color3.fromRGB(255,225,165);styleLabel.Font=Enum.Font.GothamBlack
        styleLabel.TextSize=10;styleLabel.Parent=styleFrame
        for slot=1,3 do
            local button=Instance.new("TextButton");button.Name="StyleSkill"..slot;button.Size=UDim2.new(1,0,0,37)
            button.BackgroundColor3=Color3.fromRGB(69,43,88);button.TextColor3=Color3.new(1,1,1)
            button.TextSize=10;button.Font=Enum.Font.GothamBold;button.Parent=styleFrame
            local corner=Instance.new("UICorner");corner.CornerRadius=UDim.new(0,8);corner.Parent=button
            button.Activated:Connect(function() send("StyleSkill",slot) end)
            styleButtons[slot]=button
        end
    end
    if styleLabel then styleLabel.Text=style.Name end
    for slot,skill in ipairs(style.Skills) do
        local button=styleButtons[slot]
        if button then
            local remaining=(styleCooldowns[skill.Id] or 0)-os.clock()
            button.Text=(slot..". "..skill.Name)..(remaining>0 and (" • "..math.ceil(remaining).."s") or (" • "..skill.Cooldown.."s"))
            button.BackgroundColor3=remaining>0 and Color3.fromRGB(49,43,60) or Color3.fromRGB(86,51,111)
            button.Active=remaining<=0
        end
    end
end
local function updateBaseCooldown(slot:number,skillId:string,duration:number)
    baseSkillIds[slot]=skillId
    baseCooldowns[slot]=os.clock()+duration
    local function update()
        local button=baseSkillButtons[slot]
        if not button then return end
        local remaining=(baseCooldowns[slot] or 0)-os.clock()
        button.Text=remaining>0 and ("H"..slot.." • "..math.ceil(remaining).."s") or ("H"..slot)
        button.BackgroundColor3=remaining>0 and Color3.fromRGB(48,43,60) or Color3.fromRGB(38,30,57)
    end
    update()
    task.spawn(function()
        local ending=baseCooldowns[slot]
        while os.clock()<ending do task.wait(0.2);update() end
        update()
    end)
end
local function updateStyleCooldown(skillId:string,duration:number)
    styleCooldowns[skillId]=os.clock()+duration
    buildStyleButtons()
    task.spawn(function()
        local ending=styleCooldowns[skillId]
        while os.clock()<ending do task.wait(0.2);buildStyleButtons() end
        buildStyleButtons()
    end)
end
player:GetAttributeChangedSignal("EclipseCombatStyle"):Connect(buildStyleButtons)
feedback.OnClientEvent:Connect(function(kind,a,b,c,d,e,f)
    if kind=="Skill" and typeof(a)=="number" and typeof(e)=="number" and typeof(f)=="string" then
        updateBaseCooldown(a,f,e)
    elseif kind=="StyleSkill" and typeof(e)=="string" and typeof(d)=="number" then
        updateStyleCooldown(e,d)
        if styleFrame then styleFrame.Visible=true end
    elseif kind=="ClassSkill" then
        ensureGui();local toast=Instance.new("TextLabel");toast.Size=UDim2.new(0.5,0,0,34);toast.Position=UDim2.new(0.25,0,0.16,0);toast.BackgroundColor3=Color3.fromRGB(53,112,104);toast.Text="PULSO MÉDICO • "..tostring(a).." aliados";toast.TextColor3=Color3.new(1,1,1);toast.Font=Enum.Font.GothamBold;toast.TextSize=11;toast.Parent=gui;task.delay(2.2,function() if toast.Parent then toast:Destroy() end end)
    elseif kind=="Cooldown" and typeof(a)=="string" then
        local remaining=tonumber(b) or 0
        for slot,id in pairs(baseSkillIds) do if id==a then updateBaseCooldown(slot,id,remaining) end end
        if currentStyle() then styleCooldowns[a]=os.clock()+remaining;buildStyleButtons() end
        ensureGui()
        local toast=Instance.new("TextLabel");toast.Size=UDim2.new(0.4,0,0,30);toast.Position=UDim2.new(0.3,0,0.18,0)
        toast.BackgroundColor3=Color3.fromRGB(35,28,48);toast.TextColor3=Color3.fromRGB(255,225,185)
        toast.Text="Aguarde "..string.format("%.1f",tonumber(b) or 0).."s";toast.Font=Enum.Font.GothamBold
        toast.TextSize=11;toast.Parent=gui;task.delay(1.1,function() if toast.Parent then toast:Destroy() end end)
    end
end)
buildStyleButtons()

if UserInputService.TouchEnabled then
    addButton("LightAttack","ATQ",UDim2.new(1,-148,1,-176),function() send("Light") end)
    addButton("HeavyAttack","FORTE",UDim2.new(1,-78,1,-245),function() send("Heavy") end)
    addButton("Dodge","ESQ",UDim2.new(1,-220,1,-105),function() send("Dodge") end)
    addButton("Dash","DASH",UDim2.new(1,-292,1,-105),function() send("Dash") end)
    if player:GetAttribute("EclipseClass")=="Medic" then addButton("MedicSkill","PULSO",UDim2.new(1,-292,1,-178),function() send("ClassSkill") end) end
    baseSkillButtons[1]=addButton("Skill1","H1",UDim2.new(1,-220,1,-178),function() send("Skill",1) end)
    baseSkillButtons[2]=addButton("Skill2","H2",UDim2.new(1,-148,1,-248),function() send("Skill",2) end)
    baseSkillButtons[3]=addButton("Skill3","H3",UDim2.new(1,-78,1,-315),function() send("Skill",3) end)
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
    elseif input.KeyCode==Enum.KeyCode.LeftShift then send("Dash")
    elseif input.KeyCode==Enum.KeyCode.F then send("BlockStart")
    elseif input.KeyCode==Enum.KeyCode.One then send("Skill",1)
    elseif input.KeyCode==Enum.KeyCode.Two then send("Skill",2)
    elseif input.KeyCode==Enum.KeyCode.Three then send("Skill",3)
    elseif input.KeyCode==Enum.KeyCode.Z then send("StyleSkill",1)
    elseif input.KeyCode==Enum.KeyCode.X then send("StyleSkill",2)
    elseif input.KeyCode==Enum.KeyCode.C then send("StyleSkill",3) end
end)
UserInputService.InputEnded:Connect(function(input)
    if input.KeyCode==Enum.KeyCode.F then send("BlockEnd") end
end)
