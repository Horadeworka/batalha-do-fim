class_name ConfiguracaoConstrucaoColeta
extends Resource

@export var id: String
@export var source: String
@export var terrain: String
@export_range(0,100,0.01) var bonus: float
@export var partner_id: String
@export var sprite: Texture2D
@export var titulo := "Serraria"
@export var especialidade := "Serrador"

@export_range(0, 1000) var madeira := 35
@export_range(0, 1000) var pedra := 10
@export_range(0, 1000) var ferro := 0
@export_range(0, 1000) var comida := 0
@export_range(1, 20) var vagas := 2
@export_range(0.0, 100.0, 0.1) var bonus_por_aldeao := 1.0
@export_range(0.0, 100.0, 0.1) var bonus_especializacao := 1.0

func cost() -> Array[int]:
	return [comida, madeira, ferro, pedra]
