extends RefCounted
const T = preload("troops.gd")
const W = 27
const H = 18
const Grid = preload("movimento/grade.gd")
var grid := Grid.new(Vector2(54,99),25.0)
var terrain = grid.cells
var occupied = grid.occupied
# Histórico curto de golpes autoritativos para projeções a cada 100 ms.
var events = []
var battle_time=0.0
var serial=0
var units = []
var gate_team = -1
var towers = []
var wall_damage:=0.0
const RANGE_TOWER = 10
const TOWER_DAMAGE = 12
const RELOAD = 1.5

func _init(owner=-1):
	gate_team=owner
	if owner>=0:
		for y in [5,12]:
			towers.append({cell=Vector2i(0 if owner==0 else W-1,y),cooldown=0.0})
	for x in W:
		for y in H:
			var p = Vector2i(x,y)
			if owner>=0 and depth(p)==0: continue
			terrain[p] = terrain.get(p-Vector2i.RIGHT,0) if randf()<0.35 else randi_range(0,3)

func depth(p):
	return p.x if gate_team==0 else W-1-p.x

func record(source,origin,victim,heal):
	serial+=1
	events.append([serial,battle_time,source,victim.net_id,origin,victim.cell,heal])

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
			victim.hp-=TOWER_DAMAGE*(1.0-T.DEF[victim.kind][terrain[victim.cell]]/100.0)
			record(0,tower.cell,victim,false)

# A muralha ocupa a coluna não transitável. O alvo zero é reservado ao castelo.
func siege(u):
	var reach=T.REACH[u.kind]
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
	u.delay=1.25 if u.kind==4 else 0.95
	# Conserva a taxa média anterior de dois PV por segundo de combate.
	wall_damage+=2.0*u.delay
	serial+=1
	events.append([serial,battle_time,u.net_id,0,u.cell,wall,false])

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
		if heal and v.hp>=T.HP[v.kind]: continue
		var d = Grid.distance(u.cell,v.cell)
		if d<score:
			score = d
			best = v
	return best

static func step_seconds(kind: int) -> float:
	return 0.24 if T.mounted(kind) else 0.43

func animate(delta: float):
	for u:T.Unit in units:
		# Absorve atrasos de rede sem saltar para a nova posição.
		var gap := u.pos.distance_to(grid.center(u.cell))
		if gap==0.0:
			u.marching=false
			continue
		var speed := grid.height/step_seconds(u.kind)
		grid.glide(u,delta*speed*maxf(1.0,gap/grid.height))

func tick(dt,contested=true):
	wall_damage=0.0
	battle_time+=dt
	while events and battle_time-events[0][1]>0.12: events.pop_front()
	fire_towers(dt)
	for u in units:
		u.delay-=dt
		if u.hp<=0 or u.delay>0: continue
		u.delay = step_seconds(u.kind)
		if u.goal!=null:
			if u.cell!=u.goal and not occupied.has(u.goal):
				if not grid.step(u,u.goal): u.goal=null
				continue
			u.goal=null
		if u.target and u.target not in units: u.target=null
		if not contested and gate_team>=0 and u.team!=gate_team:
			var ally=nearest(u,true) if u.kind==5 else null
			if not ally or Grid.distance(u.cell,ally.cell)>T.REACH[u.kind]:
				siege(u)
				continue
		if not contested and u.kind!=5: continue
		var v = u.target
		if not v and u.kind==5: v=nearest(u,true)
		if not v and contested: v=nearest(u,false)
		if not v: continue
		if Grid.distance(u.cell,v.cell)>T.REACH[u.kind]:
			grid.step(u,v.cell,T.REACH[u.kind])
			continue
		u.delay = 1.25 if u.kind==4 else 0.95
		var power = T.POWER[u.kind]*u.boost
		if u.team==v.team:
			v.hp=min(T.HP[v.kind],v.hp+power)
		else:
			if u.kind==2 and T.mounted(v.kind): power*=1.8
			if u.kind==5: power*=0.65
			v.hp-=power*(1.0-T.DEF[v.kind][terrain[v.cell]]/100.0)
		record(u.net_id,u.cell,v,u.team==v.team)
	for u in units.duplicate():
		if u.hp<=0: leave([u])

