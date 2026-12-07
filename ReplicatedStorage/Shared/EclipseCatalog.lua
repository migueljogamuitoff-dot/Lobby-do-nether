--!strict
-- ECLIPSE | Authoritative catalog for gear, loot, and the skill constellation.
local Catalog = {}

Catalog.Rarities = {
    Common={Color=Color3.fromRGB(210,210,215),Weight=6000},
    Uncommon={Color=Color3.fromRGB(90,210,120),Weight=2500},
    Rare={Color=Color3.fromRGB(75,155,255),Weight=1000},
    Epic={Color=Color3.fromRGB(175,95,255),Weight=400},
    Legendary={Color=Color3.fromRGB(255,190,65),Weight=90},
    Mythic={Color=Color3.fromRGB(255,75,100),Weight=9},
    Divine={Color=Color3.fromRGB(255,245,190),Weight=1},
}

Catalog.Items = {
    AshenOre={Name="Minério Cinzento",Type="Material",Stack=99,Rarity="Common",Description="Minério comum das encostas do Vale."},
    VoidShard={Name="Fragmento do Vazio",Type="Material",Stack=50,Rarity="Rare",Description="Pulsa com energia de uma fenda antiga."},
    BeastCore={Name="Núcleo Bestial",Type="Material",Stack=30,Rarity="Uncommon",Description="Condensa a força de monstros alfa."},

    StrengthTonic={Name="Poção de Força",Type="Consumable",Stack=20,Rarity="Uncommon",Buff={Strength=20},Duration=120,Description="Aumenta a força por 2 minutos."},
    DurabilityTonic={Name="Poção de Durabilidade",Type="Consumable",Stack=20,Rarity="Uncommon",Buff={Defense=18},Duration=120,Description="Aumenta a defesa por 2 minutos."},
    VitalityTonic={Name="Poção de Vida",Type="Consumable",Stack=20,Rarity="Uncommon",Heal=120,Buff={MaxHealth=40},Duration=120,Description="Recupera vida e aumenta a vida máxima temporariamente."},
    AgilityTonic={Name="Poção de Agilidade",Type="Consumable",Stack=20,Rarity="Rare",Buff={Agility=22},Duration=120,Description="Aumenta a agilidade por 2 minutos."},
    SpiritTonic={Name="Poção de Espírito",Type="Consumable",Stack=20,Rarity="Rare",Buff={Spirit=22},Duration=120,Description="Aumenta o espírito por 2 minutos."},
    LuckTonic={Name="Poção de Sorte",Type="Consumable",Stack=20,Rarity="Epic",Buff={Luck=18},Duration=120,Description="Aumenta a sorte por 2 minutos."},
    StealthTonic={Name="Poção de Furtividade",Type="Consumable",Stack=20,Rarity="Rare",Buff={Stealth=22},Duration=120,Description="Aumenta a furtividade por 2 minutos."},
    EnduranceTonic={Name="Poção de Vigor",Type="Consumable",Stack=20,Rarity="Rare",Buff={Endurance=20},Duration=120,Description="Aumenta o vigor por 2 minutos."},
    StaminaTonic={Name="Poção de Stamina",Type="Consumable",Stack=20,Rarity="Uncommon",Buff={Stamina=30},Duration=120,Description="Aumenta a stamina máxima por 2 minutos."},
    IntelligenceTonic={Name="Poção de Inteligência",Type="Consumable",Stack=20,Rarity="Rare",Buff={Intelligence=25},Duration=120,Description="Aumenta a inteligência por 2 minutos."},
    SwiftnessTonic={Name="Poção de Velocidade",Type="Consumable",Stack=20,Rarity="Rare",Buff={Speed=8},Duration=90,Description="Aumenta a velocidade por 90 segundos."},
    ExperienceElixir={Name="Elixir de Experiência",Type="Consumable",Stack=10,Rarity="Legendary",Buff={XP=0.5},Duration=180,Description="Concede 50% mais XP por 3 minutos."},
    EmberPotion={Name="Poção de Brasa",Type="Consumable",Stack=20,Rarity="Uncommon",Heal=45,Description="Recupera parte da vida."},
    RiftPotion={Name="Elixir de Fenda",Type="Consumable",Stack=10,Rarity="Rare",Energy=50,Description="Recupera energia de habilidade."},
    Kingsbane={Name="Kingsbane",Type="Weapon",Stack=1,Rarity="Legendary",WeaponArchetype="HeavySword",Power=38,Description="Uma lâmina colossal que desperta após um golpe carregado."},
    Moonfang={Name="Presa Lunar",Type="Weapon",Stack=1,Rarity="Epic",WeaponArchetype="DualBlades",Power=23,Description="Duas lâminas que favorecem velocidade e esquiva."},
    HollowSpear={Name="Lança do Oco",Type="Weapon",Stack=1,Rarity="Mythic",WeaponArchetype="Spear",Power=46,Description="Uma arma antiga que perfura guardas."},

    -- ECLIPSE professions and gathering materials
    Carrot={Name="Cenoura",Type="Material",Stack=99,Rarity="Common",Description="Cenouras frescas para atrair coelhos."},
    WoodLog={Name="Madeira",Type="Material",Stack=99,Rarity="Common",Description="Madeira retirada de árvores."},
    CopperOre={Name="Minério de Cobre",Type="Material",Stack=99,Rarity="Common",Description="Minério básico para fundição."},
    IronOre={Name="Minério de Ferro",Type="Material",Stack=99,Rarity="Uncommon",Description="Ferro bruto para ferramentas e armas."},
    Moonpetal={Name="Pétala Lunar",Type="Material",Stack=99,Rarity="Rare",Description="Uma flor que floresce ao luar."},
    HealingHerb={Name="Erva Curativa",Type="Material",Stack=99,Rarity="Common",Description="Ingrediente para poções."},
    RiverFish={Name="Peixe do Rio",Type="Material",Stack=99,Rarity="Common",Description="Peixe fresco para cozinhar."},
    SilverCarp={Name="Carpa Prateada",Type="Material",Stack=99,Rarity="Rare",Description="Peixe raro de águas frias."},
    MoonEel={Name="Enguia Lunar",Type="Material",Stack=99,Rarity="Epic",Description="Enguia brilhante das águas profundas."},
    RawMeat={Name="Carne Crua",Type="Material",Stack=99,Rarity="Common",Description="Carne obtida na caça."},
    Leather={Name="Couro",Type="Material",Stack=99,Rarity="Uncommon",Description="Couro preparado a partir de animais."},
    RabbitPelt={Name="Pelagem de Coelho",Type="Material",Stack=99,Rarity="Common",Description="Pelagem macia para artesanato."},
    UnicornMane={Name="Crina de Unicórnio",Type="Material",Stack=10,Rarity="Mythic",Description="Material extraordinário de uma criatura lendária."},
    CherryPetal={Name="Pétala de Cerejeira",Type="Material",Stack=99,Rarity="Common",Description="Pétalas rosadas do Festival Cherry."},
    BlessedSigil={Name="Selo da Bênção",Type="Material",Stack=10,Rarity="Mythic",Description="Prova de que a Igreja reconheceu sua fé."},
    DungeonKey={Name="Chave de Masmorra",Type="Material",Stack=10,Rarity="Rare",Description="Permite acessar portais de masmorra."},
    VoidEssence={Name="Essência do Vazio",Type="Material",Stack=99,Rarity="Epic",Description="Essência concentrada de fendas."},
    LastPromiseRelic={Name="Medalhão da Última Promessa",Type="Material",Stack=1,Rarity="Legendary",Description="A lembrança que uniu Mira e Kael até o fim."},
    RoyalSeal={Name="Selo Real",Type="Material",Stack=20,Rarity="Legendary",Description="Selo que representa lealdade a um reino."},
    SnowGuardianTitle={Name="GUARDIÃO DA NEVASCA",Type="Title",Stack=1,Rarity="Rare",Description="Título conquistado ao derrotar o Guardião do Boneco de Neve."},
    KrampusHunterTitle={Name="CAÇADOR DE KRAMPUS",Type="Title",Stack=1,Rarity="Epic",Description="Título conquistado ao derrotar Krampus."},
    ToymasterTitle={Name="GENERAL DOS BRINQUEDOS",Type="Title",Stack=1,Rarity="Epic",Description="Título conquistado ao derrotar o General Quebra-Nozes."},
    ChristmasSpiritTitle={Name="ESPÍRITO NATALINO",Type="Title",Stack=1,Rarity="Divine",Description="Título quase impossível concedido pelo Papai Noel."},
    SantaSupremeTitle={Name="PAPAI NOEL",Type="Title",Stack=1,Rarity="Divine",Description="O título natalino mais raro, concedido pelo próprio Papai Noel."},
    LaunchFounderTitle={Name="PIONEIRO DO ECLIPSE",Type="Title",Stack=1,Rarity="Divine",Description="Título exclusivo concedido pelo código RELEASE somente no dia do lançamento."},
    Gingerbread={Name="Biscoito de Gengibre",Type="Material",Stack=999,Rarity="Common",Description="Moeda comum da temporada de Natal."},
    SnowflakeCoin={Name="Floco de Neve",Type="Material",Stack=999,Rarity="Rare",Description="Moeda especial de Natal usada em equipamentos."},
    CandyCane={Name="Bengala Doce",Type="Material",Stack=999,Rarity="Mythic",Description="A moeda mais rara da temporada natalina."},
    SnowHeart={Name="Coração Glacial",Type="Material",Stack=99,Rarity="Epic",Description="Material exclusivo do Guardião de Gelo."},
    KrampusHorn={Name="Chifre de Krampus",Type="Material",Stack=99,Rarity="Legendary",Description="Material exclusivo do Krampus."},
    ClockworkGear={Name="Engrenagem Encantada",Type="Material",Stack=99,Rarity="Epic",Description="Material exclusivo do Soldado de Brinquedo."},
    SantaStar={Name="Estrela do Polo Norte",Type="Material",Stack=99,Rarity="Mythic",Description="Material exclusivo do Papai Noel."},
    ReindeerBell={Name="Sino de Rena",Type="Material",Stack=99,Rarity="Uncommon",Description="Sino encantado para criação de itens natalinos."},
    BossEssence={Name="Essência de Chefe",Type="Material",Stack=99,Rarity="Rare",Description="Núcleo deixado por chefes poderosos."},
    AshenCore={Name="Núcleo das Cinzas",Type="Material",Stack=99,Rarity="Uncommon",Description="Material extraído dos chefes do Vale."},
    DragonScale={Name="Escama de Dragão",Type="Material",Stack=99,Rarity="Rare",Description="Escama de um dragão ancestral."},
    DragonHeart={Name="Coração Dracônico",Type="Material",Stack=99,Rarity="Mythic",Description="Núcleo exclusivo do Dragão Invasor."},
    DeathKnightFragment={Name="Fragmento do Cavaleiro",Type="Material",Stack=99,Rarity="Mythic",Description="Fragmento exclusivo do Cavaleiro Sem Cabeça."},
    TrainingShield={Name="Escudo de Treino",Type="ClassGear",Stack=1,Rarity="Common",Description="Escudo inicial do Tanque."},
    BloodOathShard={Name="Estilhaço do Juramento",Type="Material",Stack=99,Rarity="Mythic",Description="Fragmento exclusivo de Kael na Lua de Sangue."},
    WinterstarBlade={Name="Estrela do Inverno",Type="Weapon",Stack=1,Rarity="Mythic",WeaponArchetype="LightSword",Power=154,Description="Espada de Natal feita com a estrela do Polo Norte."},
    KrampusScythe={Name="Foice de Krampus",Type="Weapon",Stack=1,Rarity="Legendary",WeaponArchetype="HeavySword",Power=126,Description="Foice forjada com os chifres do Krampus."},
    DragonHeartblade={Name="Lâmina do Coração Dracônico",Type="Weapon",Stack=1,Rarity="Mythic",WeaponArchetype="HeavySword",Power=168,Description="Espada forjada com o coração do Dragão Invasor."},
    OathbreakerBlade={Name="Lâmina Quebra-Juramento",Type="Weapon",Stack=1,Rarity="Mythic",WeaponArchetype="LightSword",Power=176,Description="A memória de Kael transformada em uma lâmina."},

    PetPickaxe={Name="Picareta de Companheiro",Type="Tool",Stack=1,Rarity="Common",Description="Ferramenta para um animal minerar."},
    PetAxe={Name="Machado de Companheiro",Type="Tool",Stack=1,Rarity="Common",Description="Ferramenta para um animal coletar madeira."},
    PetBow={Name="Arco de Caça de Companheiro",Type="Tool",Stack=1,Rarity="Common",Description="Ferramenta para um animal caçar."},
}

