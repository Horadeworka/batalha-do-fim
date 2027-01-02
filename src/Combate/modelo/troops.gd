extends RefCounted
const CATALOG = preload("res://src/balanceamento/catalogo.tres")
# IDs de protocolo e posições do atlas são estáveis entre clientes.
static var COUNT = CATALOG.CLASSES.size()
const Definition = preload("res://src/balanceamento/catalogo/unidade.gd")
const Stats = preload("res://src/balanceamento/catalogo/combate.gd")
const Skills = preload("res://src/balanceamento/habilidades.gd")
static var GUARDIAN = CATALOG.CLASSES.find("guardian")
static var TROOPS: Dictionary[String, int] = {}
static var _definitions: Array[Definition] = []

static func _static_init():
	_definitions.resize(COUNT)
	for unit in CATALOG.units + CATALOG.special:
		if not unit or not unit.combat: continue
		var index = unit.combat.index
		if index < 0 or index >= COUNT: continue
		_definitions[index] = unit
		if unit in CATALOG.units: TROOPS[unit.id] = index
	_definitions.make_read_only()
	TROOPS.make_read_only()

static func definition(kind: int) -> Definition:
	return _definitions[kind]

static func empty_counts():
	var counts = []
	counts.resize(COUNT)
	counts.fill(0)
	return counts

class Unit:
	var net_id = 0
	var pos := Vector2.ZERO
	var facing_left := false
	var marching := false
	var stride := 0.0
	var definition: Definition
	var stats: Stats
	var kind: int:
		get: return stats.index
	var team: int
	var hp: float
	var max_health: float
	var attack_factor := 1.0
	var march_factor := 1.0
	var route_factor := 1.0
	var maneuver_factor := 1.0
	var cell=null
	var goal=null
	var target=null
	var delay=randf()
	var location := Vector2.ZERO
	var reload_left := 0.0
	var frozen_until := 0.0
	var boost := 1.0

	func _init(troop: Definition, side: int, effects: Dictionary):
		definition = troop
		stats = troop.combat
		team = side
		max_health = troop.health*Skills.factor(effects,"vitality")
		hp = max_health
		attack_factor = Skills.factor(effects,"offense")
		march_factor = Skills.factor(effects,"march")
		route_factor = Skills.factor(effects,"route")
		maneuver_factor = Skills.factor(effects,"maneuver")

	func movement_speed(scale: float, strategic := false) -> float:
		var speed := definition.movement_speed(scale)*march_factor
		return speed*route_factor if strategic else speed*maneuver_factor

	func receive_damage(amount: float, terrain: int) -> void:
		hp -= amount * (1.0 - stats.defense_at(terrain) / 100.0)

	func apply_attack(target_unit: Unit, terrain: int, lawful_bonus := 0.0) -> void:
		var power := stats.power * boost
		if team == target_unit.team:
			if stats.can_heal:
				target_unit.hp = minf(target_unit.max_health, target_unit.hp + power)
			return
		if target_unit.stats.mounted:
			power *= stats.against_mounted
		target_unit.receive_damage(power * attack_factor * stats.damage_factor * stats.day_damage_multiplier(lawful_bonus), terrain)

static func create(kind: int, team: int, effects: Dictionary = {}) -> Unit:
	return Unit.new(definition(kind), team, effects)
