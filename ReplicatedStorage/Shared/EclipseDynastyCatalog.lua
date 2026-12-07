--!strict
-- ECLIPSE | Rarity, bloodline, faith, family and mount registry.
-- Probabilities use 10,000,000 tickets to preserve the 0.00001% Archangel chance.
local C = {}

C.RarityOrder = {"Common","Uncommon","Rare","Epic","Legendary","Mythic","Demon","Archangel"}
C.Rarities = {
    Common={Name="Comum",Chance=55,Color=Color3.fromRGB(205,205,212),Tickets=5500000},
    Uncommon={Name="Incomum",Chance=25,Color=Color3.fromRGB(91,205,126),Tickets=2500000},
    Rare={Name="Raro",Chance=12,Color=Color3.fromRGB(76,150,255),Tickets=1200000},
    Epic={Name="Épico",Chance=5.5,Color=Color3.fromRGB(177,100,255),Tickets=550000},
    Legendary={Name="Lendário",Chance=1.8,Color=Color3.fromRGB(255,190,74),Tickets=180000},
    Mythic={Name="Mítico",Chance=0.6,Color=Color3.fromRGB(255,73,119),Tickets=60000},
    Demon={Name="Demônio",Chance=0.09999,Color=Color3.fromRGB(190,37,47),Tickets=9999},
    Archangel={Name="Arcanjo",Chance=0.00001,Color=Color3.fromRGB(255,248,205),Tickets=1},
}
C.TotalTickets=10000000
C.RollCosts={Race=1200,Clan=1800,Family=1500,Religion=1600,Mount=3500}

local function entry(id,name,rarity,base,bonus,extra)
    local out={Id=id,Name=name,Rarity=rarity,Base=base,Bonus=bonus or {}}
    if extra then for k,v in pairs(extra) do out[k]=v end end
    return out
end

C.RarityPerks = {
    Common={Multiplier=1.0,Perk="Aprendiz",Description="Bônus básico e acesso a rotinas de profissão."},
    Uncommon={Multiplier=1.35,Perk="Talento Natural",Description="Pequeno bônus de coleta, comércio ou mobilidade."},
    Rare={Multiplier=1.8,Perk="Especialização",Description="Chance de obter recursos extras e resistência elemental."},
    Epic={Multiplier=2.5,Perk="Despertar",Description="Habilidade exclusiva com efeito visual próprio."},
    Legendary={Multiplier=3.5,Perk="Legado Ancestral",Description="Regeneração melhorada e uma técnica passiva especial."},
    Mythic={Multiplier=5.0,Perk="Domínio Místico",Description="Uma habilidade mística e grande aumento de atributos."},
    Demon={Multiplier=9.0,Perk="Instinto Demoníaco",Description="Aura intimidadora, chifres e habilidade de ruptura."},
    Archangel={Multiplier=50.0,Perk="Autoridade Celestial",Description="Asas, auréola, voo e poder celestial exclusivo."},
}
C.RarityCombatPerks = {
    Common={Damage=1.0,EnergyRegen=0,HealthRegen=0,ElementalGuard=0,GatherChance=0.03},
    Uncommon={Damage=1.03,EnergyRegen=0.5,HealthRegen=0.1,ElementalGuard=0.01,GatherChance=0.07},
    Rare={Damage=1.06,EnergyRegen=1.2,HealthRegen=0.2,ElementalGuard=0.04,GatherChance=0.1},
    Epic={Damage=1.12,EnergyRegen=1.8,HealthRegen=0.35,ElementalGuard=0.07,GatherChance=0.13},
    Legendary={Damage=1.2,EnergyRegen=2.8,HealthRegen=0.8,ElementalGuard=0.11,GatherChance=0.16},
    Mythic={Damage=1.35,EnergyRegen=4.5,HealthRegen=1.5,ElementalGuard=0.16,GatherChance=0.2},
    Demon={Damage=1.65,EnergyRegen=8,HealthRegen=3.2,ElementalGuard=0.23,GatherChance=0.25},
    Archangel={Damage=2.2,EnergyRegen=16,HealthRegen=9,ElementalGuard=0.38,GatherChance=0.35},
}

