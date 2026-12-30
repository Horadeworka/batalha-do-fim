extends Node2D

const Settings = preload("res://game/feudo/configuracao.gd")

var feudo: Node


func _ready() -> void:
	texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST

func _draw() -> void:
	if feudo == null:
		return
	draw_rect(Rect2(0, 0, 1120, 720), Color("#1d2323"))
	draw_rect(Settings.FIELD, Color("#374b35"))
	for y in range(12):
		for x in range(27):
			var p := Settings.FIELD.position + Vector2(x * 39 + 15, y * 40 + 18)
			var shade := Color("#43553c") if (x * 7 + y * 17) % 5 == 0 else Color("#3c5038")
			draw_circle(p, 9 + (x * 13 + y * 7) % 13, shade)
	draw_polyline(PackedVector2Array([Vector2(29, 388), Settings.KEEP, Vector2(465, 340), Vector2(600, 383), Vector2(820, 408), Settings.EXIT_ZONE.get_center()]), Color("#776443"), 35, true)
	draw_rect(Settings.FIELD, Color("#a28f63"), false, 2)
	var font := ThemeDB.fallback_font
	draw_string(font, Vector2(27, 36), "BATALHA DO FIM   /   O FEUDO", HORIZONTAL_ALIGNMENT_LEFT, -1, 25, Color("#f1dfb4"))
	draw_string(font, Vector2(780, 36), "Gerencie o feudo e prepare sua expedição", HORIZONTAL_ALIGNMENT_LEFT, -1, 15, Color("#f1dfb4"))
	for source_id in range(feudo.sources.size()):
		var source: Dictionary = feudo.sources[source_id]
		var count: int = feudo.workers_at_source(source_id)
		draw_string(font, source.pos + Vector2(-80, -48), "%d aldeões" % count,
			HORIZONTAL_ALIGNMENT_CENTER, 160, 15, Color("#fff0cf"))
		var color: Color = Settings.COLORS[source.kind]
		draw_circle(source.pos, 36, Color("#292f25"))
		draw_circle(source.pos, 26, color)
		draw_string(font, source.pos + Vector2(-80, 55), "%s  ∞" % source.label,
			HORIZONTAL_ALIGNMENT_CENTER, 160, 16, Color("#fff0cf"))
	draw_fort(Settings.KEEP, Color("#a5b8ce"), "Castelo", 1.0)
	draw_rect(Settings.EXIT_ZONE, Color("#695336"))
	draw_rect(Settings.EXIT_ZONE, Color("#e8ca89"), false, 2)
	draw_string(font, Settings.EXIT_ZONE.position + Vector2(12, 31), "ESTRADA DE SAÍDA  ›", HORIZONTAL_ALIGNMENT_LEFT, -1, 16, Color("#fff0cf"))
	draw_landmark(Settings.BUILDINGS["Academia"], "Academia", Color("#e7c56c"))
	draw_landmark(Settings.BUILDINGS["Igreja"], "Igreja", Color("#c7bea3"))
	draw_landmark(Settings.BUILDINGS["Ferraria"], "Ferraria", Color("#b47956"))
	draw_landmark(Settings.BUILDINGS["Mercado"], "Mercado", Color("#d3a66f"))
	draw_landmark(Settings.BUILDINGS["Quartel"], "Quartel", Color("#a5a68c"))
	for house in feudo.houses:
		draw_rect(Rect2(house - Vector2(15, 7), Vector2(30, 22)), Color("#dbc091"))
		draw_colored_polygon(PackedVector2Array([house + Vector2(-21, -5), house + Vector2(21, -5), house + Vector2(0, -23)]), Color("#865b46"))
	for i in range(feudo.units.size()):
		var unit: Dictionary = feudo.units[i]
		if feudo.is_visible_in_feudo(unit):
			if unit.soldier:
				draw_soldier(unit.pos, unit.definition.sprite, feudo.selected.has(i))
			else:
				draw_worker(unit, feudo.selected.has(i))
	if feudo.dragging:
		draw_rect(Rect2(feudo.drag_start, get_global_mouse_position() - feudo.drag_start).abs(), Color(0.5, 0.77, 1, 0.8), false, 2)
	if feudo.placing_house and Settings.FIELD.has_point(get_global_mouse_position()):
		draw_rect(Rect2(get_global_mouse_position() - Vector2(20, 20), Vector2(40, 40)), Color("#f0d391"), false, 2)

func draw_fort(pos: Vector2, color: Color, title: String, hp: float) -> void:
	draw_rect(Rect2(pos - Vector2(36, 24), Vector2(72, 49)), color)
	for x in [-32, -11, 11, 32]:
		draw_rect(Rect2(pos + Vector2(x - 6, -36), Vector2(12, 18)), color)
	draw_rect(Rect2(pos + Vector2(-10, 3), Vector2(20, 22)), Color("#493d34"))
	draw_line(pos + Vector2(-36, -44), pos + Vector2(36, -44), Color("#29252a"), 5)
	draw_line(pos + Vector2(-36, -44), pos + Vector2(-36 + 72 * clampf(hp, 0, 1), -44), Color("#add48d"), 5)
	draw_string(ThemeDB.fallback_font, pos + Vector2(-40, 45), title, HORIZONTAL_ALIGNMENT_LEFT, -1, 16, Color("#fff0cf"))

func draw_soldier(pos: Vector2, sprite: Texture2D, active: bool) -> void:
	if active:
		draw_arc(pos, 17, 0, TAU, 24, Color("#eafaff"), 2, true)
	draw_texture_rect(sprite, Rect2(pos - Vector2(36, 52), Vector2(72, 72)), false)

func draw_landmark(pos: Vector2, title: String, tint: Color) -> void:
	draw_rect(Rect2(pos - Vector2(27, 16), Vector2(54, 38)), tint)
	draw_colored_polygon(PackedVector2Array([pos + Vector2(-32, -12), pos + Vector2(32, -12),
		pos + Vector2(0, -40)]), tint.darkened(0.45))
	draw_rect(Rect2(pos + Vector2(-6, 5), Vector2(12, 17)), Color("#50392b"))
	if title == "Igreja":
		draw_line(pos + Vector2(0, -53), pos + Vector2(0, -34), tint, 3)
		draw_line(pos + Vector2(-6, -47), pos + Vector2(6, -47), tint, 3)
	draw_string(ThemeDB.fallback_font, pos + Vector2(-27, 40), title,
		HORIZONTAL_ALIGNMENT_LEFT, -1, 15, Color("#fff0cf"))

func draw_worker(unit: Dictionary, active: bool) -> void:
	var pos: Vector2 = unit.pos
	if active:
		draw_arc(pos + Vector2(0, 7), 15, 0, TAU, 24, Color("#eafaff"), 2, true)
	var box := Rect2(pos - Vector2(42, 47), Vector2(84, 84))
	draw_texture_rect(unit.definition.sprite, box, false)
