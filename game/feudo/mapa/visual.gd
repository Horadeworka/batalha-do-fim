extends Node2D

const Settings = preload("res://game/feudo/configuracao.gd")

const Landscape = preload("res://game/feudo/mapa/paisagem.gd")
const KEEP_ART = preload("res://recursos_oficiais/wesnoth/feudo/keep-tile.png")
const ACADEMY_ART = preload("res://recursos_oficiais/wesnoth/feudo/human-city.png")
const HOUSE_ART = preload("res://recursos_oficiais/wesnoth/feudo/human.png")
const BARRACKS_ART = preload("res://recursos_oficiais/wesnoth/feudo/camp.png")
const MARKET_ART = preload("res://recursos_oficiais/wesnoth/feudo/tent-shop-weapons.png")
const OAK_ART = preload("res://recursos_oficiais/wesnoth/feudo/oak-leaning.png")
const STONE_ART = preload("res://recursos_oficiais/wesnoth/terreno/montanha-granito.png")
const MINE_ART = preload("res://recursos_oficiais/wesnoth/feudo/mine-abandoned.png")
const CROPS_ART = preload("res://recursos_oficiais/wesnoth/terreno/cultivo-primavera.png")
const PASTURE_ART = preload("res://recursos_oficiais/wesnoth/terreno/dry.png")

var feudo: Node
var badge_styles := {}


func _ready() -> void:
	texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR
	var landscape := Landscape.new()
	landscape.show_behind_parent = true
	add_child(landscape)

func _draw() -> void:
	if feudo == null:
		return
	var font := ThemeDB.fallback_font
	draw_string(font, Vector2(27, 36), "BATALHA DO FIM   /   O FEUDO", HORIZONTAL_ALIGNMENT_LEFT, -1, 25, Color("#f1dfb4"))
	draw_string(font, Vector2(780, 36), "Gerencie o feudo e prepare sua expedição", HORIZONTAL_ALIGNMENT_LEFT, -1, 15, Color("#f1dfb4"))
	for source_id in range(feudo.sources.size()):
		draw_source(feudo.sources[source_id], feudo.workers_at_source(source_id))
	draw_site(Settings.KEEP, KEEP_ART, 120, "Castelo")
	draw_site(Settings.BUILDINGS["Academia"], ACADEMY_ART, 84, "Academia")
	draw_site(Settings.BUILDINGS["Mercado"], MARKET_ART, 88, "Mercado")
	draw_site(Settings.BUILDINGS["Quartel"], BARRACKS_ART, 96, "Quartel")
	for house in feudo.houses:
		draw_site(house, HOUSE_ART, 58, "")
	var exit := Settings.EXIT_ZONE
	draw_rect(exit, Color("#705736dd"))
	draw_rect(exit, Color("#d6b977"), false, 2)
	draw_string(font, exit.position + Vector2(0, 31), "ESTRADA DE SAÍDA  ›",
		HORIZONTAL_ALIGNMENT_CENTER, exit.size.x, 15, Color("#fff0cf"))
	for i in range(feudo.units.size()):
		var unit: Dictionary = feudo.units[i]
		if feudo.is_visible_in_feudo(unit):
			if unit.soldier:
				draw_soldier(unit, feudo.selected.has(i))
			else:
				draw_worker(unit, feudo.selected.has(i))
	if feudo.dragging:
		draw_rect(Rect2(feudo.drag_start, get_global_mouse_position() - feudo.drag_start).abs(), Color(0.5, 0.77, 1, 0.8), false, 2)
	if feudo.placing_house and Settings.FIELD.has_point(get_global_mouse_position()):
		draw_rect(Rect2(get_global_mouse_position() - Vector2(20, 20), Vector2(40, 40)), Color("#f0d391"), false, 2)

