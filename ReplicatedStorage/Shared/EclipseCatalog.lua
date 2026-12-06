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
    EmberPotion={Name="Poção de Brasa",Type="Consumable",Stack=20,Rarity="Uncommon",Heal=45,Description="Recupera parte da vida."},
    RiftPotion={Name="Elixir de Fenda",Type="Consumable",Stack=10,Rarity="Rare",Energy=50,Description="Recupera energia de habilidade."},
    Kingsbane={Name="Kingsbane",Type="Weapon",Stack=1,Rarity="Legendary",WeaponArchetype="HeavySword",Power=38,Description="Uma lâmina colossal que desperta após um golpe carregado."},
    Moonfang={Name="Presa Lunar",Type="Weapon",Stack=1,Rarity="Epic",WeaponArchetype="DualBlades",Power=23,Description="Duas lâminas que favorecem velocidade e esquiva."},
    HollowSpear={Name="Lança do Oco",Type="Weapon",Stack=1,Rarity="Mythic",WeaponArchetype="Spear",Power=46,Description="Uma arma antiga que perfura guardas."},
}

Catalog.Weapons = {
    TrainingBlade={Name="Lâmina de Treino",Archetype="LightSword",Rarity="Common",Damage=12,Reach=8,AttackSpeed=1.25,AnimationSet="Light"},
    Moonfang={Name="Presa Lunar",Archetype="DualBlades",Rarity="Epic",Damage=23,Reach=8,AttackSpeed=1.5,AnimationSet="Dual"},
    Kingsbane={Name="Kingsbane",Archetype="HeavySword",Rarity="Legendary",Damage=38,Reach=11,AttackSpeed=0.72,AnimationSet="Heavy"},
    HollowSpear={Name="Lança do Oco",Archetype="Spear",Rarity="Mythic",Damage=46,Reach=13,AttackSpeed=0.88,AnimationSet="Spear"},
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

return Catalog
