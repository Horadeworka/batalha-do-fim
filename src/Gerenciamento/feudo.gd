extends Node2D

signal troop_departed(kind: String)
var simulation_only := false

static var Reward = preload("res://src/balanceamento/catalogo.tres").beneficios
const Settings = preload("res://src/Gerenciamento/configuracao.gd")
const DayView = preload("res://src/ui/relogio_dia.gd")
const Skills = preload("res://src/balanceamento/habilidades.gd")
const Economy = preload("res://src/Gerenciamento/economia/estoque.gd")

const Catalog = preload("res://src/balanceamento/catalogo/catalogo.gd")
const Studies = preload("res://src/Gerenciamento/pesquisas.gd")
const Production = preload("res://src/Gerenciamento/producao/fila.gd")
const CATALOG = preload("res://src/balanceamento/catalogo.tres")
const Market = preload("res://src/Gerenciamento/economia/mercado.gd")
var market: Market
const Worksites = preload("res://src/Gerenciamento/economia/construcoes_coleta.gd")
var wood := preload("res://src/Gerenciamento/economia/madeira.gd").new()
var worksites: Worksites

var economy := Economy.new()
var stock: Array[int]:
	get: return economy.stock
var sources: Array[Dictionary]:
	get: return economy.sources

@onready var map := $Mapa
@onready var hud := $Painel


var units: Array[Dictionary] = []
var next_unit_id := 1
var worker_queue: Production
var barracks_queue: Production
var studies: Studies
var selected: Array[int] = []
var houses: Array[Vector2] = []
var grid := preload("res://src/Gerenciamento/mapa/navegacao.gd").new()

var clock_time := 0.0
var match_day_time := -1.0
var dispatched := 0
var quarry_bonus := false
var skill_effects := {}
var gathering_factors: Array[float] = [1.0,1.0,1.0,1.0]

var placing_house := false
const DEFAULT_MESSAGE = "Selecione trabalhadores e clique com o botão direito em uma fonte."
var message := DEFAULT_MESSAGE
var drag_start := Vector2.ZERO
var dragging := false

func _ready() -> void:
	var error := CATALOG.validate()
	if not error.is_empty():
		push_error(error)
		preload("res://src/ui/erro.gd").present.call_deferred(self,"FEUDO-101","Falha ao carregar o Feudo",error,"src/balanceamento/catalogo.tres")
		process_mode = Node.PROCESS_MODE_DISABLED
		return
	market = Market.new(economy, CATALOG.goods)
	worksites = Worksites.new(economy, CATALOG.buildings)
	studies = Studies.new(CATALOG, economy)
	worker_queue = Production.new(CATALOG, studies, free_slots, false)
	barracks_queue = Production.new(CATALOG, studies, free_slots, true)
	barracks_queue.military_time_factor=Skills.factor(skill_effects,"training",-1.0)
	studies.research_factor=Skills.factor(skill_effects,"research",-1.0)
	for i in stock.size():
		stock[i]+=skill_effects.get("supplies",0)
		gathering_factors[i]=Skills.factor(skill_effects,"gathering")
	economy.gold+=skill_effects.get("treasury",0)
	gathering_factors[Settings.ResourceKind.WOOD]+=skill_effects.get("logging",0)/100.0
	gathering_factors[Settings.ResourceKind.IRON]+=skill_effects.get("mining",0)/100.0
	gathering_factors[Settings.ResourceKind.STONE]+=skill_effects.get("mining",0)/100.0
	worker_queue.trained.connect(spawn_trained)
	barracks_queue.trained.connect(spawn_trained)
	houses.append(Settings.STARTER_HOUSE)
	grid.rebuild(houses,units)
	for i in range(Settings.Balance.INITIAL_WORKERS+skill_effects.get("settlers",0)):
		add_unit(worker_queue.definitions.worker, Settings.WORK_POST + Vector2(45, (i - 1) * 30))
	add_unit(barracks_queue.definitions[Settings.Balance.INITIAL_SOLDIER], Settings.BUILDINGS["Quartel"] + Vector2(46, 24))
	if simulation_only: return
	map.feudo = self
	hud.feudo = self
	hud.build_ui()
	update_daylight()

func add_unit(definition: Catalog.Unit, pos: Vector2) -> void:
	var unit := {"id": next_unit_id, "gathered": 0, "worksite": Vector2i(-1, -1), "specialized": false, "source": -1, "carry": 0.0,
		"definition": definition, "soldier": definition.military, "hp": definition.health,
		"cell": null, "marching": false, "facing_left": false, "stride": float(next_unit_id)}
	if not grid.spawn(unit,pos): return
	units.append(unit)
	next_unit_id += 1

