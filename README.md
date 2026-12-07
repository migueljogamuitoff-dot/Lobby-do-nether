# ECLIPSE — ERA DOS MONSTROS

RPG de ação dark-fantasy para Roblox, organizado em Luau para edição pelo Rustudio mobile.

O repositório reaproveita o antigo projeto `Lobby-do-nether`. O conteúdo do lobby anterior foi substituído na branch principal; o histórico Git continua disponível.

## Visão geral

- Mundo aberto com Vale das Cinzas, cinco capitais de reinos, vilas, ruínas, florestas, rios, igrejas, mercados, castelos e plantações.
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
- `EclipseCosmeticCatalog.lua`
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
- `EclipseAnimationEngine.client.lua`, `EclipseRemoteAnimationEngine.client.lua`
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
- `EclipseNecromancy_v1`

## Animações, áudio e estado de teste

O animador procedural desativa o `Animate` padrão e gera poses de locomoção, armas, combate, esquiva, escalada, planagem, queda e entrada meteórica. Os sete estilos raros têm poses e silhuetas distintas.

Os IDs definitivos de animações publicadas ainda precisam ser criados/preenchidos no `AnimationManifest.lua`. Os slots de áudio no `AudioManifest.lua` também precisam de IDs de SFX publicados e autorizados para a experiência; não há IDs de som inventados neste projeto.

**Importante:** os arquivos foram atualizados no GitHub, mas esta revisão não executou o jogo dentro do Roblox Studio/Rustudio nem publicou a experiência. Os serviços de DataStore, TeleportService, os rigs R15 e a integração de cada script precisam ser testados em um servidor publicado. A geração de cidades, montarias, chefes e efeitos ainda é majoritariamente procedural e pode ser refinada depois com modelos e animações finais.


## Temporada de Natal — ECLIPSE Christmas Festival

A temporada natalina usa o fuso de São Paulo (UTC−3) e fica ativa de **1º a 25 de dezembro**, todos os anos.

### Eventos e chefes
- Um Festival de Natal começa automaticamente a cada **3 horas** e dura **25 minutos**. O criador também pode iniciá-lo manualmente pelo painel administrativo.
- Os quatro chefes surgem em Noelheim: **Guardião do Boneco de Neve**, **Krampus**, **General Quebra-Nozes** e **Papai Noel Corrompido**.
- Cada chefe entrega seu material exclusivo ao jogador que deu o golpe final. O serviço universal também dá materiais aos demais chefes do jogo.
- As recompensas máximas do Papai Noel têm rolagens independentes: **Armadura do Papai Noel 25%**, **Espada Estrela do Inverno 5%** e **Trenó com duas renas 0,5%**. O trenó é a recompensa mais rara e é uma montaria voadora Mythic.

### Moedas, loja e forja
- **Gingerbread** — moeda mais comum, obtida dos chefes e do Diário.
- **SnowflakeCoin** — moeda intermediária, com chance de cair nos chefes.
- **CandyCane** — moeda mais rara, com chance pequena de cair nos chefes e presença em recompensas especiais.
- Durante cada aparição do evento, três NPCs temporários surgem em Noelheim: **Tília** (loja), **Mestre Elo** (forja) e **Nina** (diário). Loja e forja ficam fechadas fora do evento.
- Os materiais exclusivos dos chefes de Natal e de outros eventos podem ser transformados em armas e armaduras nas receitas da forja temporária do Polo Norte.

### Diário de Natal
- O calendário tem **25 presentes**, um resgate por dia real, de 1º até 25 de dezembro. O presente corresponde ao dia atual e não exige uma sequência de login.
- O progresso e o resgate usam o DataStore `EclipseChristmasDaily_v1`. Presentes pendentes são recuperados quando o jogador retorna, caso uma falha de inventário impeça a primeira entrega.

### Noelheim, neve e lobby
- **Noelheim — Vila da Estrela do Norte** é o quinto reino, com capital, casas, mercado, igreja, NPCs civis e pontos de rotina.
- Durante toda a temporada há neve caindo, iluminação de inverno, névoa fria e aurora boreal durante os eventos. Pinheiros decorados, presentes, bonecos de neve, ornamentos e neve nos telhados aparecem no lobby inicial, nos povoados e nas capitais.
- Um portal temporário no lobby inicial leva a Noelheim; outro portal permite retornar ao spawn.
- O botão natalino do HUD abre o Diário, a Loja e a Forja pelo celular.