C.RarityAbility = {
    Common="Gatherer",Uncommon="KeenSenses",Rare="ElementalGuard",Epic="AwakeningStrike",
    Legendary="AncientRegeneration",Mythic="MysticDominion",Demon="InfernalRupture",Archangel="CelestialFlight",
}
C.UniqueTraits = {
    Race={Aurelia={Wings="GoldenFeather",Halo="SingleSunring",Ability="SolarJudgement"},
        Elyon={Wings="PrismaticFeather",Halo="DoubleAstral",Ability="CreationFlight"},
        DemonKingBlood={Horns="CrownSweep",Ability="DemonOverlord"},
        Hellflame={Horns="InfernalFlame",Ability="HellfireBurst"},
        AbyssDevourer={Horns="CurvedAbyss",Ability="AbyssDevour"},
        NightmareBorn={Horns="NightSpikes",Ability="NightmareStep"},
        DreadSeraph={Horns="FallenCrown",Wings="DarkSeraph",Ability="FallenSeraph"}},
}

C.Races = {
    Common={
        entry("Human","Humano","Common","Human",{Health=0,Strength=0,Agility=0,Spirit=0}),
        entry("Frostborn","Nascido da Geada","Common","Vesper",{Spirit=4,Stamina=6,Endurance=3}),
        entry("SylvanElf","Elfo Silvestre","Common","Sylvan",{Agility=3,Stamina=5,Spirit=2}),
        entry("Stonekin","Povo da Pedra","Common","Drakon",{Health=5,Endurance=3,Strength=2}),
        entry("Duskborn","Nascido do Crepúsculo","Common","Vesper",{Spirit=4,Agility=1}),
        entry("Coastal","Povo Costeiro","Common","Human",{Stamina=5,Agility=2}),
        entry("Highlander","Montanhês","Common","Drakon",{Health=4,Endurance=4}),
    },
    Uncommon={
        entry("MoonElf","Elfo Lunar","Uncommon","Sylvan",{Agility=6,Spirit=5}),
        entry("Feral","Feral","Uncommon","Drakon",{Strength=6,Health=8}),
        entry("Nightkin","Noturno","Uncommon","Vesper",{Spirit=8,Stamina=8}),
        entry("Tidecaller","Chamamarés","Uncommon","Human",{Spirit=7,Stamina=10}),
        entry("Skyfolk","Povo dos Céus","Uncommon","Sylvan",{Agility=9,Stamina=6}),
    },
    Rare={
        entry("Kitsune","Kitsune","Rare","Vesper",{Agility=12,Spirit=10}),
        entry("Oni","Oni","Rare","Drakon",{Strength=13,Health=12}),
        entry("Frostkin","Filho do Gelo","Rare","Human",{Endurance=14,Stamina=8}),
        entry("NorthStarBlood","Sangue da Estrela do Norte","Rare","Vesper",{Spirit=17,Health=13,Agility=8}),
        entry("Wildwood","Coração Selvagem","Rare","Sylvan",{Agility=11,Health=10}),
        entry("Stormborn","Nascido da Tempestade","Rare","Vesper",{Spirit=14,Agility=8}),
    },
    Epic={
        entry("Phoenix","Fênix","Epic","Drakon",{Health=22,Spirit=18}),
        entry("AbyssElf","Elfo Abissal","Epic","Vesper",{Spirit=24,Agility=14}),
        entry("Titanblood","Sangue Titânico","Epic","Drakon",{Strength=25,Endurance=20}),
        entry("Celestial","Celestial","Epic","Sylvan",{Spirit=22,Stamina=20}),
    },
    Legendary={
        entry("Dragonkin","Draconato Ancestral","Legendary","Drakon",{Strength=38,Health=35,Endurance=25}),
        entry("Voidwalker","Andarilho do Vazio","Legendary","Vesper",{Spirit=45,Agility=28}),
        entry("Worldtree","Herdeiro da Árvore-Mundo","Legendary","Sylvan",{Health=32,Stamina=42,Spirit=28}),
        entry("Starborn","Nascido das Estrelas","Legendary","Human",{Spirit=40,Agility=32}),
    },
    Mythic={
        entry("EternalDragon","Dragão Eterno","Mythic","Drakon",{Strength=65,Health=70,Endurance=55}),
        entry("AstralSovereign","Soberano Astral","Mythic","Vesper",{Spirit=85,Agility=50}),
        entry("Primordial","Primordial","Mythic","Human",{Health=60,Strength=55,Spirit=45}),
    },
    Demon={
        entry("DemonKingBlood","Sangue do Rei Demônio","Demon","Drakon",{Strength=180,Health=220,Endurance=170,Spirit=120},{RollWeight=100}),
        entry("Hellflame","Chama Infernal","Demon","Vesper",{Spirit=240,Strength=120,Agility=120},{RollWeight=100}),
        entry("AbyssDevourer","Devorador Abissal","Demon","Drakon",{Health=280,Endurance=220,Strength=150},{RollWeight=100}),
        entry("NightmareBorn","Nascido do Pesadelo","Demon","Vesper",{Agility=220,Spirit=190,Health=130},{RollWeight=100}),
        entry("DreadSeraph","Serafim Caído","Demon","Sylvan",{Spirit=260,Health=180,Strength=130},{RollWeight=1}),
    },
    Archangel={
        entry("Aurelia","Aurelia, Linhagem do Arcanjo","Archangel","Sylvan",{Health=9999,Strength=9999,Endurance=9999,Agility=9999,Spirit=9999}),
        entry("Elyon","Elyon, Sangue da Criação","Archangel","Vesper",{Health=9999,Strength=9999,Endurance=9999,Agility=9999,Spirit=9999}),
    },
}

