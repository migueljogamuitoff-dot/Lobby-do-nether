# Blender Android — plano de importação e adaptação

Este repositório também será usado como área de trabalho para o port Android do Blender, sem apagar o projeto The World SMP que já existe na branch `main`.

## Importação do código-fonte

A automação `.github/workflows/import-blender-android.yml` baixa a branch Android do repositório oficial em `projects.blender.org/blender/blender` e publica uma fotografia completa dos arquivos rastreados em uma branch separada chamada `blender-android`.

Para executar:
1. Abra [Actions](https://github.com/migueljogamuitoff-dot/Lobby-do-nether/actions).
2. Escolha **Import Blender Android source**.
3. Toque em **Run workflow**.

A importação não leva o histórico Git e pula o download automático de objetos Git LFS. Submódulos, bibliotecas Android pré-compiladas e o ambiente de compilação são etapas posteriores. A automação recusa sobrescrever uma branch `blender-android` já existente.

## Adaptação prevista

- Preservar o núcleo C/C++ e a API Python do Blender.
- Usar a base Android oficial, com Vulkan e ABI arm64-v8a.
- Adaptar navegação por toque, menus, viewport e teclado.
- Preparar build reproduzível por GitHub Actions; não compilar o Blender inteiro localmente no Poco C75.
- Testar APK, memória, GPU e estabilidade no aparelho real antes de definir compatibilidade.

## Fontes e licença

- [Branch Android oficial do Blender](https://projects.blender.org/blender/blender/src/branch/android)
- [Espelho oficial no GitHub](https://github.com/blender/blender)

Blender é distribuído sob GPL-3.0. Este port será independente e não oficial; preservar os avisos de copyright e os termos da licença.
