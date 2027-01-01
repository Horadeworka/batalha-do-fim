extends Resource

@export_range(0,10000) var comida: int
@export_range(0,10000) var madeira: int
@export_range(0,10000) var ferro: int
@export_range(0,10000) var pedra: int
@export_range(1,1000) var vagas: int

func cost() -> Array[int]:
	return [comida,madeira,ferro,pedra]
