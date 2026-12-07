--!strict
-- ECLIPSE | First playable region: Vale das Cinzas
-- ServerScriptService/Eclipse/WorldGenerator.server.lua
-- Terrain-first generation keeps the world much cheaper than a giant Part map.

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local CollectionService = game:GetService("CollectionService")
local Workspace = game:GetService("Workspace")
local Terrain = Workspace.Terrain

local Config = require(ReplicatedStorage:WaitForChild("Shared"):WaitForChild("EclipseConfig"))
local W = Config.World
local P = Config.Palette
local rng = Random.new(W.Seed)

local old = Workspace:FindFirstChild(W.FolderName)
if old then old:Destroy() end
local root = Instance.new("Folder")
root.Name = W.FolderName
root.Parent = Workspace

-- Clear only the terrain volume owned by this prototype.
Terrain:FillBlock(CFrame.new(0, -80, 0), Vector3.new(2600, 300, 2600), Enum.Material.Air)

local function terrainBall(pos: Vector3, radius: number, material: Enum.Material)
    Terrain:FillBall(pos, radius, material)
end

local function part(parent: Instance, name: string, size: Vector3, cf: CFrame, color: Color3, material: Enum.Material, shape: Enum.PartType?)
    local p = Instance.new("Part")
    p.Name = name
    p.Size = size
    p.CFrame = cf
    p.Color = color
    p.Material = material
    p.Anchored = true
    p.TopSurface = Enum.SurfaceType.Smooth
    p.BottomSurface = Enum.SurfaceType.Smooth
    p.CastShadow = true
    p.CanTouch = false
    if shape then p.Shape = shape end
    p.Parent = parent
    return p
end

local function model(parent: Instance, name: string, at: Vector3)
    local m = Instance.new("Model")
    m.Name = name
    m.Parent = parent
    m:SetAttribute("WorldPosition", at)
    return m
end

-- Broad terrain bed and layered hills: not a flat baseplate.
Terrain:FillBlock(CFrame.new(0, -42, 0), Vector3.new(1900, 80, 1900), Enum.Material.Ground)
Terrain:FillBlock(CFrame.new(0, -3, 0), Vector3.new(1700, 14, 1700), Enum.Material.Grass)

-- Rolling hills around a broad, walkable central valley.
for i = 1, 68 do
    local a = rng:NextNumber(0, math.pi * 2)
    local d = rng:NextNumber(470, 880)
    local x, z = math.cos(a) * d, math.sin(a) * d
    local radius = rng:NextNumber(65, 155)
    local height = rng:NextNumber(55, 175)
    terrainBall(Vector3.new(x, height * 0.16, z), radius, Enum.Material.Ground)
    terrainBall(Vector3.new(x, height * 0.42, z), radius * 0.83, Enum.Material.Grass)
    if i % 3 == 0 then
        terrainBall(Vector3.new(x * 1.04, height * 0.83, z * 1.04), radius * 0.54, Enum.Material.Rock)
    end
end

-- Distant dark ridgeline framing the playable valley.
for i = 1, 18 do
    local x = -900 + i * 100
    local z = (i % 2 == 0) and -850 or 850
    terrainBall(Vector3.new(x, 115 + rng:NextNumber(-25, 55), z), rng:NextNumber(115, 175), Enum.Material.Rock)
    terrainBall(Vector3.new(x, 72, z), 145, Enum.Material.Ground)
end

-- River winding from the north-east to a lake on the south-west.
local riverPoints = {
    Vector3.new(600, -4, -700), Vector3.new(470, -4, -480),
    Vector3.new(520, -4, -250), Vector3.new(300, -4, -40),
    Vector3.new(120, -4, 180), Vector3.new(-120, -4, 350),
    Vector3.new(-330, -4, 520), Vector3.new(-520, -4, 650),
}
for i = 1, #riverPoints - 1 do
    local a, b = riverPoints[i], riverPoints[i + 1]
    local mid = (a + b) * 0.5
    local length = (b - a).Magnitude
    Terrain:FillBlock(CFrame.lookAt(mid, b), Vector3.new(72, 18, length + 22), Enum.Material.Water)
    Terrain:FillBlock(CFrame.lookAt(mid - Vector3.new(0, 8, 0), b), Vector3.new(90, 18, length + 24), Enum.Material.Sand)
end
Terrain:FillBall(Vector3.new(-590, -3, 700), 155, Enum.Material.Water)
Terrain:FillBall(Vector3.new(-590, -12, 700), 165, Enum.Material.Sand)

-- Main road: a readable stone-and-dirt route linking spawn, village and ruins.
local road = model(root, "OldKingsRoad", Vector3.zero)
local roadPoints = {Vector3.new(0, 8, 520), Vector3.new(0, 8, 300), Vector3.new(40, 8, 80), Vector3.new(170, 8, -110), Vector3.new(360, 8, -260)}
for i = 1, #roadPoints - 1 do
    local a, b = roadPoints[i], roadPoints[i + 1]
    local mid = (a + b) * 0.5
    local length = (b - a).Magnitude
    part(road, "WornRoad", Vector3.new(30, 1.2, length + 8), CFrame.lookAt(mid, b), Color3.fromRGB(91, 83, 78), Enum.Material.Cobblestone)