### Linhagens sazonais
O catálogo de rerrol inclui a raça **Frostborn**, o sangue raro **NorthStarBlood**, o clã **HollyWatch**, os **ReindeerRiders**, a família **WinterKin**, a religião **GuidingStarChurch** e a **ChurchOfWinterStar**. Noelheim também está disponível na seleção de reinos.

### Arquivos da temporada

**ModuleScript — ReplicatedStorage/Shared**
- `EclipseChristmasCatalog.lua` — calendário, moedas, lojas, receitas, quatro chefes e chances de drop.

**Scripts — ServerScriptService/Eclipse**
- `EclipseChristmasService.server.lua` — agenda de 3 horas, NPCs temporários, bosses, recompensas, diário, loja, forja, neve, iluminação, aurora e portais.
- `EclipseNecromancyService.server.lua` — almas, extração e desbloqueio de sombras.
- `EclipsePetCompanionService.server.lua` — pets flutuantes que seguem o jogador e aceitam carinho.
- `EclipseBossMaterialService.server.lua` — entrega materiais exclusivos de todos os chefes.

**LocalScripts — StarterPlayer/StarterPlayerScripts**
- `EclipseChristmasMenu.client.lua` — interface mobile do Diário, Loja e Forja.
- `WorldStatusPanel.client.lua`, `NecromancerCollection.client.lua` — painel 3D de status e coleção de almas.
- `CosmeticVisibilitySettings.client.lua`, `PvPToggle.client.lua` — preferências visuais locais e PvP voluntário.
- `EclipseChristmasSnow.client.lua` — neve caindo para cada jogador.

DataStore adicional: `EclipseChristmasDaily_v1`.

**Instalação e teste:** os arquivos acima precisam ser colocados nos serviços correspondentes, a experiência precisa estar publicada e os serviços de API/DataStore habilitados. A temporada e os portais ainda precisam ser verificados em um servidor Roblox real; a alteração no GitHub, por si só, não instala os scripts em um Place já publicado.


### Papai Noel — encontro em ondas e arena exclusiva
- O evento natalino tem duração padrão de **2h30** (9.000 segundos). O diretor do evento mantém um único relógio de festival.
- Papai Noel não nasce junto dos outros chefes nem em posição aleatória. Ele aparece na **Arena da Estrela**, um local fixo e exclusivo criado dentro de Noelheim enquanto o evento está ativo.
- A chegada toca o sino natalino e envia anúncio global no chat. O áudio usa o asset configurado em `EclipseChristmasCatalog.SantaBellSoundId` e também está listado em `AudioManifest.SantaArrivalBell`; o asset precisa estar autorizado para a experiência Roblox.
- São até **5 aparições** por festival: a primeira no início e as seguintes a cada 30 minutos, contados pelo relógio do evento. A luta não pausa o relógio. Se o horário de uma onda chegar enquanto Papai Noel ainda estiver vivo, a próxima onda fica aguardando; ao derrotá-lo, a onda pendente nasce imediatamente. O contador nunca reinicia ao matar o chefe.
- Quando o festival termina ou é encerrado pelo painel, Papai Noel desaparece, o contador é invalidado e as aparições restantes são canceladas.
- O Papai Noel tem modelo aumentado e musculoso, traje vermelho, barba e saco de presentes. A arena tem pilares natalinos, runas brilhantes e duas renas bípedes gigantes em estilo meme.
- Padrões de combate: invocar três Elfos Bombados, pulso de Espírito Natalino em área e chuva de estrelas doces que perseguem posições de jogadores. As habilidades têm intervalo interno de 38 segundos entre sequências.
- Cada aparição tem drops próprios: armadura (25%), espada Estrela do Inverno (5%) e trenó voador com renas (0,5%). Os dois títulos supremos são rolagens independentes de **0,000001% cada** por derrota do Papai Noel.
- Cinco títulos sazonais: Guardião da Nevasca, Caçador de Krampus, General dos Brinquedos, Espírito Natalino e Papai Noel. Os três primeiros também podem cair dos chefes correspondentes; os dois últimos são exclusivos do Papai Noel.


## Classes permanentes e combate por especialidade

