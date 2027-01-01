# Movimento hexagonal do feudo

[Combate](../../INSTRUÇÕES_COMBATE.md) · [Gerenciamento](../../INSTRUÇÕES_GERENCIAMENTO.md)

[grade.gd](grade.gd) define coordenadas, vizinhança, distância, ocupação e interpolação. [marcha.gd](marcha.gd) desenha a passada. A biblioteca não precisa conhecer custo, equipe, dano ou origem da ordem.

| Operação | Invariante |
| --- | --- |
| `center`, `nearest`, `cell_at` | Converta entre pixels e células na grade correta. Para um clique valide se a célula existe. |
| `destinations`, `step` | Distribua destinos livres e reserve apenas o próximo passo. O alcance pode permitir parar antes do alvo. |
| `place`, `release` | Mantenha `unit.cell` e `occupied` coerentes, inclusive na morte, coleta e saída do mapa. |
| `glide` | Aproxime `pos` do centro pelo orçamento de pixels. Atualize direção, marcha e fase pela distância efetiva. |

A batalha usa [movimento contínuo](../Combate/modelo/movimento.gd) em pixels. A [navegação do feudo](../Gerenciamento/mapa/navegacao.gd) decide obstáculos e saídas. Use `movement_speed(grid.height)` da definição para converter o tempo base por hexágono. Evite copiar o algoritmo de rota ou definir outra velocidade base na interface.

Rode [movimento.gd](../../tests/movimento.gd). Verifique seleção em trânsito, desvio, dois destinos disputados, falta de caminho, mudança de direção e recebimento de uma atualização sem salto visual.

**Decisão relacionada** — [Consultas espaciais e preservação dos desempates](../../padroes/OTIMIZACAO.md).
