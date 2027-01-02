extends RefCounted

# O estado transferível contém apenas valores, nunca referências de cenas ou recursos.
const Bot = preload("res://src/Gerenciamento/bot.gd")
const Scene = preload("res://src/Gerenciamento/feudo.tscn")
const Queue = preload("res://src/Gerenciamento/producao/fila.gd")
const RESEARCH = ["completed","active","remaining","extra_housing","research_factor",
	"march_factor","military_seconds_saved","gathering_bonus"]
var view = Scene.instantiate()
var shipments := {}
var paid := 0
var workers := 0

func mount(parent, simulation_only := false, effects: Dictionary = {}):
	view.skill_effects=effects
	if simulation_only:
		view.simulation_only=true
		view.hide()
		view.get_node("Painel").hide()
		view.process_mode=Node.PROCESS_MODE_DISABLED
	parent.add_child(view)
	view.hud.layer=4
	view.troop_departed.connect(_departed)

func present(shown: bool, enabled: bool):
	view.visible=shown
	view.hud.visible=shown and enabled
	view.process_mode=Node.PROCESS_MODE_INHERIT if enabled else Node.PROCESS_MODE_DISABLED
	view.set_process_unhandled_input(enabled and shown)
	if not enabled or not shown: view.dragging=false

func sync_day_time(elapsed: float) -> void:
	view.match_day_time=elapsed
	view.update_daylight()

static func valid(data: Variant) -> bool:
	if not data is Dictionary: return false
	for key in ["sent","research","bonuses"]:
		if not data.get(key) is Dictionary: return false
	for key in ["stock","houses","units","castle","barracks","buildings"]:
		if not data.get(key) is Array: return false
	for key in ["next","gold","workers","paid"]:
		if not data.get(key) is int or data[key]<0: return false
	if not data.get("clock") is float or not data.get("summary") is String: return false
	if data.stock.size()!=4 or data.summary.length()>2048: return false
	if data.has("wood_buffers"):
		if not data.wood_buffers is Array or data.wood_buffers.size() != 3: return false
		for amount in data.wood_buffers:
			if not amount is float or not is_finite(amount) or amount < 0: return false
	for key in ["wood_cut","wood_saw"]:
		var point = data.get(key,Vector2i(-1,-1))
		if not point is Vector2i or (point != Vector2i(-1,-1) and not Rect2i(0,0,12,10).has_point(point)): return false
	if not data.get("wood_belts",{}) is Dictionary: return false
	for cell in data.get("wood_belts",{}):
		var mode = data.wood_belts[cell]
		if not cell is Vector2i or not mode is int or mode < 0 or mode > 3: return false
	if not data.get("wood_shipments",[]) is Array: return false
	for cart in data.get("wood_shipments",[]):
		if not cart is Dictionary or not cart.get("path") is Array or cart.path.size() < 3: return false
		for point in cart.path:
			if not point is Vector2i or not Rect2i(0,0,12,10).has_point(point): return false
		for key in ["progress","load"]:
			if not cart.get(key) is float or not is_finite(cart[key]) or cart[key] < 0: return false
		if cart.progress >= cart.path.size()-1: return false
	for worker in data.units:
		if not worker is Dictionary: return false
		var role = worker.get("wood_role", 0)
		if not role is int or role < 0 or role >= 3: return false
	for key in RESEARCH:
		if not data.research.has(key): return false
	return true

func _departed(kind: String):
	shipments[kind]=shipments.get(kind,0)+1

func manage_for_bot():
	Bot.manage(view)

func rewards(benefits: Dictionary):
	view.quarry_bonus=benefits.quarry
	if benefits.gold > paid:
		view.economy.gold+=benefits.gold-paid
		paid=benefits.gold
	while workers < benefits.villagers:
		view.spawn_trained(view.worker_queue.definitions.worker)
		workers+=1

func _queue(queue) -> Array:
	var orders := []
	for order in queue.orders:
		orders.append([order.unit.id,order.duration,order.left])
	return orders

func _restore_queue(queue, orders: Array):
	queue.orders.clear()
	queue.reserved=0
	for row in orders:
		var unit=queue.definitions[row[0]]
		var order=Queue.Order.new(unit,row[1])
		order.left=row[2]
		queue.orders.append(order)
		if queue.uses_population:
			queue.reserved+=unit.slots