A primeira entrada apresenta seis classes. A escolha é gravada no perfil de aventura e o servidor recusa uma segunda escolha:
- **Arqueiro:** recebe Arco de Treino; +25% de alcance e bônus de dano com flechas.
- **Guerreiro:** recebe Lâmina de Treino; +8% de dano geral e bônus adicional com espadas, parry e arremesso (recarga de 8 s).
- **Tanque:** recebe Escudo de Treino; recebe 28% menos dano, causa 8% menos dano e pode erguer um escudo físico.
- **Mago:** recebe Cajado de Aprendiz; fogo, nova de gelo e raio arcano, +8% de dano mágico e +20% de alcance.
- **Necromante:** recebe Grimório de Almas; coleta almas, extrai sombras e invoca até dois súditos; +4% de dano nas habilidades e +10% de alcance.
- **Assassino:** recebe Adagas de Treino; bônus com adagas, furtividade natural e habilidades Passo Sombrio, Véu das Sombras e Execução Sombria.

O **Dono** (conta Roblox `miguelff7_83738`) recebe a classe especial Owner: acesso às habilidades das seis classes e os melhores bônus combinados. A classe Owner não é selecionável por jogadores comuns.

### Controles de combate
- **E:** parry (janela de 0,34 s; acerto frontal devolve um contra-golpe e interrompe o inimigo).
- **G pressionado:** erguer/abaixar escudo (Tanque e Dono).
- **T:** arremessar a espada equipada (Guerreiro e Dono).
- **B:** disparar flecha (Arqueiro e Dono).
- **4 / 5 / 6:** Bola de Fogo / Nova Glacial / Raio Arcano (Mago e Dono).
- **V:** invocar súdito (Necromante e Dono).
- **7 / 8 / 9:** Passo Sombrio / Véu das Sombras / Execução Sombria (Assassino e Dono).
- No celular, os mesmos comandos aparecem em botões de habilidade na tela. Parry está disponível para todas as classes.

As habilidades e seus alvos são validados no servidor; os tempos de recarga também são controlados no servidor. O parry foi integrado aos ataques da IA comum, chefes e chefe da Lua de Sangue. O escudo e o bônus defensivo da classe são aplicados aos ataques dessas fontes.


## Classes, equipamentos iniciais, atributos e colecionáveis

### Seis classes permanentes
A tela de primeira entrada oferece **Arqueiro, Guerreiro, Tanque, Mago, Necromante e Assassino**. A escolha fica salva no perfil e o servidor não aceita uma segunda escolha. O Dono `miguelff7_83738` tem acesso a todas as habilidades e ao arsenal inicial completo.

Cada classe começa com equipamento básico, não uma arma final:
- Arqueiro: Arco de Treino.
- Guerreiro: Lâmina de Treino.
- Tanque: Escudo de Treino e lâmina básica.
- Mago: Cajado de Aprendiz.
- Necromante: Grimório de Almas.
- Assassino: Adagas de Treino.

Armas melhores continuam sendo obtidas e equipadas pelo inventário. O Mercador Secreto vende melhorias de classe como Arco de Caçador, Arco Longo Real, Arco de Osso Dracônico, Adagas Presa Noturna, Adagas Abissais, Cajado Astral e Grimório do Vazio. A especialização dá bônus quando o jogador usa o tipo de arma da classe; não transforma o equipamento inicial em item obrigatório.

### Especialidades e habilidades
- **Arqueiro:** disparo de flecha, alcance ampliado e bônus de dano com arco.
- **Guerreiro:** dano corpo a corpo especializado, parry e arremesso de espada.
- **Tanque:** escudo físico enquanto bloqueia e redução de dano.
- **Mago:** Bola de Fogo, Nova Glacial e Raio Arcano.
- **Necromante:** coleta almas, extrai sombras de inimigos derrotados e invoca até dois súditos.
- **Assassino:** Passo Sombrio, Véu das Sombras (8 segundos) e Execução Sombria. A furtividade natural e o Véu reduzem o alcance de detecção dos monstros.

### Atributos e painel flutuante
Os atributos distribuíveis agora incluem **Força, Vigor, Agilidade, Espírito, Sorte, Furtividade, Inteligência, Defesa, Vida e Stamina**. A Sorte melhora as probabilidades de drops; Furtividade reduz a detecção dos monstros; Inteligência fortalece habilidades mágicas; Defesa reduz dano; Vida e Stamina aumentam os respectivos recursos.

