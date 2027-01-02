extends RefCounted

# Somente este adaptador traduz comandos e projeções para o modelo de batalha.
const Bot = preload("res://src/Combate/bot.gd")
const Scene = preload("res://src/Combate/combate.tscn")
const Game = preload("res://src/Combate/modelo/match.gd")
# Índices estáveis do protocolo. Os últimos campos de Site e Soldier são opcionais.
enum SideField { STOCK, EXTRA, GOLD, WORKER, QUARRY }
enum SiteField { KIND, PROGRESS, CLAIM, LOCKED, CONTESTED, TOWERS, EVENTS, SPAWNED, FORECAST, SPELLS, TERRAIN }
enum GroupField { ID, TEAM, POS, DEST, AT, UNITS, SLOT }
enum SoldierField { NET_ID, KIND, HP, POSITION, GOAL, FROZEN_UNTIL, TARGET }

static var TROOPS = Game.T.TROOPS
const ORDER_ERRORS = {"form":"COMB-101","send":"COMB-102","order":"COMB-103","dispatch":"COMB-104","merge":"COMB-105","split":"COMB-106","split_order":"COMB-106","scroll":"COMB-107"}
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
	if not shown or not enabled:
		view.show_fields=false
		view.picker.cancel_repeat()
		view.utilities.finish(true)
	if (not shown or not enabled) and view.visuals.arena: view.visuals.clear()
	view.visible=shown
	view.process_mode=Node.PROCESS_MODE_INHERIT if shown and enabled else Node.PROCESS_MODE_DISABLED
	if not enabled: view.drag=null
	view.queue_redraw()

func benefits(team: int) -> Dictionary:
	var side=model.sides[team]
	return {gold=int(side.gold),villagers=side.worker,quarry=side.quarry}

func show_estate(summary: String, resources: Dictionary) -> void:
	view.allied_report.update_report(summary,resources)

func orders_for_bot(team: int) -> Array:
	return Bot.orders(model,team)

func mount(parent, team: int, observer: bool, submit: Callable):
	parent.add_child(view)
	view.attach(model,team,observer)
	view.intent.connect(submit)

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
		var destination = cmd.get("site", team)
		if not destination is int: return false
		var group = model.form(team, counts, destination)
		if not group: return false
		return true
	if cmd.get("op")=="merge" and cmd.get("group") is int and cmd.get("target") is int:
		return model.join_groups(team,cmd.group,cmd.target)
	var site = cmd.get("site")
	if not model.valid_destination(site): return false
	if cmd.get("op")=="scroll":
		var kind = cmd.get("kind")
		var point = cmd.get("point")
		return kind is int and point is Vector2 and model.cast_scroll(team,site,kind,point)
	if cmd.get("op")=="split" and cmd.get("group") is int and cmd.get("ids") is Array:
		return model.split(team,cmd.group,site,cmd.ids)
	if cmd.get("op")=="dispatch" and cmd.get("origin") is int and cmd.get("ids") is Array:
		return model.dispatch(team,cmd.origin,site,cmd.ids)
	if cmd.get("op") == "send" and cmd.get("group") is int:
		for g in model.mine(team):
			if g.id == cmd.group:
				return model.send(g,site)
	if cmd.get("op") in ["order","split_order"] and cmd.get("ids") is Array:
		var point=cmd.get("point")
		var target=cmd.get("target",0)
		if not point is Vector2 or not target is int: return false
		var group=0
		if cmd.op=="split_order":
			group=cmd.get("group")
			if not group is int or group<=0: return false
		return model.order(team,site,cmd.ids,point,target,group)
	return false

