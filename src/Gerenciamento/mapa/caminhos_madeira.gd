extends RefCounted

const Grid = preload("res://src/movimento/grade.gd")
const ROWS = preload("res://src/Gerenciamento/mapa/terrenos_coleta.gd").LAYOUTS["Madeira"]
var graph := AStar2D.new()
var building_count := -1

func id(cell: Vector2i) -> int:
	return cell.y * ROWS[0].length() + cell.x

func rebuild(grid: Grid, sites: Dictionary) -> void:
	graph.clear()
	for y in ROWS.size():
		for x in ROWS[y].length():
			var cell := Vector2i(x, y)
			var cost := 1.0 if ROWS[y][x] == "R" else 1.25
			if ROWS[y][x] == "F": cost = 1.8
			if sites.has(cell): cost = 5.0
			graph.add_point(id(cell), grid.center(cell), cost)
			for neighbor in Grid.neighbors(cell):
				if neighbor.x < 0 or neighbor.x >= ROWS[y].length() or neighbor.y < 0: continue
				if graph.has_point(id(neighbor)): graph.connect_points(id(cell), id(neighbor))
	building_count = sites.size()

func travel(worker: Dictionary, grid: Grid, sites: Dictionary, start: Vector2i, target: Vector2i, seconds: float, speed: float) -> float:
	if building_count != sites.size(): rebuild(grid, sites)
	var pos: Vector2 = worker.get("wood_pos", grid.center(start))
	var path: PackedVector2Array = worker.get("wood_path", PackedVector2Array())
	if worker.get("wood_target") != target or worker.get("wood_layout") != building_count or not worker.has("wood_path"):
		# Finish the current edge before turning onto another hex.
		var first := grid.nearest(pos if path.is_empty() else path[0])
		path = graph.get_point_path(id(first), id(target))
		worker.wood_target = target
		worker.wood_layout = building_count
	var budget := seconds * speed
	while not path.is_empty():
		var distance := pos.distance_to(path[0])
		pos = pos.move_toward(path[0], budget)
		if budget < distance:
			budget = 0
			break
		budget -= distance
		path.remove_at(0)
	worker.wood_path = path
	worker.wood_pos = pos
	return budget / speed
