--!strict
-- ECLIPSE | Visual off-hand blade for dual-wield weapons.
local Players=game:GetService("Players")
local player=Players.LocalPlayer
local function clear(character:Model)
    local old=character:FindFirstChild("EclipseOffhandBlade")
    if old then old:Destroy() end
end
local function add(character:Model,tool:Tool)
    clear(character)
    local hand=character:FindFirstChild("LeftHand") :: BasePart?
    if not hand then return end
    local model=Instance.new("Model");model.Name="EclipseOffhandBlade";model.Parent=character
    local handle=Instance.new("Part");handle.Name="OffhandGrip";handle.Size=Vector3.new(0.26,0.28,0.85)
    handle.Color=Color3.fromRGB(64,49,52);handle.Material=Enum.Material.Wood
    handle.CanCollide=false;handle.Massless=true;handle.CFrame=hand.CFrame*CFrame.new(0,-0.3,0)*CFrame.Angles(math.rad(-90),0,math.rad(180));handle.Parent=model
    local blade=Instance.new("Part");blade.Name="OffhandBlade";blade.Size=Vector3.new(0.23,3.5,0.12)
    blade.Color=Color3.fromRGB(180,194,240);blade.Material=Enum.Material.Metal
    blade.CanCollide=false;blade.Massless=true;blade.CFrame=handle.CFrame*CFrame.new(0,1.95,0);blade.Parent=model
    local guard=Instance.new("Part");guard.Name="OffhandGuard";guard.Size=Vector3.new(0.95,0.14,0.2)
    guard.Color=Color3.fromRGB(144,118,189);guard.Material=Enum.Material.Metal
    guard.CanCollide=false;guard.Massless=true;guard.CFrame=handle.CFrame*CFrame.new(0,0.38,0);guard.Parent=model
    local gem=Instance.new("Part");gem.Name="MoonGem";gem.Shape=Enum.PartType.Ball;gem.Size=Vector3.new(0.3,0.3,0.2)
    gem.Color=Color3.fromRGB(178,137,255);gem.Material=Enum.Material.Neon
    gem.CanCollide=false;gem.Massless=true;gem.CFrame=guard.CFrame*CFrame.new(0,0,-0.12);gem.Parent=model
    for _,p in ipairs({blade,guard,gem}) do local weld=Instance.new("WeldConstraint");weld.Part0=handle;weld.Part1=p;weld.Parent=p end
    local weld=Instance.new("WeldConstraint");weld.Part0=hand;weld.Part1=handle;weld.Parent=handle
end
local function bind(character:Model)
    clear(character)
    local function inspect(child:Instance)
        if child:IsA("Tool") and child:GetAttribute("WeaponType")=="Dual" then task.wait();add(character,child) end
    end
    character.ChildAdded:Connect(inspect)
    character.ChildRemoved:Connect(function(child) if child:IsA("Tool") then clear(character) end end)
    for _,child in ipairs(character:GetChildren()) do inspect(child) end
end
if player.Character then task.spawn(bind,player.Character) end
player.CharacterAdded:Connect(bind)
