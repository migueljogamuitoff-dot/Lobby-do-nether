# Como gerar as animações do ECLIPSE no Rustudio

1. Abra o projeto no Rustudio em modo de edição.
2. Abra `Tools/GenerateEclipseAnimations.command.lua` no GitHub e copie o conteúdo inteiro.
3. Abra a Command Bar do Rustudio e cole o script completo.
4. Confira as opções no início do script. Atualmente `GENERATE_ALL = true`, mas `BATCH_MODE = true`, `BATCH_SIZE = 1` e `BATCH_INDEX = 2`: isso gera somente a família de arma selecionada pelo lote (atualmente Sword), não todas as 26.
5. O pacote é criado em `ServerStorage/PacoteEclipse`, com uma pasta para a família selecionada.
6. Abra cada `KeyframeSequence` no Animation Editor, confira o rig R15 e publique para obter o ID.
7. Coloque os IDs publicados nos slots correspondentes de `ReplicatedStorage/Shared/AnimationManifest.lua`.

## Famílias disponíveis

`Fists`, `Sword`, `Light`, `Heavy`, `Dual`, `Bow`, `Staff`, `Shield`, `Dagger`, `Spear`, `Grimoire`, `Pickaxe`, `Axe`, `Hammer`, `Whip`, `Tool`, `Katana`, `Greatsword`, `Scythe`, `Crossbow`, `Mace`, `Claws`, `Lance`, `FishingRod`, `Hoe`, `Sickle`.

## Montarias

O gerador de famílias de armas não gera a criatura. O cavaleiro usa postura procedural enquanto está sentado; a criatura usa `EclipseMountAnimationController.client.lua` e suas próprias Animation objects dentro de `Model/EclipseAnimations`. Veja `Animations/04_Montaria/README.md`.

## Limites e validação

O gerador cria KeyframeSequences editáveis, não IDs publicados automaticamente. A revisão visual de ombros, cotovelos, joelhos, mãos e pés no Animation Editor continua obrigatória. O controlador R15 converte os ângulos anatômicos pela orientação real de cada Motor6D.C0 para evitar membros espelhados. Ainda é necessário testar em um rig R15 real no Rustudio/Roblox, inclusive em celular.