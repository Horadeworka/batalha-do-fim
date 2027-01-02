extends RefCounted
static var Balance = preload("res://src/balanceamento/catalogo.tres").partida
static var CAPACITY = Balance.CAPACITY
static var RESET_SECONDS = Balance.RESET_SECONDS
static var MAX_UNITS = Balance.MAX_UNITS
const FIELD_KEYS = ["Q","W","E","R","A","S","D"]
static var CAPTURE_SECONDS = Balance.CAPTURE_SECONDS
static var COMBAT_RATE = Balance.COMBAT_RATE
const T = preload("res://src/Combate/modelo/troops.gd")
const Arena = preload("res://src/Combate/modelo/arena.gd")
const Scrolls = preload("res://src/Combate/modelo/pergaminhos.gd")
const Economy = preload("res://src/Combate/modelo/economy.gd")
const Day = preload("../../tempo/ciclo_dia.gd")
const Skills = preload("../../balanceamento/habilidades.gd")
const POS = [Vector2(550,728),Vector2(550,141),Vector2(283,305),Vector2(807,305),Vector2(144,480),Vector2(939,480),Vector2(382,552),Vector2(711,552)]
# A posição geográfica permanece fixa. O tipo de local pode mudar após a captura.
enum Place { SOUTH, NORTH, MINE, QUARRY, FORTRESS, SHRINE, VILLAGE, BARRACKS }
const CAPTURABLE = [Place.MINE, Place.QUARRY, Place.FORTRESS, Place.SHRINE, Place.VILLAGE, Place.BARRACKS]
const FORECAST_COUNT = 3
static var Reward = preload("res://src/balanceamento/catalogo.tres").beneficios
static var CASTLE_HP = Arena.Balance.CASTLE_HP
static var places = {
	Place.SOUTH: {title="Castelo Sul", bonus=""},
	Place.NORTH: {title="Castelo Norte", bonus=""},
	Place.MINE: {title="Mina de ouro", bonus="%d de ouro" % Reward.GOLD},
	Place.QUARRY: {title="Pedreira", bonus="+%d%% pedra · %ds" % [roundi((Reward.QUARRY_FACTOR - 1) * 100), RESET_SECONDS]},
	Place.FORTRESS: {title="Fortaleza", bonus="%dº batalhão · %ds" % [Balance.EXTRA_GROUPS, Reward.EXTRA_SECONDS]},
	Place.SHRINE: {title="Santuário", bonus="+%d%% ataque" % roundi((Reward.ATTACK - 1) * 100)},
	Place.VILLAGE: {title="Vila", bonus="Superaldeão"},
	Place.BARRACKS: {title="Quartel", bonus="%d guardiões" % Reward.GUARDIANS}
}

var sides = [Economy.new(),Economy.new()]
var scroll_stock := [Scrolls.starting_stock(),Scrolls.starting_stock()]
var health = [CASTLE_HP,CASTLE_HP]
var max_gate_health = [CASTLE_HP,CASTLE_HP]
var skill_effects := [{},{}]
var sites = []
var groups = []
var carts = []
var serial = 0
var elapsed = 0.0
var winner = -1
var news = "Monte um batalhão e escolha um destino."
var auto_enemy = false
var next_bot = 1.0

func _init(integrated := false):
	for i in POS.size():
		var forecast := PackedByteArray()
		if i>=2:
			var previous := i
			for step in FORECAST_COUNT:
				previous=next_kind(previous)
				forecast.append(previous)
		sites.append({arena=Arena.new(i if i<2 else -1),kind=i,forecast=forecast,spawned=-1.0,progress=0.0,claim=-1,locked=0.0,contested=false})
	for s in sides:
		s.simulated = not integrated
		s.tick(0)

