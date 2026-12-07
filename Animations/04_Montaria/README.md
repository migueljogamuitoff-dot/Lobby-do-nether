# 04 — Montaria

Este pacote NÃO anima a criatura. Ele define apenas a postura e as reações do personagem cavaleiro.

## Regra principal
- Cada montaria tem seu próprio rig, Animator/AnimationController e conjunto independente de animações.
- Não existe um ciclo universal de cavalo aplicado a todas as criaturas.
- A montaria controla Idle, Walk, Run, Sprint, Jump, Fall, Land e curvas conforme seu próprio corpo e locomoção.
- O personagem não usa Walk/Run/Sprint de pé enquanto está montado. Ele permanece encaixado na montaria.
- A arma equipada continua determinando a postura dos braços. Armas de duas mãos mantêm as duas mãos na arma; armas de uma mão deixam a mão livre estabilizar o cavaleiro.
- A postura do cavaleiro acompanha curvas, inclinação, aceleração, frenagem, saltos e aterrissagens.

## Configuração de cada montaria
1. O Model recebe a tag CollectionService `EclipseMount` ou o atributo booleano `EclipseMount = true`.
2. O Model possui PrimaryPart e um AnimationController (ou Humanoid).
3. O Model possui uma pasta `EclipseAnimations` com Animation objects próprios: `Idle`, `Walk`, `Run`, `Sprint`, `Jump`, `Fall`, `TurnLeft`, `TurnRight` e, quando necessário, `Land`.
4. Cada criatura recebe seus próprios IDs publicados. Não copiar IDs de outra montaria só para preencher slots.

## Ajustes opcionais no Model ou no Seat
- `EclipseRiderLegSpread`: abertura das pernas do cavaleiro em graus (0–48; padrão 24).
- `EclipseRiderLeanScale`: intensidade da inclinação do cavaleiro (0–2; padrão 1).
- `EclipseHasReins`: 1 se há rédeas/pegadores, 0 se não há.
- `EclipseMountRunSpeed`: velocidade a partir da qual a montaria usa Run (padrão 10).
- `EclipseMountSprintSpeed`: velocidade a partir da qual usa Sprint (padrão 20).

A sela é opcional. Sem rédeas, o cavaleiro usa uma postura de equilíbrio apropriada, sem criar uma sela imaginária.

## Curvas e reação do cavaleiro
A rotação angular real da montaria alimenta a inclinação do tronco e o movimento atento da cabeça. O root do cavaleiro deve acompanhar a orientação do assento/weld da montaria; o controlador acrescenta apenas a reação corporal, sem mover a criatura.

## Arquivos
- `StarterPlayer/StarterPlayerScripts/EclipseMountAnimationController.client.lua`: controlador independente das animações de cada criatura.
- `StarterPlayer/StarterPlayerScripts/EclipseAnimationEngine.client.lua`: postura procedural do cavaleiro local.
- `StarterPlayer/StarterPlayerScripts/EclipseRemoteAnimationEngine.client.lua`: mesma postura para os outros jogadores.

Os scripts e as configurações estão preparados, mas cada montaria ainda precisa receber seu rig, suas Animation objects/IDs e passar por teste no Rustudio/Roblox.