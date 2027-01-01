# Gerenciamento · Feudo e economia

[Árvore de instruções](AGENTE_FULL.md) · [Requisitos](src/Estrutura/README.md) · [Testes](tests/README.md)

A cena [feudo.tscn](src/Gerenciamento/feudo.tscn) organiza a base. [feudo.gd](src/Gerenciamento/feudo.gd) coordena as ações e o avanço do tempo. Preserve a execução sem HUD usada pelos bots. Consulte o [guia de conteúdo](src/Gerenciamento/README.md) para editar definições.

| Funcionalidade | Guia de trabalho | Responsabilidade |
| --- | --- | --- |
| Estoque, mercado, coleta e construções | [Economia](src/Gerenciamento/economia/README.md) | Validar e aplicar cada transação uma vez. |
| Treino, pesquisa, vagas e envio | [Produção](src/Gerenciamento/producao/README.md) | Preservar filas, requisitos e o instante de despacho. |
| Navegação, paisagem e rotas de madeira | [Mapa](src/Gerenciamento/mapa/README.md) e [movimento](src/movimento/README.md) | Separar ocupação, produção e desenho. |
| Janelas, painel e feedback | [Interface](src/Gerenciamento/interface/README.md) | Consultar disponibilidade no modelo. |
| Custos, atributos e novas definições | [Balanceamento](src/balanceamento/README.md) | Usar a mesma definição em treino, combate e ajuda. |
| Automação, expedições e retomada | [Bots](src/partida/BOTS.md) e [adaptadores](src/partida/README.md) | Publicar o estado pelo [adaptador de feudo](src/partida/feudo.gd). |

## Decisões de arquitetura

- Em [comportamento](padroes/COMPORTAMENTO.md), confira como separar a definição do pedido e o estado de cada indivíduo. Para o mercado, siga o exemplo de [isolamento dos estoques](padroes/DESACOPLAMENTO.md).
- Use [sequenciamento](padroes/SEQUENCIAMENTO.md) ao alterar filas e pesquisas. O feudo de bot e o humano precisam avançar uma única vez por intervalo.
- Mudanças que deslocam construções devem revisar a [invalidação de rotas](padroes/OTIMIZACAO.md), mesmo que a quantidade de lotes ocupados fique igual.

## Aplicação e testes

**Exemplo de mudança.** Para uma pesquisa que altera o treino, defina o efeito no recurso, aplique-o em `pesquisas.gd` e faça a fila consultar o efeito ao criar o pedido. Documente se afeta pedidos já pagos. Se criar estado persistente, inclua a retomada no [guia de partida](INSTRUÇÕES_PARTIDA.md).

Teste em F6 o ciclo coletar, gastar, treinar e enviar. Em F5 confirme que o aliado recebe a tropa apenas ao cruzar a saída. Rode `modulos.gd`, `movimento.gd` e `integracao.gd` em `tests/`.
