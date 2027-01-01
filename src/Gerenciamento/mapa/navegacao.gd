extends "res://src/movimento/grade.gd"

const Settings = preload("res://src/Gerenciamento/configuracao.gd")

func _init():
	super(Vector2(56,138),24.0)

func rebuild(houses: Array, units: Array):
	cells.clear()
	occupied.clear()
	for x in 29:
		for y in 11:
			var p := Vector2i(x,y)
			if center(p).distance_to(Settings.KEEP)>44:
				cells[p]=true
	for pos in Settings.BUILDINGS.values()+houses:
		cells.erase(nearest(pos))
	for source in Settings.SOURCES:
		cells.erase(nearest(source.pos))
	for unit in units:
		if unit.cell!=null: occupied[unit.cell]=unit

func spawn(unit: Dictionary, pos: Vector2):
	var cell=closest_free(pos)
	if cell==null: return false
	place(unit,cell)
	unit.goal=unit.pos
	return true

func assign_source(unit: Dictionary, source_id: int):
	var target=closest_free(Settings.SOURCES[source_id].pos)
	if target==null: return
	unit.source=source_id
	unit.goal=center(target)

func send_out(unit: Dictionary):
	unit.departing=true
	unit.goal=center(nearest(Settings.EXIT_ZONE.get_center()))

func walk(unit: Dictionary, pixels: float):
	unit.marching=false
	if unit.cell==null: return
	while pixels>0.0001 and unit.pos!=unit.goal:
		if unit.pos==center(unit.cell):
			var dest := nearest(unit.goal)
			if not step(unit,dest):
				# Uma unidade de passagem pode liberar a casa no próximo quadro.
				if occupied.has(dest) and occupied[dest].goal!=center(dest): return
				var alternative=closest_free(unit.goal)
				if alternative==null or alternative==dest: return
				if unit.get("departing",false) and not Settings.EXIT_ZONE.has_point(center(alternative)): return
				unit.goal=center(alternative)
				continue
		pixels=glide(unit,pixels)
	if unit.pos==unit.goal and unit.source>=0:
		release(unit)