O botão **STATUS** abre um painel 3D no mundo, preso ao personagem em forma de BillboardGui, não um painel que cobre a tela. O personagem fica parado enquanto consulta os atributos; outros jogadores próximos também conseguem ver o painel. Fechar o painel restaura a movimentação.

### Almas e súditos do Necromante
Derrotar monstros concede almas ao Necromante. Os corpos derrotados podem receber um prompt temporário de extração: a chance é maior para criaturas comuns e menor para inimigos poderosos e chefes. Sombras extraídas ficam desbloqueadas; outras podem ser compradas com almas no menu **ALMAS**. O súdito equipado pode ser melhorado até o nível 20 com almas: aumenta vida e dano PvE, e o dano PvP continua limitado a 500.

No PvP opcional, os dois jogadores precisam ativar PvP. Súditos só entram na luta contra jogadores que também ativaram PvP e já estão em combate. Eles atacam a cada 3,5 segundos; o dano PvP é escalonado por tipo de sombra (100 a 500) e há limite de dois súditos por Necromante.

### Cosméticos e mascotes
O catálogo possui **100 cosméticos equipáveis: 95 comuns do mundo e 5 exclusivos de Natal**. Eles podem cair de monstros; chefes têm uma chance maior de conceder cosméticos lendários e os chefes natalinos podem conceder os cinco visuais sazonais.

Mascotes raríssimos podem cair de monstros e chefes. Eles flutuam ao lado do dono, seguem o personagem, têm interação de carinho e **não atacam**. Os pets de chefe têm chance de 0,001% por derrota; os pets de monstros comuns também são raros.

### Preferências visuais e PvP
O menu **VISUAL** tem duas opções locais: esconder somente a própria armadura ou esconder as armaduras de todos os outros jogadores. Essas opções mudam apenas a aparência na sua tela, sem remover armaduras para os demais.

O botão **PVP** ativa ou desativa o PvP voluntário. O combate entre jogadores só acontece quando ambos ativaram a opção; defesa, bloqueio e bônus de classe são aplicados também nesse modo.


## Atualização de classes, status, cosméticos e companheiros

### Instalação obrigatória dos sistemas recentes

**ModuleScripts — ReplicatedStorage/Shared**
- `EclipseCatalog.lua` — catálogo principal; exige `EclipseCosmeticCatalog.lua` como ModuleScript irmão.
- `EclipseCosmeticCatalog.lua` — 100 cosméticos (95 normais e 5 natalinos) e catálogo de pets.

**Scripts — ServerScriptService/Eclipse**
- `CharacterProgressionService.server.lua` — seleção permanente das seis classes, atributos, furtividade, sorte, PvP e painel de status no mundo.
- `ClassCombatService.server.lua` — parry, escudo, espada, arco, magias, habilidades do Assassino e invocação.
- `InventorySkillService.server.lua` — entrega dos equipamentos iniciais, inventário, equipamento de cosméticos e pets.
- `EclipseNecromancyService.server.lua` — almas, extração e coleção de sombras.
- `EclipsePetCompanionService.server.lua` — mascotes flutuantes e interação.
- `SettingsService.server.lua` — preferências locais de visibilidade de armadura.
- `MonsterBrain.server.lua` e `BossDirector.server.lua` — IA, detecção por furtividade, recompensas e integração de sombras/pets.
- `EclipseChristmasService.server.lua` — recompensas e pets raros dos chefes de Natal.

**LocalScripts — StarterPlayer/StarterPlayerScripts**
- `ClassSelection.client.lua` — escolha inicial de classe.
- `ClassCombatController.client.lua` — controles mobile e teclado das habilidades.
- `WorldStatusPanel.client.lua` — botão que abre/fecha o painel 3D de status no mundo.
- `NecromancerCollection.client.lua` — coleção de almas e súditos.
- `InventorySkillMenu.client.lua` — inventário e ações de equipar armas, cosméticos e pets.
- `CosmeticVisibilitySettings.client.lua` — esconder a própria armadura ou a armadura dos outros, somente na visão local.
- `PvPToggle.client.lua` — ativação voluntária de PvP.

### Equipamentos iniciais por classe
- Arqueiro: Arco de Treino.
- Guerreiro: Lâmina de Treino.
- Tanque: Escudo de Treino e Lâmina de Treino.
- Mago: Cajado de Aprendiz.
- Necromante: Grimório de Almas.
- Assassino: Adagas de Treino.
- Criador: arsenal inicial de todas as classes e acesso a todas as habilidades.

