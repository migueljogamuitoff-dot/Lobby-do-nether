--!strict
-- ECLIPSE | Touch/keyboard controls for class combat abilities.
local Players=game:GetService("Players")
local ReplicatedStorage=game:GetService("ReplicatedStorage")
local UserInputService=game:GetService("UserInputService")
local player=Players.LocalPlayer
local folder=ReplicatedStorage:WaitForChild("EclipseClassCombat")
local action=folder:WaitForChild("Action") :: RemoteEvent
local feedback=folder:WaitForChild("Feedback") :: RemoteEvent
local gui=Instance.new("ScreenGui");gui.Name="EclipseClassCombatHUD";gui.ResetOnSpawn=false;gui.DisplayOrder=36;gui.Parent=player:WaitForChild("PlayerGui")
local frame=Instance.new("Frame");frame.Name="ClassAbilities";frame.Size=UDim2.fromOffset(154,250);frame.Position=UDim2.new(1,-166,0.22,0);frame.BackgroundColor3=Color3.fromRGB(19,16,31);frame.BackgroundTransparency=0.12;frame.Parent=gui
local round=Instance.new("UICorner");round.CornerRadius=UDim.new(0,13);round.Parent=frame
local pad=Instance.new("UIPadding");pad.PaddingTop=UDim.new(0,6);pad.PaddingLeft=UDim.new(0,8);pad.PaddingRight=UDim.new(0,8);pad.Parent=frame
local layout=Instance.new("UIListLayout");layout.Padding=UDim.new(0,4);layout.SortOrder=Enum.SortOrder.LayoutOrder;layout.Parent=frame
local title=Instance.new("TextLabel");title.Size=UDim2.new(1,0,0,20);title.BackgroundTransparency=1;title.Text="HABILIDADES";title.TextColor3=Color3.fromRGB(222,194,255);title.Font=Enum.Font.GothamBlack;title.TextSize=11;title.LayoutOrder=0;title.Parent=frame
local buttons:{[string]:TextButton}={}
local function make(name:string,text:string,order:number,callback:()->(),hold:boolean?)
 local b=Instance.new("TextButton");b.Name=name;b.Size=UDim2.new(1,0,0,31);b.LayoutOrder=order;b.BackgroundColor3=Color3.fromRGB(62,45,86);b.Text=text;b.TextColor3=Color3.new(1,1,1);b.Font=Enum.Font.GothamBold;b.TextSize=11;b.Parent=frame
 local c=Instance.new("UICorner");c.CornerRadius=UDim.new(0,8);c.Parent=b
 if hold then
  b.InputBegan:Connect(function(input) if input.UserInputType==Enum.UserInputType.Touch or input.UserInputType==Enum.UserInputType.MouseButton1 then callback() end end)
  b.InputEnded:Connect(function(input) if input.UserInputType==Enum.UserInputType.Touch or input.UserInputType==Enum.UserInputType.MouseButton1 then action:FireServer("ShieldEnd") end end)
 else b.Activated:Connect(callback) end
 buttons[name]=b;return b
end
make("Parry","PARRY  •  E",1,function() action:FireServer("ParryStart") end)
make("Shield","ESCUDO  •  G",2,function() action:FireServer("ShieldStart") end,true)
make("Throw","ARREMESSAR ESPADA  •  T",3,function() action:FireServer("ThrowSword") end)
make("Arrow","ARCO  •  B",4,function() action:FireServer("ShootArrow") end)
make("Fire","FOGO  •  4",5,function() action:FireServer("CastSpell","Fire") end)
make("Frost","GELO  •  5",6,function() action:FireServer("CastSpell","Frost") end)
make("Arcane","ARCANO  •  6",7,function() action:FireServer("CastSpell","Arcane") end)
make("Summon","INVOCAR  •  V",8,function() action:FireServer("Summon") end)
make("ShadowStep","PASSO SOMBRIO  •  7",9,function() action:FireServer("AssassinSkill","ShadowStep") end)
make("SmokeVeil","VÉU  •  8",10,function() action:FireServer("AssassinSkill","SmokeVeil") end)
make("Execution","EXECUÇÃO  •  9",11,function() action:FireServer("AssassinSkill","Execution") end)
local function refresh()
 local class=player:GetAttribute("EclipseOwner")==true and "Owner" or tostring(player:GetAttribute("EclipseClass") or "")
 buttons.Shield.Visible=class=="Tank" or class=="Owner"
 buttons.Throw.Visible=class=="Warrior" or class=="Owner"
 buttons.Arrow.Visible=class=="Archer" or class=="Owner"
 for _,id in ipairs({"Fire","Frost","Arcane"}) do buttons[id].Visible=class=="Mage" or class=="Owner" end
 buttons.Summon.Visible=class=="Necromancer" or class=="Owner"
 buttons.ShadowStep.Visible=class=="Assassin" or class=="Owner"
 buttons.SmokeVeil.Visible=class=="Assassin" or class=="Owner"
 buttons.Execution.Visible=class=="Assassin" or class=="Owner"
 frame.Visible=class~=""
 local count=1
 for _,b in ipairs(frame:GetChildren()) do if b:IsA("TextButton") and b.Visible then count+=1 end end
 frame.Size=UDim2.fromOffset(154,30+count*36)
