# Auditoria de importação — ECLIPSE

Data da revisão: 2026-12-07

## Corrigido nesta revisão
1. Removida a conversão adicional `C0.Rotation:Inverse() * pose * C0.Rotation` no motor local. `Motor6D.Transform` já recebe pose no espaço de animação do joint; converter pelo C0 novamente podia inverter os eixos da mão/ombro.
2. Aplicada a mesma correção ao renderizador remoto, para manter a convenção de pose igual nos dois clientes.
3. O gait procedural legado de montaria agora não escreve nos joints de modelos que já tenham AnimationController, Humanoid ou pasta EclipseAnimations. Isso evita competir com o controlador autoral individual.

## Limitações confirmadas no repositório
- Os diretórios de animação são principalmente documentação. Não são clipes importáveis.
- `AnimationManifest.lua` tem slots para 26 famílias, mas os IDs estão vazios.
- `OwnerStyleConfig.lua` também tem IDs vazios. Aura procedural e configuração existem, mas a identidade de animação autoral ainda depende dos clipes publicados.
- O gerador de KeyframeSequence não publica assets e não substitui o processo de publicação.
- O repositório é principalmente código-fonte. A importação de pasta cria a hierarquia de scripts, não um mapa 3D completo com modelos finais.
- O código não foi executado no runtime do Rustudio nesta revisão. A correção de articulações precisa de playtest com R15.

## Próxima validação obrigatória
1. Abrir `ECLIPSE.project.json` no Rustudio Android.
2. Rodar Play e ler Output desde a primeira linha.
3. Corrigir dependências ausentes e erros de inicialização antes de testar sistemas individuais.
4. Testar mãos/articulações em rig R15 com e sem arma.
5. Testar em segundo cliente para validar a pose remota.
6. Inserir assets reais, publicar animações e preencher IDs.
