--!strict
-- ECLIPSE | Necromancer soul and shadow collection menu.
local Players=game:GetService("Players")
local ReplicatedStorage=game:GetService("ReplicatedStorage")
local player=Players.LocalPlayer
local folder=ReplicatedStorage:WaitForChild("EclipseNecromancy")
local getData=folder:WaitForChild("GetData") :: RemoteFunction
local action=folder:WaitForChild("Action") :: RemoteEvent
local feedback=folder:WaitForChild("Feedback") :: RemoteEvent
local data=getData:InvokeServer()
local names={AshWolf="Lobo das Cinzas",HollowStalker="Perseguidor Oco",RuinKnight="Cavaleiro da Ruína",AshenWarden="Sentinela das Cinzas",SnowGolem="Guardião do Boneco de Neve",DeathKnight="Cavaleiro Sem Cabeça",Krampus="Krampus",Santa="Papai Noel",Nutcracker="General Quebra-Nozes",Dragon="Dragão Invasor"}
local prices={AshWolf=0,HollowStalker=45,RuinKnight=120,AshenWarden=350,SnowGolem=400,DeathKnight=500,Krampus=600,Santa=800,Nutcracker=650}
local gui=Instance.new("ScreenGui");gui.Name="EclipseNecromancerMenu";gui.ResetOnSpawn=false;gui.DisplayOrder=27;gui.Parent=player:WaitForChild("PlayerGui")
local open=Instance.new("TextButton");open.Size=UDim2.fromOffset(100,38);open.Position=UDim2.new(0,14,1,-204);open.Text="☠ ALMAS";open.Font=Enum.Font.GothamBold;open.TextSize=12;open.TextColor3=Color3.new(1,1,1);open.BackgroundColor3=Color3.fromRGB(48,37,65);open.Parent=gui
local oc=Instance.new("UICorner");oc.CornerRadius=UDim.new(0,10);oc.Parent=open
local panel=Instance.new("Frame");panel.Size=UDim2.new(0.88,0,0.68,0);panel.Position=UDim2.new(0.06,0,0.16,0);panel.BackgroundColor3=Color3.fromRGB(17,14,27);panel.Visible=false;panel.Parent=gui
local pc=Instance.new("UICorner");pc.CornerRadius=UDim.new(0,14);pc.Parent=panel
local constraint=Instance.new("UISizeConstraint");constraint.MaxSize=Vector2.new(460,540);constraint.Parent=panel
local title=Instance.new("TextLabel");title.Size=UDim2.new(1,-20,0,36);title.Position=UDim2.fromOffset(10,8);title.BackgroundTransparency=1;title.TextColor3=Color3.fromRGB(225,204,255);title.Font=Enum.Font.GothamBlack;title.TextSize=18;title.Parent=panel
local close=Instance.new("TextButton");close.Size=UDim2.fromOffset(32,32);close.Position=UDim2.new(1,-42,0,8);close.Text="×";close.TextSize=23;close.TextColor3=Color3.new(1,1,1);close.BackgroundColor3=Color3.fromRGB(68,48,81);close.Parent=panel;local cc=Instance.new("UICorner");cc.CornerRadius=UDim.new(0,8);cc.Parent=close
local upgrade=Instance.new("TextButton");upgrade.Size=UDim2.new(1,-20,0,38);upgrade.Position=UDim2.fromOffset(10,48);upgrade.BackgroundColor3=Color3.fromRGB(78,54,104);upgrade.TextColor3=Color3.new(1,1,1);upgrade.Font=Enum.Font.GothamBold;upgrade.TextSize=11;upgrade.Parent=panel;local uc=Instance.new("UICorner");uc.CornerRadius=UDim.new(0,8);uc.Parent=upgrade
local scroll=Instance.new("ScrollingFrame");scroll.Size=UDim2.new(1,-20,1,-104);scroll.Position=UDim2.fromOffset(10,94);scroll.BackgroundTransparency=1;scroll.ScrollBarThickness=4;scroll.CanvasSize=UDim2.new();scroll.Parent=panel
local layout=Instance.new("UIListLayout");layout.Padding=UDim.new(0,7);layout.Parent=scroll
layout:GetPropertyChangedSignal("AbsoluteContentSize"):Connect(function() scroll.CanvasSize=UDim2.fromOffset(0,layout.AbsoluteContentSize.Y+8) end)
local function row(id:string)
 local owned=data.Unlocked and data.Unlocked[id]==true
 local current=data.Equipped==id
 local level=math.clamp(tonumber(data.ShadowLevels and data.ShadowLevels[id]) or 0,0,20)
 local frame=Instance.new("Frame");frame.Size=UDim2.new(1,-8,0,62);frame.BackgroundColor3=Color3.fromRGB(37,30,50);frame.Parent=scroll
 local rc=Instance.new("UICorner");rc.CornerRadius=UDim.new(0,9);rc.Parent=frame
 local label=Instance.new("TextLabel");label.Size=UDim2.new(0.62,0,1,-8);label.Position=UDim2.fromOffset(9,4);label.BackgroundTransparency=1;label.TextXAlignment=Enum.TextXAlignment.Left;label.TextWrapped=true;label.TextColor3=Color3.fromRGB(238,232,247);label.Font=Enum.Font.GothamSemibold;label.TextSize=12
 label.Text=names[id].."\n"..(owned and ("Nível "..level.." • DESBLOQUEADO") or ("Custo: "..prices[id].." almas"));label.Parent=frame
 local b=Instance.new("TextButton");b.Size=UDim2.new(0.31,0,0,38);b.Position=UDim2.new(0.67,0,0.5,-19);b.BackgroundColor3=Color3.fromRGB(87,58,118);b.TextColor3=Color3.new(1,1,1);b.Font=Enum.Font.GothamBold;b.TextSize=10;b.Parent=frame
 b.Text=current and "EQUIPADO" or owned and "EQUIPAR" or "DESBLOQUEAR"
 local bc=Instance.new("UICorner");bc.CornerRadius=UDim.new(0,8);bc.Parent=b
 b.Activated:Connect(function()
  if owned then action:FireServer("EquipShadow",id) else action:FireServer("UnlockShadow",id) end
 end)
