extends Node2D

const Settings = preload("res://game/feudo/configuracao.gd")
const GROUND_SHADER = preload("res://game/feudo/mapa/campina.gdshader")
const GRASS = preload("res://recursos_oficiais/wesnoth/terreno/green.png")
const MEADOW = preload("res://recursos_oficiais/wesnoth/terreno/grama-semi-seca.png")
const FLOWERS = preload("res://recursos_oficiais/wesnoth/feudo/flowers-mixed.png")
const PINES = preload("res://recursos_oficiais/wesnoth/feudo/pine-tile.png")
const FOLIAGE := [
	Vector2(52, 156), Vector2(79, 194), Vector2(192, 153), Vector2(201, 211),
	Vector2(44, 260), Vector2(61, 562), Vector2(102, 576), Vector2(268, 565),
	Vector2(550, 556), Vector2(602, 582), Vector2(928, 511), Vector2(972, 540),
	Vector2(1051, 221), Vector2(1018, 181), Vector2(948, 155), Vector2(568, 151)
]

func _ready() -> void:
	texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR
	var ground := ColorRect.new()
	ground.position = Settings.FIELD.position
	ground.size = Settings.FIELD.size
	ground.mouse_filter = Control.MOUSE_FILTER_IGNORE
	ground.show_behind_parent = true
	var surface := ShaderMaterial.new()
	surface.shader = GROUND_SHADER
	surface.set_shader_parameter("grass", GRASS)
	surface.set_shader_parameter("dry_grass", MEADOW)
	surface.set_shader_parameter("field_size", Settings.FIELD.size)
	ground.material = surface
	add_child(ground)

func _draw() -> void:
	draw_rect(Rect2(0, 0, 1120, Settings.FIELD.position.y), Color("#202e2b"))
	draw_rect(Rect2(0, Settings.FIELD.end.y, 1120, 720 - Settings.FIELD.end.y), Color("#202e2b"))
	draw_rect(Rect2(0, Settings.FIELD.position.y, Settings.FIELD.position.x, Settings.FIELD.size.y), Color("#1a2724"))
	draw_rect(Rect2(Settings.FIELD.end.x, Settings.FIELD.position.y, 1120 - Settings.FIELD.end.x, Settings.FIELD.size.y), Color("#1a2724"))
	draw_line(Vector2(26, 47), Vector2(1094, 47), Color("#786a46"))
	trail([Vector2(25, 357), Vector2(173, 356), Settings.KEEP, Vector2(395, 365),
		Vector2(490, 405), Vector2(570, 431), Vector2(716, 401), Vector2(836, 380),
		Vector2(907, 340), Settings.EXIT_ZONE.end - Vector2(0, 25)], 35)
	trail([Settings.KEEP, Vector2(308, 310), Vector2(390, 260)], 19)
	trail([Vector2(490, 405), Vector2(550, 318), Vector2(620, 210)], 19)
	trail([Vector2(716, 401), Vector2(691, 341), Vector2(710, 290), Vector2(770, 252),
		Vector2(820, 200)], 18)
	trail([Vector2(716, 401), Vector2(747, 435), Vector2(760, 480)], 19)
	trail([Vector2(173, 356), Vector2(127, 405), Vector2(135, 500)], 18)
	trail([Vector2(173, 356), Vector2(143, 273), Vector2(135, 185)], 18)
	for point in FOLIAGE:
		draw_at(PINES, point, 60.0)
	for point in [Vector2(290, 219), Vector2(450, 192), Vector2(454, 492),
			Vector2(493, 527), Vector2(657, 242), Vector2(865, 512), Vector2(956, 472)]:
		draw_at(FLOWERS, point, 43.0)
	draw_rect(Settings.FIELD, Color("#9d8655"), false, 2)

func trail(points: Array[Vector2], width: float) -> void:
	var curve := Curve2D.new()
	curve.bake_interval = 4.0
	for i in range(points.size()):
		var before := points[maxi(i - 1, 0)]
		var after := points[mini(i + 1, points.size() - 1)]
		var tangent := (after - before) * 0.15
		curve.add_point(points[i], -tangent, tangent)
	var path := curve.get_baked_points()
	draw_polyline(path, Color("#514f34"), width + 5, true)
	draw_polyline(path, Color("#a28a5d"), width, true)
	draw_polyline(path, Color("#b39a6c"), width - 7, true)
	for step in range(1, int(curve.get_baked_length() / 13)):
		var pos := curve.sample_baked(step * 13.0)
		draw_circle(pos + Vector2((step % 3 - 1) * 3, (step % 5 - 2) * 2),
			1.2, Color("#78684d"), true)
func draw_at(texture: Texture2D, pos: Vector2, width: float) -> void:
	var size := texture.get_size() * (width / texture.get_width())
	draw_texture_rect(texture, Rect2(pos - size * 0.5, size), false)