end

-- Stylized low-poly trees, deliberately low part count per tree.
local function tree(at: Vector3, scale: number, autumn: boolean)
    local m = model(root, "AshenTree", at)
    local trunkH = 13 * scale
    part(m, "Trunk", Vector3.new(2.4, trunkH, 2.4) * scale, CFrame.new(at + Vector3.new(0, trunkH * 0.5, 0)), Color3.fromRGB(63, 47, 43), Enum.Material.Wood)
    local leafColor = autumn and Color3.fromRGB(112, 67, 63) or Color3.fromRGB(38, 91, 76)
    for tier = 1, 3 do
        local h = (10 - tier * 1.5) * scale
        local crown = part(m, "Crown", Vector3.new((12 - tier * 2) * scale, h, (12 - tier * 2) * scale),
            CFrame.new(at + Vector3.new(0, trunkH + (tier - 1) * 5 * scale, 0)) * CFrame.Angles(0, math.rad(rng:NextNumber(0, 360)), 0),
            leafColor:Lerp(Color3.fromRGB(22, 53, 57), tier * 0.13), Enum.Material.Grass)
        crown.Shape = Enum.PartType.Ball
        crown.CanCollide = false
        crown.CastShadow = true
        CollectionService:AddTag(crown, "EclipseWindLeaf")
        crown:SetAttribute("WindStrength", tier == 1 and 0.035 or 0.055)
    end
end

local function windGrassPatch(at: Vector3, scale: number)
    local patch = model(root, "WindGrassPatch", at)
    for bladeIndex = 1, 4 do
        local angle = rng:NextNumber(0, math.pi * 2)
        local offset = Vector3.new(math.cos(angle) * rng:NextNumber(0.4, 2.2) * scale, 0.65 * scale, math.sin(angle) * rng:NextNumber(0.4, 2.2) * scale)
        local blade = part(patch, "GrassBlade", Vector3.new(0.16, rng:NextNumber(0.8, 1.45) * scale, 0.13) * scale,
            CFrame.new(at + offset) * CFrame.Angles(math.rad(rng:NextNumber(-12, 12)), angle, math.rad(rng:NextNumber(-8, 8))),
            bladeIndex % 2 == 0 and Color3.fromRGB(67, 105, 66) or Color3.fromRGB(83, 126, 72), Enum.Material.Grass)
        blade.CanCollide = false
        blade.CastShadow = false
        CollectionService:AddTag(blade, "EclipseWindGrass")
        blade:SetAttribute("WindStrength", rng:NextNumber(0.12, 0.2))
        blade:SetAttribute("WindPhase", rng:NextNumber(0, math.pi * 2))
    end
end

local function windBush(at: Vector3, scale: number)
    local bush = part(root, "WindBush", Vector3.new(3.4, 2.2, 3.4) * scale,
        CFrame.new(at + Vector3.new(0, 1.05 * scale, 0)), Color3.fromRGB(43, 86, 61), Enum.Material.Grass, Enum.PartType.Ball)
    bush.CanCollide = false
    CollectionService:AddTag(bush, "EclipseWindBush")
    bush:SetAttribute("WindStrength", 0.045)
    bush:SetAttribute("WindPhase", rng:NextNumber(0, math.pi * 2))
end

-- Forest belts, leaving open sightlines in the central combat valley.
for i = 1, 112 do
    local a = rng:NextNumber(0, math.pi * 2)
    local d = rng:NextNumber(300, 780)
    local x, z = math.cos(a) * d, math.sin(a) * d
    if not (math.abs(x) < 180 and z > 80 and z < 620) then
        local treeScale = rng:NextNumber(0.75, 1.45)
        tree(Vector3.new(x, 7, z), treeScale, rng:NextNumber() < 0.24)
        if i % 2 == 0 then windGrassPatch(Vector3.new(x + rng:NextNumber(-12, 12), 7, z + rng:NextNumber(-12, 12)), rng:NextNumber(0.75, 1.2)) end
        if i % 3 == 0 then windBush(Vector3.new(x + rng:NextNumber(-18, 18), 7, z + rng:NextNumber(-18, 18)), rng:NextNumber(0.8, 1.25)) end
    end
end