C.Clans = {
    Common={
        entry("AshenGuard","Guarda das Cinzas","Common","Ashen",{Strength=2,Endurance=3}),
        entry("HollyWatch","Vigias do Azevinho","Common","Noelheim",{Health=3,Healing=3}),
        entry("MoonTrail","Trilha Lunar","Common","Moon",{Agility=3,Stamina=3}),
        entry("RiftScholars","Eruditos da Fenda","Common","Rift",{Spirit=4}),
        entry("Wayfarers","Peregrinos","Common","None",{Gold=2,Stamina=2}),
    },
    Uncommon={
        entry("IronPact","Pacto de Ferro","Uncommon","Ashen",{Endurance=7,Health=8}),
        entry("SilverHowl","Uivo Prateado","Uncommon","Moon",{Agility=8,Strength=3}),
        entry("Runekeepers","Guardiões Rúnicos","Uncommon","Rift",{Spirit=9,Energy=8}),
        entry("DawnRiders","Cavaleiros da Aurora","Uncommon","Ashen",{Strength=6,Stamina=7}),
    },
    Rare={
        entry("StormCrest","Brasão da Tempestade","Rare","Moon",{Agility=15,Spirit=8}),
        entry("ReindeerRiders","Cavaleiros das Renas","Rare","Noelheim",{Agility=22,Stamina=20}),
        entry("GraveWardens","Sentinelas do Túmulo","Rare","Ashen",{Health=18,Endurance=16}),
        entry("AstralOrder","Ordem Astral","Rare","Rift",{Spirit=20,Energy=14}),
        entry("ThornCovenant","Aliança dos Espinhos","Rare","Moon",{Stamina=18,Agility=12}),
    },
    Epic={
        entry("DragonThrone","Trono Dracônico","Epic","Ashen",{Strength=34,Health=32}),
        entry("NightCourt","Corte Noturna","Epic","Moon",{Agility=35,Spirit=28}),
        entry("RiftArchitects","Arquitetos da Fenda","Epic","Rift",{Spirit=42,Energy=35}),
    },
    Legendary={
        entry("SunEaters","Devoradores do Sol","Legendary","Ashen",{Strength=55,Endurance=50}),
        entry("EclipseCovenant","Pacto do Eclipse","Legendary","Rift",{Spirit=68,Agility=36}),
        entry("FirstWolves","Primeiros Lobos","Legendary","Moon",{Agility=62,Health=45}),
    },
    Mythic={
        entry("WorldKings","Reis do Mundo","Mythic","Ashen",{Strength=95,Health=90,Endurance=80}),
        entry("StarWeavers","Tecelões Estelares","Mythic","Rift",{Spirit=120,Energy=100}),
    },
    Demon={
        entry("InfernalCourt","Corte Infernal","Demon","Ashen",{Strength=240,Health=240,Endurance=180}),
        entry("BloodEclipse","Eclipse Sangrento","Demon","Moon",{Agility=240,Strength=160}),
        entry("AbyssLegion","Legião Abissal","Demon","Rift",{Spirit=280,Energy=240}),
        entry("DoomDynasty","Dinastia da Perdição","Demon","Ashen",{Health=300,Endurance=260}),
        entry("BlackSun","Sol Negro","Demon","Rift",{Spirit=300,Strength=180}),
    },
    Archangel={
        entry("SeraphicSovereigns","Soberanos Serafins","Archangel","Ashen",{Strength=9999,Health=9999,Endurance=9999,Agility=9999,Spirit=9999}),
        entry("SeraphimCouncil","Conselho dos Serafins","Archangel","Rift",{Strength=9999,Health=9999,Endurance=9999,Agility=9999,Spirit=9999}),
    },
}

