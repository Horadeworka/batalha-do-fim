extends SceneTree

const Battle = preload("../src/partida/combate.gd")
const Game = Battle.Game
const Scrolls = Game.Scrolls
const SITE = 2

func _initialize() -> void:
	run.call_deferred()

func group_at(model: Game, team: int, cell: Vector2i) -> Dictionary:
	var counts: Array = Game.T.empty_counts()
	counts[Game.T.TROOPS.spearman]=1
	model.sides[team].receive(counts)
	var group: Dictionary = model.form(team,counts,SITE)
	group.pos=Game.POS[SITE]
	model.arrive(group)
	model.sites[SITE].arena.place(group.units[0],cell)
	return group

func test_freeze() -> void:
	var host := Battle.new()
	var receiver := Battle.new()
	var model := host.model
	var ally := group_at(model,0,Vector2i(10,9))
	var enemy := group_at(model,1,Vector2i(11,9))
	var unit = ally.units[0]
	var victim = enemy.units[0]
	var start: Vector2 = unit.location
	assert(model.scroll_stock==[[1,1,1],[1,1,1]])
	assert(not host.execute(0,{op="scroll",site=SITE,kind=Scrolls.Kind.FREEZE,point=Vector2(NAN,0)}))
	assert(host.execute(0,{op="scroll",site=SITE,kind=Scrolls.Kind.FREEZE,point=start}))
	assert(not host.execute(0,{op="scroll",site=SITE,kind=Scrolls.Kind.FREEZE,point=start}))
	assert(victim.frozen_until==3.0 and unit.frozen_until==3.0 and model.scroll_stock[1][0]==1)
	assert(not model.send(ally,3) and not model.dispatch(0,SITE,3,[unit.net_id]))
	assert(model.order(0,SITE,[unit.net_id],start+Vector2(-120,0),0))
	for step in 20: model.tick(0.05)
	assert(unit.location==start)
	receiver.display(host.snapshot(true))
	assert(receiver.model.scroll_stock[0][0]==0)
	assert(receiver.model.sites[SITE].arena.scrolls.active.size()==1)
	assert(receiver.units[unit.net_id].frozen_until==unit.frozen_until)
	for step in 45: model.tick(0.05)
	assert(unit.location.x<start.x)
	receiver.display(host.snapshot(false))
	assert(receiver.model.sites[SITE].arena.scrolls.active.is_empty())
	host.view.free()
	receiver.view.free()

func test_burn() -> void:
	var model := Game.new(true)
	var a := group_at(model,0,Vector2i(10,9))
	var unit = a.units[0]
	var site = model.sites[SITE]
	var ground: int = site.arena.terrain[unit.cell]
	site.locked=1.0
	assert(not model.cast_scroll(0,SITE,Scrolls.Kind.BURN,unit.location))
	assert(model.scroll_stock[0][1]==1)
	site.locked=0.0
	assert(model.cast_scroll(0,SITE,Scrolls.Kind.BURN,unit.location))
	for step in 100: model.tick(0.05)
	var loss: float = 4.0*Scrolls.BURN_RATE*(1.0-unit.stats.defense_at(ground)/100.0)
	assert(is_equal_approx(unit.hp,unit.max_health-loss))
	assert(site.arena.scrolls.active.is_empty())

func test_wind() -> void:
	var model := Game.new(true)
	var a := group_at(model,0,Vector2i(24,8))
	var b := group_at(model,1,Vector2i(26,8))
	var unit = a.units[0]
	var obstacle = b.units[0]
	var arena = model.sites[SITE].arena
	var before: Vector2 = unit.location
	var other: Vector2 = obstacle.location
	var center: Vector2 = arena.motion.center(Vector2i(22,8))
	assert(model.cast_scroll(0,SITE,Scrolls.Kind.WIND,center))
	assert(unit.location.x>before.x and obstacle.location==other)
	assert(unit.location.distance_to(other)>=arena.Motion.GAP-0.01)
	assert(arena.motion.valid(unit.location))

func run() -> void:
	test_freeze()
	test_burn()
	test_wind()
	print("PERGAMINHOS OK")
	quit()
