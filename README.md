# ECLIPSE — ERA DOS MONSTROS

RPG de ação dark-fantasy para Roblox, desenvolvido em Luau e organizado para edição pelo Rustudio mobile.

O repositório reaproveita o antigo projeto Lobby-do-nether. O conteúdo do lobby antigo foi substituído no branch principal; o histórico Git permanece disponível.

## Visão do jogo

- Fantasia sombria com regiões abertas, vilas, ruínas, rios, florestas e entradas de masmorras.
- Progressão por nível, XP, pontos de atributo, árvores de habilidades e equipamentos.
- Combate com punhos, espadas leves/pesadas, lâminas duplas e lanças.
- IA de monstros com patrulha, perseguição, investigação, emboscada, esquiva e defesa.
- Chefes com fases, telegráficos, ataques em área, invocações e recompensas.
- Raças, clãs, armaduras com peso, montarias, planadores, escalada e stamina.
- Missões de tutorial e história, NPCs, lojas e mercador secreto.
- Cutscenes de armas raras, chefes e baús.
- Interface mobile e presets de qualidade visual.

## Estrutura no Explorer

Crie estas pastas no Roblox Studio/Rustudio se elas ainda não existirem:

- `ReplicatedStorage/Shared`
- `ServerScriptService/Eclipse`
- `StarterPlayer/StarterPlayerScripts`

### ModuleScripts em ReplicatedStorage/Shared

- `EclipseConfig.lua` — configuração do mundo e presets gráficos.
- `CombatConfig.lua` — arquétipos de armas, ataques e habilidades.
- `EclipseCatalog.lua` — catálogo de itens, armas, raças, clãs, armaduras, montarias, planadores, missões, NPCs e lojas.
- `AnimationManifest.lua` — slots para clips R15 publicados pelo criador.
- `AudioManifest.lua` — slots para SFX publicados/autorizados para a experiência.

### Scripts em ServerScriptService/Eclipse

Crie como **Script**:
- `Bootstrap.server.lua` — iluminação dark fantasy.
- `WorldGenerator.server.lua` — região inicial Vale das Cinzas.
- `SettingsService.server.lua` — preferências do jogador.
- `InventorySkillService.server.lua` — perfil, inventário, XP, ouro, armas e árvore de habilidades.
- `CombatService.server.lua` — combate validado no servidor.
- `CharacterProgressionService.server.lua` — raças, clãs, armaduras, atributos e stamina.
- `MonsterBrain.server.lua` — inteligência dos monstros.
- `MonsterSpawner.server.lua` — população inicial e chefe.
- `BossDirector.server.lua` — fases e ataques dos chefes.
- `NPCQuestShopService.server.lua` — NPCs R15 com trajes próprios, tutorial, missões e lojas.
- `MountGliderService.server.lua` — montarias com silhuetas específicas e planadores.

Crie como **ModuleScript**:
- `CinematicService.lua`
- `ArmorVisuals.lua`
- `RaceVisuals.lua`

### LocalScripts em StarterPlayer/StarterPlayerScripts

- `MobileHUD.client.lua` — HUD de vida, stamina, energia e opções.
- `AdventureMenu.client.lua` — personagem, raças, clãs, armaduras, missões, montarias e lojas.
- `InventorySkillMenu.client.lua` — inventário e constelações de habilidades.
- `CustomCharacterAnimator.client.lua` — animação R15 procedural própria do jogador; desativa o Animate padrão.
- `WeaponAnimationLoader.client.lua` — toca clips autorados quando os IDs forem preenchidos.
- `CombatAnimationController.client.lua` — botões mobile e entrada de combate.
- `ClimbController.client.lua` — escalada com botões touch, terreno rochoso e penalidade de peso.
- `EclipseEffects.client.lua` — VFX locais de ataques e habilidades.
- `EnemyAnimationController.client.lua` — animação procedural de monstros e chefes.
- `RemoteCharacterAnimator.client.lua` — reprodução das poses procedurais dos outros jogadores em cada cliente, usando estados replicados.
- `DualWeaponVisual.client.lua` — lâmina visual da mão secundária.
- `MountAnimationController.client.lua` — marcha e idle locais para as montarias.
- `TutorialGuide.client.lua` — orientação inicial mobile.

## Configuração e teste

1. Configure o tipo de rig do jogo como **R15**.
2. Insira cada arquivo no serviço indicado acima, respeitando Script, LocalScript e ModuleScript.
3. Habilite **Game Settings → Security → Enable Studio Access to API Services** para testar DataStores no ambiente de desenvolvimento.
4. Publique a experiência para testar DataStores e permissões de assets de forma representativa.
5. Use um servidor de teste com mais de um jogador para verificar combate, recompensas de chefe, loot, lojas e persistência.

Os DataStores usam os nomes `EclipsePlayerSettings_v2`, `EclipseProfiles_v2` e `EclipseAdventureData_v1`. Falhas de carregamento usam valores padrão e produzem avisos no Output.

## Animações próprias e SFX

O controlador `CustomCharacterAnimator` desativa o script padrão `Animate` e gera poses R15 para idle, caminhada, corrida, posturas de arma, ataques, esquiva, salto, queda, aterrissagem, escalada, montaria e planador.

Os clips definitivos de alta qualidade devem ser criados no Animation Editor e publicados sob uma conta/grupo que tenha permissão para usar os assets na experiência. Depois, preencha os campos vazios do `AnimationManifest.lua` com os IDs desses clips. O `WeaponAnimationLoader` só substitui a camada procedural quando o conjunto da arma tem Idle, Walk e Run válidos; clips de ação são opcionais. Não foram colocados IDs fictícios.

Preencha os campos vazios de `AudioManifest.lua` com IDs de áudio que possam ser usados na experiência. Até lá, os efeitos visuais funcionam sem sons quebrados.

## Gráficos e limites da plataforma

O menu oferece perfis Econômico, Baixo, Médio, Alto e Ultra, escala de detalhe visual, sombras, efeitos e adaptação básica por FPS. Um script Luau normal não pode forçar diretamente a resolução interna da renderização 3D do Roblox; a escala de detalhe do ECLIPSE reduz custos visuais sem alegar que altera a resolução nativa. A interface continua nítida.

## Salvamento das opções

FOV, sensibilidades e opção de pular cutscene de baú são autosalvos. A escala da HUD é uma prévia local e só é persistida quando o jogador confirma **SALVAR** no aviso ao fechar o menu. **NÃO SALVAR** restaura o último valor persistido. A experiência não pode interceptar de forma confiável o botão Home/fechamento do aplicativo para exibir um modal do próprio jogo; o aviso aparece quando o jogador fecha as configurações dentro da interface.

## Estado real do projeto

O branch principal contém uma fundação extensa e um primeiro vertical slice: cenário Vale das Cinzas, NPCs, catálogo, perfis, inventário, progressão, combate, habilidades, IA, boss, animações procedurais, escalada, montarias, planadores, opções mobile e menus.

Ainda é um **protótipo de desenvolvimento**, não uma versão certificada ou testada em aparelhos reais. O gerador cria o ambiente com Terrain e peças estilizadas; os modelos finais de qualidade de estúdio, clips de animação autorados, sons publicados, economia balanceada, construção de bases e testes de desempenho em celulares precisam de iteração e validação dentro da experiência. Não considerar um sistema pronto apenas porque aparece neste README.
