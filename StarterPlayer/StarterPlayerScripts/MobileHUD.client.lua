--!strict
-- ECLIPSE | Mobile HUD + autosaved options; HUD scale requires explicit save.
local Players=game:GetService("Players")
local ReplicatedStorage=game:GetService("ReplicatedStorage")
local Workspace=game:GetService("Workspace")
local UserInputService=game:GetService("UserInputService")
local player=Players.LocalPlayer
local settingsRemotes=ReplicatedStorage:WaitForChild("EclipseRemotes")
local getSettings=settingsRemotes:WaitForChild("GetSettings") :: RemoteFunction
local updateSettings=settingsRemotes:WaitForChild("UpdateSettings") :: RemoteEvent
local saveHUD=settingsRemotes:WaitForChild("SaveHUDSettings") :: RemoteEvent
local codeFolder=ReplicatedStorage:WaitForChild("EclipseCodes")
local redeemCode=codeFolder:WaitForChild("Redeem") :: RemoteFunction
local settings={SkipChestCutscene=false,CameraFOV=75,AimSensitivity=1,CameraSensitivity=1,MobileHUDScale=1}
pcall(function() settings=getSettings:InvokeServer() end)
local savedHUDScale=settings.MobileHUDScale
local hudDirty=false
local profile={Level=1,XP=0,SkillPoints=0}
pcall(function() profile=ReplicatedStorage:WaitForChild("EclipseRPG"):WaitForChild("GetProfile"):InvokeServer() end)

local gui=Instance.new("ScreenGui");gui.Name="EclipseMobileHUD";gui.ResetOnSpawn=false;gui.DisplayOrder=30;gui.Parent=player:WaitForChild("PlayerGui")
local function corner(obj:Instance,radius:number)
    local c=Instance.new("UICorner");c.CornerRadius=UDim.new(0,radius);c.Parent=obj
end
local function label(parent:Instance,text:string,size:UDim2,pos:UDim2,font:number)
    local l=Instance.new("TextLabel");l.Size=size;l.Position=pos;l.BackgroundTransparency=1;l.Text=text
    l.TextColor3=Color3.fromRGB(245,240,255);l.TextSize=font;l.Font=Enum.Font.GothamBold
    l.TextXAlignment=Enum.TextXAlignment.Left;l.Parent=parent;return l
end
local function bar(parent:Instance,name:string,y:number,color:Color3)
    local back=Instance.new("Frame");back.Name=name.."Back";back.Size=UDim2.new(1,-20,0,8);back.Position=UDim2.fromOffset(10,y)
    back.BackgroundColor3=Color3.fromRGB(57,48,66);back.Parent=parent;corner(back,5)
    local fill=Instance.new("Frame");fill.Name=name.."Fill";fill.Size=UDim2.fromScale(1,1);fill.BackgroundColor3=color;fill.Parent=back;corner(fill,5)
    return fill
end

local hud=Instance.new("Frame");hud.Name="Status";hud.Size=UDim2.fromOffset(218,92);hud.Position=UDim2.new(0,12,0,12)
hud.BackgroundColor3=Color3.fromRGB(27,25,38);hud.BackgroundTransparency=0.24;hud.Parent=gui;corner(hud,16)
local hudStroke=Instance.new("UIStroke");hudStroke.Color=Color3.fromRGB(186,166,214);hudStroke.Transparency=0.78;hudStroke.Thickness=1;hudStroke.Parent=hud
local levelLabel=label(hud,"NÍVEL 1  •  AVENTUREIRO",UDim2.new(1,-18,0,20),UDim2.fromOffset(10,6),12)
local xpLabel=label(hud,"XP 0  •  0 PONTOS",UDim2.new(1,-18,0,16),UDim2.fromOffset(10,25),9)
local healthFill=bar(hud,"Health",49,Color3.fromRGB(195,60,78))
local staminaFill=bar(hud,"Stamina",64,Color3.fromRGB(69,185,142))
local energyFill=bar(hud,"Energy",79,Color3.fromRGB(133,102,222))
local bars={Health=healthFill,Stamina=staminaFill,Energy=energyFill}
local function updateBar(name:string,value:number,max:number)
    local fill=bars[name];if not fill then return end
    fill.Size=UDim2.fromScale(math.clamp(value/math.max(1,max),0,1),1)
end
local function applyHudScale(value:number)
    hud.Size=UDim2.fromOffset(218*value,92*value)
    levelLabel.TextSize=12*value;xpLabel.TextSize=9*value