C.Families = {
    Common={
        entry("CommonerLine","Família Comum","Common",nil,{Health=2,Gold=2}),
        entry("FarmerLine","Família dos Agricultores","Common",nil,{Stamina=3,Gold=3}),
        entry("FisherLine","Família dos Pescadores","Common",nil,{Agility=2,Stamina=4}),
        entry("CraftsmanLine","Família dos Artesãos","Common",nil,{Endurance=3,Gold=2}),
    },
    Uncommon={
        entry("MerchantLine","Família Mercadora","Uncommon",nil,{Gold=10,Trade=5}),
        entry("RangerLine","Família dos Patrulheiros","Uncommon",nil,{Agility=8,Health=5}),
        entry("WinterKin","Família do Inverno","Uncommon",nil,{Health=9,Stamina=10,Healing=6}),
        entry("SmithLine","Família dos Ferreiros","Uncommon",nil,{Endurance=8,Mining=6}),
        entry("HealerLine","Família dos Curandeiros","Uncommon",nil,{Spirit=8,Healing=8}),
    },
    Rare={
        entry("NobleLine","Casa Nobre","Rare",nil,{Gold=18,Health=15}),
        entry("BeastHunterLine","Linhagem Caçadora","Rare",nil,{Strength=16,Agility=14}),
        entry("SeaLordLine","Casa dos Senhores do Mar","Rare",nil,{Stamina=22,Fishing=18}),
        entry("RunesmithLine","Linhagem Rúnica","Rare",nil,{Spirit=18,Mining=15}),
    },
    Epic={
        entry("RoyalLine","Casa Real","Epic",nil,{Gold=35,Strength=25,Health=25}),
        entry("DragonHeritage","Herdeiros do Dragão","Epic",nil,{Strength=38,Endurance=32}),
        entry("MoonOracleLine","Oráculo Lunar","Epic",nil,{Spirit=45,Agility=25}),
    },
    Legendary={
        entry("EmperorBlood","Sangue Imperial","Legendary",nil,{Gold=70,Health=60,Strength=55}),
        entry("AncientGuardianLine","Guardiões Ancestrais","Legendary",nil,{Endurance=75,Spirit=55}),
        entry("PhoenixDynasty","Dinastia da Fênix","Legendary",nil,{Health=75,Spirit=70}),
    },
    Mythic={
        entry("WorldFounderLine","Fundadores do Mundo","Mythic",nil,{Gold=120,Strength=110,Health=110}),
        entry("EternalSageLine","Sábios Eternos","Mythic",nil,{Spirit=160,Energy=140}),
    },
    Demon={
        entry("HellbornFamily","Família Nascida do Inferno","Demon",nil,{Strength=240,Health=240,Endurance=200}),
        entry("DreadbloodFamily","Família Sangue do Pavor","Demon",nil,{Spirit=300,Agility=200}),
        entry("AbyssHeirFamily","Herdeiros do Abismo","Demon",nil,{Health=300,Endurance=250}),
        entry("NightmareHouse","Casa do Pesadelo","Demon",nil,{Agility=280,Spirit=250}),
        entry("Doomsire","Linagem da Perdição","Demon",nil,{Strength=300,Spirit=240}),
    },
    Archangel={
        entry("FirstLightDynasty","Dinastia da Primeira Luz","Archangel",nil,{Strength=9999,Health=9999,Endurance=9999,Agility=9999,Spirit=9999,Gold=9999}),
        entry("FirstLightHouse","Casa da Primeira Luz","Archangel",nil,{Strength=9999,Health=9999,Endurance=9999,Agility=9999,Spirit=9999,Gold=9999}),
    },
}

