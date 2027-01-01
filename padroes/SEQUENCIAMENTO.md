# Relógios e ordem de resolução

[Índice de decisões](README.md) · [Guia de agentes](../AGENTE_FULL.md) · [Testes](../tests/README.md)

## Game Loop e Update Method

**Hoje.** O Godot chama os controladores. O domínio avança por `tick` ou `advance`. Os valores abaixo descrevem o código para diagnóstico. Mude a implementação na origem e mantenha esta descrição coerente.

| Contexto | Quem avança | O que preservar |
| --- | --- | --- |
| Combate integrado | [Adaptador do host](../src/partida/combate.gd) | Acumula até 0,25 s de entrada por chamada e consome passos de 0,05 s. A [partida de combate](../src/Combate/modelo/match.gd) aplica `COMBAT_RATE` ao avançar a arena. |
| Combate isolado | [Cena de combate](../src/Combate/combate.gd) | O acumulador local só roda quando a cena está desligada da partida integrada. A velocidade de teste é local. |
| Feudo | [feudo.gd](../src/Gerenciamento/feudo.gd) | `advance(delta)` processa filas, pesquisa, unidades e madeira. A fila aproveita o tempo restante de um pedido concluído. |
| Feudo de bot | [bots.gd](../src/partida/bots.gd) | O host avança o feudo manualmente. O intervalo de decisão limita escolhas, sem substituir o relógio de produção. |
| Rede e visual | [Coordenador](../src/partida/partida.gd) e [visual](../src/Combate/visual/README.md) | Envio de quadros, salvamento e animação têm cadências próprias. Receber um quadro não autoriza executar outro ataque. |

**Decisão.** Dê a cada simulação apenas um responsável pelo avanço. Se precisar alterar o passo comum, extraia primeiro o acumulador compartilhado entre o modo isolado e o integrado. Preserve o limite para intervalos longos. Confira a pausa separadamente da visibilidade de um painel.

## Double Buffer e simultaneidade

**Hoje.** Em [arena.tick](../src/Combate/modelo/arena.gd), torres agem antes das tropas. Cada unidade apta observa os efeitos anteriores e aplica sua ação na hora. Unidades sem vida são ignoradas ao chegar sua vez e removidas ao final. Em um duelo letal a primeira ação pode impedir a segunda.

**Decisão.** Preserve essa resolução sequencial em refatorações. Evite reordenar a coleção para acelerar consultas. A ordem também afeta desempates e disputa por células. Use uma segunda fase para remover entidades quando a remoção direta alteraria a iteração.

**Se mudar.** Somente uma regra explícita de simultaneidade justifica ler o estado anterior e publicar em conjunto o próximo estado. Antes disso, defina desempate de movimento, prioridade de cura, mortes simultâneas, efeito das torres e custo de memória. Um comando recebido pela rede não equivale a um turno simultâneo.

## Provas de regressão ao alterar o relógio

- Em [combate](../tests/combate.gd), fixe posição, alvos, atrasos e aleatoriedade. Compare dez entradas de 0,05 s com cinco de 0,10 s. Use intervalos abaixo do limite. Compare vida e ocupação após a mesma quantidade de passos.
- Prepare um duelo letal sem torres. Inverta a ordem inicial e confira a prioridade vigente. Ao mudar a regra, registre a nova expectativa.
- Em [integração](../tests/integracao.gd), pause com treino em curso. Verifique tempo restante, retomada e ausência de avanço duplicado. Teste também uma fila com dois pedidos concluídos numa única chamada.

**Leitura no original** — [Game Loop](https://raw.githubusercontent.com/munificent/game-programming-patterns/master/book/game-loop.markdown) · [Update Method](https://raw.githubusercontent.com/munificent/game-programming-patterns/master/book/update-method.markdown) · [Double Buffer](https://raw.githubusercontent.com/munificent/game-programming-patterns/master/book/double-buffer.markdown)
