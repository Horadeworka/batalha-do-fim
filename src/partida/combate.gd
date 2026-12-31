extends RefCounted

# Somente este adaptador traduz comandos e projeções para o modelo de batalha.
const Scene = preload("res://main.tscn")
const Game = preload("../match.gd")
const TROOPS = Game.T.TROOPS
const ORDER_ERRORS = {"form":"COMB-101","send":"COMB-102","order":"COMB-103"}
const REJECTED = "Ordem recusada. Confira o batalhão e a reserva."

static func error_id(command: Dictionary) -> String:
	return ORDER_ERRORS.get(command.get("op"),"COMB-100")
var model := Game.new(true)
var view = Scene.instantiate()
var units := {}
var time_bank := 0.0

var winner: int:
	get: return model.winner
var last_group: int:
	get: return model.serial

func present(shown: bool, enabled: bool):
	view.visible=shown
	view.process_mode=Node.PROCESS_MODE_INHERIT if shown and enabled else Node.PROCESS_MODE_DISABLED
	if not enabled: view.drag=null
	view.queue_redraw()

func benefits(team: int) -> Dictionary:
	var side=model.sides[team]
	return {gold=int(side.gold),villagers=side.worker,quarry=side.quarry}

func orders_for_bot(team: int) -> Array:
	var commands := []
	var side=model.sides[team]
	var groups=model.mine(team)
	var barracks := 7
	var captured = model.sites[barracks].owner==team
	for g in groups:
		if g.dest==barracks and captured:
			commands.append({op="send",group=g.id,site=1-team})
		# O primeiro batalhão disputa o quartel para receber guardiões.
		elif g.at==team and g.dest==team:
			commands.append({op="send",group=g.id,site=(1-team if captured or groups.size()>1 else barracks)})
	if groups.size()>=side.limit(): return commands
	var counts=side.stock.duplicate()
	var remaining := Game.CAPACITY
	for i in counts.size():
		counts[i]=mini(counts[i],remaining)
		remaining-=counts[i]
	var total := Game.CAPACITY-remaining
	if total>=16 or (not captured and groups.is_empty() and total>0):
		commands.append({op="form",counts=counts})
	return commands

func mount(parent, team: int, observer: bool, submit: Callable):
	parent.add_child(view)
	view.attach(model,team,observer)
	view.intent.connect(submit)

func show_resources(data: Dictionary):
	view.resources=data

func advance(delta: float):
	time_bank += minf(delta,0.25)
	while time_bank >= 0.05:
		model.tick(0.05)
		time_bank -= 0.05
	if view.chosen and view.chosen not in model.groups:
		view.chosen = null

func reinforce(team: int, kind: String, count: int):
	if TROOPS.has(kind) and count > 0:
		model.sides[team].stock[TROOPS[kind]] += count

func execute(team: int, cmd: Dictionary) -> bool:
	if model.winner >= 0: return false
	if cmd.get("op") == "form":
		var counts = cmd.get("counts")
		if not counts is Array or counts.size()!=Game.T.COUNT: return false
		for n in counts:
			if not n is int or n<0 or n>Game.CAPACITY: return false
		var group = model.form(team,counts)
		if not group: return false
		for u in group.units:
			u.net_id = u.get_instance_id()
		return true
	var site = cmd.get("site")
	if not site is int or site<0 or site>=model.sites.size(): return false
	if cmd.get("op") == "send" and cmd.get("group") is int:
		for g in model.mine(team):
			if g.id == cmd.group:
				model.send(g,site)
				return true
	if cmd.get("op") == "order" and cmd.get("cell") is Vector2i and cmd.get("ids") is Array:
		var arena = model.sites[site].arena
		if cmd.ids.size()>160 or not arena.terrain.has(cmd.cell): return false
		var selected = arena.units.filter(func(u): return u.team==team and u.net_id in cmd.ids)
		if selected.is_empty() or selected.size()!=cmd.ids.size(): return false
		arena.order(selected,cmd.cell)
		return true
	return false

func snapshot(full: bool) -> Dictionary:
	var result := {elapsed=model.elapsed,health=model.health,news=model.news,winner=model.winner,
		carts=model.carts,sites=[],groups=[],sides=[]}
	for side in model.sides:
		result.sides.append([side.stock,side.extra,side.gold,side.worker,side.quarry])
	for site in model.sites:
		var a = site.arena
		var data = [site.owner,site.progress,site.claim,site.locked,site.contested,a.towers,a.effects]
		if full: data.append(PackedByteArray(a.terrain.values()))
		result.sites.append(data)
	for g in model.groups:
		var soldiers := []
		for u in g.units:
			soldiers.append([u.net_id,u.kind,u.hp,u.cell,u.goal,u.hit])
		result.groups.append([g.id,g.team,g.pos,g.dest,g.at,soldiers])
	return result

func display(data: Dictionary):
	model.elapsed=data.elapsed
	model.health=data.health
	model.news=data.news
	model.winner=data.winner
	model.carts=data.carts
	for t in 2:
		var side = model.sides[t]
		var values = data.sides[t]
		side.stock=values[0]
		side.extra=values[1]
		side.gold=values[2]
		side.worker=values[3]
		side.quarry=values[4]
	for i in data.sites.size():
		var s = model.sites[i]
		var row = data.sites[i]
		s.owner=row[0]
		s.progress=row[1]
		s.claim=row[2]
		s.locked=row[3]
		s.contested=row[4]
		var a = s.arena
		a.towers=row[5]
		a.effects=row[6]
		a.units.clear()
		a.occupied.clear()
		if row.size()>7:
			var index := 0
			for cell in a.terrain:
				a.terrain[cell]=row[7][index]
				index+=1
	var keep := {}
	var chosen = view.chosen.id if view.chosen else -1
	view.chosen=null
	model.groups.clear()
	for row in data.groups:
		var g = {id=row[0],team=row[1],pos=row[2],dest=row[3],at=row[4],units=[]}
		model.groups.append(g)
		if chosen==g.id: view.chosen=g
		for item in row[5]:
			var u = units.get(item[0])
			if not u: u=Game.T.create(item[1],g.team)
			u.net_id=item[0]
			u.hp=item[2]
			if item[3]!=null and u.cell==null and g.at>=0:
				u.pos=model.sites[g.at].arena.grid.center(item[3])
				u.facing_left=g.team==1
			u.cell=item[3]
			u.goal=item[4]
			u.hit=item[5]
			g.units.append(u)
			keep[u.net_id]=u
			if g.at>=0 and u.cell!=null and u.hp>0:
				var arena=model.sites[g.at].arena
				arena.units.append(u)
				arena.occupied[u.cell]=u
	units=keep

func formed(id: int, counts: Array):
	view.previous[view.team]=counts.duplicate()
	view.draft=[]
	view.field=-1
	for g in model.mine(view.team):
		if g.id==id: view.chosen=g
