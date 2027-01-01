# Fronteiras e comunicação entre funcionalidades

[Índice de decisões](README.md) · [Guia de agentes](../AGENTE_FULL.md) · [Testes](../tests/README.md)

## Escolha o caminho da informação

| Necessidade | Mecanismo e exemplo | Risco a controlar |
| --- | --- | --- |
| Obter uma resposta agora | Chamada direta a `market.affordable(kind)` | Duplicar a fórmula na janela. |
| Pedir mudança sujeita a validação | [Comando](DESIGN.md) de formação via `intent` | Alterar a reserva antes da confirmação. |
| Notificar um fato já aplicado | Sinal `troop_departed` | Emitir duas vezes ou antes de liberar a célula. |
| Processar em outro momento | Fila de [avisos](../src/ui/ERROS.md) | Perder o contexto ao fechar a página original. |
| Reconstituir uma partida | [Estado completo e atualizações](../src/partida/SINCRONIZAÇÃO.md) | Tratar uma mensagem transitória como histórico permanente. |

## Component

**Decisão.** Separe responsabilidades com ciclos de mudança independentes. Para o feudo, o [estoque](../src/Gerenciamento/economia/estoque.gd) pertence à instância e o [mercado](../src/Gerenciamento/economia/mercado.gd) opera sobre esse mesmo estoque. Em combate, mantenha o modelo do soldado utilizável sem ator visual.

Exemplo de composição em um teste isolado, usando os construtores existentes.

```gdscript
const Economy = preload("res://src/Gerenciamento/economia/estoque.gd")
const Market = preload("res://src/Gerenciamento/economia/mercado.gd")
const ResourceKind = preload("res://src/balanceamento/recursos.gd").ResourceKind
const Catalog = preload("res://src/balanceamento/catalogo.tres")

func testar_isolamento() -> void:
    var azul := Economy.new()
    var vermelho := Economy.new()
    var mercado := Market.new(azul, Catalog.goods)
    var anterior := vermelho.stock.duplicate()
    var saldo := vermelho.gold
    var comida := ResourceKind.FOOD
    azul.gold = Catalog.goods[comida].buy_price
    var estoque := azul.stock[comida]
    var pago := mercado.buy(comida, 1)
    assert(pago > 0 and azul.gold == 0 and azul.stock[comida] == estoque + 1)
    assert(vermelho.stock == anterior and vermelho.gold == saldo)
```

Use `RefCounted` para lógica sem árvore, `Resource` para definições compartilhadas e `Node` quando precisar do ciclo de cena, entrada ou desenho. Um componente pode ser um objeto simples. Evite criar uma árvore de nós por soldado apenas para separar campos.

## Event Queue

**Hoje.** [erro.gd](../src/ui/erro.gd) conserva o aviso atual, enfileira os demais e elimina duplicatas idênticas pendentes. O histórico de golpes da [arena](../src/Combate/modelo/arena.gd) tem retenção curta e consumidores que acompanham o número de série. Perder uma animação não pode eliminar o dano já aplicado.

**Se criar outra fila**, documente produtor, consumidor, ordem, prazo, limite e política de descarte. Capture IDs, posições e valores necessários no instante de emissão. Considere um alvo já removido no consumo. Para operações econômicas, preserve o estado confirmado e os [contadores acumulados](../src/partida/README.md). Teste mensagem repetida e consumidor ausente.

## Service Locator

Prefira dependências explícitas no construtor, em `setup` ou em `mount`. Evite um registro global que devolva a partida, a sala ou o feudo ativo. Um serviço realmente compartilhado, como saída de áudio, só justificaria uma busca central se houver muitos consumidores independentes. Nesse caso, defina escopo, substituição em teste e comportamento sem o serviço. Mantenha a simulação executável sem interface e sem áudio.

**Leitura no original** — [Component](https://raw.githubusercontent.com/munificent/game-programming-patterns/master/book/component.markdown) · [Event Queue](https://raw.githubusercontent.com/munificent/game-programming-patterns/master/book/event-queue.markdown) · [Service Locator](https://raw.githubusercontent.com/munificent/game-programming-patterns/master/book/service-locator.markdown)
