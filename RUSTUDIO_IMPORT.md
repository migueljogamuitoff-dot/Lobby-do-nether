# ECLIPSE — Importação no Rustudio Android

Este repositório agora contém um projeto de pasta no formato Rojo/Argon:
**ECLIPSE.project.json**.

## O que este arquivo importa

- `ReplicatedStorage/` → ReplicatedStorage (os arquivos `.lua` viram ModuleScripts).
- `ServerScriptService/` → ServerScriptService (arquivos `.server.lua` viram Scripts).
- `StarterPlayer/StarterPlayerScripts/` → StarterPlayer > StarterPlayerScripts (arquivos `.client.lua` viram LocalScripts).

A pasta `Animations/` contém documentação e listas de clipes, não arquivos de animação Roblox publicados. A pasta `Tools/` contém ferramentas de desenvolvimento e não é inserida no DataModel.

## Como abrir no Android

1. Baixe o repositório como ZIP pelo GitHub e extraia tudo para uma pasta local.
2. Confirme que `ECLIPSE.project.json` está na raiz, junto de `ReplicatedStorage`, `ServerScriptService` e `StarterPlayer`.
3. No Rustudio Android, use a opção de abrir/sincronizar um projeto de pasta (projeto Rojo/Argon) e selecione `ECLIPSE.project.json`.
4. Aguarde a árvore aparecer no Explorer. Confira os três serviços e os tipos de script.
5. Salve uma cópia do Place antes de iniciar os testes.
6. Pressione Play e observe o Output. Corrija qualquer erro de dependência antes de publicar.

Se a sua versão do Rustudio não oferecer abrir/sincronizar projeto de pasta diretamente, crie um Place vazio, abra o recurso de File Sync/Project Folder e associe a pasta extraída. O nome exato dos menus pode variar entre versões.

## O que o projeto não consegue fabricar sozinho

- Não cria modelos 3D finais de monstros, armas, montarias, NPCs ou cenário a partir de README.
- Não publica clipes de animação nem gera IDs de asset automaticamente.
- Não configura permissões, DataStores ou publicação na conta Roblox.
- Não substitui teste em servidor real com dois jogadores e dispositivos diferentes.

Os sistemas de mundo e geração já existentes nos scripts continuam responsáveis por criar parte do ambiente durante a execução. Modelos e animações finais ainda precisam ser importados/publicados e ligados aos respectivos IDs.

## Formatos e ferramentas do Rustudio Android

De acordo com a documentação pública do fork Android, os formatos de Place são `.rbxl` e `.rbxlx`; modelos são `.rbxm` e `.rbxmx`; e também há projetos de pasta `*.project.json` com regras Rojo/Argon.

A documentação e as notas de versão do fork também descrevem:
- Editor com Explorer, Properties, Output e editor Luau.
- Ferramentas de mover, escalar, girar, terreno, desfazer/refazer e Play local.
- Importação 3D: GLB, glTF, FBX, OBJ, STL e PLY (a disponibilidade pode depender da versão/build).
- Imagens: PNG, JPG, WEBP, BMP e TGA.
- Importação de animações com remapeamento Blender/Mixamo.
- Importação de áudio e scripts; confirme os formatos aceitos no seletor de arquivos da build instalada.
- Toolbox/Creator Store, inventário/criações, plugins e publicação quando conectado à conta Roblox.

Consulte sempre as notas da versão instalada: o fork Android está em desenvolvimento e alguns recursos podem mudar ou ter limitações.

## Estado atual de animações

- Os motores procedurais R15 continuam sendo o fallback.
- Os IDs em `ReplicatedStorage/Shared/AnimationManifest.lua` estão vazios por projeto; clipes próprios precisam ser publicados e os IDs preenchidos.
- Cada montaria deve ter seu próprio `AnimationController` (ou Humanoid/Animator), sua pasta `EclipseAnimations` e os próprios Animation IDs.
- A animação procedural antiga de pernas foi mantida apenas como fallback para montarias sem controlador/animações autorais.
- A correção recente removeu a segunda rotação pelo C0 que estava espelhando e invertendo os eixos das mãos/articulações no motor local e remoto. Isso é uma correção de código, ainda precisa de Playtest no Rustudio.

## Checklist de teste

- [ ] O projeto abre sem erro e os três serviços aparecem.
- [ ] Não há erro vermelho no Output ao iniciar.
- [ ] R15: mãos, ombros, cotovelos, punhos, quadris e joelhos apontam corretamente.
- [ ] Equipar e guardar cada família de arma.
- [ ] Verificar animações em jogador local e em outro cliente.
- [ ] Montarias diferentes usam seus próprios clipes e não recebem o gait fallback duplicado.
- [ ] Testar escalada, dash, queda, combate, menus e geração de mundo.
- [ ] Testar com qualidade gráfica baixa em celular.
- [ ] Publicar os assets e preencher os IDs vazios antes de considerar as animações finais concluídas.