Catalog.Weapons = {
    TrainingBlade={Name="Lâmina de Treino",Archetype="LightSword",Rarity="Common",Damage=12,Reach=8,AttackSpeed=1.25,AnimationSet="Light",ClassWeapon="Warrior"},
    TrainingDaggers={Name="Adagas de Treino",Archetype="DualBlades",Rarity="Common",Damage=10,Reach=7,AttackSpeed=1.48,AnimationSet="Dual",ClassWeapon="Assassin"},
    ApprenticeStaff={Name="Cajado de Aprendiz",Archetype="Staff",Rarity="Common",Damage=11,Reach=10,AttackSpeed=0.92,AnimationSet="Staff",ClassWeapon="Mage"},
    SoulGrimoire={Name="Grimório de Almas",Archetype="Staff",Rarity="Common",Damage=10,Reach=9,AttackSpeed=0.9,AnimationSet="Staff",ClassWeapon="Necromancer"},
    HunterBow={Name="Arco de Caçador",Archetype="Bow",Rarity="Uncommon",Damage=24,Reach=180,AttackSpeed=1.05,AnimationSet="Bow",ClassWeapon="Archer"},
    RoyalLongbow={Name="Arco Longo Real",Archetype="Bow",Rarity="Epic",Damage=42,Reach=220,AttackSpeed=0.98,AnimationSet="Bow",ClassWeapon="Archer"},
    DragonboneBow={Name="Arco de Osso Dracônico",Archetype="Bow",Rarity="Legendary",Damage=68,Reach=260,AttackSpeed=0.92,AnimationSet="Bow",ClassWeapon="Archer"},
    NightfangDaggers={Name="Adagas Presa Noturna",Archetype="DualBlades",Rarity="Epic",Damage=34,Reach=9,AttackSpeed=1.62,AnimationSet="Dual",ClassWeapon="Assassin"},
    AbyssalDaggers={Name="Adagas Abissais",Archetype="DualBlades",Rarity="Mythic",Damage=58,Reach=10,AttackSpeed=1.7,AnimationSet="Dual",ClassWeapon="Assassin"},
    AstralStaff={Name="Cajado Astral",Archetype="Staff",Rarity="Legendary",Damage=46,Reach=13,AttackSpeed=0.98,AnimationSet="Staff",ClassWeapon="Mage"},
    VoidGrimoire={Name="Grimório do Vazio",Archetype="Staff",Rarity="Mythic",Damage=62,Reach=14,AttackSpeed=1.02,AnimationSet="Staff",ClassWeapon="Necromancer"},
    MedicStaff={Name="Cajado do Curandeiro",Archetype="Staff",Rarity="Common",Damage=8,Reach=10,AttackSpeed=0.95,AnimationSet="Staff",ClassWeapon="Medic"},
    MinerPickaxe={Name="Picareta do Minerador",Archetype="HeavySword",Rarity="Common",Damage=13,Reach=8,AttackSpeed=0.82,AnimationSet="Heavy",ClassWeapon="Miner"},
    SmithHammer={Name="Martelo do Ferreiro",Archetype="HeavySword",Rarity="Common",Damage=14,Reach=8,AttackSpeed=0.78,AnimationSet="Heavy",ClassWeapon="Smith"},
    TamerWhip={Name="Chicote do Domador",Archetype="Spear",Rarity="Common",Damage=9,Reach=12,AttackSpeed=1.12,AnimationSet="Spear",ClassWeapon="BeastTamer"},
    TrainingBow={Name="Arco de Treino",Archetype="Bow",Rarity="Common",Damage=12,Reach=150,AttackSpeed=1.1,AnimationSet="Bow",ClassWeapon="Archer"},
    Moonfang={Name="Presa Lunar",Archetype="DualBlades",Rarity="Epic",Damage=23,Reach=8,AttackSpeed=1.5,AnimationSet="Dual"},
    Kingsbane={Name="Kingsbane",Archetype="HeavySword",Rarity="Legendary",Damage=38,Reach=11,AttackSpeed=0.72,AnimationSet="Heavy"},
    HollowSpear={Name="Lança do Oco",Archetype="Spear",Rarity="Mythic",Damage=46,Reach=13,AttackSpeed=0.88,AnimationSet="Spear"},
    BloodMoonEdge={Name="Lâmina da Lua Sangrenta",Archetype="LightSword",Rarity="Mythic",Damage=112,Reach=12,AttackSpeed=1.08,AnimationSet="Light",Description="Uma lâmina que carrega a última promessa de Kael."},
    DeathKnightBlade={Name="Ceifadora do Cavaleiro",Archetype="HeavySword",Rarity="Mythic",Damage=138,Reach=15,AttackSpeed=0.82,AnimationSet="Heavy",Description="A antiga lâmina do cavaleiro que perdeu o próprio nome."},
    WinterstarBlade={Name="Estrela do Inverno",Archetype="LightSword",Rarity="Mythic",Damage=154,Reach=13,AttackSpeed=1.15,AnimationSet="Light",Description="Espada encantada do Papai Noel."},
    KrampusScythe={Name="Foice de Krampus",Archetype="HeavySword",Rarity="Legendary",Damage=126,Reach=15,AttackSpeed=0.86,AnimationSet="Heavy",Description="Uma foice de inverno forjada por artesãos do Polo Norte."},
    DragonHeartblade={Name="Lâmina do Coração Dracônico",Archetype="HeavySword",Rarity="Mythic",Damage=168,Reach=15,AttackSpeed=0.8,AnimationSet="Heavy",Description="Espada forjada com o coração do Dragão Invasor."},
    OathbreakerBlade={Name="Lâmina Quebra-Juramento",Archetype="LightSword",Rarity="Mythic",Damage=176,Reach=13,AttackSpeed=1.2,AnimationSet="Light",Description="A memória de Kael transformada em uma lâmina."},
}