C.Religions = {
    Common={
        entry("DawnPilgrims","Peregrinos da Aurora","Common",nil,{Spirit=2,Healing=2}),
        entry("GuidingStarChurch","Igreja da Estrela Guia","Common",nil,{Spirit=4,Healing=4,Stamina=3}),
        entry("RiverFaith","Fé do Rio","Common",nil,{Stamina=3,Fishing=2}),
        entry("OldRoots","Raízes Antigas","Common",nil,{Health=3,Gathering=2}),
        entry("HearthKeepers","Guardadores da Chama","Common",nil,{Endurance=3,Healing=2}),
    },
    Uncommon={
        entry("LunarPath","Caminho Lunar","Uncommon",nil,{Agility=7,Spirit=7}),
        entry("ForgePrayer","Oração da Forja","Uncommon",nil,{Strength=7,Mining=5}),
        entry("StormFaith","Fé da Tempestade","Uncommon",nil,{Spirit=8,Stamina=7}),
        entry("BeastTotem","Totem das Feras","Uncommon",nil,{Health=8,Hunting=6}),
    },
    Rare={
        entry("SunTemple","Templo Solar","Rare",nil,{Health=15,Spirit=15}),
        entry("VoidScripture","Escritura do Vazio","Rare",nil,{Spirit=22,Energy=16}),
        entry("MoonSanctum","Santuário Lunar","Rare",nil,{Agility=18,Stamina=18}),
        entry("WorldTreeFaith","Fé da Árvore-Mundo","Rare",nil,{Health=16,Gathering=14}),
    },
    Epic={
        entry("PhoenixChurch","Igreja da Fênix","Epic",nil,{Health=30,Spirit=30,Healing=25}),
        entry("ChurchOfWinterStar","Igreja da Estrela de Inverno","Epic",nil,{Spirit=48,Healing=42,Endurance=25}),
        entry("DragonDoctrine","Doutrina Dracônica","Epic",nil,{Strength=36,Endurance=28}),
        entry("AstralChoir","Coro Astral","Epic",nil,{Spirit=42,Energy=35}),
    },
    Legendary={
        entry("EternalLight","Luz Eterna","Legendary",nil,{Spirit=65,Health=55,Healing=55}),
        entry("CrownOfStars","Coroa das Estrelas","Legendary",nil,{Strength=60,Spirit=60}),
        entry("AncientBalance","Equilíbrio Ancestral","Legendary",nil,{Endurance=65,Agility=55}),
    },
    Mythic={
        entry("FirstCreation","Primeira Criação","Mythic",nil,{Spirit=130,Health=100,Healing=110}),
        entry("CelestialLaw","Lei Celestial","Mythic",nil,{Strength=110,Endurance=110,Spirit=110}),
    },
    Demon={
        entry("CultOfEmbers","Culto das Brasas Negras","Demon",nil,{Strength=230,Spirit=240}),
        entry("AbyssalScript","Escritura Abissal","Demon",nil,{Spirit=300,Energy=250}),
        entry("RedMoonFaith","Fé da Lua Vermelha","Demon",nil,{Agility=240,Strength=180}),
        entry("DoomProphets","Profetas da Perdição","Demon",nil,{Health=280,Endurance=230}),
        entry("NamelessDeep","O Fundo Sem Nome","Demon",nil,{Spirit=320,Health=220}),
    },
    Archangel={
        entry("HeavenlyScripture","Escrituras Celestiais","Archangel",nil,{Strength=9999,Health=9999,Endurance=9999,Agility=9999,Spirit=9999,Healing=9999}),
        entry("HeavenlyCovenant","Aliança Celestial","Archangel",nil,{Strength=9999,Health=9999,Endurance=9999,Agility=9999,Spirit=9999,Healing=9999}),
    },
}

