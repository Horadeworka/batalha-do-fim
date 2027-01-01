extends RefCounted
static var Balance = preload("res://src/balanceamento/catalogo.tres").cerco
const T = preload("res://src/Combate/modelo/troops.gd")
const W = 27
const H = 18
const Grid = preload("res://src/movimento/grade.gd")
var grid := Grid.new(Vector2(54,99),25.0)
var terrain = grid.cells
var occupied = grid.occupied
# Histórico curto de golpes autoritativos para projeções a cada 100 ms.
enum Event { SERIAL, TIME, SOURCE, TARGET, ORIGIN, DESTINATION, HEAL }
var events = []
var battle_time=0.0
var serial=0
var units = []
var gate_team = -1
var towers = []
var wall_damage:=0.0
static var RANGE_TOWER = Balance.RANGE_TOWER
static var TOWER_DAMAGE = Balance.TOWER_DAMAGE
static var RELOAD = Balance.RELOAD

func _init(owner=-1):
	gate_team=owner
	if owner>=0:
		for y in [5,12]:
			towers.append({cell=Vector2i(0 if owner==0 else W-1,y),cooldown=0.0})
	for x in W:
		for y in H:
			var p = Vector2i(x,y)
			if owner>=0 and depth(p)==0: continue
			terrain[p] = terrain.get(p-Vector2i.RIGHT,0) if randf()<0.35 else randi_range(0, T.CATALOG.terrains.size() - 1)

func depth(p):
	return p.x if gate_team==0 else W-1-p.x

func record(source: int, origin: Vector2i, target: int, destination: Vector2i, heal: bool):
	serial += 1
	var event := []
	event.resize(Event.size())
	event[Event.SERIAL] = serial
	event[Event.TIME] = battle_time
	event[Event.SOURCE] = source
	event[Event.TARGET] = target
	event[Event.ORIGIN] = origin
	event[Event.DESTINATION] = destination
	event[Event.HEAL] = heal
	events.append(event)

func fire_towers(dt):
	for tower in towers:
		tower.cooldown-=dt
		if tower.cooldown>0: continue
		var victim=null
		var best=RANGE_TOWER+1
		for u in units:
			if u.team==gate_team or u.hp<=0: continue
			var d=Grid.distance(tower.cell,u.cell)
			if d<best:
				best=d
				victim=u
		if victim:
			tower.cooldown=RELOAD
			victim.receive_damage(TOWER_DAMAGE, terrain[victim.cell])
			record(0, tower.cell, victim.net_id, victim.cell, false)

# A muralha ocupa a coluna não transitável. O alvo zero é reservado ao castelo.
func siege(u):
	var reach=u.stats.reach
	var wall=Vector2i(towers[0].cell.x,u.cell.y)
	if depth(u.cell)>reach:
		var next=u.cell+Vector2i.LEFT if gate_team==0 else u.cell+Vector2i.RIGHT
		if grid.is_free(next):
			place(u,next)
			return
		# Encontra uma abertura em outra fileira sem atravessar a linha de frente.
		var best=INF
		var dest=null
		for row in H:
			var p=Vector2i(reach if gate_team==0 else W-1-reach,row)
			if not grid.is_free(p): continue
			var distance=Grid.distance(p,u.cell)
			if distance<best:
				best=distance
				dest=p
		if dest!=null: grid.step(u,dest)
		return
	u.delay=u.stats.attack_delay
	# Conserva a taxa média anterior de dois PV por segundo de combate.
	wall_damage+=Balance.WALL_DAMAGE*u.delay
	record(u.net_id, u.cell, 0, wall, false)

func place(u,p):
	grid.place(u,p)

func enter(group):
	for u in group:
		for i in W*H:
			var x = floori(float(i)/H)
			var p = Vector2i(x if u.team==0 else W-1-x,(i+H/2)%H)
			if terrain.has(p) and not occupied.has(p):
				place(u,p)
				u.facing_left=u.team==1
				units.append(u)
				break

func leave(group):
	for other in units:
		if other.target and other.target in group: other.target=null
	for u in group:
		grid.release(u)
		units.erase(u)
		u.goal = null
		u.target = null

func order(selection,p):
	if not terrain.has(p): return
	var enemy = occupied.get(p)
	var free = grid.destinations(p,selection)
	for u in selection:
		if u not in units: continue
		u.target = enemy if enemy and enemy.team!=u.team else null
		u.goal = null if u.target else free.pop_front()

func nearest(u,heal):
	var best = null
	var score = INF
	for v in units:
		if (v.team==u.team)!=heal or v==u or v.hp<=0: continue
		if heal and v.hp>=v.definition.health: continue
		var d = Grid.distance(u.cell,v.cell)
		if d<score:
			score = d
			best = v
	return best

func animate(delta: float):
	for u:T.Unit in units:
		# Absorve atrasos de rede sem saltar para a nova posição.
		var gap := u.pos.distance_to(grid.center(u.cell))
		if gap==0.0:
			u.marching=false
			continue
		var speed: float = u.definition.movement_speed(grid.height)
		grid.glide(u,delta*speed*maxf(1.0,gap/grid.height))

func tick(dt,contested=true):
	wall_damage=0.0
	battle_time+=dt
	while events and battle_time-events[0][Event.TIME]>0.12: events.pop_front()
	fire_towers(dt)
	for u in units:
		u.delay-=dt
		if u.hp<=0 or u.delay>0: continue
		u.delay = u.definition.step_seconds
		if u.goal!=null:
			if u.cell!=u.goal and not occupied.has(u.goal):
				if not grid.step(u,u.goal): u.goal=null
				continue
			u.goal=null
		if u.target and u.target not in units: u.target=null
		if not contested and gate_team>=0 and u.team!=gate_team:
			var ally=nearest(u,true) if u.stats.can_heal else null
			if not ally or Grid.distance(u.cell,ally.cell)>u.stats.reach:
				siege(u)
				continue
		if not contested and not u.stats.can_heal: continue
		var v = u.target
		if not v and u.stats.can_heal: v=nearest(u,true)
		if not v and contested: v=nearest(u,false)
		if not v: continue
		if Grid.distance(u.cell,v.cell)>u.stats.reach:
			grid.step(u,v.cell,u.stats.reach)
			continue
		u.delay = u.stats.attack_delay
		u.apply_attack(v, terrain[v.cell])
		record(u.net_id, u.cell, v.net_id, v.cell, u.team == v.team)
	for u in units.duplicate():
		if u.hp<=0: leave([u])
