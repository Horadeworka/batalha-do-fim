extends RefCounted

const NAMES = ["Comida", "Madeira", "Ferro", "Pedra"]
const COLORS = [Color("#e2aa61"), Color("#ba926c"), Color("#8797aa"), Color("#b8c8d3")]
const KEEP = Vector2(240, 350)
const EXIT_ZONE = Rect2(900, 315, 195, 50)
const FIELD = Rect2(25, 105, 1070, 502)
const HOUSE = [0, 45, 0, 15]
const BUILDINGS = {"Mercado": Vector2(710, 290), "Academia": Vector2(620, 210), "Igreja": Vector2(361, 375), "Ferraria": Vector2(475, 294), "Quartel": Vector2(570, 431)}

enum ResourceKind { FOOD, WOOD, IRON, STONE }

const SOURCES = [
	{"label": "Madeira", "kind": ResourceKind.WOOD, "pos": Vector2(135, 185), "rate": 3.5},
	{"label": "Pedra", "kind": ResourceKind.STONE, "pos": Vector2(135, 500), "rate": 3.5},
	{"label": "Ferro", "kind": ResourceKind.IRON, "pos": Vector2(820, 200), "rate": 3.5},
	{"label": "Plantação", "kind": ResourceKind.FOOD, "pos": Vector2(390, 188), "rate": 3.5},
	{"label": "Pecuária", "kind": ResourceKind.FOOD, "pos": Vector2(760, 480), "rate": 3.5},
]