C.Mounts = {
    Common={
        entry("MossbackBoar","Javali Musgoso","Common",nil,{}, {Speed=31,Flying=false,Kind="Boar"}),
        entry("Greyhorse","Cavalo Cinzento","Common",nil,{}, {Speed=34,Flying=false,Kind="Horse"}),
        entry("DuneRunner","Corredor das Dunas","Common",nil,{}, {Speed=36,Flying=false,Kind="Horse"}),
    },
    Uncommon={
        entry("ForestWolf","Lobo da Floresta","Uncommon",nil,{}, {Speed=39,Flying=false,Kind="Wolf"}),
        entry("MarshTurtle","Tartaruga do Brejo","Uncommon",nil,{}, {Speed=25,Flying=false,Kind="Turtle"}),
        entry("CliffGoat","Cabra dos Penhascos","Uncommon",nil,{}, {Speed=34,Flying=false,Kind="Goat"}),
    },
    Rare={
        entry("FrostStag","Cervo Gélido","Rare",nil,{}, {Speed=43,Flying=false,Kind="Stag"}),
        entry("EmberFox","Raposa Flamejante","Rare",nil,{}, {Speed=42,Flying=false,Kind="Wolf"}),
        entry("CloudRay","Raia das Nuvens","Rare",nil,{}, {Speed=39,Flying=true,Kind="Ray"}),
    },
    Epic={
        entry("Griffin","Grifo Real","Epic",nil,{}, {Speed=52,Flying=true,Kind="Griffin"}),
        entry("CrystalWyvern","Draco de Cristal","Epic",nil,{}, {Speed=55,Flying=true,Kind="Drake"}),
        entry("StormRoc","Roc da Tempestade","Epic",nil,{}, {Speed=54,Flying=true,Kind="Bird"}),
    },
    Legendary={
        entry("SolarPhoenix","Fênix Solar","Legendary",nil,{}, {Speed=62,Flying=true,Kind="Bird"}),
        entry("MoonSerpent","Serpente Lunar","Legendary",nil,{}, {Speed=59,Flying=true,Kind="Serpent"}),
        entry("AncientUnicorn","Unicórnio Ancestral","Legendary",nil,{}, {Speed=58,Flying=false,Kind="Unicorn",Rollable=false}),
    },
    Mythic={
        entry("WorldDrake","Draco do Mundo","Mythic",nil,{}, {Speed=70,Flying=true,Kind="Drake"}),
        entry("AstralManta","Manta Astral","Mythic",nil,{}, {Speed=68,Flying=true,Kind="Ray"}),
        entry("MeteorBaby","Núcleo Meteórico","Mythic",nil,{}, {Speed=88,Flying=true,Kind="Meteor",Rollable=false}),
    },
    Demon={
        entry("Hellmare","Égua Infernal","Demon",nil,{}, {Speed=74,Flying=false,Kind="Horse"}),
        entry("AbyssDragon","Dragão Abissal","Demon",nil,{}, {Speed=82,Flying=true,Kind="Drake"}),
        entry("DoomRaven","Corvo da Perdição","Demon",nil,{}, {Speed=78,Flying=true,Kind="Bird"}),
        entry("NightTerror","Terror Noturno","Demon",nil,{}, {Speed=76,Flying=false,Kind="Wolf"}),
        entry("VoidLeviathan","Leviatã do Vazio","Demon",nil,{}, {Speed=84,Flying=true,Kind="Serpent"}),
    },
    Archangel={
        entry("ThroneOfHeaven","Trono Celestial","Archangel",nil,{}, {Speed=120,Flying=true,Kind="Celestial"}),
        entry("SeraphicPegasus","Pégaso Serafim","Archangel",nil,{}, {Speed=115,Flying=true,Kind="Pegasus"}),
    },
}