end
local function render()
 for _,child in ipairs(scroll:GetChildren()) do if child~=layout then child:Destroy() end end
 title.Text="COLEÇÃO DE SOMBRAS  •  "..tostring(data.Souls or 0).." ALMAS"
 local current=data.Equipped or "AshWolf";local level=math.clamp(tonumber(data.ShadowLevels and data.ShadowLevels[current]) or 0,0,20)
 upgrade.Text=level>=20 and ("✦ "..(names[current] or current).." • NÍVEL MÁXIMO") or ("MELHORAR "..(names[current] or current).." • NV."..level.." → "..(level+1).."  |  "..(30*(level+1)).." ALMAS")
 upgrade.Active=level<20;upgrade.AutoButtonColor=level<20;upgrade.BackgroundColor3=level<20 and Color3.fromRGB(78,54,104) or Color3.fromRGB(55,49,61)
 local order={"AshWolf","HollowStalker","RuinKnight","AshenWarden","SnowGolem","DeathKnight","Dragon","Nutcracker","Krampus","Santa"}
 for _,id in ipairs(order) do row(id) end
end
local function refreshVisibility()
 local class=player:GetAttribute("EclipseClass")
 open.Visible=class=="Necromancer" or player:GetAttribute("EclipseOwner")==true
 if not open.Visible then panel.Visible=false end
end
upgrade.Activated:Connect(function() action:FireServer("UpgradeShadow") end)
open.Activated:Connect(function() panel.Visible=not panel.Visible;if panel.Visible then render() end end)
close.Activated:Connect(function() panel.Visible=false end)
feedback.OnClientEvent:Connect(function(kind,value)
 if kind=="Data" then data=value;if panel.Visible then render() end
 elseif kind=="Extracted" then title.Text="SOMBRA EXTRAÍDA: "..tostring(value)
 elseif kind=="ShadowUpgrade" then title.Text="SÚDITO MELHORADO • NÍVEL "..tostring(value);if panel.Visible then render() end
 elseif kind=="MaxShadow" then title.Text="ESTE SÚDITO JÁ ESTÁ NO NÍVEL MÁXIMO"
 elseif kind=="Failed" or kind=="NeedSouls" or kind=="Unlocked" or kind=="Duplicate" then title.Text=tostring(value) end
end)
player:GetAttributeChangedSignal("EclipseClass"):Connect(refreshVisibility)
player:GetAttributeChangedSignal("EclipseOwner"):Connect(refreshVisibility)
refreshVisibility();render()
