--!strict
-- ECLIPSE | Procedural kingdom capitals, villages, churches and NPC routine markers.
local ReplicatedStorage=game:GetService("ReplicatedStorage")
local Workspace=game:GetService("Workspace")
local CollectionService=game:GetService("CollectionService")
local Catalog=require(ReplicatedStorage:WaitForChild("Shared"):WaitForChild("EclipseDynastyCatalog"))
local generated=Workspace:WaitForChild("EclipseGeneratedWorld",120)
if not generated then warn("[ECLIPSE] Civilization builder: world not found.");return end
local started=os.clock()
while generated.Parent and generated:GetAttribute("WorldReady")~=true and os.clock()-started<120 do task.wait(0.2) end
if generated:GetAttribute("WorldReady")~=true then warn("[ECLIPSE] Civilization builder: world not ready.");return end
if Workspace:FindFirstChild("EclipseCivilizations") then return end
local folder=Instance.new("Folder");folder.Name="EclipseCivilizations";folder.Parent=Workspace
local markers=Instance.new("Folder");markers.Name="RoutineMarkers";markers.Parent=folder
local function part(parent:Instance,name:string,size:Vector3,cf:CFrame,color:Color3,material:Enum.Material,anchored:boolean?)
    local p=Instance.new("Part");p.Name=name;p.Size=size;p.CFrame=cf;p.Color=color;p.Material=material
    p.Anchored=anchored~=false;p.TopSurface=Enum.SurfaceType.Smooth;p.BottomSurface=Enum.SurfaceType.Smooth
    p.CanCollide=true;p.CastShadow=true;p.Parent=parent;return p
end
local function ground(position:Vector3)
    local hit=Workspace:Raycast(position+Vector3.new(0,160,0),Vector3.new(0,-340,0))
    return hit and hit.Position or position
end
local function marker(name:string,position:Vector3,kingdom:string,kind:string)
    local p=Instance.new("Part");p.Name=name;p.Size=Vector3.new(1,1,1);p.Position=ground(position)+Vector3.new(0,1,0)
    p.Transparency=1;p.Anchored=true;p.CanCollide=false;p.CanTouch=false;p.CanQuery=false;p.Parent=markers
    p:SetAttribute("Kingdom",kingdom);p:SetAttribute("Routine",kind);CollectionService:AddTag(p,"EclipseNPCPoint")
    return p
end
local function tree(parent:Instance,pos:Vector3)
    local base=ground(pos)
    part(parent,"OldTreeTrunk",Vector3.new(1.8,8,1.8),CFrame.new(base+Vector3.new(0,4,0)),Color3.fromRGB(91,65,45),Enum.Material.Wood)
    local crown=part(parent,"TreeCanopy",Vector3.new(9,9,9),CFrame.new(base+Vector3.new(0,9,0)),Color3.fromRGB(53,105,67),Enum.Material.Grass)
    crown.Shape=Enum.PartType.Ball
end
local function house(parent:Instance,center:Vector3,body:Color3,roof:Color3,name:string)
    local base=ground(center)
    part(parent,name.."_Walls",Vector3.new(15,10,13),CFrame.new(base+Vector3.new(0,5,0)),body,Enum.Material.WoodPlanks)
    local roofPart=part(parent,name.."_Roof",Vector3.new(17,2,15),CFrame.new(base+Vector3.new(0,11,0))*CFrame.Angles(0,0,0),roof,Enum.Material.Slate)
    part(parent,name.."_Door",Vector3.new(2.4,5.5,0.35),CFrame.new(base+Vector3.new(0,2.8,-6.7)),Color3.fromRGB(56,35,29),Enum.Material.Wood)
    for x=-1,1,2 do
        local w=part(parent,name.."_Window",Vector3.new(1.4,1.6,0.3),CFrame.new(base+Vector3.new(x*5,6,-6.8)),Color3.fromRGB(125,192,211),Enum.Material.Glass)
        w.Transparency=0.28
    end
