extends Node2D

const Settings = preload("res://src/Gerenciamento/configuracao.gd")
const GROUND = preload("res://recursos_oficiais/feudo/paisagem/campina.png")
const PINES = preload("res://recursos_oficiais/feudo/paisagem/pinheiros.png")
const OAKS = preload("res://recursos_oficiais/feudo/paisagem/carvalho.png")
const ROCK = preload("res://recursos_oficiais/feudo/paisagem/rocha.png")
const SIGN = preload("res://recursos_oficiais/feudo/paisagem/placa.png")
const WELL = preload("res://recursos_oficiais/feudo/paisagem/poco.png")
const LAND_BOUNDS := Rect2(15, -32, 1090, 774)
const FOLIAGE := [
	Vector2(52, 156), Vector2(79, 194), Vector2(192, 153), Vector2(201, 211),
	Vector2(44, 260), Vector2(61, 562), Vector2(102, 576), Vector2(268, 565),
	Vector2(550, 556), Vector2(602, 582), Vector2(928, 511), Vector2(972, 540),
	Vector2(1051, 221), Vector2(1018, 181), Vector2(1014, 137), Vector2(659, 142)
]

func _ready() -> void:
	texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR

func _draw() -> void:
	var image_size := GROUND.get_size()
	var scale := maxf(LAND_BOUNDS.size.x / image_size.x, LAND_BOUNDS.size.y / image_size.y)
	var region_size := LAND_BOUNDS.size / scale
	draw_texture_rect_region(GROUND, LAND_BOUNDS, Rect2((image_size - region_size) / 2.0, region_size))
	draw_woodland_edge()
	draw_ground_cover()
	var plaza := Settings.KEEP + Vector2(0, 18)
	var west := Vector2(446, 414)
	var east := Vector2(659, 416)
	draw_set_transform(plaza, 0.0, Vector2(1.0, 0.54))
	draw_circle(Vector2.ZERO, 109, Color("#766c43aa"), true)
	draw_circle(Vector2.ZERO, 101, Color("#a58e62"), true)
	draw_set_transform(Vector2.ZERO)
	trail([Settings.WORK_POST, west, plaza, east, Vector2(815, 384),
		Vector2(900, 348), Settings.EXIT_ZONE.end - Vector2(0, 25)], 34)
	trail([west, Vector2(397, 345), Settings.BUILDINGS["Academia"]], 20)
	trail([east, Vector2(700, 334), Settings.BUILDINGS["Mercado"]], 20)
	trail([east, Settings.BUILDINGS["Quartel"], Vector2(835, 488), Settings.SOURCES[4].pos], 20)
	trail([Settings.WORK_POST, Vector2(237, 473), Settings.SOURCES[1].pos], 20)
	trail([Settings.BUILDINGS["Academia"], Vector2(235, 224), Settings.SOURCES[0].pos], 18)
	trail([Settings.BUILDINGS["Academia"], Vector2(453, 210), Settings.SOURCES[3].pos], 18)
	trail([Settings.BUILDINGS["Mercado"], Vector2(850, 231), Settings.SOURCES[2].pos], 18)
	trail([west, Vector2(468, 484), Settings.STARTER_HOUSE], 14)
	draw_at(WELL, Vector2(465, 447), 41)
	draw_at(SIGN, Vector2(842, 402), 22)
	draw_at(SIGN, Vector2(314, 455), 22)
	for i in range(FOLIAGE.size()):
		var image := OAKS if i % 3 == 0 else PINES
		draw_at(image, FOLIAGE[i], 55.0 + (i % 5) * 4.5)
	draw_rock_cluster(Vector2(208, 509))
	draw_rock_cluster(Vector2(874, 214))
	draw_rock_cluster(Vector2(970, 420))

func draw_woodland_edge() -> void:
	for y in [-16, 28, 70, 645, 689, 733]:
		for i in range(20):
			var point := Vector2(10 + i * 58 + 22 * sin(y + i), y + 10 * cos(i * 3 + y))
			var tree := OAKS if (i + y) % 4 == 0 else PINES
			var depth := 0.72 if y in [-16, 733] else 0.9
			draw_at(tree, point, 78 + 13 * sin(i + y), Color(depth, depth, depth))

func draw_ground_cover() -> void:
	var random := RandomNumberGenerator.new()
	random.seed = 13681
	for area in [Rect2(37, 125, 245, 160), Rect2(345, 128, 200, 131),
			Rect2(45, 450, 260, 142), Rect2(336, 457, 262, 132),
			Rect2(651, 492, 389, 108), Rect2(890, 133, 174, 126)]:
		for i in range(28):
			var point: Vector2 = area.position + Vector2(random.randf() * area.size.x, random.randf() * area.size.y)
			var tint := Color("#a5ad60") if i % 3 == 0 else Color("#495929")
			for blade in range(3):
				var start := point + Vector2(blade * 2 - 2, 0)
				draw_line(start, start + Vector2(blade - 1, -random.randf_range(2.5, 6.0)),
					tint, 1.1, true)


func draw_rock_cluster(pos: Vector2) -> void:
	draw_at(ROCK, pos, 35)
	draw_at(ROCK, pos + Vector2(20, 14), 28)
	draw_at(ROCK, pos + Vector2(-16, 12), 21)

func trail(points: Array[Vector2], width: float) -> void:
	var curve := Curve2D.new()
	curve.bake_interval = 4.0
	for i in range(points.size()):
		var before := points[maxi(i - 1, 0)]
		var after := points[mini(i + 1, points.size() - 1)]
		var tangent := (after - before) * 0.15
		curve.add_point(points[i], -tangent, tangent)
	var path := curve.get_baked_points()
	draw_polyline(path, Color("#58613a57"), width + 12, true)
	draw_polyline(path, Color("#665b3caa"), width + 5, true)
	draw_polyline(path, Color("#a28a5d"), width, true)
	draw_polyline(path, Color("#b39a6c"), width - 7, true)
	for step in range(1, int(curve.get_baked_length() / 13)):
		var pos := curve.sample_baked(step * 13.0)
		draw_circle(pos + Vector2((step % 3 - 1) * 3, (step % 5 - 2) * 2),
			1.2, Color("#78684d"), true)
func draw_at(texture: Texture2D, pos: Vector2, width: float, tint := Color.WHITE) -> void:
	var size := texture.get_size() * (width / texture.get_width())
	draw_texture_rect(texture, Rect2(pos - size * 0.5, size), false, tint)
