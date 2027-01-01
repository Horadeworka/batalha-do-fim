# Mapa do feudo e rotas de coleta

[Voltar ao guia de gerenciamento](../../../INSTRUÇÕES_GERENCIAMENTO.md)

[navegacao.gd](navegacao.gd) especializa a [grade comum](../../movimento/README.md) com limites, obstáculos e saída do feudo. `rebuild` deve repor ocupação após construção ou restauração. Valide a posição antes de cobrar a casa.

| Alteração | Onde atuar |
| --- | --- |
| Desenho geral e cenário | [visual.gd](visual.gd) e [paisagem.gd](paisagem.gd) |
| Disposição dos terrenos nas áreas de coleta | [terrenos_coleta.gd](terrenos_coleta.gd) |
| Prévia de lote e destaques | [terreno_coleta.gd](terreno_coleta.gd) |
| Percurso de toras entre postos | [caminhos_madeira.gd](caminhos_madeira.gd) |

Mantenha coordenadas de tela e células em tipos distintos. Invalide rotas quando mudar a topologia. Considere o tempo não gasto na chegada para evitar que a produção varie com a taxa de quadros.

Em [movimento.gd](../../../tests/movimento.gd), confira célula ocupada, desvio, chegada e liberação. Em F6 compare a prévia de construção com a posição aceita.

**Decisão relacionada** — [Invalidação das rotas de madeira](../../../padroes/OTIMIZACAO.md).