func snapshot(full: bool) -> Dictionary:
	var result := {elapsed=model.elapsed,health=model.health,news=model.news,winner=model.winner,
		carts=model.carts,sites=[],groups=[],sides=[],scroll_stock=model.scroll_stock.duplicate(true)}
	for side in model.sides:
		var values := []
		values.resize(SideField.size())
		values[SideField.STOCK] = side.stock
		values[SideField.EXTRA] = side.extra
		values[SideField.GOLD] = side.gold
		values[SideField.WORKER] = side.worker
		values[SideField.QUARRY] = side.quarry
		result.sides.append(values)
	for site in model.sites:
		var a = site.arena
		var data := []
		data.resize(SiteField.size() - 1)
		data[SiteField.KIND] = site.kind
		data[SiteField.PROGRESS] = site.progress
		data[SiteField.CLAIM] = site.claim
		data[SiteField.LOCKED] = site.locked
		data[SiteField.CONTESTED] = site.contested
		data[SiteField.TOWERS] = a.towers
		data[SiteField.EVENTS] = a.events
		data[SiteField.SPAWNED] = site.spawned
		data[SiteField.FORECAST] = site.forecast.duplicate()
		data[SiteField.SPELLS] = a.scrolls.active.duplicate()
		if full: data.append(PackedByteArray(a.terrain.values()))
		result.sites.append(data)
	for g in model.groups:
		var soldiers := []
		for u in g.units:
			var item := []
			item.resize(SoldierField.size() - 1)
			item[SoldierField.NET_ID] = u.net_id
			item[SoldierField.KIND] = u.kind
			item[SoldierField.HP] = u.hp
			item[SoldierField.POSITION] = u.location if g.at>=0 else null
			item[SoldierField.GOAL] = u.goal
			item[SoldierField.FROZEN_UNTIL] = u.frozen_until
			if u.target: item.append(u.target.net_id)
			soldiers.append(item)
		var group := []
		group.resize(GroupField.size())
		group[GroupField.ID] = g.id
		group[GroupField.TEAM] = g.team
		group[GroupField.POS] = g.pos
		group[GroupField.DEST] = g.dest
		group[GroupField.AT] = g.at
		group[GroupField.UNITS] = soldiers
		group[GroupField.SLOT] = g.slot
		result.groups.append(group)
	return result

func display(data: Dictionary):
	model.elapsed=data.elapsed
	model.health=data.health
	model.news=data.news
	model.winner=data.winner
	model.carts=data.carts
	model.scroll_stock=data.scroll_stock.duplicate(true)
	for t in 2:
		var side = model.sides[t]
		var values = data.sides[t]
		side.stock=values[SideField.STOCK]
		side.extra=values[SideField.EXTRA]
		side.gold=values[SideField.GOLD]
		side.worker=values[SideField.WORKER]
		side.quarry=values[SideField.QUARRY]
	for i in data.sites.size():
		var s = model.sites[i]
		var row = data.sites[i]
		s.kind=row[SiteField.KIND]
		s.forecast=row[SiteField.FORECAST]
		s.spawned=row[SiteField.SPAWNED]
		s.progress=row[SiteField.PROGRESS]
		s.claim=row[SiteField.CLAIM]
		s.locked=row[SiteField.LOCKED]
		s.contested=row[SiteField.CONTESTED]
		var a = s.arena
		a.towers=row[SiteField.TOWERS]
		a.events=row[SiteField.EVENTS]
		a.scrolls.active=row[SiteField.SPELLS]
		a.scrolls.now=model.elapsed
		if a.events: a.serial=a.events.back()[Game.Arena.Event.SERIAL]
		a.units.clear()
		a.occupied.clear()
		if row.size()>SiteField.TERRAIN:
			view.visuals.fields.erase(a)
			if view.visuals.arena==a: view.visuals.clear()
			var index := 0
			for cell in a.terrain:
				a.terrain[cell]=row[SiteField.TERRAIN][index]
				index+=1
	var keep := {}
	var targets := {}
	var chosen_id = view.chosen.id if view.chosen else -1
	var projected_selection = null
	model.groups.clear()
	for row in data.groups:
		var g = {
			id=row[GroupField.ID], team=row[GroupField.TEAM], pos=row[GroupField.POS],
			dest=row[GroupField.DEST], at=row[GroupField.AT], units=[], slot=row[GroupField.SLOT]
		}
		model.groups.append(g)
		if chosen_id==g.id: projected_selection=g
		for item in row[GroupField.UNITS]:
			var u = units.get(item[SoldierField.NET_ID])
			if not u: u=model.create_soldier(item[SoldierField.KIND],g.team)
			u.net_id=item[SoldierField.NET_ID]
			u.hp=item[SoldierField.HP]
			var point=item[SoldierField.POSITION]
			if point!=null and g.at>=0:
				if u.cell==null:
					u.pos=point
					u.facing_left=g.team==1
				u.location=point
				u.cell=model.sites[g.at].arena.motion.sample(point)
			else: u.cell=null
			u.goal=item[SoldierField.GOAL]
			u.frozen_until=item[SoldierField.FROZEN_UNTIL]
			u.target=null
			if item.size()>SoldierField.TARGET: targets[u]=item[SoldierField.TARGET]
			g.units.append(u)
			keep[u.net_id]=u
			if g.at>=0 and u.cell!=null and u.hp>0:
				var arena=model.sites[g.at].arena
				arena.units.append(u)
				arena.occupied[u.cell]=u
	for u in targets: u.target=keep.get(targets[u])
	units=keep
	view.chosen=projected_selection

func formed(_id: int, counts: Array):
	view.confirm_formation(counts)

func cancel_pending_formation():
	view.forming = false

func finish_split(accepted: bool) -> void:
	view.finish_split(accepted)

func finish_scroll(accepted: bool) -> void:
	view.utilities.finish(accepted)