### Importante antes de publicar
Coloque cada arquivo no serviço e no tipo indicados. Não crie todos como Script: arquivos `.client.lua` são LocalScripts e arquivos da pasta Shared são ModuleScripts. O painel de status é um BillboardGui criado pelo servidor e fica no mundo, não é um menu que cobre a tela. A sincronização do GitHub não altera automaticamente um Place já publicado. Ainda é necessário testar no Rustudio/Roblox, principalmente DataStores, rigs, ferramentas, animações, PvP e teleporte.


## Códigos de resgate e painel administrativo atualizado

### Códigos
A seção **CÓDIGOS • RESGATE DE RECOMPENSAS** fica no final do menu de Configurações. Cada código pode ser resgatado uma única vez por conta; a validação é feita no servidor e registrada no DataStore `EclipseRedeemedCodes_v1`.

**Lançamento**
- `RELEASE` — ouro, XP e poções; concede também o título exclusivo **PIONEIRO DO ECLIPSE** somente em 06/12/2026 (dia de lançamento).
- `WELCOME` — ouro, XP e materiais.
- `BETA` — XP, fragmentos e elixires.

**Natal**
- `NOEL2026`
- `FROSTGIFT`
- `KRAMPUSNIGHT`
- `TOYMAKER`
- `NORTHSTAR`

Todos os oito códigos expiram em **06/02/2027 às 23:59:59 no horário de Brasília**, dois meses-calendário após o lançamento. O título de lançamento não pode ser obtido depois do dia 06/12/2026, mesmo que o código RELEASE ainda esteja dentro da validade.

### Instalação adicional
- `ServerScriptService/Eclipse/EclipseCodeService.server.lua` — Script; valida códigos, controla validade e resgate único e entrega recompensas.
- `ServerScriptService/Eclipse/EclipseAdminService.server.lua` — Script; cria o comando privado `/painel` com TextChatCommand.
- `StarterPlayer/StarterPlayerScripts/EclipseAdminPanel.client.lua` — LocalScript; painel exclusivo do criador, aberto apenas pelo comando.
- `StarterPlayer/StarterPlayerScripts/MobileHUD.client.lua` — LocalScript; contém a seção de resgate no fim das Configurações.

### Painel do criador
Somente o usuário Roblox `miguelff7_83738` pode abrir e executar comandos administrativos. Digite `/painel` no chat novo do Roblox; o TextChatCommand intercepta o comando, sem publicar a mensagem no chat. O painel não possui botão permanente na tela.

Além dos controles anteriores, agora permite:
- Entregar itens e armas por ID.
- Remover itens e armas do inventário do jogador; se a última unidade removida estiver equipada, o equipamento é retirado também.
- Dar ouro, definir ou reduzir nível e entregar todos os itens.
- Definir clã por ID (`None`, `Ashen`, `Moon` ou `Rift`).

As operações são validadas novamente no servidor. O comando usa TextChatService com `DeliverMessage=false`, então a mensagem não é enviada aos outros jogadores nem aparece no chat público. Depende do sistema de chat novo; o chat legado não oferece o mesmo comportamento de comando oculto.


## Classes expandidas, poções, domador e mobilidade

O sistema de seleção inicial agora oferece dez classes permanentes:
- **Guerreiro, Arqueiro, Tanque, Mago, Necromante e Assassino** — as seis classes existentes.
- **Médico** — Cajado do Curandeiro e habilidade Pulso Médico: cura aliados próximos e concede bônus temporários de combate.
- **Minerador** — Picareta do Minerador e bônus de rendimento na mineração.
- **Domador** — Chicote do Domador; pode domar animais selvagens com requisitos e chance de sucesso diferentes por espécie. O limite inicial é três companheiros.
- **Ferreiro** — Martelo do Ferreiro, classe adicional para completar as dez opções.

A seleção é permanente e aparece para contas que ainda não escolheram classe. O criador mantém suas permissões especiais.

### Botica do Eclipse

A NPC Serena, a Botica, abre uma loja própria de poções em Greywatch. Há poções temporárias de força, durabilidade/defesa, vida, stamina, inteligência, velocidade, agilidade, espírito, sorte, furtividade e vigor. O **Elixir de Experiência** é intencionalmente o item mais caro da botica e concede bônus temporário de XP. A duração e os efeitos são controlados pelo servidor.

### Companheiros do Domador

