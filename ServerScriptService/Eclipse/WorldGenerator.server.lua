--!strict
-- ECLIPSE | Procedural stylized rock formations
-- Place as a Script in ServerScriptService/Eclipse.

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Workspace = game:GetService("Workspace")

local Config = require(ReplicatedStorage:WaitForChild("Shared"):WaitForChild("EclipseConfig"))
local worldConfig = Config.World
local palette = Config.Palette

local random = Random.new(worldConfig.Seed)
local old = Workspace:FindFirstChild(worldConfig.FolderName)
if old and worldConfig.ClearPreviousGeneratedWorld then
    old:Destroy()
end

local root = Workspace:FindFirstChild(worldConfig.FolderName)
if not root then
    root = Instance.new("Folder")
    root.Name = worldConfig.FolderName
    root.Parent = Workspace
end

local function makePart(parent: Instance, name: string, size: Vector3, cf: CFrame, color: Color3, material: Enum.Material, shape: Enum.PartType?)
    local part = Instance.new("Part")
    part.Name = name
    part.Size = size
    part.CFrame = cf
    part.Color = color
    part.Material = material
    part.Anchored = true
    part.TopSurface = Enum.SurfaceType.Smooth
    part.BottomSurface = Enum.SurfaceType.Smooth
    part.CastShadow = true
    if shape then part.Shape = shape end
    part.Parent = parent
    return part
end

local function makeGrass(parent: Instance, position: Vector3, scale: number)
    local count = random:NextInteger(3, 5)
    for i = 1, count do
        local height = random:NextNumber(1.1, 2.6) * scale
        local width = random:NextNumber(0.16, 0.34) * scale
        local blade = Instance.new("WedgePart")
        blade.Name = "GrassBlade"
        blade:SetAttribute("EclipseDetail", true)
        blade.Size = Vector3.new(width, height, width)
        blade.CFrame = CFrame.new(position + Vector3.new(
            random:NextNumber(-0.65, 0.65) * scale,
            height * 0.5,
            random:NextNumber(-0.65, 0.65) * scale
        )) * CFrame.Angles(
            math.rad(random:NextNumber(-9, 9)),
            math.rad(random:NextNumber(0, 360)),
            math.rad(random:NextNumber(-12, 12))
        )
        blade.Color = (i % 2 == 0) and palette.Grass or palette.GrassLight
        blade.Material = Enum.Material.Grass
        blade.Anchored = true
        blade.CanCollide = false
        blade.CastShadow = false
        blade.Parent = parent
    end
end

local function makeRock(parent: Instance, position: Vector3, size: Vector3, yaw: number, tilt: number)
    local useWedge = random:NextNumber() < 0.38
    local rockClass = useWedge and Instance.new("WedgePart") or Instance.new("Part")
    rockClass.Name = "FacetedRock"
    rockClass.Size = size
    rockClass.CFrame = CFrame.new(position) * CFrame.Angles(math.rad(tilt), math.rad(yaw), math.rad(random:NextNumber(-7, 7)))
    rockClass.Color = palette[({"RockDark", "RockMid", "RockLight"})[random:NextInteger(1, 3)]]
    rockClass.Material = Enum.Material.Slate
    rockClass.Anchored = true
    rockClass.TopSurface = Enum.SurfaceType.Smooth
    rockClass.BottomSurface = Enum.SurfaceType.Smooth
    rockClass.CastShadow = true
    rockClass.Parent = parent
    local rock = rockClass
    rock.CanCollide = true
    rock.Reflectance = 0.025

    -- A narrow lighter face creates a stylized fractured-stone highlight.
    if random:NextNumber() < 0.48 then
        local seam = makePart(
            parent,
            "StoneSeam",
            Vector3.new(math.max(0.12, size.X * 0.055), size.Y * random:NextNumber(0.35, 0.8), 0.07),
            rock.CFrame * CFrame.new(size.X * 0.18, 0, -size.Z * 0.505) * CFrame.Angles(0, 0, math.rad(random:NextNumber(-18, 18))),
            palette.RockLight,
            Enum.Material.Slate
        )
        seam:SetAttribute("EclipseDetail", true)
        seam.CanCollide = false
        seam.CastShadow = false
    end

    if random:NextNumber() < 0.72 then
        makeGrass(parent, position + Vector3.new(0, size.Y * 0.5, 0), math.clamp(size.X / 8, 0.55, 1.35))
    end
    return rock
end

local function makeCluster(index: number)
    local angle = random:NextNumber(0, math.pi * 2)
    local distance = random:NextNumber(28, worldConfig.Radius)
    local center = worldConfig.Origin + Vector3.new(math.cos(angle) * distance, 0, math.sin(angle) * distance)
    local model = Instance.new("Model")
    model.Name = string.format("AncientStoneFormation_%02d", index)
    model.Parent = root

    local pieces = random:NextInteger(5, 9)
    for i = 1, pieces do
        local width = random:NextNumber(5, 12)
        local depth = random:NextNumber(4, 9)
        local height = random:NextNumber(7, 19)
        local offset = Vector3.new(random:NextNumber(-9, 9), height * 0.5, random:NextNumber(-7, 7))
        makeRock(
            model,
            center + offset,
            Vector3.new(width, height, depth),
            random:NextNumber(0, 360),
            random:NextNumber(-8, 8)
        )
    end

    for _ = 1, worldConfig.GrassTuftsPerCluster do
        local offset = Vector3.new(random:NextNumber(-13, 13), 0, random:NextNumber(-11, 11))
        makeGrass(model, center + offset, random:NextNumber(0.65, 1.15))
    end
end

-- One compact test clearing and a ring of formations. The full terrain comes later.
local ground = makePart(
    root,
    "EclipseTestGround",
    Vector3.new(620, 2, 620),
    CFrame.new(worldConfig.Origin + Vector3.new(0, -1.5, 0)),
    palette.Ground,
    Enum.Material.Ground
)
ground.CastShadow = false

for i = 1, worldConfig.RockClusters do
    makeCluster(i)
end

print(string.format("[ECLIPSE] Generated %d stylized stone formations.", worldConfig.RockClusters))