end
local function classLabel():string
    if player:GetAttribute("EclipseOwner")==true then return "DONO" end
    local names={Archer="ARQUEIRO",Warrior="GUERREIRO",Tank="TANQUE",Mage="MAGO",Necromancer="NECROMANTE",Assassin="ASSASSINO",Medic="MÉDICO",Miner="MINERADOR",BeastTamer="DOMADOR",Smith="FERREIRO"}
    return names[tostring(player:GetAttribute("EclipseClass") or "")] or "SEM CLASSE"
end
local function updateProfile(p:any)
    profile=p
    levelLabel.Text="NÍVEL "..tostring(p.Level or 1).."  •  "..classLabel()
    xpLabel.Text="XP "..tostring(p.XP or 0).."  •  "..tostring(p.SkillPoints or 0).." PONTOS"
end
player:GetAttributeChangedSignal("EclipseClass"):Connect(function() updateProfile(profile) end)
player:GetAttributeChangedSignal("EclipseOwner"):Connect(function() updateProfile(profile) end)
local function bindCharacter(character:Model)
    local humanoid=character:WaitForChild("Humanoid",10) :: Humanoid?
    if not humanoid then return end
    local function updateHealth()
        updateBar("Health",humanoid.Health,humanoid.MaxHealth)
    end
    humanoid.HealthChanged:Connect(updateHealth)
    humanoid:GetPropertyChangedSignal("MaxHealth"):Connect(updateHealth)
    updateHealth()
end
if player.Character then task.spawn(bindCharacter,player.Character) end
player.CharacterAdded:Connect(bindCharacter)
local function updateStamina()
    updateBar("Stamina",player:GetAttribute("EclipseStamina") or 100,player:GetAttribute("EclipseMaxStamina") or 100)
end
player:GetAttributeChangedSignal("EclipseStamina"):Connect(updateStamina)
player:GetAttributeChangedSignal("EclipseMaxStamina"):Connect(updateStamina)
updateStamina()
local combatFolder=ReplicatedStorage:WaitForChild("EclipseCombat")
local combatFeedback=combatFolder:WaitForChild("Feedback") :: RemoteEvent
combatFeedback.OnClientEvent:Connect(function(kind,a,b)
    if kind=="Energy" then updateBar("Energy",tonumber(a) or 0,tonumber(b) or 100) end
end)
local profileFolder=ReplicatedStorage:WaitForChild("EclipseRPG")
profileFolder:WaitForChild("ProfileChanged").OnClientEvent:Connect(updateProfile)
updateProfile(profile)

local settingsButton=Instance.new("TextButton");settingsButton.Size=UDim2.fromOffset(42,42);settingsButton.Position=UDim2.new(1,-54,0,12)
settingsButton.BackgroundColor3=Color3.fromRGB(35,31,48);settingsButton.BackgroundTransparency=0.2;settingsButton.Text="⚙";settingsButton.TextSize=20
settingsButton.TextColor3=Color3.fromRGB(245,240,255);settingsButton.Parent=gui;corner(settingsButton,15)
local settingsStroke=Instance.new("UIStroke");settingsStroke.Color=Color3.fromRGB(186,166,214);settingsStroke.Transparency=0.78;settingsStroke.Parent=settingsButton

local panel=Instance.new("ScrollingFrame");panel.Name="PlayerOptions";panel.Size=UDim2.new(0.88,0,0.74,0)
panel.Position=UDim2.new(0.06,0,0.13,0);panel.BackgroundColor3=Color3.fromRGB(17,15,27)
panel.BackgroundTransparency=0.02;panel.ScrollBarThickness=4;panel.CanvasSize=UDim2.fromOffset(0,600)
panel.Visible=false;panel.Parent=gui;corner(panel,16)
local constraint=Instance.new("UISizeConstraint");constraint.MaxSize=Vector2.new(440,650);constraint.Parent=panel
local padding=Instance.new("UIPadding");padding.PaddingTop=UDim.new(0,14);padding.PaddingBottom=UDim.new(0,12);padding.PaddingLeft=UDim.new(0,14);padding.PaddingRight=UDim.new(0,14);padding.Parent=panel
local list=Instance.new("UIListLayout");list.Padding=UDim.new(0,9);list.SortOrder=Enum.SortOrder.LayoutOrder;list.Parent=panel
list:GetPropertyChangedSignal("AbsoluteContentSize"):Connect(function() panel.CanvasSize=UDim2.fromOffset(0,list.AbsoluteContentSize.Y+24) end)
local function section(text:string)
    local l=label(panel,text,UDim2.new(1,0,0,24),UDim2.new(),13);l.TextColor3=Color3.fromRGB(200,172,247)