func capacity() -> int:
	return Settings.Balance.BASE_HOUSING + skill_effects.get("housing",0) + (Settings.Balance.house.vagas + studies.extra_housing) * houses.size()

func resource_totals() -> Dictionary:
	return {stock=stock, gold=economy.gold, population=population(), capacity=capacity()}

func population() -> int:
	var count := worker_queue.reserved
	for unit in units:
		if unit.hp > 0.0 and not unit.soldier:
			count += unit.definition.slots
	return count

func action_error(error_id: String, reason: String):
	message=reason
	if not simulation_only:
		preload("res://src/ui/erro.gd").present(self,error_id,"Ação recusada no Feudo",reason)

func affordable(cost: Array) -> bool:
	var missing := economy.missing_resource(cost)
	if missing < 0:
		return true
	action_error("FEUDO-102",economy.shortage(cost))
	return false

func free_slots() -> int:
	return capacity() - population()

func start_house() -> void:
	if affordable(Settings.HOUSE):
		placing_house = true
		message = "Clique em um terreno livre para construir. Esc cancela."

func build_house(pos: Vector2) -> void:
	var cell := grid.nearest(pos)
	pos=grid.center(cell)
	if not Settings.FIELD.grow(-24).has_point(pos) or Settings.EXIT_ZONE.grow(24).has_point(pos):
		action_error("FEUDO-103","Escolha um terreno dentro do feudo e fora da estrada de saída.")
		return
	if Settings.KEEP_HITBOX.grow(24).has_point(pos):
		action_error("FEUDO-104","Escolha um terreno afastado do castelo.")
		return
	for center in Settings.BUILDINGS.values():
		if pos.distance_to(center) < 55:
			action_error("FEUDO-104","Escolha um terreno afastado das construções.")
			return
	for source in sources:
		if pos.distance_to(source.pos) < 52:
			action_error("FEUDO-105","Escolha um terreno afastado das fontes de recursos.")
			return
	for house in houses:
		if pos.distance_to(house) < 44:
			action_error("FEUDO-106","Escolha um terreno afastado das outras casas.")
			return
	if not grid.is_free(cell) or units.any(func(u): return u.goal==pos):
		action_error("FEUDO-107","Este hexágono está ocupado ou reservado.")
		return
	if affordable(Settings.HOUSE):
		economy.spend(Settings.HOUSE)
		houses.append(pos)
		grid.cells.erase(cell)
		message = "Casa construída. Capacidade ampliada."
	placing_house = false

func open_window(window: Control) -> void:
	placing_house = false
	dragging = false
	hud.show_window(window)

func _unhandled_input(event: InputEvent) -> void:
	if hud.has_open_window():
		if event.is_action_pressed("ui_cancel"):
			hud.close_windows()
		return
	if event is InputEventKey and event.pressed and event.keycode == KEY_ESCAPE:
		placing_house = false
		selected.clear()
		dragging = false
	if not event is InputEventMouseButton:
		return
	var pos: Vector2 = map.get_global_transform_with_canvas().affine_inverse() * event.position
	if event.button_index == MOUSE_BUTTON_LEFT:
		if event.pressed and Settings.FIELD.has_point(pos):
			if placing_house:
				build_house(pos)
			else:
				drag_start = pos
				dragging = true
		elif not event.pressed and dragging:
			dragging = false
			select_units(pos, event.shift_pressed)
	elif event.pressed and event.button_index == MOUSE_BUTTON_RIGHT and Settings.FIELD.has_point(pos):
		placing_house = false
		command(pos)

