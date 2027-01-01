extends SceneTree

const Grid=preload("../src/movimento/grade.gd")
const Estate=preload("../src/partida/feudo.gd")
const Battle=preload("../src/partida/combate.gd")

func _initialize():
	run.call_deferred()

func run():
	var grid=Grid.new(Vector2(40,50),24)
	for x in 6:
		for y in 6:
			var cell=Vector2i(x,y)
			grid.cells[cell]=true
			assert(grid.nearest(grid.center(cell))==cell)
			for q in Grid.neighbors(cell):
				assert(Grid.distance(cell,q)==1 and cell in Grid.neighbors(q))
				assert(is_equal_approx(grid.center(cell).distance_to(grid.center(q)),grid.height))
	var soldier={cell=null,pos=Vector2.ZERO,marching=false}
	grid.place(soldier,Vector2i(0,2))
	grid.cells.erase(Vector2i(1,2))
	var goal=Vector2i(4,2)
	for i in 10:
		var old=soldier.cell
		assert(grid.step(soldier,goal))
		assert(Grid.distance(old,soldier.cell)==1 and grid.is_free(old))
		assert(soldier.cell!=Vector2i(1,2))
		if soldier.cell==goal: break
	assert(soldier.cell==goal)
	for p in Grid.neighbors(goal): grid.cells.erase(p)
	assert(not grid.step(soldier,Vector2i.ZERO))
	print("GRADE OK")

	var estate=Estate.new()
	estate.mount(root)
	var f=estate.view
	var u=f.units[3]
	var start: Vector2=u.pos
	f.selected.assign([3])
	f.command(Vector2(755,380))
	f.advance(0.05)
	assert(u.marching and u.pos!=start and u.pos!=f.grid.center(u.cell))
	var data=bytes_to_var(var_to_bytes(estate.save()))
	var before: Vector2=u.pos
	estate.restore(data)
	u=f.units[3]
	assert(u.pos==before and f.grid.occupied[u.cell]==u)
	f.selected.assign([3])
	f.command(Vector2(85,380))
	assert(u.goal.x<before.x)
	for i in 800:
		var prior: Vector2=u.pos
		f.advance(0.016)
		assert(u.pos.distance_to(prior)<=u.definition.movement_speed(f.grid.height)*0.016+0.001)
		if u.pos==u.goal: break
	assert(u.pos==u.goal and u.pos==f.grid.center(u.cell) and u.facing_left)
	f.selected.assign([0,1,2,3])
	f.command(Vector2(625,400))
	for i in 120: f.advance(0.1)
	var taken={}
	for unit in f.units:
		assert(unit.pos==unit.goal and not taken.has(unit.cell))
		taken[unit.cell]=true
	f.assign_idle(0,3)
	var stock=f.stock[1]
	for i in 130: f.advance(0.1)
	assert(f.stock[1]>stock and f.grid.occupied.size()==1)
	var panel = f.hud.gathering
	panel.source_id = 0
	panel.refresh()
	for index in 3:
		panel.select_worker(index)
		panel.change_role(0)
	var previous_stock: int = f.stock[1]
	assert(f.worksites.sites(0).is_empty())
	for tick in 150: f.advance(0.1)
	assert(f.stock[1] > previous_stock)
	var wood_state = estate.save()
	estate.restore(wood_state)
	assert(f.wood.delivered == wood_state.wood_buffers[1] and f.worksites.sites(0).is_empty())
	f.release_worker(0,f.units[0].id)
	assert(f.grid.occupied.size()==2)
	var pair_state = estate.save()
	var pair_start: int = f.stock[1]
	var pair_actions := {}
	for tick in 600:
		f.advance(0.1)
		pair_actions[f.units[2].wood_activity] = true
	var manual_output: int = f.stock[1] - pair_start
	assert(manual_output > 0 and pair_actions.has("Levando toras") and pair_actions.has("Serrando"))
	estate.restore(pair_state)
	var configs = f.worksites.options(0)
	f.worksites.place(0, Vector2i(3,2), configs[f.wood.POST])
	f.worksites.place(0, Vector2i(7,2), configs[f.wood.MILL])
	for tick in 600: f.advance(0.1)
	var base_output: int = f.stock[1] - pair_start
	assert(base_output > manual_output)
	estate.restore(pair_state)
	for entry in [[Vector2i(3,2), f.wood.POST], [Vector2i(7,2), f.wood.MILL],
			[Vector2i(4,2), f.wood.NURSERY], [Vector2i(7,3), f.wood.CARPENTRY],
			[Vector2i(3,3), f.wood.DEPOT]]:
		f.worksites.place(0, entry[0], configs[entry[1]])
	assert(not f.wood.supports(f.worksites, 0, f.wood.NURSERY, Vector2i(12,8)))
	for tick in 600:
		f.advance(0.1)
		var trail: PackedVector2Array = f.units[2].wood_path
		for step in range(1, trail.size()):
			assert(Grid.distance(f.wood.grid.nearest(trail[step-1]), f.wood.grid.nearest(trail[step])) == 1)
	assert(f.stock[1] - pair_start > base_output)
	panel.terrain_map.selected = Vector2i(4,2)
	panel.show_tile(Vector2i(4,2), "G")
	assert(panel.wood_ledger.visible and "Alcança: corte" in panel.placement_info.text)
	f.dispatch()
	for i in 110: f.advance(0.1)
	assert(f.dispatched==1 and f.grid.occupied.size()==1)
	f.release_worker(0, f.units[1].id)
	f.wood.piles.clear()
	f.wood.bins.clear()
	var solo_start: int = f.stock[1]
	var activities := {}
	for tick in 180:
		f.advance(0.1)
		activities[f.units[2].wood_activity] = true
	assert(f.stock[1] > solo_start)
	for activity in ["Cortando", "Levando toras", "Serrando"]:
		assert(activities.has(activity))
	var houses_before: int = f.houses.size()
	var wood_before: float = f.stock[1]
	f.simulation_only = true
	f.build_house(f.Settings.EXIT_ZONE.get_center())
	assert(f.houses.size() == houses_before and f.stock[1] == wood_before)
	var eastern_plot: Vector2 = f.grid.center(f.grid.nearest(Vector2(812, 520)))
	f.build_house(eastern_plot)
	assert(f.houses.size() == houses_before + 1 and eastern_plot in f.houses)
	assert(f.stock[1] == wood_before - f.Settings.HOUSE[1])
	f.free()
	print("FEUDO OK")

	var host=Battle.new()
	var client=Battle.new()
	host.mount(root,0,false,func(_action): pass)
	client.mount(root,0,true,func(_action): pass)
	host.reinforce(0,"spearman",1)
	var counts=host.Game.T.empty_counts()
	counts[host.TROOPS.spearman]=1
	assert(host.execute(0,{op="form",counts=counts}))
	client.display(host.snapshot(true))
	var arena=host.model.sites[0].arena
	var remote=client.model.sites[0].arena
	var a=arena.units[0]
	var b=remote.units[0]
	var origin: Vector2=a.pos
	a.delay=0
	for destination in [Vector2(675.25,origin.y),Vector2(901.75,198.25),Vector2(181.125,752.625)]:
		var segment_origin=a.location
		var direction=(destination-segment_origin).normalized()
		arena.order([a],destination)
		for i in 600:
			var last_location=a.location
			arena.tick(0.025,false)
			client.display(host.snapshot(false))
			assert(a.location==b.location and a.pos==b.pos)
			assert(absf((a.location-segment_origin).cross(direction))<0.02)
			assert(a.location.distance_to(last_location)<=a.definition.movement_speed(arena.Motion.SCALE)*0.025+0.001)
			for j in 3:
				arena.animate(0.025/3)
				remote.animate(0.025/3)
				assert(a.pos==b.pos)
			if a.goal==null: break
		assert(a.location.distance_to(destination)<0.01 and a.pos.distance_to(destination)<0.01)
		assert(client.view.under_cursor(remote,b.pos)==b)
	host.view.free()
	client.view.free()
	print("MOVIMENTO OK")
	quit()
