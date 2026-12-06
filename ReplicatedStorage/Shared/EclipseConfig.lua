--!strict
-- ECLIPSE | Shared configuration
-- Keep gameplay tuning in this module instead of scattering constants.

local Config = {}

Config.ProjectName = "ECLIPSE — ERA DOS MONSTROS"
Config.World = {
    Seed = 67321,
    GenerateOnBoot = true,
    ClearPreviousGeneratedWorld = true,
    FolderName = "EclipseGeneratedWorld",
    Origin = Vector3.new(0, 0, 0),
    Radius = 260,
    RockClusters = 34,
    GrassTuftsPerCluster = 13,
}

Config.Visual = {
    -- This is a visual-detail multiplier, NOT a render-resolution control.
    MinDetailScale = 0.30,
    MaxDetailScale = 1.00,
    DefaultDetailScale = 0.75,
    AutoAdjust = true,
    LowFpsThreshold = 27,
    RecoveryFpsThreshold = 48,
}

Config.Presets = {
    Economico = { detail = 0.30, shadows = false, particles = false, atmosphere = false, view = 90 },
    Baixo     = { detail = 0.48, shadows = false, particles = true,  atmosphere = false, view = 135 },
    Medio     = { detail = 0.68, shadows = true,  particles = true,  atmosphere = true,  view = 190 },
    Alto      = { detail = 0.86, shadows = true,  particles = true,  atmosphere = true,  view = 260 },
    Ultra     = { detail = 1.00, shadows = true,  particles = true,  atmosphere = true,  view = 360 },
}

Config.Palette = {
    RockDark = Color3.fromRGB(43, 54, 91),
    RockMid = Color3.fromRGB(73, 91, 151),
    RockLight = Color3.fromRGB(143, 159, 202),
    Grass = Color3.fromRGB(49, 174, 77),
    GrassLight = Color3.fromRGB(104, 224, 105),
    Ground = Color3.fromRGB(38, 37, 48),
}

return Config
