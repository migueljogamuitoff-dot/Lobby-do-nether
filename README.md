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

## Próximos módulos

Combate, atributos, inventário, drops, IA de monstros, chefes, crafting, construção, lobby, streaming por regiões, áudio e VFX serão adicionados em etapas testáveis. Nenhum sistema futuro é considerado pronto apenas por estar listado aqui.

## Estado

Marco 01 — fundação visual e opções gráficas mobile. Protótipo inicial; precisa ser executado e testado no Rustudio antes de avançar.
