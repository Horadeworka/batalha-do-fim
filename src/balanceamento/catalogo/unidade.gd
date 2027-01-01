class_name UnidadeFeudo
extends "res://src/balanceamento/catalogo/definicao.gd"

@export_group("Unidade")
@export var military := true
@export var sprite: Texture2D
@export_range(1, 10000) var health: int
## Tempo base de deslocamento entre os centros de dois hexágonos vizinhos.
@export_range(0.01, 60, 0.01) var step_seconds: float
@export_range(1, 100) var slots := 1

const Combat = preload("combate.gd")
@export_multiline var description: String
@export_group("Combate")
@export var combat: Combat

func movement_speed(hex_height: float) -> float:
	return hex_height / step_seconds
