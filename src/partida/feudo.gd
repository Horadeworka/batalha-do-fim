extends RefCounted

# O estado transferível contém apenas valores, nunca referências de cenas ou recursos.
const Scene = preload("res://game/feudo.tscn")
const Queue = preload("res://game/feudo/producao/fila.gd")
const RESEARCH = ["completed","active","remaining","extra_housing","research_factor",
	"march_factor","military_seconds_saved","gathering_bonus"]
var view = Scene.instantiate()
var shipments := {}
var paid := 0
var workers := 0

func mount(parent, simulation_only := false):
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
	# Prioriza comida e ferro para sustentar a produção de lanceiros.
	var kinds=view.Settings.ResourceKind
	var priorities=[kinds.FOOD,kinds.IRON,kinds.WOOD,kinds.STONE,kinds.WOOD,kinds.WOOD,kinds.FOOD,kinds.IRON]
	var assigned := 0
	for unit in view.units:
		if not unit.soldier and unit.source>=0: assigned+=1
	for index in range(assigned,priorities.size()):
		for source in view.sources.size():
			if view.sources[source].kind==priorities[index]:
				view.assign_idle(source,1)
				break
	view.dispatch()
	if view.barracks_queue.orders.is_empty():
		view.barracks_queue.enqueue("spearman")
	if assigned<priorities.size() and view.worker_queue.orders.is_empty():
		view.worker_queue.enqueue("worker")
	if view.houses.size()==1 and view.economy.missing_resource(view.Settings.HOUSE)<0:
		view.build_house(Vector2(290,460))
	if view.studies.active=="":
		for tech in view.studies.technologies:
			if view.studies.blocked_reason(tech)=="":
				view.studies.start(tech)
				break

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
	var data := {wood_piles=view.wood.piles,wood_bins=view.wood.bins,wood_buffers=[view.wood.logs, view.wood.delivered, view.wood.finished],houses=view.houses,clock=view.clock_time,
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
			data.buildings.append([source,cell,view.worksites.options(source).find(sites[cell])])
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
	for row in data.buildings:
		if not view.worksites.buildings.has(row[0]): view.worksites.buildings[row[0]]={}
		view.worksites.buildings[row[0]][row[1]]=view.worksites.options(row[0])[row[2]]
	view.worksites.placement_bonuses=data.bonuses.duplicate(true)
	var stations: Dictionary = view.worksites.sites(0)
	var options: Array = view.worksites.options(0)
	var post = stations.find_key(options[view.wood.POST])
	var mill = stations.find_key(options[view.wood.MILL])
	if post == null: post = view.wood.MANUAL_CUT
	if mill == null: mill = view.wood.MANUAL_SAW
	view.wood.piles = data.get("wood_piles", {post: buffers[0]}).duplicate()
	view.wood.bins = data.get("wood_bins", {mill: buffers[1]}).duplicate()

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
