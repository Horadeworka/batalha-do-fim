extends SceneTree
const Game=preload("res://src/Combate/modelo/match.gd")
var view

func _initialize():
	run.call_deferred()

func capture(title):
	if DisplayServer.get_name()=="headless": return
	view.queue_redraw()
	await RenderingServer.frame_post_draw
	root.get_texture().get_image().save_png("res://.godot/"+title+".png")

func run():
	seed(723)
	for owner in 2:
		for k in Game.T.COUNT:
			var a=Game.Arena.new(owner)
			var u=Game.T.create(k,1-owner)
			u.net_id=123
			a.enter([u])
			u.delay=0
			a.tick(0.025,false)
			assert(a.wall_damage==0)
			a.place(u,Vector2i(1 if owner==0 else 25,8))
			u.delay=0
			a.tick(0.025,true)
			assert(a.wall_damage==0)
			u.delay=0
			a.tick(0.025,false)
			assert(a.wall_damage>0 and a.events.back()[Game.Arena.Event.TARGET]==0)
			a.tick(0.025,false)
			assert(a.wall_damage==0)
	view=load("res://src/Combate/combate.tscn").instantiate()
	root.add_child(view)
	view.start()
	view.set_process(false)
	await capture("reino")
	var game=view.game
	var counts=[6,5,4,2,4,1,2,3,3,2]
	game.sides[0].receive(counts)
	var group=game.form(0,counts)
	assert(game.send(group,1))
	group.pos=Game.POS[1]
	game.tick(0.05)
	# A captura também mostra a rota de uma coluna inimiga em marcha.
	game.sides[1].receive(counts)
	assert(game.form(1,counts,Game.Place.FORTRESS))
	view.watch(1)
	view.toggle(group)
	var arena=game.sites[1].arena
	for i in arena.units.size():
		var u=arena.units[i]
		var d=u.stats.reach
		var cell=Vector2i(26-d,i%18)
		while arena.occupied.has(cell): cell.y=(cell.y+1)%18
		arena.place(u,cell)
		u.delay=0.12+(i%8)*0.055
	var saw_strike=false
	for i in 100:
		view._process(1.0/60)
		if view.visuals.strikes: saw_strike=true
		if i==68: await capture("cerco")
		await process_frame
	assert(saw_strike and game.health[1]<1000 and game.health[0]==1000)
	view.close()
	view._process(0.016)
	assert(view.visuals.strikes.is_empty())
	await capture("invasao")
	print("CERCO OK")
	quit()