func select_units(pos: Vector2, append: bool) -> void:
	if pos.distance_to(drag_start) <= 9:
		var source_id := source_at(pos, 30.0)
		if source_id >= 0:
			hud.gathering.source_id = source_id
			open_window(hud.gathering)
			return
	if pos.distance_to(drag_start) <= 9 and pos.distance_to(Settings.BUILDINGS["Mercado"]) < 40:
		open_window(hud.market_window)
		return
	if pos.distance_to(drag_start) <= 9 and pos.distance_to(Settings.BUILDINGS["Quartel"]) < 40:
		open_window(hud.barracks)
		return
	if pos.distance_to(drag_start) <= 9 and pos.distance_to(Settings.BUILDINGS["Academia"]) < 45:
		open_window(hud.academy)
		return
	if pos.distance_to(drag_start) <= 9 and pos.distance_to(Settings.WORK_POST) < 42:
		open_window(hud.work_post)
		return
	if pos.distance_to(drag_start) <= 9 and Settings.KEEP_HITBOX.has_point(pos):
		message = "Castelo · sede do feudo. Recrute aldeões no Posto de Trabalho."
		return
	if not append:
		selected.clear()
	if pos.distance_to(drag_start) > 9:
		var box := Rect2(drag_start, pos - drag_start).abs()
		for i in range(units.size()):
			if is_visible_in_feudo(units[i]) and box.has_point(units[i].pos) and not selected.has(i):
				selected.append(i)
		return
	var nearest := -1
	var distance := 21.0
	for i in range(units.size()):
		var candidate: float = pos.distance_to(units[i].pos)
		if is_visible_in_feudo(units[i]) and candidate < distance:
			nearest = i
			distance = candidate
	if nearest < 0:
		for house in houses:
			if pos.distance_to(house) < 23:
				message = "Casa · amplia a população."
	if nearest >= 0 and not selected.has(nearest):
		selected.append(nearest)

func source_at(pos: Vector2, radius: float) -> int:
	for i in range(sources.size()):
		if pos.distance_to(sources[i].pos) <= radius:
			return i
	return -1

func command(pos: Vector2) -> void:
	var source_id := source_at(pos, 42.0)
	var group := []
	for index in selected:
		var unit := units[index]
		if not is_visible_in_feudo(unit) or unit.get("departing", false):
			continue
		unit.source = -1
		unit.worksite = Vector2i(-1, -1)
		unit.specialized = false
		unit.carry = 0.0
		unit.gathered = 0
		if unit.soldier and Settings.EXIT_ZONE.has_point(pos):
			grid.send_out(unit)
		elif source_id >= 0 and not unit.soldier:
			send_to_source(unit,source_id)
		else:
			group.append(unit)
	if not group.is_empty():
		var targets := grid.destinations(grid.nearest(pos),group)
		for i in targets.size():
			group[i].goal=grid.center(targets[i])
	if source_id >= 0 and not selected.is_empty():
		message = "Ordem registrada em %s." % sources[source_id].label.to_lower()
	selected.assign(selected.filter(func(index: int): return units[index].source<0))

func _process(delta: float) -> void:
	advance(delta)
	if not simulation_only and match_day_time<0.0: update_daylight()
	if hud.visible and not simulation_only: hud.update_ui()
	if not simulation_only and not hud.gathering.visible: map.queue_redraw()

func update_daylight() -> void:
	var elapsed := match_day_time if match_day_time>=0.0 else clock_time
	var light := DayView.terrain_tint(elapsed)
	map.set_daylight(light)
	hud.set_daylight(elapsed,light)

func advance(delta: float) -> void:
	clock_time += delta
	worker_queue.advance(delta)
	barracks_queue.advance(delta)
	var finished := studies.advance(delta)
	if finished != "":
		message = "Pesquisa concluída · " + finished
	for i in range(units.size() - 1, -1, -1):
		var unit := units[i]
		var previous: Vector2 = unit.pos
		update_unit(unit, delta)
		if unit.soldier and crosses_exit(previous, unit.pos):
			remove_troop(i)

	wood.advance(self, delta)

func spawn_trained(definition: Catalog.Unit) -> void:
	var origin: Vector2 = Settings.BUILDINGS["Quartel"] if definition.military else Settings.WORK_POST
	add_unit(definition, origin + Vector2(38, 18 + (units.size() % 4) * 14))

func update_unit(unit: Dictionary, delta: float) -> void:
	var speed: float = unit.definition.movement_speed(grid.height)
	if unit.soldier:
		speed *= studies.march_factor
	var entering: bool = unit.cell != null and unit.source >= 0
	grid.walk(unit,speed*delta)
	if entering and unit.cell == null: unit.collection_arrival = clock_time
	if unit.source < 0 or unit.cell!=null:
		return
	if sources[unit.source].kind == Settings.ResourceKind.WOOD:
		return
	var rate := worker_rate(unit)
	unit.carry += rate * delta
	var amount := economy.collect(unit.source, int(unit.carry))
	unit.carry -= amount
	unit.gathered += amount

func gathering_rate(source_id: int) -> float:
	var source := sources[source_id]
	var rate: float = source.rate + studies.gathering_bonus[source.kind]
	return rate * Reward.QUARRY_FACTOR if quarry_bonus and source.kind == Settings.ResourceKind.STONE else rate

