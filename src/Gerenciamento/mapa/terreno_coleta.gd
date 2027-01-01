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
const LAYOUTS = preload("res://src/Gerenciamento/mapa/terrenos_coleta.gd").LAYOUTS
var grid := preload("res://src/movimento/grade.gd").new(Vector2(50,40),32.0)

signal cell_selected(coordinate: Vector2i, terrain: String)
var layout: Array = []
var feudo: Node
const WOOD_SCALE := 0.70
const ACCENTS := [Color("#e7bd73"), Color("#e8a65b"), Color("#75c9d0"), Color("#9bd37b"), Color("#cfa580")]
const MARKS := ["Serra", "+4", "+25%", "+35%", "Corte"]
var preview_kind := -1
var show_wood := false
var occupied: Dictionary = {}
var selected := Vector2i(-1, -1)

func show_source(label: String) -> void:
	show_wood = label == "Madeira"
	layout = LAYOUTS.get(label, LAYOUTS["Madeira"])
	selected = Vector2i(-1, -1)
	custom_minimum_size = Vector2(98 + (layout[0].length() - 1) * 1.5 * grid.radius,
		104 + (layout.size() - 1) * grid.height)
	if show_wood: custom_minimum_size *= WOOD_SCALE
	queue_redraw()

func cell_polygon(cell: Vector2i) -> PackedVector2Array:
	var center := grid.center(cell)
	var polygon := PackedVector2Array()
	for point in grid.polygon:
		polygon.append(center + point)
	return polygon

func _draw() -> void:
	draw_rect(Rect2(Vector2.ZERO, size), Color("#172321"))
	if show_wood: draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE * WOOD_SCALE)
	for y in range(layout.size()):
		for x in range(layout[y].length()):
			var cell := Vector2i(x, y)
			var polygon := cell_polygon(cell)
			var uv := PackedVector2Array()
			for point in grid.polygon:
				uv.append(point / Vector2(2*grid.radius,grid.height) + Vector2(0.5,0.5))
			var terrain: String = layout[y][x]
			var base := "G"
			if terrain in ["M", "I"]:
				base = "H"
			elif terrain == "A":
				base = "D"
			draw_colored_polygon(polygon, Color.WHITE, uv, TILES.get(terrain, TILES[base]))
			if OVERLAYS.has(terrain):
				draw_colored_polygon(polygon, Color.WHITE, uv, OVERLAYS[terrain])
			if show_wood and preview_kind in [1, 2, 3] and grid.distance(selected, cell) <= feudo.wood.REACH:
				var tint: Color = ACCENTS[preview_kind]
				tint.a = 0.24
				draw_colored_polygon(polygon, tint)
			polygon.append(polygon[0])
			var color := Color("#ffe3a0") if cell == selected else Color("#16231bbb")
			draw_polyline(polygon, color, 3 if cell == selected else 1, true)

	if show_wood:
		for w in feudo.units:
			if w.source != 0 or w.cell != null or not w.has("wood_pos"): continue
			var trail := PackedVector2Array([w.wood_pos])
			trail.append_array(w.get("wood_path", PackedVector2Array()))
			if trail.size() > 1: draw_polyline(trail, Color("#f4d49baf"), 3.0, true)
		for point in [feudo.wood.MANUAL_CUT, feudo.wood.MANUAL_SAW]:
			var kind: int = feudo.wood.POST if point == feudo.wood.MANUAL_CUT else feudo.wood.MILL
			if feudo.worksites.options(0)[kind] not in occupied.values():
				badge(grid.center(point) + Vector2(0,-19), MARKS[kind], ACCENTS[kind])
	var cells := occupied.keys()
	cells.sort_custom(func(a: Vector2i, b: Vector2i): return (a.y * 2 + a.x % 2) < (b.y * 2 + b.x % 2))
	for cell in cells:
		draw_building(cell)

	if show_wood and feudo:
		for w in feudo.units:
			if w.source != 0 or w.cell != null or w.hp <= 0 or not w.has("wood_pos"): continue
			var pos: Vector2 = w.wood_pos + Vector2((int(w.id) % 3 - 1) * 8, 9)
			var action: String = w.get("wood_activity", "")
			var bob := sin(feudo.clock_time * 9 + w.id) * 1.6
			draw_texture_rect(w.definition.sprite, Rect2(pos + Vector2(-13,-22+bob), Vector2(26,26)), false)
			if w.get("wood_cargo", 0.0) > 0:
				draw_line(pos + Vector2(2,-5), pos + Vector2(14,-10), Color.SADDLE_BROWN, 6)
			draw_string_outline(ThemeDB.fallback_font, pos + Vector2(-40,14), action, HORIZONTAL_ALIGNMENT_CENTER, 80, 10, 3, Color.BLACK)
			draw_string(ThemeDB.fallback_font, pos + Vector2(-40,14), action, HORIZONTAL_ALIGNMENT_CENTER, 80, 10, Color.WHITE)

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
	if show_wood:
		var kind: int = feudo.worksites.options(0).find(definition)
		badge(center + Vector2(0,-22), MARKS[kind], ACCENTS[kind])
	elif not definition.sprite or cell == selected:
		draw_string(ThemeDB.fallback_font, center + Vector2(-48, 25), definition.titulo,
			HORIZONTAL_ALIGNMENT_CENTER, 96, 12, Color.WHITE)

func badge(at: Vector2, caption: String, ink: Color) -> void:
	draw_rect(Rect2(at - Vector2(24,14), Vector2(48,19)), Color("#18271ff0"))
	draw_string(ThemeDB.fallback_font, at + Vector2(-24,0), caption, HORIZONTAL_ALIGNMENT_CENTER, 48, 14, ink)

func _gui_input(event: InputEvent) -> void:
	if event is not InputEventMouseButton or not event.pressed or event.button_index != MOUSE_BUTTON_LEFT:
		return
	var cell := grid.nearest(event.position / WOOD_SCALE if show_wood else event.position)
	if cell.y<0 or cell.y>=layout.size() or cell.x<0 or cell.x>=layout[cell.y].length(): return
	selected=cell
	cell_selected.emit(cell,layout[cell.y][cell.x])
	queue_redraw()
	accept_event()
