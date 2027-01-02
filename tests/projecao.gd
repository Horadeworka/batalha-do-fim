extends SceneTree
const Combat=preload("../src/partida/combate.gd")

func _initialize():
	run.call_deferred()

func run():
	var host=Combat.new()
	var client=Combat.new()
	var model=host.model
	for team in 2:
		var counts=model.T.empty_counts()
		counts[1]=2
		model.sides[team].stock[1]=2
		var g=model.form(team,counts)
		model.sites[team].arena.leave(g.units)
		g.at=2
		g.dest=2
		var a=model.sites[2].arena
		a.enter(g.units)
		for j in 2:
			var u=g.units[j]
			a.place(u,Vector2i(10+team*4,8+j))
			u.delay=0
	client.display(host.snapshot(true))
	var v=client.view.visuals
	var site=client.model.sites[2]
	assert(site.forecast==model.sites[2].forecast)
	v.update(site,0.01)
	var a=model.sites[2].arena
	a.order([a.units[0]],a.units[2].location,a.units[2])
	a.tick(0.025)
	var data=host.snapshot(false)
	client.display(data)
	v.update(site,0.01)
	assert(v.shots.size()==4 and site.arena.units[0].target==site.arena.units[2])
	client.display(data)
	v.update(site,0.01)
	assert(v.shots.size()==4)
	var forecast: PackedByteArray = site.forecast.duplicate()
	model.sites[2].locked=0.05
	model.resolve(2,0.05)
	client.display(host.snapshot(false))
	assert(site.kind==forecast[0] and site.forecast.slice(0,2)==forecast.slice(1))
	client.present(false,true)
	assert(v.active.is_empty() and v.shots.is_empty() and not v.arena)
	v.update(site,0.01)
	assert(v.shots.is_empty())
	var u=site.arena.units[0]
	u.location+=Vector2(37.25,1.75)
	var pos=u.pos
	for i in 30: v.update(client.model.sites[3],0.016)
	assert(u.pos==pos)
	v.update(site,0.016)
	assert(u.pos==u.location)
	site.kind=7
	for i in 100:
		v.update(site,0.016)
		if v.ground.mesh: break
		await process_frame
	assert(v.ground.theme==7 and v.shots.is_empty())
	host.view.free()
	client.view.free()
	print("PROJEÇÃO OK")
	quit()
