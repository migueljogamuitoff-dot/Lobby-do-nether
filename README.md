# ECLIPSE — ERA DOS MONSTROS

RPG de ação dark-fantasy para Roblox, organizado em Luau para edição pelo Rustudio mobile.

O repositório reaproveita o antigo projeto `Lobby-do-nether`. O conteúdo do lobby anterior foi substituído na branch principal; o histórico Git continua disponível.

## Visão geral

- Mundo aberto com Vale das Cinzas, quatro capitais de reinos, vilas, ruínas, florestas, rios, igrejas, mercados, castelos e plantações.
- Progressão até o **nível 2.500**, atributos, inventário, economia, armas, armaduras e árvores de habilidades.
- Sete estilos raros de combate exclusivos: dois Arcanjos e cinco Demônios, com armas, posturas, combos e três habilidades próprias por estilo.
- Rerrol de raça, clã, família, religião e montaria, com probabilidades controladas pelo servidor.
- Reinos com reis, cidadãos, tesouro, impostos, juramentos e guerras por pontuação.
- Religiões de catálogo e religiões fundadas pelos próprios jogadores; igrejas e orações.
- Montarias de várias espécies, montarias voadoras, filhotes, maturação em tempo real e cuidados.
- Profissões de coleta de madeira, mineração, pesca, herbalismo e caça.
- Matchmaking de masmorras em servidores reservados, com requisitos de nível e materiais.
- Eventos automáticos e manuais, bosses, recompensas raras, atmosfera visual e avisos no chat.
- Painel mobile exclusivo do criador, tags, sistema de proteção contra movimento inválido e otimização de VFX por distância.

## Sistema de raridades

As chances são sorteadas no servidor usando 10.000.000 de tickets. A mesma tabela é usada nos rerrols de raça, clã, família, religião e montaria.

| Raridade | Chance | Probabilidade equivalente |
|---|---:|---:|
| Comum | 55% | 55 em 100 |
| Incomum | 25% | 25 em 100 |
| Raro | 12% | 12 em 100 |
| Épico | 5,5% | 5,5 em 100 |
| Lendário | 1,8% | 1,8 em 100 |
| Mítico | 0,6% | 6 em 1.000 |
| Demônio | 0,09999% | 9.999 em 10.000.000 |
| Arcanjo | **0,00001%** | **1 em 10.000.000** |

Cada faixa tem um multiplicador e benefícios próprios em dano, energia, regeneração de vida, resistência elemental e coleta. Os valores estão em `EclipseDynastyCatalog.lua`.

Existem cinco linhagens Demoníacas e duas Arcanjo em cada categoria de rerrol. Entre as cinco raças Demoníacas, **DreadSeraph** tem peso de sorte menor que as outras quatro e é a única com asas. Os outros quatro Demônios têm chifres e aparências diferentes. As duas raças Arcanjo têm asas e auréolas distintas.

As sete disciplinas de combate são:
- Arcanjos: **Aurelia** (Lâmina Solar) e **Elyon** (Lâminas Astrais).
- Demônios: **DemonKingBlood** (espadão), **Hellflame** (punhos ígneos), **AbyssDevourer** (garras), **NightmareBorn** (lâminas duplas) e **DreadSeraph** (foice).

Cada estilo tem três habilidades e cooldown próprio. O servidor valida cooldown e energia; o HUD mostra a espera restante.

### Conteúdo exclusivo do criador

A conta reconhecida pelo nome de usuário `miguelff7_83738` recebe automaticamente:
- Clã privado **O Primeiro Criador**, família **Família do Dono** e religião **A Igreja do Criador**. Esses três registros não fazem parte dos rerrols públicos.
- Título **Arcanjo de Deus**, bênção permanente e atributos no máximo configurado.
- Todos os itens, armas, armaduras, planadores e montarias, além da montaria exclusiva **Serafim Soberano**.
- Montaria própria voadora com opção de abrir/recolher as asas.
- Painel de criador para entregar itens, ouro, definir nível, conceder tudo, atribuir tags e iniciar/encerrar eventos.

