# Como gerar as animações do ECLIPSE no Rustudio

1. Abra o projeto no Rustudio em modo de edição.
2. Abra `Tools/GenerateEclipseAnimations.command.lua` no GitHub e copie o conteúdo inteiro.
3. Abra a Command Bar do Rustudio e cole o script completo.
4. O script está configurado com `GENERATE_ALL = true`: ele cria as 26 famílias em uma execução.
5. O pacote será criado em `ServerStorage/PacoteEclipse`, com uma pasta para cada família.
6. Abra cada `KeyframeSequence` no Animation Editor, confira o rig R15 e publique para obter o ID.
7. Coloque os IDs publicados nos slots correspondentes de `ReplicatedStorage/Shared/AnimationManifest.lua`.

## Famílias disponíveis

`Fists`, `Sword`, `Light`, `Heavy`, `Dual`, `Bow`, `Staff`, `Shield`, `Dagger`, `Spear`, `Grimoire`, `Pickaxe`, `Axe`, `Hammer`, `Whip`, `Tool`, `Katana`, `Greatsword`, `Scythe`, `Crossbow`, `Mace`, `Claws`, `Lance`, `FishingRod`, `Hoe`, `Sickle`.

## Estrutura gerada

São 26 famílias e 43 slots por família, totalizando 1.118 clipes. Cada clipe recebe uma duração escolhida conforme a ação: por exemplo, ataques leves são curtos, enquanto idle e locomoção têm ciclos mais longos. O gerador grava keyframes espaçados ao longo da duração para reduzir o número de instâncias no Rustudio mobile.

As posturas e sequências de combate são diferentes conforme a categoria da arma: lâminas, armas duplas, armas pesadas, armas de haste, armas de longo alcance, escudos, grimórios e chicotes têm tratamentos separados. Ações como equipar, desequipar, escalar, montar, esquivar e atacar também têm blocos próprios.

O gerador cria poses R15 proceduralmente. Isso é uma base autoral editável, não substitui revisão artística e teste de cada clipe no Animation Editor. Confira especialmente ombros, cotovelos, joelhos, mãos e pés antes de publicar. A geração local e a publicação ainda precisam ser testadas no seu Rustudio/Roblox.
