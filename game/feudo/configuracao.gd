extends RefCounted

const NAMES = preload("res://src/recursos.gd").NAMES
const COLORS = [Color("#e2aa61"), Color("#ba926c"), Color("#8797aa"), Color("#b8c8d3")]
const KEEP = Vector2(550, 390)
const KEEP_HITBOX := Rect2(KEEP - Vector2(62, 116), Vector2(124, 153))
const EXIT_ZONE = Rect2(900, 315, 195, 50)
const FIELD = Rect2(25, 105, 1070, 502)
const HOUSE = [0, 45, 0, 15]
const WORK_POST := Vector2(365, 443)
const STARTER_HOUSE := Vector2(436, 525)
const BUILDINGS = {
	"Mercado": Vector2(731, 247),
	"Academia": Vector2(373, 250),
	"Quartel": Vector2(737, 455),
	"Posto de Trabalho": WORK_POST
}

enum ResourceKind { FOOD, WOOD, IRON, STONE }

const SOURCES = [
	{"label": "Madeira", "kind": ResourceKind.WOOD, "pos": Vector2(115, 187), "rate": 3.5},
	{"label": "Pedra", "kind": ResourceKind.STONE, "pos": Vector2(128, 516), "rate": 3.5},
	{"label": "Ferro", "kind": ResourceKind.IRON, "pos": Vector2(970, 187), "rate": 3.5},
	{"label": "Plantação", "kind": ResourceKind.FOOD, "pos": Vector2(548, 164), "rate": 3.5},
	{"label": "Pecuária", "kind": ResourceKind.FOOD, "pos": Vector2(967, 518), "rate": 3.5},
]
