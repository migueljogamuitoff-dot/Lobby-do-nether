--!strict
-- ECLIPSE | Christmas season data shared by the server and mobile UI.
local C={}
C.EventId="ChristmasFestival"
C.EventInterval=10800
C.SantaSpawnInterval=1800
C.SantaMaxSpawns=5
C.SantaBellSoundId="rbxassetid://108947619607595"
C.EventDuration=9000
C.SeasonStartDay=1
C.SeasonEndDay=25
C.SeasonMonth=12
C.LocalUtcOffsetHours=-3
C.Calendar={
    {Title="Primeiro presente",Item="Gingerbread",Amount=40},
    {Title="Sino de rena",Item="ReindeerBell",Amount=1},
    {Title="Biscoitos extras",Item="Gingerbread",Amount=60},
    {Title="Flocos brilhantes",Item="SnowflakeCoin",Amount=2},
    {Title="Pacote de inverno",Item="Gingerbread",Amount=80},
    {Title="Coração glacial",Item="SnowHeart",Amount=1},
    {Title="Bengala doce",Item="CandyCane",Amount=1},
    {Title="Biscoitos da vila",Item="Gingerbread",Amount=100},
    {Title="Peça de brinquedo",Item="ClockworkGear",Amount=1},
    {Title="Sinos dourados",Item="ReindeerBell",Amount=2},
    {Title="Flocos preciosos",Item="SnowflakeCoin",Amount=4},
    {Title="Chifre misterioso",Item="KrampusHorn",Amount=1},
    {Title="Cesta de gengibre",Item="Gingerbread",Amount=150},
    {Title="Bengala especial",Item="CandyCane",Amount=1},
    {Title="Estrela do Polo Norte",Item="SantaStar",Amount=1},
    {Title="Nevasca de moedas",Item="SnowflakeCoin",Amount=8},
    {Title="Grande cesta natalina",Item="Gingerbread",Amount=200},
    {Title="Dois corações glaciais",Item="SnowHeart",Amount=2},
    {Title="Sinos da manada",Item="ReindeerBell",Amount=3},
    {Title="Engrenagens de brinquedo",Item="ClockworkGear",Amount=3},
    {Title="Duas bengalas doces",Item="CandyCane",Amount=2},
    {Title="Chifres de Krampus",Item="KrampusHorn",Amount=2},
    {Title="Baú de biscoitos",Item="Gingerbread",Amount=300},
    {Title="Flocos do trenó",Item="SnowflakeCoin",Amount=12},
    {Title="Presente da Noite de Natal",Item="CandyCane",Amount=5,BonusItem="SnowflakeCoin",BonusAmount=20,ExtraItem="Gingerbread",ExtraAmount=500},
}
C.Shop={
    ReindeerBell={Name="Sino de Rena",Description="Material de criação para equipamentos natalinos.",Costs={Gingerbread=35},Grant="Item",Output="ReindeerBell",Amount=1},
    SnowflakeBundle={Name="Pacote de Flocos",Description="Troque biscoitos e bengalas por flocos especiais.",Costs={Gingerbread=120,CandyCane=1},Grant="Item",Output="SnowflakeCoin",Amount=15},
    FrostguardArmor={Name="Armadura dos Guardiões da Neve",Description="Proteção leve para explorar a nevasca.",Costs={Gingerbread=180,SnowflakeCoin=12},Grant="Armor",Output="FrostguardArmor"},
    ToymakerArmor={Name="Armadura do Mestre Brinquedeiro",Description="Placas feitas com mecanismos encantados.",Costs={Gingerbread=150,ClockworkGear=4},Grant="Armor",Output="ToymakerArmor"},
}
C.Recipes={
    FrostguardArmor={Name="Armadura dos Guardiões da Neve",Description="Use corações glaciais para criar uma armadura de inverno.",Grant="Armor",Output="FrostguardArmor",Costs={SnowHeart=5,Gingerbread=60}},
    KrampusScythe={Name="Foice de Krampus",Description="Uma arma pesada feita com os chifres do demônio natalino.",Grant="Weapon",Output="KrampusScythe",Costs={KrampusHorn=6,SnowflakeCoin=14}},
    ToymakerArmor={Name="Armadura do Mestre Brinquedeiro",Description="Uma armadura construída com engrenagens do soldado de brinquedo.",Grant="Armor",Output="ToymakerArmor",Costs={ClockworkGear=7,ReindeerBell=4}},
    NorthStarMantle={Name="Manto da Estrela do Norte",Description="Manto raro tecido com a essência da estrela do Papai Noel.",Grant="Armor",Output="NorthStarMantle",Costs={SantaStar=3,CandyCane=2}},
    DraconicHeartplate={Name="Couraça do Coração Dracônico",Description="Armadura feita com o coração e as escamas do Dragão Invasor.",Grant="Armor",Output="DraconicHeartplate",Costs={DragonHeart=3,DragonScale=8,BossEssence=4}},
    DragonHeartblade={Name="Lâmina do Coração Dracônico",Description="Uma espada pesada forjada com o núcleo do dragão.",Grant="Weapon",Output="DragonHeartblade",Costs={DragonHeart=5,DragonScale=12}},
    DeathKnightRegalia={Name="Regalia do Cavaleiro Sem Cabeça",Description="Armadura negra feita com fragmentos do cavaleiro.",Grant="Armor",Output="DeathKnightRegalia",Costs={DeathKnightFragment=8,BossEssence=5}},
    OathbreakerBlade={Name="Lâmina Quebra-Juramento",Description="A última promessa de Kael se transforma em uma espada lendária.",Grant="Weapon",Output="OathbreakerBlade",Costs={BloodOathShard=8,VoidEssence=6,LastPromiseRelic=1}},
    OathboundMantle={Name="Manto do Último Juramento",Description="Um manto criado com a memória de Mira e Kael.",Grant="Armor",Output="OathboundMantle",Costs={BloodOathShard=5,LastPromiseRelic=2}},
    AshenCoreArmor={Name="Armadura do Núcleo das Cinzas",Description="Uma armadura forjada com os núcleos dos guardiões do Vale.",Grant="Armor",Output="AshenCoreArmor",Costs={AshenCore=6,AshenOre=12,BossEssence=2}},
}
C.Bosses={
    {Id="SnowGolem",Name="Guardião do Boneco de Neve",Title="O Coração da Nevasca",Material="SnowHeart",MaterialMin=2,MaterialMax=4,TagId="SnowGuardian",TagChance=0.18,Health=260000,Damage=180,Speed=15,XP=9500,Color=Color3.fromRGB(177,218,239),Kind="SnowGolem"},
    {Id="Krampus",Name="Krampus, o Quebra-Presentes",Title="O Terror da Véspera",Material="KrampusHorn",MaterialMin=1,MaterialMax=3,TagId="KrampusHunter",TagChance=0.15,Health=420000,Damage=260,Speed=21,XP=18000,Color=Color3.fromRGB(105,36,48),Kind="Krampus"},
    {Id="Nutcracker",Name="General Quebra-Nozes",Title="O Último Brinquedo",Material="ClockworkGear",MaterialMin=2,MaterialMax=5,TagId="Toymaster",TagChance=0.15,Health=350000,Damage=225,Speed=17,XP=14500,Color=Color3.fromRGB(152,43,47),Kind="Nutcracker"},
    {Id="Santa",Name="Papai Noel, Guardião do Polo Norte",Title="O Guardião do Último Presente",Material="SantaStar",MaterialMin=2,MaterialMax=4,Health=1450000,Damage=680,Speed=19,XP=65000,Color=Color3.fromRGB(145,38,48),Kind="Santa"},
}
C.Tags={
    SnowGuardian={Name="GUARDIÃO DA NEVASCA",Rarity="Raro",Description="Derrote o Guardião do Boneco de Neve.",Item="SnowGuardianTitle",Chance=0.18},
    KrampusHunter={Name="CAÇADOR DE KRAMPUS",Rarity="Épico",Description="Derrote Krampus.",Item="KrampusHunterTitle",Chance=0.15},
    Toymaster={Name="GENERAL DOS BRINQUEDOS",Rarity="Épico",Description="Derrote o General Quebra-Nozes.",Item="ToymasterTitle",Chance=0.15},
    ChristmasSpirit={Name="ESPÍRITO NATALINO",Rarity="ARCONTE",Description="Título ultra raro do Papai Noel.",Item="ChristmasSpiritTitle",Chance=0.00000001,ChancePercent=0.000001},
    SantaBlessed={Name="PAPAI NOEL",Rarity="ARCONTE",Description="A bênção máxima do Guardião do Polo Norte.",Item="SantaSupremeTitle",Chance=0.00000001,ChancePercent=0.000001},
}

C.SantaDrops={
    ArmorChance=25,
    SwordChance=5,
    SleighChance=0.5,
}
return C