Animais selvagens de quatro espécies iniciais aparecem em áreas naturais: coelho, cervo, lobo e javali. A tentativa de domar consome o alimento exigido pela espécie e pode falhar. O Domador pode configurar cada companheiro para:
- Seguir o jogador.
- Caçar com Arco de Caça de Companheiro.
- Minerar com Picareta de Companheiro.
- Coletar madeira com Machado de Companheiro.

Cada atividade exige a ferramenta correspondente no inventário do jogador. Os companheiros de trabalho geram recursos em ciclos de 45 segundos. A lista de até três animais e suas atividades é salva por jogador.

### Mercado dos Aventureiros

Uma barraca no lobby abre o mercado entre jogadores. É possível anunciar itens do inventário, comprar anúncios de outros jogadores e cancelar anúncios próprios. Cada jogador pode manter até cinco anúncios, cada anúncio dura sete dias e títulos exclusivos não podem ser vendidos. Os itens são retirados do inventário ao anunciar (escrow); o ouro da venda é creditado ao vendedor, inclusive por saldo pendente se ele estiver offline.

### Dash e efeitos

O dash tem cooldown validado no servidor, impulso direcional, botão touch e atalho Shift. A animação procedural inclina o corpo e articula braços e pernas; o cliente adiciona rastro e partículas com limpeza automática. O som usa o slot `Dodge` do `AudioManifest.lua`; ele só toca quando um ID de áudio autorizado for configurado.

### Arquivos adicionais

**Scripts — ServerScriptService/Eclipse**
- `EclipsePlayerMarket.server.lua` — barraca, anúncios, escrow, compras e pagamentos pendentes.
- `EclipseTamingService.server.lua` — animais selvagens, domar, companheiros e atividades.

**LocalScripts — StarterPlayer/StarterPlayerScripts**
- `EclipseClassSelection.client.lua` — seleção inicial das dez classes.
- `EclipsePlayerMarket.client.lua` — interface mobile do mercado.
- `EclipseTamerPanel.client.lua` — comandos de atividade dos companheiros.
- `EclipseDashEffects.client.lua` — rastro, partículas e slot de SFX do dash.

O NPC `PotionVendor` é criado por `NPCQuestShopService.server.lua`; as poções e preços ficam no catálogo compartilhado.


### Importação no Rustudio (Android)

O arquivo `main.zip` é o **código-fonte do jogo**, não é um modelo 3D. Não use o importador gITF/GLB/FBX/OBJ. Extraia o ZIP com o gerenciador de arquivos e transfira os scripts para os serviços/pastas correspondentes no projeto do Rustudio. Os arquivos `.server.lua` são Scripts; `.client.lua` são LocalScripts; módulos compartilhados são ModuleScripts. O ZIP não é um projeto Roblox Studio pronto para abrir diretamente como um único arquivo place.

### HUD mobile atualizado

O HUD de combate mobile foi reorganizado para reduzir a obstrução da tela: ataque, dash, esquiva e defesa ficam como controles compactos e discretos; habilidades secundárias e ataque forte ficam recolhidos no botão **HAB.** e aparecem somente quando o jogador abre o painel. O painel de status e o botão de configurações receberam transparência e bordas mais suaves. O dash permanece acessível diretamente no HUD.


## Motor de animação próprio R15

O controlador local foi substituído por `EclipseAnimationEngine.client.lua`, com poses procedurais próprias para locomoção, postura de arma, ataques, combos, dash, salto, queda, aterrissagem, escalada e planagem. `EclipseRemoteAnimationEngine.client.lua` renderiza a linguagem de movimento dos outros jogadores no cliente. O `WeaponAnimationLoader.client.lua` permanece como camada opcional: com IDs vazios, o motor procedural continua responsável; quando IDs de locomoção válidos forem publicados e configurados, a camada de clipes pode assumir a locomoção. O antigo `CustomCharacterAnimator.client.lua` e `RemoteCharacterAnimator.client.lua` foram removidos para evitar dois controladores locais concorrentes. O gerador procedural não substitui a publicação de clipes autorais; esses IDs continuam sendo adicionados posteriormente em `AnimationManifest.lua`.


## Animações contextuais de traversal e recuperação de queda

O AnimationManifest.lua agora reserva slots autorais para armas e contextos: combate, idle/caminhada/corrida, salto/queda, escalada, montaria e profissões de coleta/plantio. Os IDs ficam vazios até o criador publicar os próprios clipes R15. O motor procedural continua como fallback.

