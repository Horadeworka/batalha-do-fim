# Revisão de código por risco

[Índice de decisões](README.md) · [Guia de agentes](../AGENTE_FULL.md) · [Testes](../tests/README.md)

Use as linhas pertinentes ao diff. A última coluna sugere uma verificação para executar ou acrescentar. Não presuma que cada cenário já tem cobertura automática.

| Sinal no diff | Caminho recomendado | Como revelar o problema |
| --- | --- | --- |
| Nova classe exige editar arrays paralelos | [Definição por ID](COMPORTAMENTO.md) e índice derivado | Inverta a ordem das defesas em uma cópia e consulte cada terreno. |
| `if kind == 5` decide se a unidade cura | Capacidade na ficha e regra no modelo | Dê a capacidade a uma segunda ficha de teste. |
| Duas telas descontam recursos | Uma operação no [modelo econômico](../src/Gerenciamento/economia/README.md) | Tente comprar duas vezes com saldo para uma compra. |
| Sinal conectado a cada atualização da janela | [Conectar na montagem](DESIGN.md) e controlar troca de origem | Reabra três vezes e conte os efeitos de um clique. |
| A animação reduz a vida no quadro de impacto | [Simulação decide o dano](SEQUENCIAMENTO.md) | Troque de campo antes do impacto e confira a vida real. |
| Bot chama uma função para criar tropas gratuitamente | [Mesmas validações da partida](../src/partida/BOTS.md) | Compare uma ordem humana e uma automática com estoque vazio. |
| Pacote usa um índice sem nome ou guarda um objeto vivo | [Esquema compartilhado](../src/partida/SINCRONIZAÇÃO.md) e ID estável | Envie quadro completo e depois parcial sem alvo. |
| Novo singleton guarda o feudo atual | [Dependência explícita](DESACOPLAMENTO.md) por instância | Avance um feudo e confira que o outro não mudou. |
| Cache depende só do tamanho da coleção | [Invalidação pela causa real](OTIMIZACAO.md) | Troque um elemento mantendo a quantidade. |
| Refatoração muda a ordem dos ataques | Declare a regra de [sequenciamento](SEQUENCIAMENTO.md) | Compare um duelo letal antes e depois. |

### Critério para encerrar a revisão

Explique quem decide a regra, o que permanece intacto em caso de falha e qual teste demonstra isso. Se introduzir uma abstração, registre a mudança concreta que ela simplifica. Quando mexer no contrato, confirme os dois consumidores e a retomada. Se o trabalho foi apenas documental, valide caminhos e exemplos e informe quais execuções ficaram fora do escopo.

**Leitura no original** — [Architecture Performance And Games](https://raw.githubusercontent.com/munificent/game-programming-patterns/master/book/architecture-performance-and-games.markdown)
