# Personalização do feudo

Abra a cena `game/feudo.tscn`, selecione Feudo e abra Catalog no Inspetor. A cena usa `dados/feudo.tres`. Para testar outro balanceamento, salve uma cópia desse recurso e atribua a cópia à cena.

## Adicionar conteúdo

- Em Technologies, adicione um recurso TecnologiaFeudo. Preencha ID único, título, descrição, categoria (Branch), duração, custos e efeitos. Uma categoria nova cria outra coluna. A ordem do catálogo define a ordem dos cartões.
- Em Requires, use os IDs das tecnologias necessárias. Todas precisam estar concluídas. As dependências podem atravessar categorias. O catálogo valida IDs repetidos, dependências ausentes e ciclos ao abrir a cena.
- Em Units, adicione um recurso UnidadeFeudo com Military ativo, sprite oficial, vagas, velocidade, vida, título, custo e tempo. O quartel cria o cartão automaticamente. Requires também pode bloquear o treino até uma pesquisa terminar.
- Prefira um recurso novo ou uma cópia profunda com `duplicate(true)` em GDScript para editar listas de requisitos de forma independente. Preserve os IDs iniciais `worker` e `spearman`. Atualize o texto da descrição quando mudar os efeitos.

## Regras da partida

`pesquisas.gd` acumula bônus de coleta e moradia, multiplica fatores de marcha e duração de pesquisa e reduz o tempo de novos treinos militares. Criar uma mecânica de efeito diferente exige implementar a regra na simulação.

`producao/fila.gd` reserva vagas, cobra os recursos uma vez e fixa a duração ao enfileirar. O Posto de Trabalho treina aldeões e o quartel treina unidades militares em filas independentes e simultâneas. Ambos usam o mesmo estoque. Somente aldeões, inclusive os enfileirados, ocupam vagas de moradia. O sinal `trained` entrega a definição da unidade à cena do feudo. Os recursos do catálogo guardam parâmetros, e cada partida cria seu próprio estado.

`interface/janela.gd` concentra os controles comuns. Academia e quartel geram seus cartões a partir das definições e consultam os modelos para saber quais ações estão disponíveis.

## Construções de coleta

Cada uma das cinco áreas tem cinco tipos de construção. As cinco construções principais usam as configurações exportadas na cena Feudo. Edite os demais custos, vagas, especialidades e regras de terreno em `dados/variantes_coleta.json`. A primeira entrada de cada área define apenas a adjacência da construção principal. Os demais atributos dessa construção vêm do Inspetor.

O bônus de terreno considera até três dos seis hexágonos vizinhos. Um gramado só conta enquanto estiver livre. A construção parceira indicada no painel concede um bônus único quando adjacente. As parcerias são específicas de cada tipo e podem ser unidirecionais. Construir recalcula o lote ocupado e os vizinhos. Os bônus de posição e especialização se somam à produção de cada aldeão alocado.
