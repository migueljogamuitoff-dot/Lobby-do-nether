# ECLIPSE — Biblioteca de animações

Biblioteca organizada por pacotes. As especificações e controladores estão no repositório; os IDs publicados serão preenchidos depois.

## Pacotes
- `01_Basico`: locomoção, agachar e rastejar.
- `02_Escalada`: agarrar e escalar paredes.
- `03_Dash_Recuperacao`: esquivas, flash steps e recuperação.
- `04_Montaria`: postura e reações do cavaleiro; cada criatura possui animações próprias e independentes.
- `05_Profissoes`: plantar, cavar, regar e colher.
- `06_Familias_Armas`: conjuntos próprios para cada família de arma.

## Regras
- Não copiar uma animação de uma família de arma para outra.
- Cada família tem sua própria locomoção, saque, guarda e ataques.
- Montarias não compartilham um ciclo genérico: cada criatura tem seu próprio rig e Animator/AnimationController.
- O personagem montado não executa caminhada/corrida de pé; mantém a postura da arma e reage ao movimento real da montaria.
- Especializações profissionais têm animações próprias e velocidade sincronizada com a ação real.
- Transições devem ser suaves; não misturar poses incompatíveis.
- A conversão das poses dos membros usa a base real de cada Motor6D R15 (C0), em vez de inverter sinais de Euler de forma genérica.

Os arquivos são código e especificações. Os clipes/IDs ainda precisam ser gerados ou publicados e testados visualmente em rigs R15 reais antes de serem considerados finalizados.