# Variantes de conteúdo e regras novas

[Índice de decisões](README.md) · [Guia de agentes](../AGENTE_FULL.md) · [Testes](../tests/README.md)

## Type Object como primeira escolha

[UnidadeFeudo](../src/balanceamento/catalogo/unidade.gd) representa um tipo de unidade. O arquivo do [lanceiro](../src/balanceamento/tropas/spearman.tres) é uma instância dessa definição. O soldado em [troops.gd](../src/Combate/modelo/troops.gd) mantém o estado de um indivíduo. O [catálogo](../src/balanceamento/catalogo/README.md) valida a relação entre tipos, referências e índices.

| Mudança | Caminho escolhido | Verificação |
| --- | --- | --- |
| Ajustar a vida de uma tropa | Alterar `health` na ficha compartilhada | Recrutar e criar o mesmo ID em combate. Conferir a vida máxima e ferir apenas um indivíduo. |
| Dar a outra classe a capacidade existente de curar | Configurar `can_heal` e revisar alvo, potência e apresentação | Curar aliado ferido até o máximo e conferir a animação. |
| Criar uma classe recrutável | Registrar definição, índice estável, formações, simulação, atlas e requisitos | Conferir treino, envio, seleção, ajuda e compatibilidade em rede. |
| Criar um efeito que dura vários passos | Modelar aplicação, relógio, empilhamento e término no motor responsável | Verificar expiração, morte, pausa e retomada. |

**Limite atual.** O catálogo de classes, os índices de combate e os recursos de formação têm restrições explícitas. Adicionar um arquivo sozinho não expande o protocolo. A apresentação também tem regras próprias. Por exemplo, a animação de cura passa pelo estilo mágico em [combate_visual.gd](../src/Combate/visual/combate_visual.gd). Revise o estilo ao mudar a capacidade de uma tropa.

## Como implementar uma habilidade nova

Para uma cura instantânea, mantenha a seleção de alvo em [arena.gd](../src/Combate/modelo/arena.gd) e a regra de aplicação na unidade. Exemplo de predicado isolado para testar se um aliado é elegível, antes da verificação de alcance.

```gdscript
const Troops = preload("res://src/Combate/modelo/troops.gd")

func pode_curar(origem: Troops.Unit, aliado: Troops.Unit) -> bool:
    if not origem or not aliado or origem == aliado:
        return false
    if origem.hp <= 0 or not origem.stats.can_heal or origem.team != aliado.team:
        return false
    return aliado.hp > 0 and aliado.hp < aliado.definition.health
```

O exemplo ilustra a condição. Ao implementá-la, faça a seleção e a execução consultarem a mesma regra. Evite manter uma versão no bot e outra no jogador. Reavalie a validade do alvo se houver atraso entre seleção e aplicação.

## Limites para Subclass Sandbox e Bytecode

**Decisão.** Uma habilidade com lógica própria pode começar como uma função tipada. Se várias habilidades precisarem combinar as mesmas operações restritas, ofereça um contexto pequeno com operações como aplicar dano, curar e registrar efeito. Uma classe base com essas operações só compensa quando as variações realmente compartilham o ciclo de execução. Preserve a autoridade do modelo sobre os cálculos.

O jogo não precisa hoje de uma máquina virtual para habilidades. Considere instruções interpretadas apenas se houver uma necessidade concreta de autoria de comportamentos fora do GDScript. Antes disso, defina validação, limite de execução, versionamento e compatibilidade das partidas. Para números e requisitos, use o [balanceamento](../src/balanceamento/README.md).

**Leitura no original** — [Type Object](https://raw.githubusercontent.com/munificent/game-programming-patterns/master/book/type-object.markdown) · [Subclass Sandbox](https://raw.githubusercontent.com/munificent/game-programming-patterns/master/book/subclass-sandbox.markdown) · [Bytecode](https://raw.githubusercontent.com/munificent/game-programming-patterns/master/book/bytecode.markdown)
