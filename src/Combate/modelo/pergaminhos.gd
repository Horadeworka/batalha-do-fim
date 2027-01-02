extends RefCounted

enum Kind { FREEZE, BURN, WIND }

const DEFINITIONS = [
	{title="Congelar", radius=104.0, duration=3.0, description="Imobiliza e impede ataques."},
	{title="Queimar", radius=116.0, duration=4.0, description="Causa dano contínuo na área."},
	{title="Explosão de vento", radius=120.0, duration=0.85, description="Empurra tropas para fora do centro."}
]
const BURN_RATE := 8.0
const WIND_DISTANCE := 145.0
var active: Array = []
var now := 0.0

static func starting_stock() -> Array[int]:
	return [1,1,1]

static func valid(kind: int) -> bool:
	return kind>=0 and kind<DEFINITIONS.size()

func launch(arena, kind: int, point: Vector2, time: float) -> void:
	var definition: Dictionary = DEFINITIONS[kind]
	active.append({kind=kind,point=point,started=time})
	match kind:
		Kind.FREEZE:
			for unit in arena.units:
				if unit.hp>0 and point.distance_squared_to(unit.location)<=definition.radius*definition.radius:
					unit.frozen_until=maxf(unit.frozen_until,time+definition.duration)
		Kind.WIND:
			push_units(arena,point,definition.radius)

func advance(arena, time: float, dt: float, damage_enabled: bool) -> void:
	now=time
	if active.is_empty(): return
	if damage_enabled:
		var burns := active.filter(func(event): return event.kind==Kind.BURN)
		if not burns.is_empty(): burn_units(arena,burns,time,dt)
	active=active.filter(func(event): return event.started+DEFINITIONS[event.kind].duration>time)

func burn_units(arena, burns: Array, time: float, dt: float) -> void:
	var definition: Dictionary = DEFINITIONS[Kind.BURN]
	var radius_squared: float = definition.radius*definition.radius
	for unit in arena.units:
		if unit.hp<=0: continue
		var exposure := 0.0
		for zone in burns:
			if zone.point.distance_squared_to(unit.location)>radius_squared: continue
			var finish: float = zone.started+definition.duration
			var overlap := minf(time,finish)-maxf(time-dt,zone.started)
			exposure=maxf(exposure,overlap)
		if exposure>0.0:
			unit.receive_damage(BURN_RATE*exposure,arena.terrain[arena.motion.sample(unit.location)])

func push_units(arena, point: Vector2, radius: float) -> void:
	var targets: Array = arena.units.filter(func(u):
		return u.hp>0 and point.distance_squared_to(u.location)<=radius*radius)
	if targets.is_empty(): return
	# Abre espaço a partir da borda antes de empurrar quem está no centro.
	targets.sort_custom(func(a,b): return point.distance_squared_to(a.location)>point.distance_squared_to(b.location))
	var motion = arena.motion
	motion.begin_step(arena.units,0.0)
	for unit in targets:
		var from: Vector2 = unit.location
		var direction := point.direction_to(from)
		if direction==Vector2.ZERO: direction=Vector2.from_angle(TAU*(unit.net_id%16)/16.0)
		var end: Vector2 = (from+direction*WIND_DISTANCE).clamp(motion.low,motion.high)
		if not motion.clear_segment(unit,from,end):
			var free := 0.0
			var blocked := 1.0
			for attempt in 10:
				var middle := (free+blocked)*0.5
				if motion.clear_segment(unit,from,from.lerp(end,middle)): free=middle
				else: blocked=middle
			end=from.lerp(end,free)
		motion.move_unit(unit,end)
		motion.forget(unit)
	arena.refresh_occupied()
