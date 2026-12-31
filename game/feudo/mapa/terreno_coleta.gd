extends Control

const OVERLAYS = {
	"F": preload("res://recursos_oficiais/wesnoth/terreno/deciduous-summer-tile.png"),
	"M": preload("res://recursos_oficiais/wesnoth/terreno/montanha-granito.png"),
	"I": preload("res://recursos_oficiais/wesnoth/terreno/montanha-seca.png"),
	"A": preload("res://recursos_oficiais/wesnoth/terreno/cultivo-primavera.png")
}
const TILES = {
	"P": preload("res://recursos_oficiais/wesnoth/terreno/grama-semi-seca.png"),
	"G": preload("res://recursos_oficiais/wesnoth/terreno/green.png"),
	"S": preload("res://recursos_oficiais/wesnoth/terreno/dry.png"),
	"H": preload("res://recursos_oficiais/wesnoth/terreno/regular.png"),
	"D": preload("res://recursos_oficiais/wesnoth/terreno/dirt.png"),
	"R": preload("res://recursos_oficiais/wesnoth/terreno/road.png")
}
# Colunas ímpares deslocadas meia linha. R é caminho e D é lote reservado.
const LAYOUTS = preload("res://game/feudo/dados/terrenos_coleta.gd").LAYOUTS
const HEX = [Vector2(-32,0),Vector2(-16,-28),Vector2(16,-28),
	Vector2(32,0),Vector2(16,28),Vector2(-16,28)]

signal cell_selected(coordinate: Vector2i, terrain: String)
var layout: Array = []
var occupied: Dictionary = {}
var selected := Vector2i(-1, -1)

func show_source(label: String) -> void:
	layout = LAYOUTS.get(label, LAYOUTS["Madeira"])
	selected = Vector2i(-1, -1)
	custom_minimum_size = Vector2(98 + (layout[0].length() - 1) * 48,
		104 + (layout.size() - 1) * 56)
	queue_redraw()

func cell_polygon(cell: Vector2i) -> PackedVector2Array:
	var center := Vector2(50 + cell.x * 48, 40 + cell.y * 56 + (cell.x % 2) * 28)
	var polygon := PackedVector2Array()
	for point in HEX:
		polygon.append(center + point)
	return polygon

func _draw() -> void:
	draw_rect(Rect2(Vector2.ZERO, size), Color("#172321"))
	for y in range(layout.size()):
		for x in range(layout[y].length()):
			var cell := Vector2i(x, y)
			var polygon := cell_polygon(cell)
			var uv := PackedVector2Array()
			for point in HEX:
				uv.append(point / Vector2(64,56) + Vector2(0.5,0.5))
			var terrain: String = layout[y][x]
			var base := "G"
			if terrain in ["M", "I"]:
				base = "H"
			elif terrain == "A":
				base = "D"
			draw_colored_polygon(polygon, Color.WHITE, uv, TILES.get(terrain, TILES[base]))
			if OVERLAYS.has(terrain):
				draw_colored_polygon(polygon, Color.WHITE, uv, OVERLAYS[terrain])
			polygon.append(polygon[0])
			var color := Color("#ffe3a0") if cell == selected else Color("#16231bbb")
			draw_polyline(polygon, color, 3 if cell == selected else 1, true)

	var cells := occupied.keys()
	cells.sort_custom(func(a: Vector2i, b: Vector2i): return (a.y * 2 + a.x % 2) < (b.y * 2 + b.x % 2))
	for cell in cells:
		draw_building(cell)

func draw_building(cell: Vector2i) -> void:
	var polygon := cell_polygon(cell)
	var center := (polygon[0] + polygon[3]) / 2.0
	var definition: Resource = occupied[cell]
	if definition.sprite:
		var dimensions: Vector2 = definition.sprite.get_size()
		var sprite_size := dimensions * minf(55.0 / dimensions.x, 56.0 / dimensions.y)
		draw_texture_rect(definition.sprite, Rect2(center + Vector2(-sprite_size.x / 2, 17 - sprite_size.y),
			sprite_size), false)
	else:
		draw_rect(Rect2(center - Vector2(19, 10), Vector2(38, 24)), Color("#97623d"))
		draw_colored_polygon(PackedVector2Array([center + Vector2(-22, -8),
			center + Vector2(0, -22), center + Vector2(22, -8)]), Color("#4b3024"))
	if not definition.sprite or cell == selected:
		draw_string(ThemeDB.fallback_font, center + Vector2(-48, 25), definition.titulo,
			HORIZONTAL_ALIGNMENT_CENTER, 96, 12, Color.WHITE)

func _gui_input(event: InputEvent) -> void:
	if event is not InputEventMouseButton or not event.pressed or event.button_index != MOUSE_BUTTON_LEFT:
		return
	for y in range(layout.size()):
		for x in range(layout[y].length()):
			var cell := Vector2i(x, y)
			if Geometry2D.is_point_in_polygon(event.position, cell_polygon(cell)):
				selected = cell
				cell_selected.emit(cell, layout[y][x])
				queue_redraw()
				accept_event()
				return
