# Como escolher um padrão em Batalha do Fim

[Guia de agentes](../AGENTE_FULL.md) · [Testes](../tests/README.md)

Use *Game Programming Patterns*, de Robert Nystrom, para identificar o custo de uma mudança. As decisões abaixo são específicas deste jogo. Os capítulos originais aparecem no fim de cada guia. Comece pela pergunta que descreve a tarefa.

| Pergunta | Guia | Decisão padrão do projeto |
| --- | --- | --- |
| Como um jogador ou bot pede uma ação? Quem reage ao resultado? | [Design](DESIGN.md) | Comando com dados simples, validação no dono da regra e sinal para o fato concluído. |
| Quem avança o relógio? Dois ataques podem ocorrer juntos? | [Sequenciamento](SEQUENCIAMENTO.md) | Preservar o passo do combate, o tempo do feudo e a ordem de resolução atual. |
| A tropa nova exige código ou dados? | [Comportamento](COMPORTAMENTO.md) | Definir variantes por recursos. Extrair uma regra quando surgir um comportamento novo. |
| Quem conhece a dependência? O evento pode esperar? | [Desacoplamento](DESACOPLAMENTO.md) | Passar dependências explicitamente. Enfileirar apenas quando emissão e consumo ocorrerem em momentos diferentes. |
| O custo cresce com o número de tropas, lotes ou efeitos? | [Otimização](OTIMIZACAO.md) | Medir o trecho, preservar resultados e comparar com a versão anterior. |
| Como descobrir uma regressão de arquitetura no diff? | [Revisão e antipadrões](ANTIPADROES.md) | Reproduzir a falha mais provável da mudança e conferir o contrato na fronteira. |

## Como decidir antes de criar outro arquivo

1. Descreva um caso concreto e quem tem autoridade para resolvê-lo. Identifique o dado que pode mudar e o que precisa continuar verdadeiro.
2. Procure um caminho existente no [índice dos motores](../AGENTE_FULL.md). Se o modelo já resolve a operação, reutilize-o. Uma nova entrada no catálogo costuma bastar quando variam apenas valores.
3. Escolha a menor abstração que isola a mudança. Registre o custo aceito quando houver uma alternativa relevante, como consistência versus latência ou memória versus tempo por quadro.
4. Teste pelo comportamento. Documente uma decisão permanente no guia da funcionalidade. Para mudanças que atravessam motores, atualize o [registro de desenvolvimento](../DESENVOLVIMENTO.md).

**Exemplo de decisão.** Um segundo tipo de curandeiro com outro alcance usa a capacidade existente e uma ficha própria. Uma cura periódica exige decidir quem conta o tempo, quando o efeito expira e o que acontece após uma reconexão. Comece pela regra e pelo teste de recuperação antes de escolher um componente.

Os rótulos **Hoje**, **Decisão** e **Se mudar** distinguem o código observado, a orientação para manutenção e uma alternativa futura. Exemplos de teste descritos como propostas precisam ser implementados quando a respectiva regra mudar.

**Leitura no original** — [Architecture Performance And Games](https://raw.githubusercontent.com/munificent/game-programming-patterns/master/book/architecture-performance-and-games.markdown)
