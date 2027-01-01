extends SceneTree
const T=preload("res://src/Combate/modelo/troops.gd")
var view
var actions={}
var states={}

func _initialize():
	run.call_deferred()

func populate(a,count):
	for team in 2:
		for i in count:
			var k=i%10
			var u=T.create(k,team)
			u.net_id=u.get_instance_id()
			u.delay=0.4+fmod(i*0.23,1.5)
			u.facing_left=team==1
			if k==0: u.hp=35
			var x=int(i/16)+(2 if k in [1,4,5] and count<50 else 0)
			var p=Vector2i(12-x if team==0 else 14+x,1+i%16)
			while a.occupied.has(p): p.x+=1 if team else -1
			a.units.append(u)
			a.place(u,p)

func capture(name):
	if DisplayServer.get_name()=="headless": return
	await RenderingServer.frame_post_draw
	root.get_texture().get_image().save_png("res://.godot/"+name+".png")

func run():
	seed(421)
	view=load("res://src/Combate/combate.tscn").instantiate()
	root.add_child(view)
	view.start()
	for rect in view.Kingdom.WALLS+view.Kingdom.CASTLES:
		assert(Rect2(Vector2.ZERO,view.Kingdom.FORTS.get_size()).encloses(rect))
	assert(view.Kingdom.SITES.get_size()==Vector2(1536,1024))
	view.set_process(false)
	var v=view.visuals
	for id in [2,5,6,0,4,3,7]: populate(view.game.sites[id].arena,32)
	view.field=2
	var a=view.game.sites[2].arena
	view.selection=a.units.slice(0,6)
	for i in 360:
		if i==60: set_meta("small",Time.get_ticks_usec())
		if i==130: print("64 frame ms ",(Time.get_ticks_usec()-get_meta("small"))/70000.0)
		if i%3==0: a.tick(0.025)
		v.update(view.game.sites[2],1.0/60)
		for s in v.active:
			states[s.state]=true
			if s.attack>=0: actions[s.unit.kind]=true
		view.queue_redraw()
		if i==132: await capture("mina")
		if i==221: await capture("golpes")
		await process_frame
	assert(actions.size()==10 and states.size()==9)
	print("classes ",actions," estados ",states," texturas ",v.textures.size())
	for id in [5,6,0,4,3,7]:
		view.field=id
		for i in 8:
			v.update(view.game.sites[id],0.016)
			view.queue_redraw()
			await process_frame
		assert(v.ground.theme==id and v.ground.mesh)
		if id>=2:
			assert(not view.mini_map.AREA.intersects(v.ground.landmark))
		await capture("tema"+str(id))
	var big=view.game.sites[1]
	populate(big.arena,160)
	view.field=1
	var sim=0
	var anim=0
	for i in 240:
		var start=Time.get_ticks_usec()
		if i%3==0: big.arena.tick(0.025)
		if i>=60: sim+=Time.get_ticks_usec()-start
		start=Time.get_ticks_usec()
		if i==60: set_meta("start",Time.get_ticks_usec())
		v.update(big,1.0/60)
		if i>=60: anim+=Time.get_ticks_usec()-start
		view.queue_redraw()
		await process_frame
	print("sim ms ",sim/180000.0," anim ms ",anim/180000.0)
	print("320 frame ms ",(Time.get_ticks_usec()-get_meta("start"))/180000.0," fps ",Engine.get_frames_per_second()," objetos ",Performance.get_monitor(Performance.OBJECT_COUNT)," memoria ",OS.get_static_memory_usage()," textura ",Performance.get_monitor(Performance.RENDER_TEXTURE_MEM_USED))
	await capture("massa")
	for i in 80:
		view.field=i%8
		view._process(0.016)
		await process_frame
		if i%8==7: print("ciclo ",i," memoria ",OS.get_static_memory_usage()," objetos ",Performance.get_monitor(Performance.OBJECT_COUNT))
	view.field=-1
	view._process(0.016)
	assert(v.arena==null and v.active.is_empty() and v.shots.is_empty())
	view.field=2
	view._process(0.016)
	assert(v.shots.is_empty())
	view.hide()
	view._process(0.016)
	assert(v.arena==null)
	print("VISUAL OK")
	quit()
