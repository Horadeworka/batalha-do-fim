extends Control

const March = preload("res://src/movimento/marcha.gd")
const GROUND := {
	"G": preload("res://recursos_oficiais/feudo/coleta/terrenos/clareira.png"),
	"F": preload("res://recursos_oficiais/feudo/coleta/terrenos/floresta.png"),
	"A": preload("res://recursos_oficiais/feudo/coleta/terrenos/lavoura.png"),
	"M": preload("res://recursos_oficiais/feudo/coleta/terrenos/granito.png"),
	"I": preload("res://recursos_oficiais/feudo/coleta/terrenos/ferro.png"),
	"R": preload("res://recursos_oficiais/feudo/coleta/terrenos/caminho.png"),
	"P": preload("res://recursos_oficiais/feudo/coleta/terrenos/pastagem.png"),
	"S": preload("res://recursos_oficiais/feudo/coleta/terrenos/campo-seco.png"),
	"H": preload("res://recursos_oficiais/feudo/coleta/terrenos/colina.png"),
	"D": preload("res://recursos_oficiais/feudo/coleta/terrenos/caminho.png")
}
var source_index := 0
var gathering_spots: Array[Vector2i] = []

# Colunas ímpares deslocadas meia linha. R é caminho e D é lote reservado.
const LAYOUTS = preload("res://src/Gerenciamento/mapa/terrenos_coleta.gd").LAYOUTS
var grid := preload("res://src/movimento/grade.gd").new(Vector2(50,40),32.0)

signal cell_selected(coordinate: Vector2i, terrain: String)
var layout: Array = []
var feudo: Node
const ACCENTS := [Color("#e7bd73"), Color("#e8a65b"), Color("#75c9d0"), Color("#9bd37b"), Color("#cfa580")]
const MARKS := ["Serra", "+4", "+25%", "+35%", "Corte"]
var preview_kind := -1
var show_wood := false
var occupied: Dictionary = {}
var selected := Vector2i(-1, -1)

func show_source(label: String) -> void:
	texture_repeat = CanvasItem.TEXTURE_REPEAT_ENABLED
	show_wood = label == "Madeira"
	layout = LAYOUTS.get(label, LAYOUTS["Madeira"])
	gathering_spots.clear()
	for index in feudo.sources.size():
		if feudo.sources[index].label == label: source_index = index
	var productive: String = {"Madeira":"F","Pedra":"M","Ferro":"I","Plantação":"A","Pecuária":"P"}[label]
	for y in range(1, layout.size()-1):
		for x in range(1, layout[y].length()-1):
			if layout[y][x] == productive: gathering_spots.append(Vector2i(x,y))
	selected = Vector2i(-1, -1)
	custom_minimum_size = Vector2(98 + (layout[0].length() - 1) * 1.5 * grid.radius,
		104 + (layout.size() - 1) * grid.height)
	queue_redraw()

func cell_polygon(cell: Vector2i) -> PackedVector2Array:
	var center := grid.center(cell)
	var polygon := PackedVector2Array()
	for point in grid.polygon:
		polygon.append(center + point)
	return polygon

