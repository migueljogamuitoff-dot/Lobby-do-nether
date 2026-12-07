--!strict
-- ECLIPSE | Author animation registry.
-- Paste published R15 IDs into matching slots. Empty IDs use procedural fallback.
-- Tool attribute priority: EclipseWeaponSet, EclipseWeaponType, WeaponType.
local slots = {
    "Idle","Walk","Run","Sprint","Equip","Unequip","Jump","Fall","Land",
    "ClimbIdle","ClimbUp","ClimbFast","ClimbHeavy","ClimbFail",
    "MountIdle","MountWalk","MountRun","MountJump","MountFall",
    "PlantIdle","PlantDig","PlantWater","PlantHarvest",
    "Light1","Light2","Light3","Light4","Heavy","Block","Parry","Dodge",
    "Skill1","Skill2","Skill3","Cast","Aim","Shoot",
    "WallCatch","WallKick","FlashStep1","FlashStep2","FlashStep3","RecoveryLand",
}
local sets = {
    "Fists","Sword","Light","Heavy","Dual","Bow","Staff","Shield","Dagger",
    "Spear","Grimoire","Pickaxe","Axe","Hammer","Whip","Tool","Katana","Greatsword",
    "Scythe","Crossbow","Mace","Claws","Lance","FishingRod","Hoe","Sickle",
}
local Manifest = {}
for _, setName in ipairs(sets) do
    local set = {}
    for _, slot in ipairs(slots) do set[slot] = "" end
    Manifest[setName] = set
end
Manifest.Metadata = {
    Version = 2,
    Notes = "IDs stay blank until the creator publishes their own R15 clips.",
    WeaponAttributePriority = {"EclipseWeaponSet","EclipseWeaponType","WeaponType"},
}
return Manifest