func save() -> Dictionary:
	# A chave castle preserva a fila civil nos estados de partidas anteriores.
	var data := {wood_cut=view.wood.manual_cut,wood_saw=view.wood.manual_saw,wood_belts=view.wood.belt_modes,wood_shipments=view.wood.shipments,wood_piles=view.wood.piles,wood_bins=view.wood.bins,wood_buffers=[view.wood.logs, view.wood.delivered, view.wood.finished],houses=view.houses,clock=view.clock_time,
		next=view.next_unit_id,units=[],research={},buildings=[],bonuses=view.worksites.placement_bonuses,
		castle=_queue(view.worker_queue),barracks=_queue(view.barracks_queue),sent=shipments,
		paid=paid,workers=workers,summary=summary()}
	data.merge(view.resource_totals())
	for key in RESEARCH:
		data.research[key]=view.studies.get(key)
	for u in view.units:
		var row = u.duplicate()
		row.definition=u.definition.id
		data.units.append(row)
	for source in view.worksites.buildings:
		var sites = view.worksites.sites(source)
		for cell in sites:
			data.buildings.append([source,cell,sites[cell].id])
	return data.duplicate(true)

static func totals(data: Dictionary) -> Dictionary:
	if data.is_empty(): return {}
	var result := {stock=data.stock,gold=data.gold}
	for key in ["population","capacity"]:
		if data.get(key) is int: result[key]=data[key]
	return result

func restore(data: Dictionary):
	if data.is_empty(): return
	var buffers: Array = data.get("wood_buffers", [0.0, 0.0, 0.0])
	view.wood.manual_cut = data.get("wood_cut", Vector2i(2,2))
	view.wood.manual_saw = data.get("wood_saw", Vector2i(6,3))
	view.wood.belt_modes = data.get("wood_belts",{}).duplicate()
	view.wood.shipments = data.get("wood_shipments", []).duplicate(true)
	view.wood.finished = buffers[2]
	view.stock.assign(data.stock)
	view.economy.gold=data.gold
	view.houses.assign(data.houses)
	view.clock_time=data.clock
	view.next_unit_id=data.next
	paid=data.paid
	workers=data.workers
	shipments=data.sent.duplicate()
	view.dispatched=shipments.values().reduce(func(a,b): return a+b,0)
	view.selected.clear()
	view.units.clear()
	for item in data.units:
		var u=item.duplicate()
		var queue=view.barracks_queue if u.soldier else view.worker_queue
		u.definition=queue.definitions[u.definition]
		view.units.append(u)
	view.grid.rebuild(view.houses,view.units)
	for key in RESEARCH:
		if view.studies.get(key) is Array:
			view.studies.get(key).assign(data.research[key])
		else:
			view.studies.set(key,data.research[key])
	_restore_queue(view.worker_queue,data.castle)
	_restore_queue(view.barracks_queue,data.barracks)
	view.wood.routes.building_count = -1
	view.worksites.buildings.clear()
	var old_wood := ["serraria","deposito-de-toras","oficina-de-carpintaria","viveiro-florestal","posto-de-lenhadores","esteira","trilho","serra-longitudinal","refilamento","estufa","tratamento"]
	for row in data.buildings:
		var options: Array = view.worksites.options(row[0])
		var id = row[2]
		if id is int:
			id = old_wood[id] if row[0] == 0 else options[id].id
			if id == "serraria": id = "serra-longitudinal"
		for definition in options:
			if definition.id != id: continue
			if not view.worksites.buildings.has(row[0]): view.worksites.buildings[row[0]]={}
			view.worksites.buildings[row[0]][row[1]]=definition
			break
	for worker in view.units:
		if worker.source == 0 and not view.worksites.sites(0).has(worker.worksite):
			worker.worksite = Vector2i(-1,-1)
			worker.specialized = false
	view.worksites.placement_bonuses=data.bonuses.duplicate(true)
	var stations: Dictionary = view.worksites.sites(0)
	var options: Array = view.worksites.options(0)
	var post = stations.find_key(options[view.wood.POST])
	var mill = stations.find_key(options[view.wood.MILL])
	if post == null: post = view.wood.manual_cut
	if mill == null: mill = view.wood.manual_saw
	view.wood.piles = data.get("wood_piles", {post: buffers[0]}).duplicate()
	view.wood.bins = data.get("wood_bins", {mill: buffers[1]}).duplicate()
	for cart in data.get("wood_carts",[]):
		var end: Vector2i = cart.path.back()
		view.wood.bins[end] = view.wood.bins.get(end,0.0) + cart.load

func summary() -> String:
	var lines := PackedStringArray()
	lines.append("Casas   %d" % view.houses.size())
	for i in view.sources.size():
		var workers=view.workers_at_source(i)
		var sites=view.worksites.sites(i).size()
		lines.append("%s    %d %s    •    %d %s" % [view.sources[i].label,workers,
			"aldeão" if workers==1 else "aldeões",sites,"construção" if sites==1 else "construções"])
	lines.append("Filas    Posto de Trabalho %d    •    Quartel %d" % [view.worker_queue.orders.size(),view.barracks_queue.orders.size()])
	lines.append("Pesquisas concluídas   %d     •     Tropas enviadas   %d" % [view.studies.completed.size(),view.dispatched])
	if view.studies.active!="": lines.append("Pesquisa atual   %s   •   %.1f s" % [view.studies.technologies[view.studies.active].title,view.studies.remaining])
	return "\n".join(lines)