func _draw() -> void:
	draw_rect(Rect2(Vector2.ZERO, size), Color("#172321"))
	for y in range(layout.size()):
		for x in range(layout[y].length()):
			var cell := Vector2i(x, y)
			var polygon := cell_polygon(cell)
			draw_ground(cell, polygon, layout[y][x])
			if show_wood and preview_kind == feudo.wood.MILL and selected.x >= 0 and grid.distance(selected,cell)<=1:
				var valid: bool = occupied.has(selected) or feudo.worksites.terrain_at(0,cell)=="G" and not feudo.worksites.definition_at(0,cell)
				draw_colored_polygon(polygon,Color("#efcb663a") if valid else Color("#d8504566"))
			polygon.append(polygon[0])
			var color := Color("#ffe3a0") if cell == selected else Color("#425f3a42")
			draw_polyline(polygon, color, 3 if cell == selected else 1, true)

	if show_wood:
		for w in feudo.units:
			if w.source != 0 or w.cell != null or not w.has("wood_pos"): continue
			var trail := PackedVector2Array([w.wood_pos])
			trail.append_array(w.get("wood_path", PackedVector2Array()))
			if trail.size() > 1: draw_polyline(trail, Color("#f4d49baf"), 3.0, true)
		for point in [feudo.wood.manual_cut, feudo.wood.manual_saw]:
			if point == feudo.wood.NONE: continue
			var kind: int = feudo.wood.POST if point == feudo.wood.manual_cut else feudo.wood.MILL
			if feudo.worksites.options(0)[kind] not in occupied.values():
				badge(grid.center(point) + Vector2(0,-19), "Corte" if kind == feudo.wood.POST else "Serra", Color.WHEAT)
	if show_wood:
		for anchor in occupied:
			if occupied[anchor].id != feudo.worksites.MILL_ID: continue
			for plot in feudo.worksites.footprint(anchor,occupied[anchor]):
				draw_colored_polygon(cell_polygon(plot),Color("#9b764c64"))
	var cells := occupied.keys()
	cells.sort_custom(func(a: Vector2i, b: Vector2i): return (a.y * 2 + a.x % 2) < (b.y * 2 + b.x % 2))
	for cell in cells:
		draw_building(cell)

	if show_wood:
		for load in feudo.wood.shipments:
			var step := floori(load.progress)
			var pos := grid.center(load.path[step]).lerp(grid.center(load.path[step+1]), fmod(load.progress,1.0))
			draw_line(pos-Vector2(6,-2),pos+Vector2(6,-2),Color("#513421"),6,true)
			draw_circle(pos+Vector2(6,-2),2.8,Color.TAN)
	if not show_wood:
		for w in feudo.units:
			if w.source != source_index or w.cell != null or w.hp <= 0: continue
			var workplace: Vector2i = w.worksite if occupied.has(w.worksite) else gathering_spots[(int(w.id) * 7) % gathering_spots.size()]
			draw_arriving_worker(workplace, w)
	if show_wood and feudo:
		for w in feudo.units:
			if w.source != 0 or w.cell != null or w.hp <= 0 or not w.has("wood_pos"): continue
			var pos: Vector2 = w.wood_pos + Vector2((int(w.id) % 3 - 1) * 8, 9)
			var action: String = w.get("wood_activity", "")
			draw_worker(pos, w)
			if w.get("wood_cargo", 0.0) > 0:
				draw_line(pos + Vector2(2,-5), pos + Vector2(14,-10), Color.SADDLE_BROWN, 6)
			draw_string_outline(ThemeDB.fallback_font, pos + Vector2(-40,14), action, HORIZONTAL_ALIGNMENT_CENTER, 80, 10, 3, Color.BLACK)
			draw_string(ThemeDB.fallback_font, pos + Vector2(-40,14), action, HORIZONTAL_ALIGNMENT_CENTER, 80, 10, Color.WHITE)

func draw_worker(feet: Vector2, worker: Dictionary) -> void:
	var pose := {"pos": feet, "marching": worker.marching, "stride": worker.stride, "facing_left": worker.facing_left}
	March.draw_sprite(self, pose, worker.definition.sprite, Rect2(-40,-49,80,80))

func draw_arriving_worker(workplace: Vector2i, worker: Dictionary) -> void:
	workplace = workplace.clampi(0, 999).min(Vector2i(layout[0].length()-1,layout.size()-1))
	var cell := Vector2i(0, 4)
	var elapsed := maxf(0.0, feudo.clock_time - float(worker.get("collection_arrival", 0.0)))
	var distance: float = elapsed * worker.definition.movement_speed(grid.height)
	var pose := {"definition": worker.definition, "marching": false, "stride": 0.0, "facing_left": false}
	var pos := grid.center(cell)
	while cell != workplace:
		for adjacent in grid.neighbors(cell):
			if adjacent.y < 0 or adjacent.y >= layout.size() or adjacent.x < 0 or adjacent.x >= layout[0].length(): continue
			if grid.distance(adjacent, workplace) >= grid.distance(cell, workplace): continue
			var destination := grid.center(adjacent)
			var step := pos.move_toward(destination, distance)
			grid.update_stride(pose, step - pos)
			distance = maxf(0, distance - pos.distance_to(step))
			pos = step
			cell = adjacent
			break
		if distance <= 0.001: break
	if cell == workplace and pos == grid.center(workplace): pose.marching = false
	draw_worker(pos + Vector2((int(worker.id) % 3 - 1) * 9, 15), pose)

func draw_ground(cell: Vector2i, polygon: PackedVector2Array, terrain: String) -> void:
	if terrain != "R":
		paint_ground(polygon, terrain)
		if show_wood and terrain == "G":
			var center := grid.center(cell)
			for edge in 6:
				var a := polygon[edge]
				var b := polygon[(edge+1)%6]
				var neighbor := grid.nearest(a+b-center)
				if feudo.worksites.terrain_at(0,neighbor) != "F": continue
				var strip := PackedVector2Array([a,b,b.lerp(center,0.32),a.lerp(center,0.32)])
				var uv := PackedVector2Array()
				for point in strip: uv.append(point/138.0+Vector2(0.17,0.31))
				draw_polygon(strip,PackedColorArray([Color.WHITE,Color.WHITE,Color(1,1,1,0),Color(1,1,1,0)]),uv,GROUND["F"])
		return
	paint_ground(polygon, "G")
	var center := grid.center(cell)
	var hub := PackedVector2Array()
	for i in 16:
		hub.append(center + Vector2.from_angle(i * TAU / 16) * 14.0)
	paint_ground(hub, "R")
	for neighbor in grid.neighbors(cell):
		if neighbor.y < 0 or neighbor.y >= layout.size() or neighbor.x < 0 or neighbor.x >= layout[0].length(): continue
		if layout[neighbor.y][neighbor.x] != "R": continue
		var edge := (grid.center(neighbor) + center) * 0.5
		var shoulder := center.direction_to(edge).orthogonal() * 14.0
		paint_ground(PackedVector2Array([center - shoulder, edge - shoulder, edge + shoulder, center + shoulder]), "R")