func draw_source(source: Dictionary, count: int) -> void:
	var pos: Vector2 = source.pos
	match source.label:
		"Madeira":
			draw_landscape_sprite(pos + Vector2(-19, -9), OAK_ART, 75)
			draw_landscape_sprite(pos + Vector2(19, 0), OAK_ART, 65)
		"Pedra":
			draw_landscape_sprite(pos, STONE_ART, 87)
		"Ferro":
			draw_landscape_sprite(pos, MINE_ART, 84)
		"Plantação":
			for offset in [Vector2(-15, -10), Vector2(12, -10), Vector2(-15, 10), Vector2(12, 10)]:
				var plot := Rect2(pos + offset - Vector2(13, 9), Vector2(26, 18))
				draw_rect(plot, Color("#75573c"))
				draw_texture_rect(CROPS_ART, plot, false)
		"Pecuária":
			draw_landscape_sprite(pos, PASTURE_ART, 76)
			var fence := Rect2(pos - Vector2(29, 20), Vector2(58, 40))
			draw_rect(fence, Color("#503822"), false, 5)
			draw_rect(fence.grow(2), Color("#c19b61"), false, 2)
			for offset in [Vector2(-12, -6), Vector2(12, 7), Vector2(13, -11)]:
				draw_circle(pos + offset, 5, Color("#e8e0cd"))
				draw_circle(pos + offset + Vector2(5, 2), 2.5, Color("#59483f"))
	draw_badge(pos + Vector2(0, 36), "%s  ·  %d" % [source.label, count], Settings.COLORS[source.kind])

func draw_site(pos: Vector2, sprite: Texture2D, width: float, title: String) -> void:
	draw_set_transform(pos + Vector2(0, 9), 0.0, Vector2(1.0, 0.38))
	draw_circle(Vector2.ZERO, width * 0.4, Color("#252b2380"))
	draw_set_transform(Vector2.ZERO)
	draw_landscape_sprite(pos + Vector2(0, -7), sprite, width)
	if title != "":
		draw_badge(pos + Vector2(0, 37), title, Color("#dec191"))

func draw_landscape_sprite(pos: Vector2, sprite: Texture2D, width: float) -> void:
	var size := sprite.get_size() * (width / sprite.get_width())
	draw_texture_rect(sprite, Rect2(pos - size * 0.5, size), false)

func draw_badge(pos: Vector2, title: String, accent: Color) -> void:
	var font := ThemeDB.fallback_font
	var width := font.get_string_size(title, HORIZONTAL_ALIGNMENT_LEFT, -1, 15).x + 24
	var plaque := Rect2(pos - Vector2(width / 2.0, 7), Vector2(width, 24))
	if not badge_styles.has(accent):
		var style := StyleBoxFlat.new()
		style.bg_color = Color("#1b2925ee")
		style.border_color = accent
		style.set_border_width_all(1)
		style.set_corner_radius_all(6)
		style.anti_aliasing = true
		badge_styles[accent] = style
	draw_style_box(badge_styles[accent], plaque)
	draw_string(font, plaque.position + Vector2(0, 17), title,
		HORIZONTAL_ALIGNMENT_CENTER, width, 15, Color("#fff0cf"))
func draw_soldier(unit: Dictionary, active: bool) -> void:
	var pos: Vector2 = unit.pos
	draw_ellipse_shadow(pos)
	if active:
		draw_arc(pos, 17, 0, TAU, 24, Color("#eafaff"), 2, true)
	var stride := 0.0
	if unit.get("marching", false):
		stride = sin(feudo.clock_time * 13.0 * unit.definition.speed / 103.0 + unit.id)
	var facing := -1.0 if unit.get("facing_left", false) else 1.0
	draw_set_transform(pos - Vector2(0, absf(stride) * 3.0), stride * 0.05, Vector2(facing, 1))
	draw_texture_rect(unit.definition.sprite, Rect2(-36, -52, 72, 72), false)
	draw_set_transform(Vector2.ZERO)

func draw_ellipse_shadow(pos: Vector2) -> void:
	draw_set_transform(pos + Vector2(0, 5), 0.0, Vector2(1.0, 0.35))
	draw_circle(Vector2.ZERO, 14, Color(0, 0, 0, 0.30))
	draw_set_transform(Vector2.ZERO)
func draw_worker(unit: Dictionary, active: bool) -> void:
	var pos: Vector2 = unit.pos
	if active:
		draw_arc(pos + Vector2(0, 7), 15, 0, TAU, 24, Color("#eafaff"), 2, true)
	var box := Rect2(pos - Vector2(42, 47), Vector2(84, 84))
	draw_texture_rect(unit.definition.sprite, box, false)
