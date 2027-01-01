extends RefCounted
static var Rules = preload("res://src/balanceamento/catalogo.tres").bots

static func manage(view):
	# Prioriza comida e ferro para sustentar a produção de lanceiros.
	if view.wood.manual_cut == view.wood.NONE: view.wood.set_manual(view.worksites,Vector2i(2,2))
	if view.wood.manual_saw == view.wood.NONE: view.wood.set_manual(view.worksites,Vector2i(6,3))
	var priorities=Rules.WORKER_PRIORITIES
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
		view.barracks_queue.enqueue(Rules.MILITARY_UNIT)
	if assigned<priorities.size() and view.worker_queue.orders.is_empty():
		view.worker_queue.enqueue("worker")
	if view.houses.size()==1 and view.economy.missing_resource(view.Settings.HOUSE)<0:
		view.build_house(Vector2(290,460))
	if view.studies.active=="":
		for tech in view.studies.technologies:
			if view.studies.blocked_reason(tech)=="":
				view.studies.start(tech)
				break