A autorização é verificada no servidor pelo campo `Player.Name`, não pelo DisplayName.

## Reinos, civilização e economia

Os quatro reinos iniciais são:
- **Emberfall** — Cidadela de Emberfall.
- **Luminara** — Aurora de Luminara.
- **Noxvale** — Fortaleza de Noxvale.
- **Sylvaris** — Bosque-Coroa.

Cada capital tem castelo, muralhas, torres, casas, mercado, ferreiro, taverna, estábulo, plantações e igreja com altar de oração. Há também três pequenos povoados entre as capitais.

Os jogadores podem jurar lealdade a um reino. Cada reino mantém um rei, cidadãos e tesouro. O rei pode definir imposto de 0% a 15%, declarar guerra e receber pontuação por eliminações de monstros durante a guerra. A guerra termina após 15 minutos e o reino vencedor recebe recompensa no tesouro.

A economia classifica a riqueza em **Pobre**, **Trabalhador**, **Rico**, **Nobre** e **Magnata**. Ganhos de ouro podem sofrer o imposto do reino e a parte tributada alimenta o tesouro.

Os NPCs das capitais têm rotinas simples por horário: trabalho, mercado, taverna/refeição e retorno para casa. Mercadores viajantes percorrem os mercados dos quatro reinos. Eles são uma simulação de rotina feita em Luau, não uma reprodução integral da IA de um jogo de mundo aberto comercial.

## Religiões, igrejas e oração

Os jogadores podem rerrolar uma religião do catálogo ou fundar uma religião própria por 10.000 de ouro. Religiões criadas por jogadores têm bônus próprios persistentes e podem receber membros.

A oração só funciona junto ao altar de uma igreja e é limitada a uma vez por fase da vida real no fuso configurado no servidor:
- Manhã: 06:00–11:59.
- Tarde: 12:00–17:59.
- Noite: 18:00–05:59.

A chance inicial de ser escolhido é **1 em 1.000 (0,1%)**. Cada oração válida aumenta a chance em 0,02 ponto percentual, até o limite de 5%. O jogador escolhido recebe a bênção, o item Selo da Bênção e o título **Santo**, além dos bônus de atributos.

## Montarias: filhotes e maturação

Todas as montarias passam pelos estágios **Baby → Juvenile → Adolescent → Adult**. O crescimento usa tempo real e continua enquanto o jogador está offline.

| Raridade | Tempo total para adulto |
|---|---:|
| Comum | 1 hora |
| Incomum | 2 horas |
| Raro | 5 horas |
| Épico | 10 horas |
| Lendário | 18 horas |
| Mítico | 36 horas |
| Demônio | 72 horas |
| Arcanjo | 168 horas (7 dias) |

Alimentar a montaria com comida aceita acelera o crescimento em 3,5% do tempo total por alimento, até um limite de 40% de aceleração acumulada. O HUD da montaria mostra estágio e progresso e oferece alimentação pelo celular.

O catálogo inclui cavalos, javalis, lobos, tartarugas, cabras, cervos, grifos, raias, pássaros, serpentes e dracos. Montarias voadoras têm controles de asas, subida e descida. O Serafim Soberano é exclusivo do criador.

## Profissões e coleta

- **Madeira:** cortar árvores para obter toras.
- **Mineração:** veios minerais com requisitos mínimos de nível.
- **Herbalismo:** coletar ervas, pétalas e cenouras.
- **Pesca:** peixes comuns e raros em pontos de água.
- **Caça:** carne, couro e materiais de criaturas.

Os materiais alimentam requisitos de domar, crafting e acesso às masmorras. Os recursos são adicionados ao inventário pelo servidor após validação de distância e nível.

## Masmorras e matchmaking

Cada fila verifica nível e materiais no servidor antes de cobrar. O grupo pode ter até quatro jogadores. Os materiais só são consumidos no lançamento; uma falha no teleporte tenta devolver os recursos.

