# Combate · Regras, ordens e visualização

[Árvore de instruções](AGENTE_FULL.md) · [Requisitos](src/Estrutura/README.md) · [Testes](tests/README.md)

A cena [combate.tscn](src/Combate/combate.tscn) recebe entradas e mostra a batalha. Em partida integrada, o [controlador](src/Combate/combate.gd) emite `intent`. O host valida a ordem, avança a simulação e distribui o resultado.

| Se a tarefa envolver | Leia | Limite da alteração |
| --- | --- | --- |
| Ataques, cura, torres, controle de locais, batalhões | [Modelo](src/Combate/modelo/README.md) | A simulação decide dano, custo e vitória. |
| Retratos, seleção, mapas e atalhos | [Interface](src/Combate/interface/README.md) | Mantenha a seleção local separada da reserva confirmada. |
| Efeitos, poses, atlas e cenário | [Visual](src/Combate/visual/README.md) e [ferramentas](tools/README.md) | O desenho consome eventos e preserva o estado lógico. |
| Alcance, defesas ou nova classe | [Balanceamento](src/balanceamento/README.md) e [catálogo](src/balanceamento/catalogo/README.md) | Edite a definição compartilhada e confira o recrutamento. |
| Passos, ocupação ou interpolação | [Movimento](src/movimento/README.md) | Teste também o feudo. |
| Bot, envio de comandos ou projeção do cliente | [Bots](src/partida/BOTS.md) e [sincronização](src/partida/SINCRONIZAÇÃO.md) | Use o [adaptador de combate](src/partida/combate.gd). |

## Decisões de arquitetura

- [Sequenciamento](padroes/SEQUENCIAMENTO.md) explica a prioridade das torres, a ordem de ação e a diferença entre tempo de combate e animação. Preserve os desempates ao otimizar a busca de alvos.
- [Comportamento](padroes/COMPORTAMENTO.md) distingue uma variante de tropa de uma habilidade com regra própria. [Design](padroes/DESIGN.md) mostra como enviar a ordem sem alterar a reserva local.
- Consulte [otimização](padroes/OTIMIZACAO.md) antes de introduzir armazenamento compacto, índices espaciais adicionais ou reutilização de efeitos.

## Aplicação e testes

**Exemplo de mudança.** Para uma nova ordem, escreva a regra no modelo, defina o comando e a recusa no adaptador, ligue a intenção da interface e teste o observador. Se a ordem depender do feudo, combine a entrada pelo [guia de partida](INSTRUÇÕES_PARTIDA.md).

Use F6 para isolar a batalha. A economia simulada dessa cena não mede a produção real do feudo. Confirme em F5 com o Combatente. Comece com `combate.gd` e `cerco.gd` em `tests/`. Inclua `visual.gd` para animações e `integracao.gd` para ordens.
