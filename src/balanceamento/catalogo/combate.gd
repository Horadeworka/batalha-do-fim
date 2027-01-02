extends Resource

const Defense = preload("defesa.gd")
const Day = preload("../../tempo/ciclo_dia.gd")
@export_range(0,9) var index: int
@export_range(0,10000) var power: int
@export_range(1,100) var reach: int
@export var mounted: bool
@export var can_heal := false
@export var alignment: Day.Alignment = Day.Alignment.NEUTRAL
@export_range(0.01,60,0.01) var attack_delay: float
@export var damage_factor := 1.0
@export var against_mounted := 1.0
@export var defenses: Array[Defense] = []

func day_damage_multiplier(lawful_bonus: float) -> float:
	return Day.damage_multiplier(alignment,lawful_bonus)

# A ordem de edição das defesas no Inspetor é livre.
func defense_at(terrain_index: int) -> int:
	for entry in defenses:
		if entry.terrain.index == terrain_index:
			return entry.percent
	assert(false, "Terreno ausente nas defesas da unidade")
	return 0
