extends Resource

@export var id: String
@export var title: String
@export_range(0.1, 3600, 0.1, "or_greater") var seconds := 1.0
@export var requires: Array[String] = []
@export_group("Custo")
@export_range(0, 10000) var food := 0
@export_range(0, 10000) var wood := 0
@export_range(0, 10000) var iron := 0
@export_range(0, 10000) var stone := 0

func cost() -> Array[int]:
	return [food, wood, iron, stone]