| Masmorra | Nível mínimo | Materiais de entrada |
|---|---:|---|
| Cripta das Cinzas | 10 | 1 DungeonKey, 2 VoidShard |
| Catedral Submersa | 45 | 1 DungeonKey, 2 SilverCarp, 2 Moonpetal |
| Portão do Abismo | 120 | 2 DungeonKey, 4 VoidEssence, 3 IronOre |
| Santuário do Dragão | 350 | 3 DungeonKey, 8 BeastCore, 1 RoyalSeal |

As masmorras usam servidores reservados da própria experiência, separados do mapa aberto. A função de teleporte precisa ser testada em uma experiência publicada.

## Eventos do mundo

Um dia completo dentro de ECLIPSE dura **1 hora real**. No início de cada dia do mundo, o sistema faz uma rolagem de evento:

| Evento | Chance por dia do mundo |
|---|---:|
| Corrida do Ouro | 30% |
| Experiência em Dobro | 30% |
| Chuva de Meteoros | 10% |
| Lua de Sangue | 5% |
| Festival Cherry | 1% |
| Noite dos Mortos | 0,001% |

O painel do criador também permite iniciar qualquer evento manualmente e definir duração.

### Recompensas e encontros especiais

- **Lua de Sangue:** NPC fantasma Mira aparece em local aleatório e pode levar o jogador a uma arena privada. A história apresenta Kael, o guardião que ficou para proteger sua vila, com três fases de boss e uma relíquia de história. A **Lâmina da Lua Sangrenta** pode surgir em altar aleatório com 1% de chance por evento.
- **Chuva de Meteoros:** meteoro cai pelo mapa. Há 1% de chance por evento de surgir um Filhote Meteórico voador. Requisitos de domar são aleatórios e a captura é globalmente exclusiva para uma pessoa por dia do mundo.
- **Festival Cherry:** árvores ficam rosadas, coelhinhos podem ser domados com cenouras e flores concedem pétalas. O Unicórnio Ancestral tem chance de spawn de **1 em 1.000.000 (0,0001%) por evento**. Seus requisitos são aleatórios, o aviso aparece no chat e apenas um jogador na experiência pode conquistá-lo naquele dia do mundo.
- **Noite dos Mortos:** mortos-vivos surgem pelo mapa. O Cavaleiro Sem Cabeça aparece como boss nível 2.000. Recompensas para quem o derrota: Armadura do Cavaleiro 5%, Ceifadora do Cavaleiro 1% e Corcel do Cavaleiro 0,001%. O corcel é a montaria de evento mais rápida depois da montaria exclusiva do criador.
- **Lua de Sangue, Cherry e meteoros** usam registros globais de recompensa para impedir que servidores diferentes concedam a mesma captura especial mais de uma vez no mesmo dia do mundo.

Os eventos também alteram cor, atmosfera, luz, partículas, fogo, brilho, alertas e efeitos locais. O LOD desliga VFX de eventos que estejam longe da câmera para aliviar celulares.

## Segurança e desempenho

- Ações de combate, rerrol, inventário, compras, requisitos de dungeon e painel administrativo são validados no servidor.
- Cooldowns e custos de energia são verificados no servidor.
- `EclipseAntiExploit.server.lua` monitora deslocamentos anormais e tenta reverter movimento inválido. É uma camada inicial de proteção, não uma solução anti-cheat infalível.
- `EclipseClientLOD.client.lua` reduz efeitos de eventos distantes.
- HUDs e menus foram montados para telas touch.

## Estrutura no Explorer

Crie as pastas abaixo se ainda não existirem:

- `ReplicatedStorage/Shared`
- `ServerScriptService/Eclipse`
- `StarterPlayer/StarterPlayerScripts`

### ModuleScripts — ReplicatedStorage/Shared

- `EclipseConfig.lua`
- `CombatConfig.lua`
- `EclipseCatalog.lua`
- `EclipseDynastyCatalog.lua`
- `DynastyCombatConfig.lua`
- `AnimationManifest.lua`
- `AudioManifest.lua`

### Scripts — ServerScriptService/Eclipse

