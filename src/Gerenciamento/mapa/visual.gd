extends Node2D

const Settings = preload("res://src/Gerenciamento/configuracao.gd")
const March = preload("res://src/movimento/marcha.gd")

const Landscape = preload("res://src/Gerenciamento/mapa/paisagem.gd")
const KEEP_ART = preload("res://recursos_oficiais/feudo/construcoes/castelo-fortificado.png")
const ACADEMY_ART = preload("res://recursos_oficiais/feudo/construcoes/academia.png")
const WORK_POST_ART = preload("res://recursos_oficiais/feudo/construcoes/posto-de-trabalho.png")
const HOUSE_ART = preload("res://recursos_oficiais/feudo/construcoes/casa.png")
const BARRACKS_ART = preload("res://recursos_oficiais/feudo/construcoes/quartel.png")
const MARKET_ART = preload("res://recursos_oficiais/feudo/construcoes/mercado.png")
const SOURCE_ART = {
	"Madeira": preload("res://recursos_oficiais/feudo/pontos-de-coleta/madeira.png"),
	"Pedra": preload("res://recursos_oficiais/feudo/pontos-de-coleta/pedra.png"),
	"Ferro": preload("res://recursos_oficiais/feudo/pontos-de-coleta/ferro.png"),
	"Plantação": preload("res://recursos_oficiais/feudo/pontos-de-coleta/plantacao.png"),
	"Pecuária": preload("res://recursos_oficiais/feudo/pontos-de-coleta/pecuaria.png")
}

var feudo: Node
var badge_styles := {}
@onready var landscape := Landscape.new()


func _ready() -> void:
	position=Vector2(-15,92)
	texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR
	landscape.show_behind_parent = true
	add_child(landscape)

func set_daylight(light: Color) -> void:
	landscape.modulate=light
	self_modulate=Color.WHITE.lerp(light,0.40)
func _draw() -> void:
	if feudo == null:
		return
	var font := ThemeDB.fallback_font
	draw_grid()
	for source_id in range(feudo.sources.size()):
		draw_source(feudo.sources[source_id], feudo.workers_at_source(source_id))
	draw_site(Settings.KEEP, KEEP_ART, 178, "Castelo")
	draw_site(Settings.BUILDINGS["Academia"], ACADEMY_ART, 84, "Academia")
	draw_site(Settings.BUILDINGS["Mercado"], MARKET_ART, 88, "Mercado")
	draw_site(Settings.BUILDINGS["Quartel"], BARRACKS_ART, 96, "Quartel")
	draw_site(Settings.WORK_POST, WORK_POST_ART, 96, "Posto de Trabalho")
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
			draw_unit(unit, feudo.selected.has(i))
	if feudo.dragging:
		draw_rect(Rect2(feudo.drag_start, get_local_mouse_position() - feudo.drag_start).abs(), Color(0.5, 0.77, 1, 0.8), false, 2)

func draw_grid():
	var grid=feudo.grid
	var hover=grid.cell_at(get_local_mouse_position())
	var active=feudo.placing_house or not feudo.selected.is_empty()
	var edge=Color("18271870") if active else Color("18271842")
	for cell in grid.cells:
		draw_set_transform(grid.center(cell))
		if cell==hover:
			draw_colored_polygon(grid.polygon,Color("f8df8d50"))
			draw_polyline(grid.outline,Color("ffe1a1"),2,true)
		else:
			draw_polyline(grid.outline,edge,1,true)
	draw_set_transform(Vector2.ZERO)

func draw_source(source: Dictionary, count: int) -> void:
	var pos: Vector2 = source.pos
	var sprite: Texture2D = SOURCE_ART[source.label]
	draw_site(pos, sprite, 80, "")
	draw_badge(pos + Vector2(0, 36), "%s  ·  %d" % [source.label, count], Settings.COLORS[source.kind])

func draw_site(pos: Vector2, sprite: Texture2D, width: float, title: String) -> void:
	draw_set_transform(pos + Vector2(0, 9), 0.0, Vector2(1.0, 0.38))
	draw_circle(Vector2.ZERO, width * 0.4, Color("#252b2380"))
	draw_set_transform(Vector2.ZERO)
	var dimensions := sprite.get_size()
	var sprite_size := dimensions * minf(width / dimensions.x, (width * 0.88) / dimensions.y)
	var footprint := pos + Vector2(0, 18)
	draw_texture_rect(sprite, Rect2(footprint - Vector2(sprite_size.x * 0.5, sprite_size.y), sprite_size), false)
	if title != "":
		draw_badge(pos + Vector2(0, 37), title, Color("#dec191"))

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
func draw_unit(unit: Dictionary, active: bool) -> void:
	var pos: Vector2 = unit.pos
	draw_ellipse_shadow(pos)
	if active:
		if pos!=unit.goal:
			draw_dashed_line(pos,unit.goal,Color("ffe1a1b0"),1.5,6)
			draw_set_transform(unit.goal)
			draw_polyline(feudo.grid.outline,Color("ffe1a1"),2,true)
			draw_set_transform(Vector2.ZERO)
		draw_arc(pos, 17, 0, TAU, 24, Color("#eafaff"), 2, true)
	var rect := Rect2(-36,-52,72,72) if unit.soldier else Rect2(-42,-47,84,84)
	March.draw_sprite(self,unit,unit.definition.sprite,rect)

func draw_ellipse_shadow(pos: Vector2) -> void:
	draw_set_transform(pos + Vector2(0, 5), 0.0, Vector2(1.0, 0.35))
	draw_circle(Vector2.ZERO, 14, Color(0, 0, 0, 0.30))
	draw_set_transform(Vector2.ZERO)