- EclipseAnimationEngine.client.lua: reconhece os atributos EclipseWeaponSet, EclipseWeaponType e WeaponType; adapta a postura de montaria e escalada ao tipo/peso da arma e exibe a pose de recuperação.
- EclipseTraversalRecovery.server.lua: valida no servidor uma sequência direcional de quatro entradas durante quedas perigosas; aplica impulso de recuperação somente após sequência correta e calcula dano de queda no pouso.
- EclipseFallRecovery.client.lua: minigame compatível com toque e teclado; sequência curta e janela de tempo apertada. O efeito visual de flash-step é local, enquanto a validação e o impulso são do servidor.

**Instalação:** Script em ServerScriptService/Eclipse/EclipseTraversalRecovery.server.lua; LocalScript em StarterPlayer/StarterPlayerScripts/EclipseFallRecovery.client.lua; substituir o ModuleScript ReplicatedStorage/Shared/AnimationManifest.lua pela versão atualizada. O Place publicado não recebe alterações automaticamente pelo GitHub.

**Limites desta etapa:** os slots de animação ainda precisam receber IDs publicados. O minigame de queda já tem validação e dano no servidor, mas a sequência visual final de agarrar a parede/flash-step ainda depende dos clipes autorais e de teste real no Roblox. A stamina de escalada e a animação específica de plantio precisam ser conectadas aos sistemas de escalada/profissão correspondentes antes de serem consideradas concluídas.


## Vento natural e vegetação animada

- WorldGenerator marca as copas das árvores e gera pequenas manchas de grama e arbustos com tags EclipseWindLeaf, EclipseWindGrass e EclipseWindBush.
- EclipseNaturalWind.client.lua aplica balanço local suave com fases diferentes, rajadas variáveis e LOD por distância (não cria física de servidor por folha).
- O serviço de coleta marca ervas para que também reajam ao vento.

## Escalada, stamina e ações de profissão

- CharacterProgressionService aplica custo extra de stamina ao escalar com armas pesadas (Heavy/Axe/Hammer), médio com espada/lança/picareta e menor com armas leves.
- ClimbController reduz a velocidade conforme o peso da arma e entra em estado de queda quando a stamina zera.
- EclipseAnimationEngine e EclipseRemoteAnimationEngine renderizam poses diferentes de escalada e montaria para o jogador local e para os outros jogadores.
- EclipseProfessionAnimation.client.lua aciona a pose contextual de coleta/plantio nos prompts de profissão.
- EclipseTraversalRecovery valida o minigame no servidor e agora exige uma parede próxima para executar o agarrão e o impulso de recuperação.

**Novos arquivos para importar:** StarterPlayer/StarterPlayerScripts/EclipseNaturalWind.client.lua e StarterPlayer/StarterPlayerScripts/EclipseProfessionAnimation.client.lua. Atualize também os scripts existentes listados acima. O vento é local por cliente para manter o custo de rede baixo. IDs de clipes autorais permanecem em branco até serem publicados; as poses procedurais são o fallback. Teste em servidor Roblox antes de publicar para validar física, replicação e desempenho no seu celular.


### Importação desta revisão

Arquivos novos: `StarterPlayer/StarterPlayerScripts/EclipseNaturalWind.client.lua`, `EclipseProfessionAnimation.client.lua`, `EclipseFallRecovery.client.lua` e `ServerScriptService/Eclipse/EclipseTraversalRecovery.server.lua`.

Arquivos substituídos/atualizados: `ServerScriptService/Eclipse/WorldGenerator.server.lua`, `EclipseGatheringService.server.lua`, `CharacterProgressionService.server.lua`; `StarterPlayer/StarterPlayerScripts/ClimbController.client.lua`, `EclipseAnimationEngine.client.lua`, `EclipseRemoteAnimationEngine.client.lua`, `WeaponAnimationLoader.client.lua`; e `ReplicatedStorage/Shared/AnimationManifest.lua`.

No Rustudio, mantenha cada arquivo como o tipo correto (Script no ServerScriptService, LocalScript no StarterPlayerScripts e ModuleScript em ReplicatedStorage/Shared). Não duplique os controladores antigos. Depois teste em um servidor com pelo menos dois jogadores: animação remota, escalada com e sem arma, queda, sequência de parede, montaria, coleta de ervas e vento em dispositivos móveis.
