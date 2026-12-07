# ECLIPSE — Checklist de IDs de animação

Este documento acompanha `ReplicatedStorage/Shared/AnimationManifest.lua`.
Publique animações **R15** na conta/grupo proprietário da experiência e substitua cada slot vazio no Manifest pelo ID numérico publicado.

Formato aceito no Roblox: `rbxassetid://1234567890` (no Manifest, pode guardar apenas os dígitos como string, conforme o loader).

## Conjuntos de armas

Crie um conjunto separado para cada família abaixo. O sistema seleciona o conjunto pela Tool equipada e volta para Fists quando nenhuma arma estiver equipada.

- Fists (desarmado)
- Sword
- Light
- Heavy
- Dual
- Bow
- Staff
- Shield
- Dagger
- Spear
- Grimoire
- Pickaxe
- Axe
- Hammer
- Whip
- Tool
- Katana
- Greatsword
- Scythe
- Crossbow
- Mace
- Claws
- Lance
- FishingRod
- Hoe
- Sickle

## Slots de cada conjunto

Cada conjunto acima pode receber os mesmos slots. Se um movimento não fizer sentido para aquela arma, deixe o campo vazio para usar o fallback procedural.

### Locomoção e transições
- Idle — parado / postura própria da arma
- Walk — caminhada
- Run — corrida
- Sprint — corrida rápida
- Equip — sacar/equipar
- Unequip — guardar
- Jump — salto
- Fall — queda
- Land — aterrissagem

### Escalada
- ClimbIdle — parado na parede
- ClimbUp — subir
- ClimbFast — subida rápida
- ClimbHeavy — escalada com arma pesada
- ClimbFail — perder a pegada / começar a cair

### Montaria
- MountIdle — montado parado
- MountWalk — montaria andando
- MountRun — montaria correndo
- MountJump — montaria saltando
- MountFall — montaria caindo

### Profissões e interação
- PlantIdle — preparar plantio/coleta
- PlantDig — cavar/plantar
- PlantWater — regar
- PlantHarvest — colher

### Combate
- Light1, Light2, Light3, Light4 — sequência de ataques leves
- Heavy — ataque pesado
- Block — defesa
- Parry — aparar no tempo certo
- Dodge — esquiva
- Skill1, Skill2, Skill3 — habilidades
- Cast — conjuração
- Aim — mirar (arco/besta)
- Shoot — disparar (arco/besta)

### Recuperação de queda
- WallCatch — agarrar a parede
- WallKick — impulso para sair da parede
- FlashStep1, FlashStep2, FlashStep3 — passos/afterimages
- RecoveryLand — aterrissagem final dramática

## Quantidade

O Manifest atual possui **26 conjuntos × 43 slots = 1.118 campos possíveis**. Não é necessário criar 1.118 animações únicas: você pode reutilizar animações compatíveis entre armas, e deixar slots sem uso vazios. Para uma identidade visual forte, priorize Idle, Walk, Run, Sprint, Equip, Unequip, Jump, Fall, Land e os ataques específicos de cada arma.

## Requisitos importantes
- Tipo de rig: R15.
- Publique as animações com a conta/grupo que tem permissão para usá-las na experiência.
- Copie o ID da animação publicada, não o ID do arquivo local/editor.
- Teste cada clipe em personagem R15 antes de preencher o Manifest.
- Não use o mesmo clipe de ataque para armas com movimentos muito diferentes.
- Animações vazias continuam usando o controlador procedural como fallback.
- Os IDs ainda precisam ser inseridos no Manifest; este checklist não contém IDs inventados.
