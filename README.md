# ECLIPSE — ERA DOS MONSTROS

Projeto Roblox/Luau para ser aberto e continuado no Rustudio (mobile).

> Este repositório foi reaproveitado com autorização do proprietário. O conteúdo antigo do lobby Nether não faz mais parte do projeto principal. O histórico Git continua preservado.

## Primeiro marco: fundação jogável

- Geração procedural de um cenário de fantasia sombria com formações rochosas estilizadas, rachaduras visuais e vegetação.
- Configuração central compartilhada.
- Menu gráfico mobile com perfis Econômico, Baixo, Médio, Alto e Ultra.
- Ajustes reais de sombras, efeitos locais, distância de detalhes e densidade visual.
- Adaptação automática básica por desempenho.
- Scripts separados por responsabilidade.

## Importar no Roblox Studio / Rustudio

Copie os arquivos Luau para os serviços indicados pela estrutura de pastas:

- `ReplicatedStorage/Shared/EclipseConfig.lua` → ModuleScript em ReplicatedStorage/Shared.
- `ServerScriptService/Eclipse/WorldGenerator.server.lua` → Script em ServerScriptService/Eclipse.
- `ServerScriptService/Eclipse/Bootstrap.server.lua` → Script em ServerScriptService/Eclipse.
- `StarterPlayer/StarterPlayerScripts/GraphicsController.client.lua` → LocalScript em StarterPlayerScripts.

Crie as pastas `Shared` e `Eclipse` se não existirem. Os scripts de servidor geram o protótipo quando o servidor inicia.

## Limites gráficos do Roblox

Experiências Roblox não podem definir diretamente a resolução interna de renderização por Luau. O menu oferece uma escala de detalhe visual (LOD/efeitos/distância) e perfis gráficos reais; o motor Roblox continua responsável pelo escalonamento interno de resolução. A interface permanece nítida.

## Cutscenes e integração

O módulo `CinematicService` fornece `PlayLegendaryWeapon(player, nome, raridade)`, `PlayBossIntro(player, nome, posição)` e `PlayChest(player, posição, raridade)`. Os sistemas de drop, boss e baú devem chamar essas funções no servidor quando forem implementados. A opção de pular a animação de baú é salva por jogador. A HUD mobile apresenta barra de vida, menu de opções, FOV e escala de interface. Sensibilidade fica persistida para ser consumida pelo futuro controlador de combate/câmera; a câmera padrão do Roblox não expõe um controle Luau universal de sensibilidade touch.

## Combate, estilos e animação

O primeiro framework de combate oferece ataques leves/pesados, esquiva e três habilidades com energia e recarga validadas no servidor. O cliente apresenta botões touch e atalhos de teclado. Os arquétipos definidos são `Fists`, `LightSword`, `HeavySword`, `DualBlades` e `Spear`. Em cada Tool, configure `WeaponArchetype` com a chave exata do arquétipo para dano/alcance/velocidade e `WeaponType` com `Fists`, `Light`, `Heavy`, `Dual` ou `Spear` para a postura procedural. A camada procedural atual cria postura idle, oscilação de caminhada/corrida, golpes, esquiva e saque/guarda em rigs R15. É uma base funcional de movimento, não substitui clips finais autorados no Animation Editor; IDs de animação publicados não são inventados.

## Escalada

O controlador contextual procura peças com a tag `EclipseClimbable`. As paredes do posto de vigia gerado recebem essa tag. Para ampliar a escalada, marque faces/peças de montanha adequadas com a mesma tag. No celular, o direcional virtual move o personagem para cima durante a escalada; pular solta a parede.

## Próximos módulos

Combate, atributos, inventário, drops, IA de monstros, chefes, crafting, construção, lobby, streaming por regiões, áudio e VFX serão adicionados em etapas testáveis. Nenhum sistema futuro é considerado pronto apenas por estar listado aqui.

## Estado

Marco 03 — cenário Vale das Cinzas, gráficos mobile, HUD/opções, cutscene API, combate inicial, habilidades, animação procedural R15 e escalada contextual. Requer teste no Roblox/Rustudio; clips finais de animação, modelos de armas, VFX/SFX, chefes e drops ainda serão integrados.