Catalog.SkillTrees = {
    Eclipse={
        Name="Constelação do Eclipse",Color=Color3.fromRGB(151,92,230),
        Nodes={
            Eclipse_1={Name="Corte Umbral",Description="Desbloqueia Ruptura Sombria.",Cost=1,Level=2,Prerequisites={},SkillId="ShadowRend"},
            Eclipse_2={Name="Passo Fantasma",Description="Avanço rápido que atravessa o perigo.",Cost=1,Level=5,Prerequisites={"Eclipse_1"},SkillId="GhostStep"},
            Eclipse_3={Name="Lâmina do Eclipse",Description="Golpe amplo com dano aumentado.",Cost=2,Level=10,Prerequisites={"Eclipse_2"},SkillId="EclipseCleave"},
            Eclipse_4={Name="Ressonância",Description="Habilidades custam menos energia.",Cost=3,Level=18,Prerequisites={"Eclipse_3"},Passive={EnergyCostMultiplier=0.9}},
        },
    },
    Blood={
        Name="Juramento de Sangue",Color=Color3.fromRGB(205,65,80),
        Nodes={
            Blood_1={Name="Pulso Vital",Description="Aumenta a vida máxima.",Cost=1,Level=2,Prerequisites={},Passive={MaxHealth=20}},
            Blood_2={Name="Contra-Ataque",Description="Fortalece o ataque após uma esquiva perfeita.",Cost=1,Level=6,Prerequisites={"Blood_1"},Passive={CounterDamage=1.2}},
            Blood_3={Name="Frenesi",Description="Combos consecutivos aumentam o dano.",Cost=2,Level=12,Prerequisites={"Blood_2"},Passive={ComboDamage=1.08}},
            Blood_4={Name="Último Fôlego",Description="Uma vez por combate, evita um golpe fatal.",Cost=3,Level=20,Prerequisites={"Blood_3"},Passive={LastStand=true}},
        },
    },
    Warden={
        Name="Vontade do Guardião",Color=Color3.fromRGB(80,165,190),
        Nodes={
            Warden_1={Name="Guarda de Ferro",Description="Reduz dano recebido ao defender.",Cost=1,Level=2,Prerequisites={},Passive={DamageReduction=0.05}},
            Warden_2={Name="Impacto",Description="Ataque pesado causa mais desequilíbrio.",Cost=1,Level=7,Prerequisites={"Warden_1"},Passive={PoiseDamage=1.2}},
            Warden_3={Name="Muralha",Description="Desbloqueia uma proteção breve.",Cost=2,Level=13,Prerequisites={"Warden_2"},SkillId="AegisWall"},
            Warden_4={Name="Fortaleza",Description="Aumenta defesa e resistência a interrupção.",Cost=3,Level=21,Prerequisites={"Warden_3"},Passive={DamageReduction=0.1}},
        },
    },
}

