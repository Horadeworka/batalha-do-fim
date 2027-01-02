extends RefCounted
static var Balance = preload("res://src/balanceamento/catalogo.tres").cerco
const T = preload("res://src/Combate/modelo/troops.gd")
const W = 27
const H = 18
const Motion = preload("movimento.gd")
const Scrolls = preload("pergaminhos.gd")
var motion := Motion.new()
var scrolls := Scrolls.new()
var terrain = {}
var occupied = {}
# Histórico curto de golpes autoritativos para projeções a cada 100 ms.
enum Event { SERIAL, TIME, SOURCE, TARGET, ORIGIN, DESTINATION, HEAL }
var events = []
var battle_time=0.0
var serial=0
var units = []
var tracking = {}
var gate_team = -1
var towers = []
var tower_damage_factor := 1.0
var wall_damage:=0.0
static var RANGE_TOWER = Balance.RANGE_TOWER
static var TOWER_DAMAGE = Balance.TOWER_DAMAGE
static var RELOAD = Balance.RELOAD

func _init(owner=-1):
	gate_team=owner
	motion.configure(owner)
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

func record(source: int, origin: Vector2, target: int, destination: Vector2, heal: bool):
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
		var best=(RANGE_TOWER+0.5)*Motion.SCALE
		for u in units:
			if u.team==gate_team or u.hp<=0: continue
			var d=motion.center(tower.cell).distance_to(u.location)
			if d<best:
				best=d
				victim=u
		if victim:
			tower.cooldown=RELOAD
			victim.receive_damage(TOWER_DAMAGE*tower_damage_factor, terrain[victim.cell])
			record(0, motion.center(tower.cell), victim.net_id, victim.location, false)

# A muralha ocupa a coluna não transitável. O alvo zero é reservado ao castelo.
func siege(u,dt,lawful_bonus: float):
	var wall=Vector2(motion.center(towers[0].cell).x,u.location.y)
	var reach=u.stats.reach*Motion.SPACING.x
	if absf(wall.x-u.location.x)>reach+0.01:
		motion.advance(u,wall,dt,reach)
		return
	if u.reload_left>0: return
	u.reload_left=u.stats.attack_delay
	wall_damage+=Balance.WALL_DAMAGE*u.reload_left*u.attack_factor*u.stats.day_damage_multiplier(lawful_bonus)
	record(u.net_id,u.location,0,wall,false)

func place(u,p):
	motion.forget(u)
	if u.cell!=null: occupied.erase(u.cell)
	u.cell=p
	u.location=motion.center(p)
	u.pos=u.location
	occupied[p]=u

func enter(group):
	for u in group:
		for i in W*H:
			var x = floori(float(i)/H)
			var p = Vector2i(x if u.team==0 else W-1-x,(i+H/2)%H)
			if terrain.has(p) and not occupied.has(p) and can_spawn(motion.center(p)):
				place(u,p)
				u.facing_left=u.team==1
				units.append(u)
				break

func can_spawn(point: Vector2) -> bool:
	for unit in units:
		if unit.hp>0 and unit.location.distance_squared_to(point)<Motion.GAP*Motion.GAP:
			return false
	return true

func leave(group):
	tracking.clear()
	for other in units:
		if other.target and other.target in group: other.target=null
	for u in group:
		motion.forget(u)
		occupied.erase(u.cell)
		u.cell=null
		u.marching=false
		units.erase(u)
		u.goal = null
		u.target = null

func order(selection: Array,p: Vector2,enemy=null):
	if selection.is_empty(): return
	if not motion.valid(p): return
	if enemy and enemy.team==selection.front().team: enemy=null
	var goals={} if enemy else motion.formation(selection,p)
	for u in selection:
		if u not in units: continue
		motion.forget(u)
		tracking.erase(u)
		u.delay=0.0
		u.target=enemy
		u.goal=null if enemy else goals[u]

func nearest(u:T.Unit,heal:bool):
	var best = null
	var score = INF
	for v:T.Unit in units:
		if (v.team==u.team)!=heal or v==u or v.hp<=0: continue
		if heal and v.hp>=v.max_health: continue
		var d = u.location.distance_squared_to(v.location)
		if d<score:
			score = d
			best = v
	return best

# Refaz a busca automática em intervalos curtos. Ordens explícitas têm prioridade.
func automatic_target(u:T.Unit,contested:bool):
	var cached=tracking.get(u)
	if cached and cached.until>battle_time and cached.contested==contested:
		var other=cached.unit
		if other and other.hp>0 and (other.team!=u.team or other.hp<other.max_health):
			return other
		if not other and not contested: return null
	var v=nearest(u,true) if u.stats.can_heal else null
	if not v and contested: v=nearest(u,false)
	tracking[u]={unit=v,until=battle_time+0.14+0.012*(u.net_id%7),contested=contested}
	return v

func animate(delta: float):
	for u in units: motion.interpolate(u,delta)

func tick(dt,contested=true,combat_enabled=true,lawful_bonus:=0.0):
	wall_damage=0.0
	battle_time+=dt
	while events and battle_time-events[0][Event.TIME]>0.12: events.pop_front()
	if combat_enabled: fire_towers(dt)
	motion.begin_step(units,dt)
	for u in units:
		if u.hp<=0: continue
		u.reload_left=maxf(0,u.reload_left-dt)
		u.delay-=dt
		if u.delay>0 or u.frozen_until>scrolls.now: continue
		if u.goal!=null:
			if motion.advance(u,u.goal,dt): u.goal=null
			continue
		if not combat_enabled: continue
		if u.target and (u.target.hp<=0 or u.target not in units): u.target=null
		var v=u.target
		var reach=u.stats.reach*Motion.SCALE
		if not v and (contested or u.stats.can_heal): v=automatic_target(u,contested)
		if not contested and gate_team>=0 and u.team!=gate_team:
			if not v or u.location.distance_to(v.location)>reach:
				siege(u,dt,lawful_bonus)
				continue
		if not v: continue
		if u.location.distance_to(v.location)>reach+0.01:
			motion.advance(u,v.location,dt,reach)
			continue
		if u.reload_left>0: continue
		u.reload_left=u.stats.attack_delay
		u.apply_attack(v,terrain[motion.sample(v.location)],lawful_bonus)
		record(u.net_id,u.location,v.net_id,v.location,u.team==v.team)
	for u in units.duplicate():
		if u.hp<=0: leave([u])
	refresh_occupied()

func refresh_occupied() -> void:
	occupied.clear()
	for u in units:
		u.cell=motion.sample(u.location)
		occupied[u.cell]=u
