# Bots por função

[Voltar ao guia de partida](../../INSTRUÇÕES_PARTIDA.md)

O host administra os assentos em [sala.gd](../sessao/sala.gd). [bots.gd](bots.gd) agenda decisões durante a partida. O intervalo e as prioridades ficam em [bots.tres](../balanceamento/configuracoes/bots.tres).

| Função | Decisão | Execução |
| --- | --- | --- |
| Gerenciador | [Gerenciamento/bot.gd](../Gerenciamento/bot.gd) escolhe ações de economia e produção | O feudo em simulação avança com `delta` e envia o estado pelo adaptador. |
| Combatente | [Combate/bot.gd](../Combate/bot.gd) escolhe composição e destino | Produz comandos submetidos a `_bot_action` e `receive`. |

Uma nova estratégia pode mudar a prioridade das ações. Preserve os custos, requisitos, tempo de treino e limite de batalhões. Evite escrever na reserva para simular uma compra. Para investigar vantagem aparente, compare tropas despachadas, reserva, tropas em campo e guardiões conquistados no mesmo instante.

**Teste** em [bots.gd](../../tests/bots.gd) com o humano nas duas funções e [bots_lan.gd](../../tests/bots_lan.gd) com visitante. Em F5 confira inclusão no slot escolhido, mudança de função, remoção pelo host e pausa.

**Decisão relacionada** — [Simulação do feudo e frequência de decisão](../../padroes/SEQUENCIAMENTO.md).