end
local function actionButton(text:string,callback:()->())
    local b=Instance.new("TextButton");b.Size=UDim2.new(1,0,0,40);b.BackgroundColor3=Color3.fromRGB(47,39,66)
    b.Text=text;b.TextColor3=Color3.fromRGB(247,243,255);b.TextSize=12;b.Font=Enum.Font.GothamSemibold;b.Parent=panel;corner(b,9)
    b.Activated:Connect(callback);return b
end
local function slider(name:string,min:number,max:number,value:number,suffix:string,callback:(number)->())
    local wrap=Instance.new("Frame");wrap.Size=UDim2.new(1,0,0,48);wrap.BackgroundTransparency=1;wrap.Parent=panel
    local txt=label(wrap,name..": "..tostring(value)..suffix,UDim2.new(1,0,0,18),UDim2.new(),11)
    local minus=Instance.new("TextButton");minus.Size=UDim2.new(0.18,0,0,26);minus.Position=UDim2.new(0,0,0,20)
    minus.BackgroundColor3=Color3.fromRGB(53,46,70);minus.Text="−";minus.TextColor3=Color3.new(1,1,1);minus.TextSize=19;minus.Parent=wrap;corner(minus,7)
    local plus=Instance.new("TextButton");plus.Size=UDim2.new(0.18,0,0,26);plus.Position=UDim2.new(0.82,0,0,20)
    plus.BackgroundColor3=Color3.fromRGB(53,46,70);plus.Text="+";plus.TextColor3=Color3.new(1,1,1);plus.TextSize=19;plus.Parent=wrap;corner(plus,7)
    local current=value
    local function change(direction:number)
        current=math.clamp(math.floor((current+direction*(max-min)/10)*100+0.5)/100,min,max)
        txt.Text=name..": "..tostring(current)..suffix
        callback(current)
    end
    minus.Activated:Connect(function() change(-1) end)
    plus.Activated:Connect(function() change(1) end)
end

section("ECLIPSE  •  CONFIGURAÇÕES")
local chestButton:TextButton
chestButton=actionButton("Pular cutscene de baú: "..(settings.SkipChestCutscene and "SIM" or "NÃO"),function()
    settings.SkipChestCutscene=not settings.SkipChestCutscene
    chestButton.Text="Pular cutscene de baú: "..(settings.SkipChestCutscene and "SIM" or "NÃO")
    updateSettings:FireServer(settings)
end)
slider("Campo de visão (FOV)",60,100,settings.CameraFOV,"°",function(v)
    settings.CameraFOV=v
    if Workspace.CurrentCamera then Workspace.CurrentCamera.FieldOfView=v end
    updateSettings:FireServer(settings)
end)
slider("Sensibilidade da câmera",0.5,2,settings.CameraSensitivity,"x",function(v)
    settings.CameraSensitivity=v;updateSettings:FireServer(settings)
end)
slider("Sensibilidade de mira",0.35,2.5,settings.AimSensitivity,"x",function(v)
    settings.AimSensitivity=v;updateSettings:FireServer(settings)
end)
section("HUD  •  SALVAMENTO MANUAL")
slider("Tamanho da HUD",0.8,1.25,settings.MobileHUDScale,"x",function(v)
    settings.MobileHUDScale=v
    hudDirty=math.abs(v-savedHUDScale)>0.001
    applyHudScale(v)
end)

