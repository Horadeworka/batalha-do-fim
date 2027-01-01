# Janelas e painel do feudo

[Voltar ao guia de gerenciamento](../../../INSTRUÇÕES_GERENCIAMENTO.md)

[painel.gd](painel.gd) monta a HUD. [janela.gd](janela.gd) concentra o comportamento comum e a formatação de recursos. Reutilize [hud.gd](../../ui/hud.gd) e [estilo.gd](../../ui/estilo.gd) para manter alinhamento e legibilidade.

| Janela | Consulta ao modelo |
| --- | --- |
| [Treinamento](treinamento.gd) | Custo, requisitos, duração e vagas da [fila](../producao/README.md) |
| [Academia](academia.gd) | Disponibilidade e progresso de [pesquisas](../pesquisas.gd) |
| [Mercado](mercado.gd) | Preços, saldo e quantidade disponível na [economia](../economia/README.md) |
| [Coleta](coleta.gd) | Lotes, alocação e especialização na fonte ativa |

Conecte sinais ao criar os controles. Atualizar uma linha ou reabrir a janela não deve registrar o mesmo clique duas vezes. Mostre o motivo da recusa fornecido pela regra. Use o [aviso central](../../ui/ERROS.md) quando a falha exigir diagnóstico.

Abra e feche cada janela em F6. Em F5 alterne para observar o aliado e volte. Confira que o clique não atravessou o painel e que filas, saldos e seleção permanecem coerentes.

**Decisão relacionada** — [Ciclo de vida dos sinais das janelas](../../../padroes/DESIGN.md).
