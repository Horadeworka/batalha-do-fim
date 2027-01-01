# Treinamento, pesquisas e expedições

[Voltar ao guia de gerenciamento](../../../INSTRUÇÕES_GERENCIAMENTO.md)

[fila.gd](fila.gd) atende o posto de trabalho e o quartel com instâncias separadas e estoque comum. [pesquisas.gd](../pesquisas.gd) avalia pré-requisitos e efeitos.

1. `blocked_reason` explica impedimentos. `enqueue` confirma disponibilidade, cobra uma vez e fixa a duração. Reserve vagas somente na fila que usa população.
2. `advance` consome o tempo recebido, inclusive a sobra após concluir um pedido. Libere a reserva antes de emitir `trained`. [feudo.gd](../feudo.gd) cria a unidade.
3. `dispatch` inicia a saída. `crosses_exit` verifica o trajeto. `remove_troop` libera a célula, ajusta a seleção e emite `troop_departed`. O [adaptador](../../partida/feudo.gd) registra o envio.

**Ao mudar um pedido**, atualize `_queue` e `_restore_queue` juntos. Restaure o tempo restante e as vagas sem cobrar novamente. Para uma nova pesquisa, revise também os campos `RESEARCH`.

Rode [integração](../../../tests/integracao.gd). Cubra treino sem vaga, dois pedidos no mesmo intervalo, pesquisa concluída durante o treino e despacho repetido. Verifique a reserva aliada antes e depois do cruzamento.

**Decisão relacionada** — [Relógios das filas e conclusão de pedidos](../../../padroes/SEQUENCIAMENTO.md).