end
local function buildKingdom(id:string,definition:any)
    local city=Instance.new("Model");city.Name=id;city.Parent=folder
    local center=ground(definition.Position)
    local stone=definition.Color:Lerp(Color3.fromRGB(47,43,55),0.35)
    local field=part(city,"MainPlaza",Vector3.new(70,1,70),CFrame.new(center+Vector3.new(0,0.25,0)),Color3.fromRGB(91,88,82),Enum.Material.Cobblestone)
    field.CanCollide=true
    -- Castle keep with four towers and banners.
    part(city,"RoyalKeep",Vector3.new(36,25,30),CFrame.new(center+Vector3.new(0,12.5,-38)),stone,Enum.Material.Brick)
    part(city,"KeepRoof",Vector3.new(40,3,34),CFrame.new(center+Vector3.new(0,26.5,-38)),definition.Color,Enum.Material.Slate)
    for x=-1,1,2 do for z=-1,1,2 do
        local tower=part(city,"RoyalTower",Vector3.new(8,33,8),CFrame.new(center+Vector3.new(x*18,16.5,-38+z*15)),stone,Enum.Material.Brick)
        local cap=part(city,"TowerCap",Vector3.new(10,4,10),tower.CFrame*CFrame.new(0,18.5,0),definition.Color,Enum.Material.Slate);cap.Shape=Enum.PartType.Ball
        local flag=part(city,"KingdomBanner",Vector3.new(0.25,8,4),tower.CFrame*CFrame.new(0,10,-5),definition.Color,Enum.Material.Fabric)
        flag.CanCollide=false
    end end
    part(city,"RoyalGate",Vector3.new(12,12,1.5),CFrame.new(center+Vector3.new(0,6,-22)),Color3.fromRGB(75,48,33),Enum.Material.Wood)
    -- Defensive walls and gate towers around the town.
    for _,spec in ipairs({
        {Vector3.new(0,5,100),Vector3.new(230,10,5)},
        {Vector3.new(0,5,-100),Vector3.new(230,10,5)},
        {Vector3.new(100,5,0),Vector3.new(5,10,200)},
        {Vector3.new(-100,5,0),Vector3.new(5,10,200)},
    }) do
        part(city,"StoneWall",spec[2],CFrame.new(center+spec[1]),stone,Enum.Material.Brick)
    end
    for x=-1,1,2 do for z=-1,1,2 do
        local tower=part(city,"WallWatchtower",Vector3.new(12,18,12),CFrame.new(center+Vector3.new(x*99,9,z*99)),stone,Enum.Material.Brick)
        part(city,"WatchRoof",Vector3.new(14,3,14),tower.CFrame*CFrame.new(0,10,0),definition.Color,Enum.Material.Slate)
    end end
    -- Workshops, homes, tavern, market, stables and granary.
    local sites={
        {Vector3.new(-45,0,38),Color3.fromRGB(146,111,80),Color3.fromRGB(77,48,43),"Blacksmith"},
        {Vector3.new(45,0,38),Color3.fromRGB(174,145,108),Color3.fromRGB(73,66,88),"Tavern"},
        {Vector3.new(-52,0,-8),Color3.fromRGB(118,142,105),Color3.fromRGB(64,81,55),"MarketHall"},
        {Vector3.new(52,0,-8),Color3.fromRGB(151,128,100),Color3.fromRGB(91,55,42),"Stable"},
        {Vector3.new(-48,0,-63),Color3.fromRGB(164,139,111),Color3.fromRGB(69,64,91),"HouseA"},
        {Vector3.new(48,0,-63),Color3.fromRGB(154,134,109),Color3.fromRGB(83,62,47),"HouseB"},
        {Vector3.new(-45,0,72),Color3.fromRGB(132,117,103),Color3.fromRGB(74,54,69),"HouseC"},
        {Vector3.new(45,0,72),Color3.fromRGB(135,147,118),Color3.fromRGB(76,75,54),"Granary"},
    }
    for _,s in ipairs(sites) do house(city,center+s[1],s[2],s[3],id.."_"..s[4]) end
    -- A small farm with crop rows beside each settlement.
    for row=1,4 do
        for col=1,5 do
            local crop=part(city,"CropRow",Vector3.new(2,1.6,6),CFrame.new(center+Vector3.new(-85+col*4,1,-10+row*8)),Color3.fromRGB(84,145,64),Enum.Material.Grass)
            crop.Shape=Enum.PartType.Ball
        end
    end
    for _,offset in ipairs({Vector3.new(-85,0,-72),Vector3.new(85,0,-72),Vector3.new(-85,0,83),Vector3.new(85,0,83)}) do tree(city,center+offset) end
    -- Church and altar are marked for real-time prayer validation.
    local churchBase=center+Vector3.new(0,0,62)
    part(city,"ChurchNave",Vector3.new(22,16,30),CFrame.new(churchBase+Vector3.new(0,8,0)),Color3.fromRGB(203,196,177),Enum.Material.Marble)
    part(city,"ChurchRoof",Vector3.new(26,3,34),CFrame.new(churchBase+Vector3.new(0,17,0)),definition.Color,Enum.Material.Slate)
    local spire=part(city,"ChurchSpire",Vector3.new(5,15,5),CFrame.new(churchBase+Vector3.new(0,25,0)),Color3.fromRGB(227,218,193),Enum.Material.Marble)
    local altar=part(city,"EclipseChurchAltar",Vector3.new(5,2,3),CFrame.new(churchBase+Vector3.new(0,2,-7)),Color3.fromRGB(228,214,178),Enum.Material.Marble)
    altar:SetAttribute("Kingdom",id);CollectionService:AddTag(altar,"EclipseChurchAltar")
    local glow=Instance.new("PointLight");glow.Color=definition.Color;glow.Brightness=1.5;glow.Range=24;glow.Parent=altar
    -- Routine nodes are kept invisible and do not collide with players.
    for i=1,8 do
        local a=(i/8)*math.pi*2
        local pos=center+Vector3.new(math.cos(a)*55,0,math.sin(a)*55)
        marker(id.."_Home_"..i,pos,id,"Home")
        marker(id.."_Work_"..i,center+Vector3.new(math.cos(a)*73,0,math.sin(a)*73),id,"Work")
    end
    marker(id.."_Tavern",center+Vector3.new(45,0,38),id,"Tavern")
    marker(id.."_Market",center+Vector3.new(-52,0,-8),id,"Market")
    marker(id.."_Capital",center+Vector3.new(0,0,-38),id,"Castle")
    city:SetAttribute("KingdomId",id);city:SetAttribute("CapitalName",definition.Capital)
    local sign=Instance.new("BillboardGui");sign.Size=UDim2.fromOffset(300,58);sign.StudsOffset=Vector3.new(0,23,0);sign.AlwaysOnTop=true;sign.Parent=spire
    local txt=Instance.new("TextLabel");txt.Size=UDim2.fromScale(1,1);txt.BackgroundTransparency=1;txt.Text=definition.Name
    txt.TextColor3=definition.Color;txt.TextStrokeTransparency=0.25;txt.Font=Enum.Font.GothamBlack;txt.TextSize=21;txt.Parent=sign
end
for id,definition in pairs(Catalog.Kingdoms) do buildKingdom(id,definition) end
-- Small neutral hamlets between capitals make the map feel inhabited.
for i=1,3 do
    local pos=Vector3.new((i-2)*45,0,0)
    local hamlet=Instance.new("Model");hamlet.Name="Hamlet_"..i;hamlet.Parent=folder
    house(hamlet,ground(pos)+Vector3.new(0,0,0),Color3.fromRGB(142,125,101),Color3.fromRGB(76,62,52),"HamletHome_"..i)
    house(hamlet,ground(pos+Vector3.new(19,0,13)),Color3.fromRGB(128,139,111),Color3.fromRGB(77,72,58),"HamletShop_"..i)
end
generated:SetAttribute("CivilizationsReady",true)
print("[ECLIPSE] Five kingdom capitals, churches, markets and village structures created.")
