extends RefCounted
const CAPACITY = 32
const CAPTURE_SECONDS = 15.0
const COMBAT_RATE = 0.5
const T = preload("troops.gd")
const Arena = preload("arena.gd")
const Economy = preload("economy.gd")
const POS = [Vector2(550,728),Vector2(550,141),Vector2(283,305),Vector2(807,305),Vector2(144,480),Vector2(939,480),Vector2(382,552),Vector2(711,552)]
const NAMES = ["Nexus Sul","Nexus Norte","Mina de ouro","Pedreira","Fortaleza","Santuário","Vila","Quartel"]
const BONUS = ["","","200 de ouro","+10% pedra","5º batalhão · 60s","+25% ataque","Superaldeão","3 guardiões"]
var sides = [Economy.new(),Economy.new()]
var health = [1000.0,1000.0]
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
		sites.append({arena=Arena.new(i if i<2 else -1),owner=-1,progress=0.0,claim=-1,locked=0.0,contested=false})
	for s in sides:
		s.simulated = not integrated
		s.tick(0)

func mine(team):
	return groups.filter(func(g): return g.team==team)

func form(team,counts):
	var side = sides[team]
	if mine(team).size()>=side.limit() or counts.size()!=T.COUNT: return
	var total = 0
	for k in T.COUNT:
		if counts[k]<0 or counts[k]>side.stock[k]: return
		total+=counts[k]
	if total<1 or total>CAPACITY: return
	serial+=1
	var g = {id=serial,team=team,units=[],pos=POS[team],dest=team,at=team}
	for k in T.COUNT:
		side.stock[k]-=counts[k]
		for n in counts[k]: g.units.append(T.create(k,team))
	groups.append(g)
	sites[team].arena.enter(g.units)
	return g

func send(g,id):
	if g.dest==id: return
	if g.at>=0: sites[g.at].arena.leave(g.units)
	g.at=-1
	g.dest=id

func reward(id,team,local):
	var side = sides[team]
	news = ["Sul","Norte"][team]+" dominou "+NAMES[id]+" • "+BONUS[id]
	match id:
		2,6: carts.append({team=team,pos=POS[id],cargo=id})
		4: side.extra=60
		5:
			for g in local:
				for u in g.units: u.boost=1.25
		7: side.stock[T.GUARDIAN]+=3

func resolve(id,dt):
	var site = sites[id]
	site.locked=max(0,site.locked-dt)
	var local = groups.filter(func(g): return g.at==id)
	var teams = [0,0]
	for g in local: teams[g.team]+=g.units.size()
	site.contested=teams[0]>0 and teams[1]>0
	if teams[0]+teams[1]>0 or not site.arena.effects.is_empty(): site.arena.tick(dt*COMBAT_RATE,site.contested)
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
	if site.contested or local.is_empty():
		site.progress=0
		return
	var team = local[0].team
	if id<2:
		if team!=id:
			health[id]=max(0,health[id]-site.arena.siege_damage(dt*COMBAT_RATE))
			if health[id]<=0: winner=team
		return
	if site.claim!=team:
		site.claim=team
		site.progress=0
	if site.owner==team and (site.locked>0 or id in [3,5]): return
	site.progress+=dt
	if won_battle or site.progress>=CAPTURE_SECONDS:
		site.owner=team
		site.progress=0
		site.locked=60 if id==4 else 32
		reward(id,team,local)

func tick(dt):
	if winner>=0: return
	elapsed+=dt
	for team in 2:
		sides[team].quarry=sites[3].owner==team
		sides[team].tick(dt)
		if mine(team).size()>sides[team].limit():
			var g = mine(team).back()
			sides[team].extra=0
			if g.at>=0: sites[g.at].arena.leave(g.units)
			for u in g.units: sides[team].stock[u.kind]+=1
			groups.erase(g)
			news="Vaga expirada • sobreviventes voltaram à reserva"
	if auto_enemy and elapsed>=next_bot:
		next_bot=elapsed+10
		var g = form(1,[2,2,2,1,1,1,0,1,1,1])
		if g: send(g,[2,3,0,1][mine(1).size()-1])
	for g in groups.duplicate():
		g.units=g.units.filter(func(u): return u.hp>0)
		if g.units.is_empty():
			news="Batalhão %d eliminado em %s" % [g.id,NAMES[g.dest]]
			groups.erase(g)
		elif g.at<0:
			g.pos=g.pos.move_toward(POS[g.dest],dt*75)
			if g.pos==POS[g.dest]:
				g.at=g.dest
				sites[g.at].arena.enter(g.units)
	for i in sites.size(): resolve(i,dt)
	for c in carts.duplicate():
		c.pos=c.pos.move_toward(POS[c.team],dt*43)
		if c.pos==POS[c.team]:
			if c.cargo==2: sides[c.team].gold+=200
			else: sides[c.team].worker+=1
			news=NAMES[c.team]+" recebeu "+BONUS[c.cargo]
			carts.erase(c)

