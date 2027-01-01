# Personalização do feudo

[Guia de gerenciamento e índice das funcionalidades](../../INSTRUÇÕES_GERENCIAMENTO.md)

Abra `src/balanceamento/catalogo.tres` no Inspetor. O feudo, o combate e a ajuda leem o mesmo catálogo. Consulte o [guia de balanceamento](../balanceamento/README.md).

## Adicionar conteúdo

- Em Technologies, adicione um recurso TecnologiaFeudo. Preencha ID único, título, descrição, categoria (Branch), duração, custos e efeitos. Uma categoria nova cria outra coluna. A ordem do catálogo define a ordem dos cartões.
- Em Requires, use os IDs das tecnologias necessárias. Todas precisam estar concluídas. As dependências podem atravessar categorias. O catálogo valida IDs repetidos, dependências ausentes e ciclos ao abrir a cena.
- Em `tropas/`, edite a unidade compartilhada. `Health` define a vida inicial e `Step Seconds` o tempo por hexágono. `Requires` pode bloquear o treino até uma pesquisa terminar. Para novas classes militares, siga também as instruções de compatibilidade do guia.
- Prefira um recurso novo ou uma cópia profunda com `duplicate(true)` em GDScript para editar listas de requisitos de forma independente. Preserve os IDs iniciais `worker` e `spearman`. Atualize o texto da descrição quando mudar os efeitos.

## Regras da partida

`pesquisas.gd` acumula bônus de coleta e moradia, multiplica fatores de marcha e duração de pesquisa e reduz o tempo de novos treinos militares. Criar uma mecânica de efeito diferente exige implementar a regra na simulação.

`producao/fila.gd` reserva vagas, cobra os recursos uma vez e fixa a duração ao enfileirar. O Posto de Trabalho treina aldeões e o quartel treina unidades militares em filas independentes e simultâneas. Ambos usam o mesmo estoque. Somente aldeões, inclusive os enfileirados, ocupam vagas de moradia. O sinal `trained` entrega a definição da unidade à cena do feudo. Os recursos do catálogo guardam parâmetros, e cada partida cria seu próprio estado.

`interface/janela.gd` concentra os controles comuns. Academia e quartel geram seus cartões a partir das definições e consultam os modelos para saber quais ações estão disponíveis.

## Construções de coleta

Cada uma das cinco áreas tem cinco tipos de construção. Edite custos, vagas, especialidades, sprites, parceiro e regras de terreno em `src/balanceamento/construcoes/`. A primeira entrada de cada área no catálogo é a construção principal.

O bônus de terreno considera até três dos seis hexágonos vizinhos. Um gramado só conta enquanto estiver livre. A construção parceira indicada no painel concede um bônus único quando adjacente. As parcerias são específicas de cada tipo e podem ser unidirecionais. Construir recalcula o lote ocupado e os vizinhos. Os bônus de posição e especialização se somam à produção de cada aldeão alocado.

**Decisão relacionada** — [Critérios para criar uma variante ou uma nova regra](../../padroes/COMPORTAMENTO.md).