-- Central settlement: six varied timber/stone buildings, lanterns and a palisade.
local village = model(root, "GreywatchVillage", Vector3.new(0, 0, 0))
local function house(at: Vector3, sx: number, sz: number, wallColor: Color3, index: number)
    local h = model(village, "House_" .. index, at)
    part(h, "StoneFoundation", Vector3.new(sx + 4, 2, sz + 4), CFrame.new(at + Vector3.new(0, 1, 0)), Color3.fromRGB(67, 66, 72), Enum.Material.Cobblestone)
    part(h, "Walls", Vector3.new(sx, 13, sz), CFrame.new(at + Vector3.new(0, 8.5, 0)), wallColor, Enum.Material.WoodPlanks)
    part(h, "RoofLeft", Vector3.new(sx * 0.58, 2.2, sz + 3), CFrame.new(at + Vector3.new(-sx * 0.25, 16, 0)) * CFrame.Angles(0, 0, math.rad(-32)), Color3.fromRGB(48, 43, 57), Enum.Material.Slate)
    part(h, "RoofRight", Vector3.new(sx * 0.58, 2.2, sz + 3), CFrame.new(at + Vector3.new(sx * 0.25, 16, 0)) * CFrame.Angles(0, 0, math.rad(32)), Color3.fromRGB(58, 47, 61), Enum.Material.Slate)
    part(h, "Door", Vector3.new(4, 8, 0.6), CFrame.new(at + Vector3.new(0, 5, -sz * 0.5 - 0.36)), Color3.fromRGB(38, 28, 26), Enum.Material.Wood)
    for side = -1, 1, 2 do
        local window = part(h, "WarmWindow", Vector3.new(2.2, 2.6, 0.35), CFrame.new(at + Vector3.new(side * sx * 0.29, 9, -sz * 0.5 - 0.4)), Color3.fromRGB(255, 174, 91), Enum.Material.Neon)
        window.CastShadow = false
    end
end

house(Vector3.new(-92, 7, 110), 30, 25, Color3.fromRGB(103, 83, 72), 1)
house(Vector3.new(90, 7, 115), 34, 26, Color3.fromRGB(88, 78, 76), 2)
house(Vector3.new(-115, 7, 205), 27, 23, Color3.fromRGB(99, 79, 69), 3)
house(Vector3.new(112, 7, 215), 28, 25, Color3.fromRGB(85, 76, 76), 4)
house(Vector3.new(0, 7, 250), 42, 32, Color3.fromRGB(91, 78, 73), 5)
house(Vector3.new(0, 7, 65), 25, 22, Color3.fromRGB(108, 85, 72), 6)

-- Village square and central bonfire.
part(village, "Square", Vector3.new(105, 1.5, 72), CFrame.new(0, 7.2, 165), Color3.fromRGB(78, 73, 78), Enum.Material.Cobblestone)
local fire = part(village, "EternalEmber", Vector3.new(3, 5, 3), CFrame.new(0, 11, 165), Color3.fromRGB(255, 112, 49), Enum.Material.Neon, Enum.PartType.Ball)
fire.CanCollide = false
fire.CastShadow = false
local light = Instance.new("PointLight")
light.Color = Color3.fromRGB(255, 128, 66)
light.Range = 28
light.Brightness = 2
light.Parent = fire

-- Ruined watchtower on a hill beyond the village.
local ruins = model(root, "BrokenWatchtower", Vector3.new(390, 0, -300))
for i = 1, 8 do
    local angle = (i / 8) * math.pi * 2
    local x, z = math.cos(angle) * 25, math.sin(angle) * 25
    local height = rng:NextNumber(17, 32)
    local column = part(ruins, "BrokenWall", Vector3.new(9, height, 7),
        CFrame.new(390 + x, 9 + height * 0.5, -300 + z) * CFrame.Angles(0, -angle, math.rad(rng:NextNumber(-4, 4))),
        Color3.fromRGB(77, 79, 91), Enum.Material.Slate)
    column:SetAttribute("EclipseDetail", true)
    CollectionService:AddTag(column, "EclipseClimbable")
end
part(ruins, "AncientSeal", Vector3.new(14, 1.5, 14), CFrame.new(390, 12, -300), Color3.fromRGB(103, 49, 147), Enum.Material.Neon, Enum.PartType.Cylinder)

-- Landmark crystals mark the first dungeon entrance.
local dungeon = model(root, "HollowGate", Vector3.new(-390, 0, -260))
for i = 1, 5 do
    local x = (i - 3) * 15
    local crystal = part(dungeon, "VoidCrystal", Vector3.new(5, rng:NextNumber(18, 34), 5),
        CFrame.new(-390 + x, 18, -260) * CFrame.Angles(0, 0, math.rad(rng:NextNumber(-12, 12))),
        Color3.fromRGB(107, 61, 174), Enum.Material.Neon)
    crystal.CanCollide = false
    crystal.CastShadow = false
end
part(dungeon, "GateLintel", Vector3.new(90, 8, 12), CFrame.new(-390, 40, -260), Color3.fromRGB(47, 43, 61), Enum.Material.Slate)

-- Player spawn marker.
local spawn = Instance.new("SpawnLocation")
spawn.Name = "EclipseSpawn"
spawn.Size = Vector3.new(12, 1, 12)
spawn.CFrame = CFrame.new(0, 9, 520)
spawn.Anchored = true
spawn.Neutral = true
spawn.Duration = 0
spawn.Transparency = 1
spawn.CanCollide = false
spawn.Parent = root

-- Spawn a clear name marker above the village.
local marker = part(root, "VillageBeacon", Vector3.new(1, 48, 1), CFrame.new(0, 44, 165), Color3.fromRGB(255, 179, 92), Enum.Material.Neon)
marker.Transparency = 0.55
marker.CanCollide = false
marker.CastShadow = false

root:SetAttribute("WorldReady",true)
print("[ECLIPSE] Vale das Cinzas generated: rolling terrain, river, forest, village, ruins and Hollow Gate.")