func setup_skills(team: int, effects: Dictionary) -> void:
	skill_effects[team]=effects
	max_gate_health[team]=CASTLE_HP*Skills.factor(effects,"gate")
	health[team]=max_gate_health[team]
	sites[team].arena.tower_damage_factor=Skills.factor(effects,"towers")
	var reserves = sides[team].stock
	reserves[T.TROOPS.spearman]+=effects.get("vanguard",0)
	reserves[T.TROOPS.bowman]+=effects.get("archers",0)
	reserves[T.TROOPS.cavalryman]+=effects.get("cavalry",0)
	reserves[T.GUARDIAN]+=effects.get("guard",0)

func create_soldier(kind: int, team: int) -> T.Unit:
	return T.create(kind,team,skill_effects[team])

func mine(team):
	return groups.filter(func(g): return g.team==team)

func site_name(id):
	var title = places[sites[id].kind].title
	return title if id < 2 else "%s · %s" % [title, FIELD_KEYS[id-2]]

static func next_kind(current: int) -> int:
	var offset := randi_range(1,CAPTURABLE.size()-1)
	return CAPTURABLE[(CAPTURABLE.find(current)+offset)%CAPTURABLE.size()]

# A vaga permanece com o batalhão mesmo que outros sejam eliminados ou unidos.
func free_slot(team):
	var used=mine(team).map(func(g): return g.slot)
	for slot in range(1,Balance.EXTRA_GROUPS+1):
		if slot not in used: return slot
	return 0

func strength(team):
	var n = 0
	for g in mine(team): n+=g.units.size()
	return n

func march_speed(units: Array) -> float:
	var total := 0.0
	for unit in units:
		total+=unit.movement_speed(Balance.MARCH_STEP_PIXELS,true)
	return total/units.size()

func valid_destination(id) -> bool:
	return id is int and id >= 0 and id < sites.size()

func cast_scroll(team: int, site: int, kind: int, point: Vector2) -> bool:
	if winner>=0 or team not in [0,1] or not valid_destination(site) or not Scrolls.valid(kind): return false
	var destination: Dictionary = sites[site]
	if destination.locked>0 or scroll_stock[team][kind]<=0 or not destination.arena.motion.valid(point): return false
	scroll_stock[team][kind]-=1
	destination.arena.scrolls.launch(destination.arena,kind,point,elapsed)
	return true

func form(team, counts, destination = null):
	if destination == null: destination = team
	if not valid_destination(destination): return
	var side = sides[team]
	if mine(team).size()>=side.limit() or counts.size()!=T.COUNT: return
	var total = 0
	for k in T.COUNT:
		if counts[k]<0 or counts[k]>side.stock[k]: return
		total+=counts[k]
	if total<1 or total>CAPACITY or strength(team)+total>MAX_UNITS: return
	serial+=1
	var g = {
		id=serial, slot=free_slot(team), team=team, units=[], pos=POS[team],
		dest=destination, at=team if destination==team else -1, follow=0
	}
	for k in T.COUNT:
		side.stock[k]-=counts[k]
		for n in counts[k]:
			var u := create_soldier(k,team)
			u.net_id = u.get_instance_id()
			g.units.append(u)
	groups.append(g)
	if g.at == team: return arrive(g)
	return g

func find_group(team,id):
	for g in groups:
		if g.team==team and g.id==id: return g
	return null

func send(g,id):
	if not valid_destination(id): return false
	if g.at>=0 and g.dest!=id and g.units.any(func(u): return u.hp>0 and u.frozen_until>elapsed): return false
	g.follow=0
	if g.dest==id: return true
	if g.at>=0: sites[g.at].arena.leave(g.units)
	g.at=-1
	g.dest=id
	return true

func combine(source,target):
	target.units.append_array(source.units)
	for g in groups:
		if g.follow==source.id: g.follow=target.id
	groups.erase(source)
	if target.follow==target.id: target.follow=0

func join_groups(team,source_id,target_id):
	var source=find_group(team,source_id)
	var target=find_group(team,target_id)
	if not source or not target or source==target: return false
	if source.at>=0 and source.at==target.at:
		combine(source,target)
		return true
	if not send(source,target.dest): return false
	target.follow=0
	source.follow=target.id
	return true