end
for _,attribute in ipairs({"EclipseClass","EclipseOwner"}) do player:GetAttributeChangedSignal(attribute):Connect(refresh) end
refresh()
UserInputService.InputBegan:Connect(function(input,processed)
 if processed then return end
 if input.KeyCode==Enum.KeyCode.E then action:FireServer("ParryStart")
 elseif input.KeyCode==Enum.KeyCode.G then action:FireServer("ShieldStart")
 elseif input.KeyCode==Enum.KeyCode.T then action:FireServer("ThrowSword")
 elseif input.KeyCode==Enum.KeyCode.B then action:FireServer("ShootArrow")
 elseif input.KeyCode==Enum.KeyCode.Four then action:FireServer("CastSpell","Fire")
 elseif input.KeyCode==Enum.KeyCode.Five then action:FireServer("CastSpell","Frost")
 elseif input.KeyCode==Enum.KeyCode.Six then action:FireServer("CastSpell","Arcane")
 elseif input.KeyCode==Enum.KeyCode.V then action:FireServer("Summon")
 elseif input.KeyCode==Enum.KeyCode.Seven then action:FireServer("AssassinSkill","ShadowStep")
 elseif input.KeyCode==Enum.KeyCode.Eight then action:FireServer("AssassinSkill","SmokeVeil")
 elseif input.KeyCode==Enum.KeyCode.Nine then action:FireServer("AssassinSkill","Execution") end
end)
UserInputService.InputEnded:Connect(function(input)
 if input.KeyCode==Enum.KeyCode.G then action:FireServer("ShieldEnd") end
end)
feedback.OnClientEvent:Connect(function(kind:any,value:any,remaining:any)
 if kind=="ParrySuccess" then
  local old=buttons.Parry.Text;buttons.Parry.Text="PARRY PERFEITO!";buttons.Parry.BackgroundColor3=Color3.fromRGB(49,139,105)
  task.delay(0.8,function() if buttons.Parry.Parent then buttons.Parry.Text=old;buttons.Parry.BackgroundColor3=Color3.fromRGB(62,45,86) end end)
 elseif kind=="Cooldown" then
  local map={ThrowSword={"Throw"},Arrow={"Arrow"},Spell={"Fire","Frost","Arcane"},Summon={"Summon"},Parry={"Parry"},Assassin_SmokeVeil={"SmokeVeil"},Assassin_ShadowStep={"ShadowStep"},Assassin_Execution={"Execution"}}
  local ids=map[tostring(value)]
  if ids then
   local originals={Throw="ARREMESSAR ESPADA  •  T",Arrow="ARCO  •  B",Fire="FOGO  •  4",Frost="GELO  •  5",Arcane="ARCANO  •  6",Summon="INVOCAR  •  V",Parry="PARRY  •  E",SmokeVeil="VÉU  •  8",ShadowStep="PASSO SOMBRIO  •  7",Execution="EXECUÇÃO  •  9"}
   local seconds=math.max(0,tonumber(remaining) or 0);local untilAt=os.clock()+seconds
   for _,id in ipairs(ids) do
    local b=buttons[id]
    if b then
     b.Text="RECARGA "..math.ceil(seconds).."s"
     task.spawn(function() while b.Parent and os.clock()<untilAt do task.wait(0.2);b.Text="RECARGA "..math.ceil(math.max(0,untilAt-os.clock())).."s" end;if b.Parent then b.Text=originals[id] end end)
    end
   end
  end
 elseif kind=="Ability" then
  local old=title.Text;title.Text=tostring(value);task.delay(1.3,function() if title.Parent then title.Text=old end end)
 elseif kind=="SummonLimit" then title.Text="LIMITE: 2 SERVOS";task.delay(1.4,function() if title.Parent then title.Text="HABILIDADES" end end)
 elseif kind=="NeedWeapon" then title.Text=player:GetAttribute("EclipseClass")=="Archer" and "EQUIPE UM ARCO" or "EQUIPE UMA ARMA";task.delay(1.4,function() if title.Parent then title.Text="HABILIDADES" end end)
 elseif kind=="NeedTarget" then title.Text="NENHUM ALVO PRÓXIMO";task.delay(1.4,function() if title.Parent then title.Text="HABILIDADES" end end)
 end
end)