local prompt=Instance.new("Frame");prompt.Name="UnsavedHUDPrompt";prompt.Size=UDim2.new(0.88,0,0,190)
prompt.Position=UDim2.new(0.06,0,0.5,-95);prompt.BackgroundColor3=Color3.fromRGB(24,20,36);prompt.Visible=false;prompt.ZIndex=50;prompt.Parent=gui;corner(prompt,16)
local promptTitle=Instance.new("TextLabel");promptTitle.Size=UDim2.new(1,-24,0,48);promptTitle.Position=UDim2.fromOffset(12,10)
promptTitle.BackgroundTransparency=1;promptTitle.Text="ALTERAÇÕES NÃO SALVAS";promptTitle.TextColor3=Color3.fromRGB(255,229,192)
promptTitle.Font=Enum.Font.GothamBlack;promptTitle.TextSize=17;promptTitle.ZIndex=51;promptTitle.Parent=prompt
local promptBody=Instance.new("TextLabel");promptBody.Size=UDim2.new(1,-24,0,46);promptBody.Position=UDim2.fromOffset(12,56)
promptBody.BackgroundTransparency=1;promptBody.Text="Você alterou o tamanho da HUD. Deseja salvar antes de fechar as configurações?"
promptBody.TextColor3=Color3.fromRGB(224,216,239);promptBody.TextWrapped=true;promptBody.Font=Enum.Font.Gotham;promptBody.TextSize=12;promptBody.ZIndex=51;promptBody.Parent=prompt
local function promptButton(text:string,x:number,color:Color3,callback:()->())
    local b=Instance.new("TextButton");b.Size=UDim2.new(0.43,0,0,40);b.Position=UDim2.new(x,0,1,-52)
    b.BackgroundColor3=color;b.Text=text;b.TextColor3=Color3.new(1,1,1);b.Font=Enum.Font.GothamBold;b.TextSize=12;b.ZIndex=51;b.Parent=prompt;corner(b,9)
    b.Activated:Connect(callback)
end
local pendingClose=false
local function attemptClose()
    if hudDirty then pendingClose=true;prompt.Visible=true else panel.Visible=false end
end
promptButton("SALVAR",0.04,Color3.fromRGB(90,61,139),function()
    saveHUD:FireServer(settings.MobileHUDScale)
end)
promptButton("NÃO SALVAR",0.53,Color3.fromRGB(85,49,59),function()
    settings.MobileHUDScale=savedHUDScale;applyHudScale(savedHUDScale);hudDirty=false;prompt.Visible=false
    if pendingClose then panel.Visible=false end;pendingClose=false
end)
section("CÓDIGOS • RESGATE DE RECOMPENSAS")
local codeBox=Instance.new("TextBox");codeBox.Size=UDim2.new(1,0,0,42);codeBox.BackgroundColor3=Color3.fromRGB(37,33,49)
codeBox.PlaceholderText="Digite seu código aqui";codeBox.Text="";codeBox.ClearTextOnFocus=false
codeBox.TextColor3=Color3.new(1,1,1);codeBox.PlaceholderColor3=Color3.fromRGB(158,151,175)
codeBox.Font=Enum.Font.GothamBold;codeBox.TextSize=14;codeBox.TextXAlignment=Enum.TextXAlignment.Center
codeBox.Parent=panel;corner(codeBox,9)
local codeStatus=label(panel,"Códigos de lançamento e Natal. Cada código pode ser usado uma vez por conta.",UDim2.new(1,0,0,34),UDim2.new(),10)
codeStatus.TextWrapped=true;codeStatus.TextColor3=Color3.fromRGB(193,183,211)
local redeemButton:TextButton
redeemButton=actionButton("RESGATAR CÓDIGO",function()
    local value=string.upper(codeBox.Text:gsub("%s+",""))
    if value=="" then codeStatus.Text="Digite um código primeiro.";return end
    redeemButton.Active=false;redeemButton.Text="VALIDANDO..."
    task.spawn(function()
        local ok,success,message=pcall(function() return redeemCode:InvokeServer(value) end)
        if ok then codeStatus.Text=tostring(message or (success and "Código resgatado!" or "Código inválido."))
        else codeStatus.Text="Falha de conexão. Tente novamente." end
        redeemButton.Active=true;redeemButton.Text="RESGATAR CÓDIGO"
    end)
end)

actionButton("FECHAR CONFIGURAÇÕES",attemptClose)
saveHUD.OnClientEvent:Connect(function(value)
    savedHUDScale=value;settings.MobileHUDScale=value;hudDirty=false;prompt.Visible=false
    if pendingClose then panel.Visible=false end;pendingClose=false
end)
updateSettings.OnClientEvent:Connect(function(updated)
    if typeof(updated)=="table" then settings.SkipChestCutscene=updated.SkipChestCutscene;settings.CameraFOV=updated.CameraFOV;settings.AimSensitivity=updated.AimSensitivity;settings.CameraSensitivity=updated.CameraSensitivity end
end)
settingsButton.Activated:Connect(function()
    if panel.Visible then attemptClose() else panel.Visible=true end
end)
local camera=Workspace.CurrentCamera
if camera then camera.FieldOfView=settings.CameraFOV end
applyHudScale(savedHUDScale)
if not UserInputService.TouchEnabled then hud.Position=UDim2.fromOffset(20,20) end