func is_idle_worker(unit: Dictionary) -> bool:
	return not unit.soldier and unit.hp > 0 and unit.source < 0 and unit.pos==unit.goal

func send_to_source(unit: Dictionary, source_id: int) -> void:
	if sources[source_id].kind == Settings.ResourceKind.WOOD:
		unit.wood_role = wood.next_role(units, source_id)
		unit.carry = 0.0
		unit.gathered = 0
	grid.assign_source(unit,source_id)

func assign_idle(source_id: int, limit := -1) -> void:
	var source := sources[source_id]
	var count := 0
	for unit in units:
		if count == limit:
			break
		if not is_idle_worker(unit):
			continue
		send_to_source(unit,source_id)
		count += 1
	message = "%s · trabalhadores enviados: %d" % [source.label, count]

func release_worker(source_id: int, worker_id: int) -> void:
	for unit in units:
		if unit.id == worker_id and unit.source == source_id:
			if unit.cell==null and not grid.spawn(unit,unit.pos): return
			if unit.get("wood_cargo", 0.0) > 0 and sources[source_id].kind == Settings.ResourceKind.WOOD:
				var post := wood.station(unit, worksites, wood.POST)
				wood.piles[post] = wood.piles.get(post, 0.0) + unit.wood_cargo
			for key in ["wood_cargo", "wood_pos", "wood_activity", "wood_path", "wood_target", "wood_layout"]: unit.erase(key)
			unit.source = -1
			unit.worksite = Vector2i(-1, -1)
			unit.specialized = false
			unit.goal = grid.center(unit.cell)
			unit.carry = 0.0
			unit.gathered = 0
			return

func crosses_exit(start: Vector2, end: Vector2) -> bool:
	var zone := Settings.EXIT_ZONE
	if zone.has_point(start) or zone.has_point(end):
		return true
	var corners := [zone.position, Vector2(zone.end.x, zone.position.y),
		zone.end, Vector2(zone.position.x, zone.end.y)]
	for i in range(4):
		if Geometry2D.segment_intersects_segment(start, end, corners[i], corners[(i + 1) % 4]) != null:
			return true
	return false

func remove_troop(index: int) -> void:
	var kind: String = units[index].definition.id
	grid.release(units[index])
	units.remove_at(index)
	selected.erase(index)
	for i in range(selected.size()):
		if selected[i] > index:
			selected[i] -= 1
	dispatched += 1
	troop_departed.emit(kind)
	message = "Soldado enviado ao campo de batalha."

func dispatch() -> void:
	var count := 0
	for unit in units:
		if unit.soldier and unit.hp > 0 and not unit.get("departing", false):
			grid.send_out(unit)
			count += 1
	message = "%d soldado(s) seguindo para fora do feudo." % count

func worker_rate(unit: Dictionary) -> float:
	var kind: int = sources[unit.source].kind
	return (gathering_rate(unit.source) + worksites.bonus(unit))*gathering_factors[kind]

func worksite_workers(source_id: int, tile: Vector2i) -> Array[Dictionary]:
	var result: Array[Dictionary] = []
	if worksites.sites(source_id).has(tile):
		for unit in units:
			if unit.hp > 0 and unit.worksite == tile and unit.source == source_id:
				result.append(unit)
	return result

func assign_worksite(source_id: int, tile: Vector2i) -> void:
	if not worksites.sites(source_id).has(tile):
		return
	if worksite_workers(source_id, tile).size() >= worksites.definition_at(source_id, tile).vagas:
		return
	for unit in units:
		if is_idle_worker(unit):
			send_to_source(unit,source_id)
			unit.worksite = tile
			if sources[source_id].kind == Settings.ResourceKind.WOOD:
				var index := worksites.options(source_id).find(worksites.definition_at(source_id, tile))
				if index == wood.POST: unit.wood_role = 0
				elif wood.is_mill(worksites.definition_at(source_id,tile)): unit.wood_role = 2
				elif worksites.definition_at(source_id,tile).id == "esteira": unit.wood_role = 1
			unit.specialized = false
			unit.gathered = 0
			unit.carry = 0.0
			return

func specialize_worker(source_id: int, tile: Vector2i, worker_id: int) -> void:
	for unit in worksite_workers(source_id, tile):
		if unit.id == worker_id:
			unit.specialized = true
			return

func is_visible_in_feudo(unit: Dictionary) -> bool:
	return unit.hp > 0 and unit.cell!=null

func workers_at_source(source_id: int) -> int:
	var count := 0
	for unit in units:
		if unit.hp > 0 and not unit.soldier and unit.source == source_id:
			count += 1
	return count
