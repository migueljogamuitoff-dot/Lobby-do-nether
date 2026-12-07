# 07 — Identidade exclusiva do dono

## Regra de igualdade
- Todos os jogadores comuns usam os mesmos conjuntos padrão por família de arma e habilidade/fruta. Dois jogadores com a mesma habilidade (por exemplo, Arcanjo) veem o mesmo conjunto padrão, como em Blox Fruits.
- Somente o dono `miguelff7_83738` recebe a camada cosmética exclusiva de animações e a aura negra com corvos.
- A exclusividade é visual; não concede dano, alcance, velocidade ou vantagem de combate.

## Animações especiais do dono
Clipes R15 próprios, com identidade sombria e movimentos mais elaborados:
- Idle de presença: postura confiante, cabeça atenta e micro movimentos.
- Walk/Run/Sprint: passada firme e fluida, com balanço de ombros e tecido/capa se houver.
- Draw/Sheathe: saque e guarda da arma com contato correto na bainha.
- CombatIdle e ataques especiais: entradas fortes, recuperação com peso e transições limpas.
- Jump/Fall/Land: pose integrada, sem quebrar a orientação das articulações.
- A animação especial do dono substitui apenas a camada visual comum para o dono; não altera as animações dos demais.

## Aura negra e corvos
- Aura escura replicada pelo servidor, visível para todos.
- Três corvos orbitam o dono em alturas/ângulos diferentes, com asas batendo.
- Partículas escuras leves; sem luz forte nem tela coberta.
- Efeito cosmético, com limite de corvos para preservar desempenho mobile.

## Publicação
Os IDs de `OwnerStyleConfig.lua` começam vazios. Publicar os clipes R15 especiais e preencher os IDs para ativar as animações completas. A aura/corvos têm controlador próprio. Testar replicação e FPS em servidor com vários jogadores.