# Valida toda a seleção antes de retirar qualquer unidade da arena.
func dispatch(team,origin,id,ids):
	if not valid_destination(origin) or origin==id or not valid_destination(id): return false
	if ids.is_empty() or ids.size()>MAX_UNITS: return false
	var here=mine(team).filter(func(g): return g.at==origin)
	var moving=[]
	var complete=[]
	for g in here:
		var picked=g.units.filter(func(u): return u.hp>0 and u.net_id in ids)
		moving.append_array(picked)
		if picked.size()==g.units.size(): complete.append(g)
	if moving.size()!=ids.size(): return false
	if moving.any(func(u): return u.frozen_until>elapsed): return false
	if complete.is_empty() and mine(team).size()>=sides[team].limit(): return false
	var convoy
	if complete.is_empty():
		serial+=1
		convoy={id=serial,slot=free_slot(team),team=team,pos=POS[origin],at=origin,dest=origin,units=[],follow=0}
		groups.append(convoy)
	else:
		convoy=complete.front()
	for g in here:
		if g in complete:
			if g!=convoy: groups.erase(g)
		else:
			g.units=g.units.filter(func(u): return u not in moving)
	convoy.units=moving
	return send(convoy,id)

# A divisão só muda a associação. Vida, posição e ordens pertencem às unidades.
func split(team: int, group_id: int, site: int, ids: Array) -> bool:
	var g=find_group(team,group_id)
	if not g or not valid_destination(site) or g.at!=site: return false
	if ids.is_empty() or ids.size()>=g.units.size() or mine(team).size()>=sides[team].limit(): return false
	var moving=[]
	var staying=[]
	for u in g.units:
		if u.hp<=0: continue
		if u.net_id in ids: moving.append(u)
		else: staying.append(u)
	if moving.size()!=ids.size() or staying.is_empty(): return false
	serial+=1
	g.units=staying
	groups.append({id=serial,slot=free_slot(team),team=team,pos=g.pos,at=site,dest=site,units=moving,follow=0})
	return true

func order(team: int, site: int, ids: Array, point: Vector2, target_id: int, split_group: int = 0) -> bool:
	if not valid_destination(site) or ids.size()>MAX_UNITS: return false
	if sites[site].locked>0 and target_id!=0: return false
	var arena = sites[site].arena
	if not arena.motion.valid(point): return false
	var target = null
	if target_id!=0:
		for unit in arena.units:
			if unit.net_id==target_id and unit.team!=team and unit.hp>0:
				target=unit
				break
		if not target: return false
	var selected = arena.units.filter(func(unit): return unit.team==team and unit.hp>0 and unit.net_id in ids)
	if selected.is_empty() or selected.size()!=ids.size(): return false
	if split_group!=0 and not split(team,split_group,site,ids): return false
	arena.order(selected,point,target)
	return true

func arrive(g):
	g.at=g.dest
	sites[g.at].arena.enter(g.units)
	# Só uma chegada reúne os destacamentos. Preserve o identificador do residente.
	var local=mine(g.team).filter(func(other): return other.at==g.at and other!=g)
	var target=g
	for other in local:
		if target==g or other.id==g.follow: target=other
	for other in local:
		if other!=target: combine(other,target)
	if target!=g: combine(g,target)
	if not find_group(target.team,target.follow): target.follow=0
	return target

func reward(id,team,local):
	var side = sides[team]
	var kind=sites[id].kind
	news = ["Sul","Norte"][team]+" conquistou "+site_name(id)+" • "+places[kind].bonus
	match kind:
		Place.MINE, Place.VILLAGE: carts.append({team=team,pos=POS[id],cargo=kind})
		Place.QUARRY:
			side.quarry_time=RESET_SECONDS
			side.quarry=true
		Place.FORTRESS: side.extra=Reward.EXTRA_SECONDS
		Place.SHRINE:
			for g in local:
				for u in g.units: u.boost=Reward.ATTACK
		Place.BARRACKS: side.stock[T.GUARDIAN]+=Reward.GUARDIANS