C.EventMounts = {
    DeathKnightHorse=entry("DeathKnightHorse","Corcel do Cavaleiro Sem Cabeça","Mythic",nil,{}, {Speed=108,Flying=false,Kind="HeadlessHorse",ObtainableByRoll=false}),
    ChristmasSleigh=entry("ChristmasSleigh","Trenó do Papai Noel","Mythic",nil,{}, {Speed=132,Flying=true,Kind="Sleigh",Rollable=false}),
}

C.Kingdoms = {
    Emberfall={Name="Reino de Emberfall",Capital="Cidadela das Brasas",Color=Color3.fromRGB(166,75,65),Position=Vector3.new(-520,8,-480)},
    Luminara={Name="Reino de Luminara",Capital="Aurora Dourada",Color=Color3.fromRGB(215,190,117),Position=Vector3.new(520,8,-480)},
    Noxvale={Name="Reino de Noxvale",Capital="Fortaleza Sombria",Color=Color3.fromRGB(105,88,166),Position=Vector3.new(-520,8,480)},
    Sylvaris={Name="Reino de Sylvaris",Capital="Bosque-Coroa",Color=Color3.fromRGB(75,145,102),Position=Vector3.new(520,8,480)},
    Noelheim={Name="Reino de Noelheim",Capital="Vila da Estrela do Norte",Color=Color3.fromRGB(154,207,232),Position=Vector3.new(0,8,-1050)},
}
C.OwnerOnly = {
    Race={Id="FirstCreator",Name="O Primeiro Criador",Rarity="Archangel",Base="Human",Bonus={Strength=999999,Health=999999,Endurance=999999,Agility=999999,Spirit=999999,Stamina=999999,Energy=999999,Healing=999999}},
    Clan={Id="OwnerClan",Name="O Primeiro Criador",Rarity="Archangel",Bonus={Strength=999999,Health=999999,Endurance=999999,Agility=999999,Spirit=999999}},
    Family={Id="OwnerFamily",Name="Família do Dono",Rarity="Archangel",Bonus={Strength=999999,Health=999999,Endurance=999999,Agility=999999,Spirit=999999,Gold=999999}},
    Religion={Id="OwnerReligion",Name="A Igreja do Criador",Rarity="Archangel",Bonus={Strength=999999,Health=999999,Endurance=999999,Agility=999999,Spirit=999999,Healing=999999}},
}

C.OwnerMount = {Id="SovereignSeraph",Name="Serafim Soberano",Rarity="Owner",Speed=125,Flying=true,StaminaDrain=0,Kind="Celestial",OwnerOnly=true}
C.Owner = {
    Username="miguelff7_83738",
    Title="Arcanjo de Deus",
    Family="Família do Dono",
    Clan="O Primeiro Criador",
    Religion="A Igreja do Criador",
}
return C
