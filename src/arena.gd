extends RefCounted
const T = preload("troops.gd")
const W = 27
const H = 18
var terrain = {}
var occupied = {}
var effects = []
var units = []
var gate_team = -1
var towers = []
const FRONT = 5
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

func fire_towers(dt):
	for tower in towers:
		tower.cooldown-=dt
		if tower.cooldown>0: continue
		var victim=null
		var best=RANGE_TOWER+1
		for u in units:
			if u.team==gate_team or u.hp<=0: continue
			var d=distance(tower.cell,u.cell)
			if d<best:
				best=d
				victim=u
		if victim:
			tower.cooldown=RELOAD
			victim.hp-=TOWER_DAMAGE*(1.0-T.DEF[victim.kind][terrain[victim.cell]]/100.0)
			victim.hit=0.16
			effects.append({a=tower.cell,b=victim.cell,life=0.22,heal=false})

func siege_damage(dt):
	var damage=0.0
	for u in units:
		if u.team!=gate_team and depth(u.cell)<=FRONT:
			damage+=dt*2
	return damage

static func cube(p):
	var z = p.y - floori(p.x*0.5)
	return Vector3i(p.x,-p.x-z,z)

static func distance(a,b):
	var d = (cube(a)-cube(b)).abs()
	return max(d.x,d.y,d.z)

func neighbors(p):
	var dy = 1 if p.x%2 else -1
	var result = []
	for step in [Vector2i.UP,Vector2i.DOWN,Vector2i.LEFT,Vector2i.RIGHT,Vector2i(-1,dy),Vector2i(1,dy)]:
		var q = p+step
		if terrain.has(q) and not occupied.has(q):
			result.append(q)
	return result

func place(u,p):
	if u.cell != null:
		occupied.erase(u.cell)
	u.cell = p
	occupied[p] = u

func enter(group):
	for u in group:
		for i in W*H:
			var x = floori(float(i)/H)
			var p = Vector2i(x if u.team==0 else W-1-x,(i+H/2)%H)
			if terrain.has(p) and not occupied.has(p):
				place(u,p)
				units.append(u)
				break

func leave(group):
	for other in units:
		if other.target and other.target in group: other.target=null
	for u in group:
		occupied.erase(u.cell)
		units.erase(u)
		u.cell = null
		u.goal = null
		u.target = null

func order(selection,p):
	if not terrain.has(p): return
	var enemy = occupied.get(p)
	var free = terrain.keys().filter(func(q): return not occupied.has(q) or occupied[q] in selection)
	free.sort_custom(func(a,b): return distance(a,p)<distance(b,p))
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
		var d = distance(u.cell,v.cell)
		if d<score:
			score = d
			best = v
	return best

# Breadth-first search around occupied tiles
func advance(u,dest,reach):
	var queue = [u.cell]
	var first = {u.cell:null}
	var idx = 0
	while idx<queue.size():
		var p = queue[idx]
		idx+=1
		for q in neighbors(p):
			if first.has(q): continue
			first[q] = q if p==u.cell else first[p]
			if distance(q,dest)<=reach:
				place(u,first[q])
				return
			queue.append(q)
	u.goal = null

func tick(dt,contested=true):
	for e in effects: e.life-=dt
	effects = effects.filter(func(e): return e.life>0)
	fire_towers(dt)
	for u in units:
		u.hit-=dt
		u.delay-=dt
		if u.hp<=0 or u.delay>0: continue
		u.delay = 0.24 if T.mounted(u.kind) else 0.43
		if u.goal!=null:
			if u.cell!=u.goal and not occupied.has(u.goal):
				advance(u,u.goal,0)
				continue
			u.goal=null
		if u.target and u.target not in units: u.target=null
		if not contested and gate_team>=0 and u.team!=gate_team and depth(u.cell)>FRONT:
			advance(u,Vector2i(towers[0].cell.x,u.cell.y),FRONT)
			continue
		if not contested and u.kind!=5: continue
		var v = u.target
		if not v and u.kind==5: v=nearest(u,true)
		if not v and contested: v=nearest(u,false)
		if not v: continue
		if distance(u.cell,v.cell)>T.REACH[u.kind]:
			advance(u,v.cell,T.REACH[u.kind])
			continue
		u.delay = 1.25 if u.kind==4 else 0.95
		var power = T.POWER[u.kind]*u.boost
		if u.team==v.team:
			v.hp=min(T.HP[v.kind],v.hp+power)
		else:
			if u.kind==2 and T.mounted(v.kind): power*=1.8
			if u.kind==5: power*=0.65
			v.hp-=power*(1.0-T.DEF[v.kind][terrain[v.cell]]/100.0)
			v.hit=0.16
		effects.append({a=u.cell,b=v.cell,life=0.19,heal=u.team==v.team})
	for u in units.duplicate():
		if u.hp<=0: leave([u])

