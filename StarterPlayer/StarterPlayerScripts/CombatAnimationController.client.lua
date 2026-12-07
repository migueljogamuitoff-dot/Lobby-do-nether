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
    local button=Instance.new("TextButton");button.Name=name;button.Size=UDim2.fromOffset(52,52);button.Position=position
    button.BackgroundColor3=Color3.fromRGB(35,31,48);button.BackgroundTransparency=0.2
    button.Text=text;button.TextColor3=Color3.fromRGB(247,242,255);button.TextSize=11
    button.Font=Enum.Font.GothamSemibold;button.AutoButtonColor=true;button.Parent=gui
    local c=Instance.new("UICorner");c.CornerRadius=UDim.new(1,0);c.Parent=button
    local stroke=Instance.new("UIStroke");stroke.Color=Color3.fromRGB(173,151,205);stroke.Transparency=0.55;stroke.Thickness=1;stroke.Parent=button
    local scale=Instance.new("UIScale");scale.Scale=1;scale.Parent=button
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
    -- Minimal always-visible controls: attack, dash, dodge and guard.
    addButton("LightAttack","ATQ",UDim2.new(1,-76,1,-86),function() send("Light") end)
    addButton("Dash","DASH",UDim2.new(1,-139,1,-78),function() send("Dash") end)
    addButton("Dodge","ESQ",UDim2.new(1,-202,1,-86),function() send("Dodge") end)
    local block=addButton("Block","DEF",UDim2.new(1,-139,1,-143),function() end)
    block.InputBegan:Connect(function(input)
        if input.UserInputType==Enum.UserInputType.Touch or input.UserInputType==Enum.UserInputType.MouseButton1 then send("BlockStart") end
    end)
    block.InputEnded:Connect(function(input)
        if input.UserInputType==Enum.UserInputType.Touch or input.UserInputType==Enum.UserInputType.MouseButton1 then send("BlockEnd") end
    end)

    -- Secondary skills stay tucked away until requested, reducing permanent screen clutter.
    local trayToggle=addButton("SkillTrayToggle","HAB.",UDim2.new(1,-76,1,-151),function() end)
    trayToggle.Size=UDim2.fromOffset(43,43);trayToggle.TextSize=10
    local tray=Instance.new("Frame");tray.Name="CompactSkillTray";tray.Size=UDim2.fromOffset(184,176)
    tray.Position=UDim2.new(1,-200,1,-340);tray.BackgroundColor3=Color3.fromRGB(26,23,36)
    tray.BackgroundTransparency=0.12;tray.Visible=false;tray.Parent=gui
    local trayCorner=Instance.new("UICorner");trayCorner.CornerRadius=UDim.new(0,16);trayCorner.Parent=tray
    local trayStroke=Instance.new("UIStroke");trayStroke.Color=Color3.fromRGB(173,151,205);trayStroke.Transparency=0.68;trayStroke.Parent=tray
    local trayPad=Instance.new("UIPadding");trayPad.PaddingTop=UDim.new(0,8);trayPad.PaddingLeft=UDim.new(0,8);trayPad.PaddingRight=UDim.new(0,8);trayPad.Parent=tray
    local trayLayout=Instance.new("UIGridLayout");trayLayout.CellSize=UDim2.fromOffset(80,43);trayLayout.CellPadding=UDim2.fromOffset(6,6);trayLayout.Parent=tray
    local function trayButton(name:string,caption:string,callback:()->())
        local b=Instance.new("TextButton");b.Name=name;b.BackgroundColor3=Color3.fromRGB(70,57,88)
        b.BackgroundTransparency=0.08;b.Text=caption;b.TextColor3=Color3.fromRGB(249,244,255)
        b.TextSize=10;b.Font=Enum.Font.GothamSemibold;b.Parent=tray
        local round=Instance.new("UICorner");round.CornerRadius=UDim.new(0,11);round.Parent=b
        b.Activated:Connect(callback);return b
    end
    trayButton("HeavyAttack","FORTE",function() send("Heavy") end)
    for slot=1,3 do
        local b=trayButton("Skill"..slot,"H"..slot,function() send("Skill",slot) end)
        baseSkillButtons[slot]=b
    end
    if player:GetAttribute("EclipseClass")=="Medic" then trayButton("MedicSkill","PULSO",function() send("ClassSkill") end) end
    if styleToggle then styleToggle.Visible=false end
    trayButton("StyleOpen","ESTILO ✦",function()
        if styleFrame then styleFrame.Visible=not styleFrame.Visible end
    end)
    trayToggle.Activated:Connect(function() tray.Visible=not tray.Visible end)
    player:GetAttributeChangedSignal("EclipseClass"):Connect(function()
        if player:GetAttribute("EclipseClass")=="Medic" and not tray:FindFirstChild("MedicSkill") then
            trayButton("MedicSkill","PULSO",function() send("ClassSkill") end)
        end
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