func paint_ground(polygon: PackedVector2Array, terrain: String) -> void:
	# Coordenadas do mapa mantêm a pincelada contínua entre hexágonos do mesmo terreno.
	var uv := PackedVector2Array()
	for point in polygon:
		uv.append(point / 138.0 + Vector2(0.17, 0.31))
	var tint := Color("#cfac8b") if terrain == "D" else Color.WHITE
	draw_colored_polygon(polygon, tint, uv, GROUND[terrain])

func draw_building(cell: Vector2i) -> void:
	var polygon := cell_polygon(cell)
	var center := (polygon[0] + polygon[3]) / 2.0
	var definition: Resource = occupied[cell]
	if show_wood and definition.id == "esteira":
		draw_belt(cell)
		return
	if definition.sprite:
		var dimensions: Vector2 = definition.sprite.get_size()
		var sprite_size := dimensions * minf(55.0 / dimensions.x, 56.0 / dimensions.y)
		if show_wood and definition.id == feudo.worksites.MILL_ID:
			sprite_size *= 2.45
			center.y += 24
		draw_texture_rect(definition.sprite, Rect2(center + Vector2(-sprite_size.x / 2, 17 - sprite_size.y),
			sprite_size), false)
	else:
		draw_rect(Rect2(center - Vector2(19, 10), Vector2(38, 24)), Color("#97623d"))
		draw_colored_polygon(PackedVector2Array([center + Vector2(-22, -8),
			center + Vector2(0, -22), center + Vector2(22, -8)]), Color("#4b3024"))
	if show_wood:

		draw_machine(center, definition.id)
	elif not definition.sprite or cell == selected:
		draw_string(ThemeDB.fallback_font, center + Vector2(-48, 25), definition.titulo,
			HORIZONTAL_ALIGNMENT_CENTER, 96, 12, Color.WHITE)

func draw_belt(cell: Vector2i) -> void:
	var center := grid.center(cell)
	var ports: Array = feudo.wood.ports(cell,feudo.worksites)
	draw_circle(center,10,Color("#543c28"))
	for neighbor in ports:
		var end := (center + grid.center(neighbor))*0.5
		var dir := center.direction_to(end)
		var side := dir.orthogonal()*6
		draw_line(center,end,Color("#483526"),18,true)
		draw_line(center,end,Color("#b08156"),13,true)
		for n in 4:
			var p := center.lerp(end,fmod(n*0.25+feudo.clock_time*0.5,1.0))
			draw_line(p-side,p+side,Color("#dfb87f"),2.5,true)
	if ports.is_empty():
		draw_texture_rect(occupied[cell].sprite,Rect2(center-Vector2(16,16),Vector2(32,32)),false)
		draw_arc(center,7,feudo.clock_time,feudo.clock_time+PI,12,Color.TAN,2,true)

func draw_machine(center: Vector2, id: String) -> void:
	var phase: float = feudo.clock_time * 4.0 + center.x
	var pos := center + Vector2(0,5)
	match id:
		"serra-longitudinal","refilamento":
			draw_circle(pos,5,Color.SILVER)
			for tooth in 6:
				var ray := Vector2.from_angle(phase+tooth*TAU/6)
				draw_line(pos+ray*3,pos+ray*7,Color.DARK_SLATE_GRAY,1.6)
		"posto-de-lenhadores":
			var tip := pos + Vector2.from_angle(-1.3+0.65*sin(phase))*12
			draw_line(pos,tip,Color.SADDLE_BROWN,2.5)
			draw_line(tip,tip+Vector2(4,2),Color.SILVER,3)

		"estufa":
			for puff in 3:
				var age := fmod(feudo.clock_time*0.6+puff/3.0,1.0)
				draw_circle(center+Vector2(sin(phase*0.3+age)*3,-15-age*13),2+age*2,Color(0.85,0.85,0.79,0.5*(1-age)))
		"tratamento":
			draw_arc(pos,3+fmod(phase,5),0.1,2.9,10,Color.PALE_TURQUOISE,1.5)

func badge(at: Vector2, caption: String, ink: Color) -> void:
	draw_rect(Rect2(at - Vector2(24,14), Vector2(48,19)), Color("#18271ff0"))
	draw_string(ThemeDB.fallback_font, at + Vector2(-24,0), caption, HORIZONTAL_ALIGNMENT_CENTER, 48, 14, ink)

func _gui_input(event: InputEvent) -> void:
	if event is not InputEventMouseButton or not event.pressed or event.button_index != MOUSE_BUTTON_LEFT:
		return
	var cell := grid.nearest(event.position)
	if cell.y<0 or cell.y>=layout.size() or cell.x<0 or cell.x>=layout[cell.y].length(): return
	selected=cell
	cell_selected.emit(cell,layout[cell.y][cell.x])
	queue_redraw()
	accept_event()