Catalog.SkillDefinitions = {
    ShadowRend={Name="Ruptura Sombria",Energy=20,Cooldown=8,Damage=32,Range=13,Kind="Slash"},
    GhostStep={Name="Passo Fantasma",Energy=24,Cooldown=11,Damage=0,Range=0,Kind="Dash"},
    EclipseCleave={Name="Corte do Eclipse",Energy=42,Cooldown=18,Damage=62,Range=17,Kind="Cleave"},
    AegisWall={Name="Muralha de Éter",Energy=35,Cooldown=22,Damage=0,Range=0,Kind="Guard"},
}

Catalog.Monsters = {
    AshWolf={Name="Lobo das Cinzas",Level=3,Health=110,Damage=12,Speed=19,Detection=90,Behavior="PackHunter",XP=35,DropTable={"BeastCore","AshenOre"}},
    HollowStalker={Name="Perseguidor Oco",Level=9,Health=280,Damage=22,Speed=17,Detection=115,Behavior="Ambusher",XP=90,DropTable={"VoidShard","AshenOre"}},
    RuinKnight={Name="Cavaleiro da Ruína",Level=16,Health=620,Damage=34,Speed=13,Detection=100,Behavior="GuardFighter",XP=210,DropTable={"VoidShard","Kingsbane"}},
    DeathKnight={Name="Cavaleiro Sem Cabeça",Level=2000,Health=2500000,Damage=2000,Speed=26,Detection=240,Behavior="GuardFighter",XP=30000,AttackDelay=1.25,DropTable={"DeathKnightFragment"}},
    Dragon={Name="Dragão Invasor",Level=1200,Health=1800000,Damage=950,Speed=21,Detection=210,Behavior="GuardFighter",XP=12000,AttackDelay=1.4,DropTable={"DragonHeart","DragonScale"}},
}

