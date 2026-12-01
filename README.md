# Lobby do Nether — The World SMP

Hub temático do Nether com blackstone, basalto, tijolos do Nether, portais e NPC cartógrafo de RTP.

## Conteúdo e estado

- Tipo: NETHER
- Mundo configurado: `nether_lobby`
- Spawn de referência: `0.5,74,18.5`
- Construção: Fortaleza infernal, portais, pilares de basalto, bancas e iluminação temática; sem mobs e sem PvP no lobby.
- Interação central: NPC cartógrafo protegido; clique com o botão direito para abrir o menu RTP do The World SMPCore.

> Este repositório guarda a especificação e a configuração do lobby. O mundo Minecraft jogável é gerado pelo The World SMPCore no servidor e pode ser exportado como ZIP com `/theworld exportlobbies`. Não há um arquivo de mundo binário neste repositório ainda.

## Gerar no servidor

1. Instale o JAR compilado do The World SMPCore em `plugins/`.
2. Reinicie o servidor.
3. Como administrador, execute `/theworld gerarlobbies` para criar os mundos que ainda não existem.
4. Para gerar uma nova versão sem apagar os mundos antigos, faça backup e execute `/theworld regenerarlobbies`.
5. Use `/theworld setspawn nether` se quiser ajustar o ponto de chegada.

## Requisitos

- Paper 26.3
- Java 25
- The World SMPCore

Projeto The World SMP — mundos de lobby separados do Survival.

## Identificação dos NPCs

O NPC de teleporte tem uma placa flutuante com o nome **The World SMP** e uma descrição da função (RTP). A placa usa TextDisplay com alcance de visualização ampliado, para continuar visível de mais longe. Clique com o botão direito no cartógrafo para abrir os destinos.
