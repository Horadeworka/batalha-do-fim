extends RefCounted

# Ordem do estoque compartilhado pelo Feudo e pela HUD.
const Catalog = preload("catalogo.tres")
static var NAMES = Catalog.goods.map(func(item): return item.title)

enum ResourceKind { FOOD, WOOD, IRON, STONE }
