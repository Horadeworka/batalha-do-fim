extends RefCounted

const Catalog = preload("res://src/balanceamento/catalogo/catalogo.gd")
const Studies = preload("res://src/Gerenciamento/pesquisas.gd")

signal trained(unit: Catalog.Unit)

class Order:
	var unit: Catalog.Unit
	var duration: float
	var left: float

	func _init(definition: Catalog.Unit, seconds: float) -> void:
		unit = definition
		duration = seconds
		left = seconds

var definitions := {}
var orders: Array[Order] = []
var reserved := 0
var uses_population := true
var studies: Studies
var free_slots: Callable
var military_time_factor := 1.0

func _init(catalog: Catalog, research: Studies, vacancies: Callable, military: bool) -> void:
	studies = research
	free_slots = vacancies
	uses_population = not military
	for unit in catalog.units:
		if unit.military == military:
			definitions[unit.id] = unit

func duration(unit: Catalog.Unit) -> float:
	if unit.military:
		return maxf(0.1,(unit.seconds - studies.military_seconds_saved)*military_time_factor)
	return unit.seconds

func blocked_reason(id: String) -> String:
	if not definitions.has(id):
		return "Unidade desconhecida"
	var unit: Catalog.Unit = definitions[id]
	var reason := studies.prerequisite_error(unit.requires)
	if not reason.is_empty():
		return reason
	if uses_population and free_slots.call() < unit.slots:
		return "Sem vagas. Construa uma casa."
	return studies.economy.shortage(unit.cost())

func enqueue(id: String) -> String:
	var reason := blocked_reason(id)
	if not reason.is_empty():
		return reason
	var unit: Catalog.Unit = definitions[id]
	if not studies.economy.spend(unit.cost()):
		return "Recursos insuficientes"
	if uses_population:
		reserved += unit.slots
	orders.append(Order.new(unit, duration(unit)))
	return ""

func advance(delta: float) -> void:
	while not orders.is_empty() and delta > 0:
		var order := orders[0]
		var elapsed := minf(delta, order.left)
		order.left -= elapsed
		delta -= elapsed
		if order.left <= 0:
			orders.pop_front()
			if uses_population:
				reserved -= order.unit.slots
			trained.emit(order.unit)
