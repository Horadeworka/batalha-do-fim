# Batalha do Fim · Guia para agentes

Comece pelo módulo que **decide o resultado** da alteração. Leia o guia principal e siga os links para as funcionalidades afetadas. Se a tarefa cruzar módulos, leia os dois lados do contrato antes de editar.

| Guia principal | Quando começar aqui | Entrada no projeto |
| --- | --- | --- |
| [INSTRUÇÕES_COMBATE](INSTRUÇÕES_COMBATE.md) | Batalhões, ordens, ataques, cerco, captura, bot combatente e animações | [combate.tscn](src/Combate/combate.tscn) |
| [INSTRUÇÕES_GERENCIAMENTO](INSTRUÇÕES_GERENCIAMENTO.md) | Feudo, produção, pesquisas, mercado, coleta e expedições | [feudo.tscn](src/Gerenciamento/feudo.tscn) |
| [INSTRUÇÕES_PARTIDA](INSTRUÇÕES_PARTIDA.md) | Trocas entre motores, simulação, bots, autoridade, sincronização e retomada | [partida.gd](src/partida/partida.gd) |
| [INSTRUÇÕES_MENU](INSTRUÇÕES_MENU.md) | Páginas, ajuda, busca, lobby, avisos, HUD comum e navegação | [menu.tscn](src/ui/menu.tscn) |

## Como aplicar Game Programming Patterns

Use o [índice de decisões](padroes/README.md) para escolher a orientação relevante à tarefa. Comece pelo comportamento esperado e pela regra que o protege. Preserve a solução simples quando um recurso, uma função ou um sinal já resolver o caso.

- Para comandos, estados exclusivos e sinais, consulte [design](padroes/DESIGN.md). Para relógios, troca de turnos e efeitos no mesmo passo, leia [sequenciamento](padroes/SEQUENCIAMENTO.md).
- Para novas habilidades e variantes, consulte [comportamento](padroes/COMPORTAMENTO.md). Para composição, dependências e consumo posterior de eventos, leia [desacoplamento](padroes/DESACOPLAMENTO.md).
- Quando o objetivo for desempenho, siga o [roteiro de medição](padroes/OTIMIZACAO.md). Antes de entregar, revise os [antipadrões](padroes/ANTIPADROES.md) pertinentes ao diff.

## Antes de editar

1. Leia as [instruções do projeto](src/Instruções%20Agentes.txt) e consulte o [índice de requisitos](src/Estrutura/README.md). Confira `git status --short` e preserve alterações em andamento.
2. Registre objetivo, critérios de aceite observáveis, módulos e dependências em [DESENVOLVIMENTO.md](DESENVOLVIMENTO.md). Localize quem escreve o estado, quem o lê e o teste mais próximo.
3. Escolha a menor mudança que mantém uma única fonte de verdade. Para um ajuste de vida, por exemplo, siga [balanceamento](src/balanceamento/README.md). Para uma mudança no caminho dos dois motores, siga [movimento](src/movimento/README.md).

## Contratos e responsabilidade

- **Menu e sessão.** A página coleta a intenção. A sessão transporta a solicitação e aplica o estado confirmado. As regras da sala ficam em [sala.gd](src/sessao/sala.gd).
- **Partida e motores.** Combate e Gerenciamento não importam um ao outro. A partida conecta os [adaptadores](src/partida/README.md). Antes de alterar um contrato, defina origem, destinatário, campos, unidades de medida, rejeição e comportamento em repetição.
- **Dados e estado.** Um recurso `.tres` define a entidade. Cada partida mantém vida atual, estoque e filas próprios. Nunca escreva dano ou bônus no recurso compartilhado. Balanceamento não importa cenas dos motores.
- **Modelo e apresentação.** A regra deve funcionar sem clicar na interface. A tela pede a ação e mostra o resultado. Mantenha o desenho livre de débitos, sorteios e mudanças na simulação.

## Como revisar uma implementação

| Sinal de alerta | Correção esperada |
| --- | --- |
| O mesmo lanceiro precisa de edições em várias listas | Use uma definição por ID. Acesse `unit.definition.health` e `unit.stats.reach`. Teste o mesmo ID nos dois motores. |
| `kind == 5` representa uma habilidade | Modele a capacidade, como `stats.can_heal`. Para categorias fechadas use um enum nomeado. |
| Um botão e um bot repetem a fórmula de custo | Mova a regra para o modelo. Reutilize a consulta e valide de novo ao executar. |
| Um método cresce a cada nova tela ou ação | Extraia a responsabilidade para o diretório da funcionalidade. Deixe no controlador apenas coordenação e ciclo de vida. |
| `row[4]` precisa de um comentário para ser entendido | Use campos nomeados. Em pacotes compactos compartilhe o esquema entre escrita e leitura e teste a ida e volta. |
| Uma otimização exige uma segunda cópia dos atributos | Meça o trecho. Quando necessário, indexe referências por ID e defina quando reconstruir o índice. |

Use tipos de GDScript nas fronteiras e sinais para eventos. Mantenha listas para coleções e formatos compactos com ordem explícita. Extraia código comum quando os consumidores compartilham a mesma regra e a mesma razão para mudar. Evite um arquivo genérico de utilidades como destino de regras sem dono.

## Antes de entregar

- Execute os [testes relevantes](tests/README.md) e verifique a entrada normal com F5. Registre o resultado, os testes pendentes e o ambiente real de rede.
- Revise o diff. Confirme que nenhum módulo passou a importar o outro motor e que o fluxo de recusa mantém o estado consistente.
- Se criar uma funcionalidade, inclua no README mais próximo o dono, o ponto de entrada, o contrato, uma falha e o teste. Se precisar de outro README, ligue-o ao guia principal e inclua uma volta. Mantenha os nomes e a capitalização exatos.
