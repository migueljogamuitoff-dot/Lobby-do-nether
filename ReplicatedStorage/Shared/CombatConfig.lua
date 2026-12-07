--!strict
-- ECLIPSE | Weapon archetypes, combo timing and skill definitions.
local Config = {}

Config.Weapons = {
    Fists = {Type="Fists", WalkSpeed=15, RunSpeed=23, AttackSpeed=1.0, Damage=9, Reach=6, Stance="Fists"},
    LightSword = {Type="Light", WalkSpeed=16, RunSpeed=25, AttackSpeed=1.28, Damage=13, Reach=8, Stance="Light"},
    HeavySword = {Type="Heavy", WalkSpeed=13, RunSpeed=21, AttackSpeed=0.72, Damage=25, Reach=10, Stance="Heavy"},
    DualBlades = {Type="Dual", WalkSpeed=17, RunSpeed=26, AttackSpeed=1.42, Damage=10, Reach=7, Stance="Dual"},
    Spear = {Type="Spear", WalkSpeed=15, RunSpeed=23, AttackSpeed=0.92, Damage=17, Reach=12, Stance="Spear"},
    Staff = {Type="Staff", WalkSpeed=15, RunSpeed=23, AttackSpeed=0.9, Damage=15, Reach=10, Stance="Staff"},
    Bow = {Type="Bow", WalkSpeed=15, RunSpeed=23, AttackSpeed=1.0, Damage=12, Reach=150, Stance="Bow"},
}

Config.Skills = {
    [1] = {Name="Ruptura Sombria", Cooldown=8, Cost=20, Damage=28, Radius=12, Kind="Burst"},
    [2] = {Name="Passo Fantasma", Cooldown=12, Cost=25, Damage=0, Radius=0, Kind="Dash"},
    [3] = {Name="Corte do Eclipse", Cooldown=18, Cost=40, Damage=48, Radius=16, Kind="Cleave"},
}
Config.MaxEnergy = 100
Config.EnergyRegenPerSecond = 8
Config.ComboResetSeconds = 1.15

return Config
