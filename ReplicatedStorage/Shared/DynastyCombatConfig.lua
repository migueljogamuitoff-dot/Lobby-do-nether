--!strict
-- ECLIPSE | Seven exclusive combat disciplines for the two Archangels and five Demons.
local Styles={}
Styles.Aurelia={
    Id="Aurelia",Name="Lâmina Solar • Dança Celestial",Faction="Archangel",Weapon="SolarRapier",
    AttackSpeed=1.12,Damage=1.65,Reach=12,Stance="Solar",Combo={1.0,1.15,1.35,2.1},
    HitEffect="Radiance",Color=Color3.fromRGB(255,220,125),
    Skills={
        {Id="SolarPierce",Name="Perfuração Solar",Cooldown=12,Energy=26,Damage=125,Range=31,Kind="Line",Effect="Radiance"},
        {Id="JudgementRain",Name="Chuva do Julgamento",Cooldown=28,Energy=58,Damage=245,Range=29,Kind="Burst",Effect="Radiance"},
        {Id="SunAegis",Name="Égide do Sol",Cooldown=42,Energy=65,Damage=0,Range=0,Kind="Guard",Duration=4.5},
    },
}
Styles.Elyon={
    Id="Elyon",Name="Dança Prismática • Lâminas Astrais",Faction="Archangel",Weapon="AstralTwinblades",
    AttackSpeed=1.38,Damage=1.48,Reach=10,Stance="Astral",Combo={1.0,1.0,1.45,1.85},
    HitEffect="Prismatic",Color=Color3.fromRGB(132,215,255),
    Skills={
        {Id="PrismaticStep",Name="Passo Prismático",Cooldown=10,Energy=22,Damage=75,Range=17,Kind="Dash",Effect="Prismatic"},
        {Id="CreationNova",Name="Nova da Criação",Cooldown=26,Energy=55,Damage=225,Range=25,Kind="Burst",Effect="Prismatic"},
        {Id="AstralBarrier",Name="Barreira Astral",Cooldown=39,Energy=60,Damage=0,Range=0,Kind="Guard",Duration=4},
    },
}
Styles.DemonKingBlood={
    Id="DemonKingBlood",Name="Execução do Tirano • Espadão",Faction="Demon",Weapon="TyrantGreatsword",
    AttackSpeed=0.76,Damage=2.15,Reach=14,Stance="Tyrant",Combo={1.35,1.55,1.8,2.8},
    HitEffect="Rend",Color=Color3.fromRGB(151,35,49),
    Skills={
        {Id="TyrantBreaker",Name="Ruptura do Tirano",Cooldown=16,Energy=32,Damage=190,Range=17,Kind="Cleave",Effect="Rend"},
        {Id="BloodQuake",Name="Terremoto de Sangue",Cooldown=31,Energy=62,Damage=330,Range=23,Kind="Burst",Effect="Rend"},
        {Id="DemonOverlord",Name="Soberania Demoníaca",Cooldown=48,Energy=70,Damage=0,Range=0,Kind="Frenzy",Duration=6},
    },
}
Styles.Hellflame={
    Id="Hellflame",Name="Punhos da Fornalha • Artes Ígneas",Faction="Demon",Weapon="InfernalFists",
    AttackSpeed=1.5,Damage=1.42,Reach=8,Stance="Flame",Combo={0.9,1.25,1.65,2.0},
    HitEffect="Burn",Color=Color3.fromRGB(255,87,32),
    Skills={
        {Id="HellfireRush",Name="Investida Infernal",Cooldown=11,Energy=25,Damage=140,Range=15,Kind="Dash",Effect="Burn"},
        {Id="CinderCyclone",Name="Ciclone de Brasas",Cooldown=25,Energy=48,Damage=215,Range=20,Kind="Burst",Effect="Burn"},
        {Id="InfernalHeart",Name="Coração da Fornalha",Cooldown=44,Energy=65,Damage=0,Range=0,Kind="Frenzy",Duration=5},
    },
}
Styles.AbyssDevourer={
    Id="AbyssDevourer",Name="Garras Devoradoras • Predação Abissal",Faction="Demon",Weapon="AbyssClaws",
    AttackSpeed=1.28,Damage=1.72,Reach=9,Stance="Abyss",Combo={1.0,1.1,1.6,2.15},
    HitEffect="Lifesteal",Color=Color3.fromRGB(87,65,139),
    Skills={
        {Id="VoidRake",Name="Rasgo do Vazio",Cooldown=13,Energy=28,Damage=165,Range=14,Kind="Cleave",Effect="Lifesteal"},
        {Id="DevourPulse",Name="Pulso Devorador",Cooldown=29,Energy=58,Damage=260,Range=22,Kind="Burst",Effect="Lifesteal"},
        {Id="AbyssHunger",Name="Fome do Abismo",Cooldown=46,Energy=68,Damage=0,Range=0,Kind="Frenzy",Duration=6},
    },
}
Styles.NightmareBorn={
    Id="NightmareBorn",Name="Dança do Pesadelo • Passos Fantasmas",Faction="Demon",Weapon="NightmareTwinblades",
    AttackSpeed=1.62,Damage=1.34,Reach=10,Stance="Nightmare",Combo={0.85,1.0,1.45,2.35},
    HitEffect="Fear",Color=Color3.fromRGB(111,78,170),
    Skills={
        {Id="NightmareBlink",Name="Salto do Pesadelo",Cooldown=9,Energy=22,Damage=95,Range=18,Kind="Dash",Effect="Fear"},
        {Id="ShadowRift",Name="Fenda Sombria",Cooldown=24,Energy=49,Damage=205,Range=24,Kind="Burst",Effect="Fear"},
        {Id="NightTerror",Name="Terror Noturno",Cooldown=41,Energy=64,Damage=0,Range=0,Kind="Frenzy",Duration=5},
    },
}
Styles.DreadSeraph={
    Id="DreadSeraph",Name="Ceifador Caído • Foice das Asas Negras",Faction="Demon",Weapon="FallenScythe",
    AttackSpeed=0.98,Damage=1.9,Reach=15,Stance="Fallen",Combo={1.15,1.4,1.65,2.5},
    HitEffect="SoulRend",Color=Color3.fromRGB(167,58,93),
    Skills={
        {Id="FeatherExecution",Name="Execução de Penas Negras",Cooldown=14,Energy=30,Damage=175,Range=24,Kind="Line",Effect="SoulRend"},
        {Id="FallenTempest",Name="Tempestade Caída",Cooldown=30,Energy=60,Damage=290,Range=28,Kind="Burst",Effect="SoulRend"},
        {Id="WingOfRuin",Name="Asas da Ruína",Cooldown=47,Energy=68,Damage=0,Range=0,Kind="Frenzy",Duration=5},
    },
}
function Styles.Get(id:string)
    return Styles[id]
end
return Styles
