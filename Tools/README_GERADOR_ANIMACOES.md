# Como gerar as animações do ECLIPSE no Rustudio

1. Abra o projeto no Rustudio em modo de edição.
2. Abra `Tools/GenerateEclipseAnimations.command.lua` no GitHub e copie o conteúdo inteiro.
3. Abra a Command Bar do Rustudio e cole o script.
4. No começo do script, escolha `SELECTED_SET = "Sword"` (ou outro nome exato da lista `SETS`).
5. Execute. O pacote será criado em `ServerStorage/PacoteEclipse/Sword`.
6. Repita alterando `SELECTED_SET` para cada família de arma.
7. Abra cada `KeyframeSequence` no Animation Editor, revise o rig R15 e publique para obter o ID.
8. Coloque os IDs publicados nos slots correspondentes de `ReplicatedStorage/Shared/AnimationManifest.lua`.

## Famílias disponíveis

`Fists`, `Sword`, `Light`, `Heavy`, `Dual`, `Bow`, `Staff`, `Shield`, `Dagger`, `Spear`, `Grimoire`, `Pickaxe`, `Axe`, `Hammer`, `Whip`, `Tool`, `Katana`, `Greatsword`, `Scythe`, `Crossbow`, `Mace`, `Claws`, `Lance`, `FishingRod`, `Hoe`, `Sickle`.

## Sobre os frames

Cada clipe tem uma linha do tempo de 9 segundos com 516 amostras. Para não criar milhões de instâncias e travar o Rustudio no celular, o gerador grava um keyframe a cada 6 amostras (87 keyframes por clipe, incluindo o final). O Roblox interpola os movimentos entre os keyframes. Isso não equivale a 516 keyframes gravados.

O gerador cria poses R15 proceduralmente e aplica diferenças de postura por família de arma. Ele é uma base autoral editável, não um conjunto de animações artísticas revisadas. Revise cada clipe no Animation Editor antes de publicar. A execução e a publicação ainda precisam ser testadas no seu Rustudio/Roblox.
