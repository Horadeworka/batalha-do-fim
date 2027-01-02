# Módulos e balanceamento

[Árvore de instruções](../../AGENTE_FULL.md) · [Definições e validação](catalogo/README.md) · [Testes](../../tests/README.md)

Os caminhos abaixo partem da raiz que contém `project.godot`. Use a capitalização indicada, inclusive ao trabalhar no Windows.

## Responsabilidades

| Pasta | Responsabilidade |
| --- | --- |
| `src/Combate` | `combate.tscn` e seu controlador. O modelo simula tropas, campos e batalhões. A interface trata comandos e a camada visual desenha as batalhas. |
| `src/Gerenciamento` | `feudo.tscn` e seu controlador. Economia, produção, pesquisas, mapa e janelas do Feudo. |
| `src/partida` | Coordenação, validação de ordens, transferência de tropas, recompensas e sincronização. Os adaptadores `combate.gd` e `feudo.gd` isolam os motores. |
| `src/sessao` | Conexão, descoberta LAN, sala e ciclo da sessão. |
| `src/ui` | Entrada em `menu.tscn`, navegação, relatório da partida e componentes visuais compartilhados. |
| `src/movimento` | Grade hexagonal, caminhos e marcha compartilhados. |
| `src/balanceamento` | Parâmetros, catálogos e formatos de dados. Não importa os motores. |

Cada motor tem um `bot.gd` para as decisões de sua função. O host agenda as decisões em `src/partida/bots.gd`. Uma ação do bot passa pelo mesmo adaptador que uma ação humana. Os motores não importam um ao outro.

## Onde editar os valores

Abra `catalogo.tres` no Inspetor do Godot ou abra diretamente o arquivo da entidade. Todos os caminhos da tabela são relativos a `src/balanceamento/`.

| Arquivo ou pasta | O que editar |
| --- | --- |
| `tropas/` | Oito tropas recrutáveis, aldeão, guardião e curandeiro. Cada unidade tem um único arquivo com nome, imagem, descrição, custo, duração de treino, vida e tempo de marcha. |
| `terrenos/` | Identificação dos quatro terrenos. A defesa de cada tropa fica em `Combat → Defenses` no arquivo da tropa. |
| `tecnologias/` | Seis pesquisas, requisitos, custos e efeitos. |
| `recursos/` | Preços de compra e venda, estoque inicial, nome, descrição e ícone de cada um dos quatro recursos. |
| `construcoes/` | Casa e 25 construções de coleta. Cada construção de coleta indica o parceiro por ID para evitar referências circulares. |
| `formacoes/` | Pesos por classe nos três perfis de formação. |
| `habilidades.gd` | Caminhos, níveis, efeitos, orçamento e pré-requisitos das árvores de habilidades. |
| `configuracoes/partida.tres`, `cerco.tres`, `simulacao.tres` | Batalhões, captura, marcha no mapa estratégico, caravanas, castelo, torres e simulação isolada. |
| `configuracoes/feudo.tres`, `coleta.tres`, `madeira.tres` | População, ouro inicial, taxas de produção, adjacência e processamento. |
| `configuracoes/beneficios.tres`, `bots.tres` | Recompensas e decisões automáticas. |

## Exemplo de alteração

Abra `tropas/spearman.tres`. O campo `Health` define os 102 PV iniciais do lanceiro no quartel e em batalha. `Step Seconds` define os 0,43 segundos por hexágono antes de modificadores. A grade converte esse tempo em distância visual conforme a escala do mapa. `Seconds` é a duração do treino. Para ajustar só a defesa na mata, expanda `Combat → Defenses` e edite `Percent` na entrada Mata.

Salve e reinicie o jogo para recarregar os índices. O combate mantém um índice somente de leitura com referências às definições. Cada soldado consulta a própria definição para obter vida máxima, dano, alcance e defesas. A habilidade de curar aliados é definida em `Combat → Can Heal`. O estado de cada partida guarda vida atual, posição, estoques, filas e bônus. Nunca aplique dano ou bônus diretamente no recurso compartilhado.

## Mercado e animações

Para mudar o preço da madeira, abra `recursos/madeira.tres` e edite `Sell Price` e `Buy Price` no grupo Mercado. São os preços por unidade na perspectiva do jogador. A janela e as transações usam os mesmos campos.

Os tempos de animação são visuais. A cadência de dano continua em `Attack Delay`. Edite os metadados visuais pelo ID da tropa em `tools/atlas.py` e execute `python tools/atlas.py` com Pillow e NumPy instalados. O script gera as imagens e `src/Combate/visual/catalogo.gd`. Preserve os índices usados nos nomes dos PNGs.

## Compatibilidade e testes

Preserve IDs, índices de classe, ordem dos recursos e dos terrenos. Uma classe nova também requer atualizar `CLASSES`, atlas, formações e composição da simulação. O catálogo valida referências, dependências de pesquisa, valores e cobertura das defesas. O host confere a assinatura dos campos exportados ao entrar na sala. Texturas ficam fora dessa comparação. Se ocorrer `SALA-107`, confira se os participantes usam a mesma versão dos dados e reinicie o jogo.

Após importar o projeto, rode `godot --headless --script tests/modulos.gd` para verificar os limites entre módulos, o catálogo e a vida das tropas nos dois motores. Use `tests/movimento.gd` para conferir a marcha e `tests/bots_lan.gd` para testar a conexão com dados diferentes e a nova tentativa com dados compatíveis.

**Decisão relacionada** — [Escolha entre alterar dados e implementar comportamento](../../padroes/COMPORTAMENTO.md).