Catalog.Bosses = {
    AshenWarden={
        Name="A Sentinela das Cinzas",Level=22,Health=12000,Damage=48,XP=2500,
        Phases={
            {At=1.0,Name="Sentinela Desperta",Speed=12,AttackDelay=2.6,Radius=18,Damage=48},
            {At=0.65,Name="Fúria da Fornalha",Speed=16,AttackDelay=1.9,Radius=22,Damage=64,Shockwave=true},
            {At=0.30,Name="Coração Partido",Speed=19,AttackDelay=1.35,Radius=27,Damage=82,Shockwave=true,Summon=true},
        },
        Drops={{Item="BeastCore",Min=5,Max=9},{Item="VoidShard",Min=2,Max=4},{Item="Kingsbane",Chance=0.04}},
    },
}


Catalog.Races = {
    Human={Name="Humano",Description="Versátil; aprende qualquer estilo.",Health=100,Stamina=100,Strength=1,Agility=1,Spirit=1,Carry=1},
    Vesper={Name="Vesper",Description="Herdeiros da noite; grande afinidade com energia.",Health=90,Stamina=115,Strength=0.9,Agility=1.08,Spirit=1.25,Carry=0.95},
    Drakon={Name="Drakon",Description="Sangue dracônico; força e resistência elevadas.",Health=125,Stamina=90,Strength=1.2,Agility=0.88,Spirit=0.9,Carry=1.25},
    Sylvan={Name="Silvestre",Description="Povos das florestas; mobilidade e fôlego.",Health=95,Stamina=130,Strength=0.92,Agility=1.18,Spirit=1.05,Carry=0.9},
}
Catalog.Clans = {
    None={Name="Sem Clã",Description="Um aventureiro sem juramento.",Bonus={}},
    Ashen={Name="Cinzas Reais",Description="Guerreiros das muralhas antigas.",Bonus={Strength=0.05,Endurance=0.08}},
    Moon={Name="Lua Velada",Description="Caçadores que dominam o movimento.",Bonus={Agility=0.1,Stamina=0.05}},
    Rift={Name="Fenda Antiga",Description="Estudiosos de energia proibida.",Bonus={Spirit=0.12}},
}
Catalog.Armors = {
    Traveler={Name="Traje do Viajante",Weight=2,Defense=1,StaminaCost=1.0,Rarity="Common"},
    Ranger={Name="Couro do Batedor",Weight=6,Defense=5,StaminaCost=1.08,Rarity="Uncommon"},
    Moonweave={Name="Manto Lunar",Weight=4,Defense=4,StaminaCost=0.92,Rarity="Rare"},
    Knight={Name="Placas do Juramento",Weight=17,Defense=16,StaminaCost=1.32,Rarity="Epic"},
    Abyssal={Name="Couraça Abissal",Weight=13,Defense=13,StaminaCost=1.22,Rarity="Legendary"},
    DeathKnightArmor={Name="Armadura do Cavaleiro Sem Cabeça",Weight=8,Defense=45,StaminaCost=1.05,Rarity="Mythic"},
    SantaArmor={Name="Armadura do Papai Noel",Weight=7,Defense=52,StaminaCost=0.92,Rarity="Mythic"},
    FrostguardArmor={Name="Armadura dos Guardiões da Neve",Weight=5,Defense=34,StaminaCost=0.9,Rarity="Legendary"},
    ToymakerArmor={Name="Armadura do Mestre Brinquedeiro",Weight=6,Defense=39,StaminaCost=0.94,Rarity="Legendary"},
    NorthStarMantle={Name="Manto da Estrela do Norte",Weight=3,Defense=47,StaminaCost=0.82,Rarity="Mythic"},
    DraconicHeartplate={Name="Couraça do Coração Dracônico",Weight=9,Defense=58,StaminaCost=1.12,Rarity="Mythic"},
    DeathKnightRegalia={Name="Regalia do Cavaleiro Sem Cabeça",Weight=7,Defense=62,StaminaCost=1.0,Rarity="Mythic"},
    OathboundMantle={Name="Manto do Último Juramento",Weight=4,Defense=55,StaminaCost=0.86,Rarity="Mythic"},
    AshenCoreArmor={Name="Armadura do Núcleo das Cinzas",Weight=8,Defense=48,StaminaCost=0.98,Rarity="Legendary"},

}
Catalog.Mounts = {
    AshenSteed={Name="Corcel das Cinzas",Price=0,Speed=34,StaminaDrain=5,Description="Montaria inicial de exploração."},
    MoonStag={Name="Cervo da Lua",Price=1800,Speed=39,StaminaDrain=4,Description="Ágil nas trilhas e florestas."},
    RiftDrake={Name="Draco da Fenda",Price=8500,Speed=46,StaminaDrain=7,Description="Montaria rara de grande velocidade."},
}
Catalog.Gliders = {
    WandererGlider={Name="Planador do Viajante",Price=0,Drain=7,Description="Planador simples para atravessar vales."},
    Moonwing={Name="Asa Lunar",Price=3200,Drain=5,Description="Planador leve com maior sustentação."},
    AbyssWings={Name="Asas do Abismo",Price=9000,Drain=8,Description="Asas raras com velocidade de mergulho superior."},
}
Catalog.Quests = {
    Tutorial_01={Title="O Primeiro Fôlego",NPC="ElderRowan",Type="Talk",Target="ElderRowan",Count=1,XP=40,Gold=25,Next="Tutorial_02",Description="Fale com Rowan e aprenda os fundamentos."},
    Tutorial_02={Title="A Lâmina Desperta",NPC="ElderRowan",Type="EquipWeapon",Target="TrainingBlade",Count=1,XP=65,Gold=35,Next="Main_01",Description="Equipe sua primeira espada."},
    Main_01={Title="Uivos na Estrada",NPC="CaptainMira",Type="Kill",Target="AshWolf",Count=4,XP=180,Gold=120,Next="Main_02",Description="Derrote quatro Lobos das Cinzas."},
    Main_02={Title="Fragmentos do Vazio",NPC="ScholarIven",Type="Collect",Target="VoidShard",Count=3,XP=320,Gold=240,Next="Main_03",Description="Reúna três Fragmentos do Vazio."},
    Main_03={Title="A Sentinela Desperta",NPC="CaptainMira",Type="Boss",Target="AshenWarden",Count=1,XP=2500,Gold=1600,Next=nil,Description="Enfrente a Sentinela das Cinzas."},
}
Catalog.NPCs = {
    ElderRowan={Name="Rowan, o Mentor",Role="Mentor",Position=Vector3.new(-45,8,142),Color=Color3.fromRGB(112,145,111)},
    CaptainMira={Name="Capitã Mira",Role="Quest",Position=Vector3.new(35,8,145),Color=Color3.fromRGB(125,91,111)},
    PotionVendor={Name="Serena, a Botica",Role="PotionVendor",Position=Vector3.new(95,8,205),Color=Color3.fromRGB(117,91,151)},
    ScholarIven={Name="Iven, o Erudito",Role="Scholar",Position=Vector3.new(65,8,205),Color=Color3.fromRGB(95,117,155)},
    SecretMerchant={Name="Mercador Sem Rosto",Role="Secret",Position=Vector3.new(520,8,-390),Color=Color3.fromRGB(105,70,145)},
}
Catalog.Shops = {
    Potions={Name="Botica do Eclipse",Items={StrengthTonic=450,DurabilityTonic=450,VitalityTonic=520,StaminaTonic=480,IntelligenceTonic=650,AgilityTonic=650,SpiritTonic=650,StealthTonic=680,EnduranceTonic=620,LuckTonic=1600,SwiftnessTonic=700,ExperienceElixir=12500}},
    General={Name="Mercado de Greywatch",Items={EmberPotion=65,RiftPotion=130,AshenOre=20}},
    Blacksmith={Name="Forja do Juramento",Items={TrainingBlade=0,Ranger=450, Moonweave=1100,Knight=2600}},
    Secret={Name="Mercador Sem Rosto",Items={Moonfang=4200,Abyssal=6800,MoonStag=1800,Moonwing=3200,RiftDrake=12500,AbyssWings=9000,HollowSpear=15000,HunterBow=4200,NightfangDaggers=7800,AstralStaff=11000,RoyalLongbow=15000,VoidGrimoire=18000,AbyssalDaggers=24000,DragonboneBow=30000}},
}

local CosmeticData=require(script.Parent:WaitForChild("EclipseCosmeticCatalog"))
Catalog.Cosmetics=CosmeticData.Cosmetics
Catalog.Pets=CosmeticData.Pets
for id,cosmetic in pairs(Catalog.Cosmetics) do
    Catalog.Items[id]={Name=cosmetic.Name,Type="Cosmetic",Stack=1,Rarity=cosmetic.Rarity,Description="Cosmético visual colecionável."}
end
for id,pet in pairs(Catalog.Pets) do
    Catalog.Items[id]={Name=pet.Name,Type="Pet",Stack=1,Rarity=pet.Tier>=4 and "Mythic" or "Legendary",Description="Mascote flutuante que segue você e não ataca."}
end

return Catalog