Crie como **Script**:
- `Bootstrap.server.lua`, `WorldGenerator.server.lua`, `SettingsService.server.lua`
- `InventorySkillService.server.lua`, `CombatService.server.lua`, `CharacterProgressionService.server.lua`
- `MonsterBrain.server.lua`, `MonsterSpawner.server.lua`, `BossDirector.server.lua`
- `NPCQuestShopService.server.lua`, `MountGliderService.server.lua`
- `EclipseDynastyService.server.lua`, `EclipseKingdomService.server.lua`
- `EclipseCivilizationWorld.server.lua`, `EclipseCitizenRoutine.server.lua`
- `EclipseGatheringService.server.lua`, `EclipseMountGrowthService.server.lua`
- `EclipseDungeonService.server.lua`, `EclipseDungeonInstance.server.lua`
- `EclipseEventService.server.lua`, `EclipseBloodMoonArena.server.lua`, `EclipseDayCycle.server.lua`
- `EclipseFlightService.server.lua`, `EclipseAdminService.server.lua`, `EclipseAntiExploit.server.lua`
- `DynastyWeaponVisualService.server.lua`

Crie como **ModuleScript**:
- `CinematicService.lua`
- `ArmorVisuals.lua`
- `RaceVisuals.lua`
- `DynastyVisuals.lua`

### LocalScripts — StarterPlayer/StarterPlayerScripts

- `MobileHUD.client.lua`, `AdventureMenu.client.lua`, `InventorySkillMenu.client.lua`
- `EclipseDestinyMenu.client.lua`, `EclipseAdminPanel.client.lua`
- `CustomCharacterAnimator.client.lua`, `RemoteCharacterAnimator.client.lua`
- `WeaponAnimationLoader.client.lua`, `CombatAnimationController.client.lua`
- `ClimbController.client.lua`, `EclipseEffects.client.lua`, `EnemyAnimationController.client.lua`
- `DualWeaponVisual.client.lua`, `TutorialGuide.client.lua`, `MountAnimationController.client.lua`
- `EclipseFlightController.client.lua`, `EclipseMountCareHUD.client.lua`, `EclipseMountFlightHUD.client.lua`
- `EclipseWorldNotifications.client.lua`, `EclipseEventAtmosphere.client.lua`, `EclipseClientLOD.client.lua`
- `EclipseCitizenDialogue.client.lua`, `EclipseNameplates.client.lua`, `EclipseMeteorFall.client.lua`

## Instalação e publicação

1. Configure o rig da experiência como **R15**.
2. Coloque cada arquivo no serviço indicado, respeitando Script, LocalScript e ModuleScript.
3. Ative **Game Settings → Security → Enable Studio Access to API Services** para testar DataStores no ambiente de desenvolvimento.
4. Publique a experiência antes de testar TeleportService, servidores reservados e permissões de assets.
5. Teste com vários jogadores: rerrols, oração, economia, guerras, dungeons, eventos, recompensas e salvamento.

DataStores usados:
- `EclipsePlayerSettings_v2`
- `EclipseProfiles_v2`
- `EclipseAdventureData_v1`
- `EclipseDynastyProfiles_v1`
- `EclipseFaithRegistry_v1`
- `EclipseKingdoms_v1`
- `EclipseMountGrowth_v1`
- `EclipseAdminTags_v1`
- `EclipseGlobalEventClaims_v1`

## Animações, áudio e estado de teste

O animador procedural desativa o `Animate` padrão e gera poses de locomoção, armas, combate, esquiva, escalada, planagem, queda e entrada meteórica. Os sete estilos raros têm poses e silhuetas distintas.

Os IDs definitivos de animações publicadas ainda precisam ser criados/preenchidos no `AnimationManifest.lua`. Os slots de áudio no `AudioManifest.lua` também precisam de IDs de SFX publicados e autorizados para a experiência; não há IDs de som inventados neste projeto.

**Importante:** os arquivos foram atualizados no GitHub, mas esta revisão não executou o jogo dentro do Roblox Studio/Rustudio nem publicou a experiência. Os serviços de DataStore, TeleportService, os rigs R15 e a integração de cada script precisam ser testados em um servidor publicado. A geração de cidades, montarias, chefes e efeitos ainda é majoritariamente procedural e pode ser refinada depois com modelos e animações finais.