func resolve(id,dt):
	var site = sites[id]
	site.arena.scrolls.advance(site.arena,elapsed,dt,site.locked<=0)
	if site.locked>0:
		if site.arena.units or site.arena.events:
			site.arena.tick(dt*COMBAT_RATE,false,false)
		site.locked-=dt
		if site.locked<=0.00001:
			site.locked=0.0
			site.kind=site.forecast[0]
			site.forecast.remove_at(0)
			site.forecast.append(next_kind(site.forecast[-1]))
			site.spawned=elapsed
		return
	var local = groups.filter(func(g): return g.at==id)
	var teams = [0,0]
	for g in local: teams[g.team]+=g.units.size()
	site.contested=teams[0]>0 and teams[1]>0
	if teams[0]+teams[1]>0 or not site.arena.events.is_empty():
		site.arena.tick(dt*COMBAT_RATE,site.contested,true,Day.damage_bonus(elapsed))
	var won_battle=false
	if id>=2 and site.contested:
		var survivors=site.arena.units
		if survivors.is_empty():
			site.progress=0
			site.contested=false
			return
		var victor=survivors[0].team
		if survivors.all(func(u): return u.team==victor):
			won_battle=true
			site.contested=false
			local=local.filter(func(g): return g.team==victor)
	if site.contested or local.is_empty() or site.arena.units.is_empty():
		site.progress=0
		return
	var team = local[0].team
	if id<2:
		if team!=id:
			health[id]=max(0,health[id]-site.arena.wall_damage)
			if health[id]<=0: winner=team
		return
	if site.claim!=team:
		site.claim=team
		site.progress=0
	site.progress+=dt
	if won_battle or site.progress>=CAPTURE_SECONDS:
		site.claim=-1
		site.progress=0
		site.locked=RESET_SECONDS
		reward(id,team,local)

func tick(dt):
	if winner>=0: return
	elapsed+=dt
	for team in 2:
		sides[team].tick(dt)
		if mine(team).size()>sides[team].limit():
			var g = mine(team).back()
			sides[team].extra=0
			if g.at>=0: sites[g.at].arena.leave(g.units)
			for u in g.units: sides[team].stock[u.kind]+=1
			groups.erase(g)
			news="Vaga expirada • sobreviventes voltaram à reserva"
	if auto_enemy and elapsed>=next_bot:
		next_bot=elapsed+Balance.SIM_BOT_INTERVAL
		var g = form(1,T.CATALOG.CLASSES.map(func(id): return Balance.SIM_BOT_COUNTS[id]))
		if g and not send(g,[2,3,0,1,0][mine(1).size()-1]): send(g,0)
	for g in groups.duplicate():
		if g not in groups: continue
		g.units=g.units.filter(func(u): return u.hp>0)
		if g.units.is_empty():
			news="Batalhão %d eliminado em %s" % [g.slot,site_name(g.dest)]
			groups.erase(g)
			continue
		if g.follow:
			var leader=find_group(g.team,g.follow)
			if not leader: g.follow=0
			elif g.dest!=leader.dest and send(g,leader.dest): g.follow=leader.id
		if g.at<0:
			g.pos=g.pos.move_toward(POS[g.dest],dt*march_speed(g.units))
			if g.pos==POS[g.dest]:
				arrive(g)
	for i in sites.size(): resolve(i,dt)
	for c in carts.duplicate():
		c.pos=c.pos.move_toward(POS[c.team],dt*Balance.CART_SPEED)
		if c.pos==POS[c.team]:
			if c.cargo==Place.MINE: sides[c.team].gold+=Reward.GOLD
			else: sides[c.team].worker+=Reward.WORKERS
			news=places[c.team].title+" recebeu "+places[c.cargo].bonus
			carts.erase(c)
