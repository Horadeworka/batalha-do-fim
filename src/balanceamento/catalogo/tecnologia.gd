class_name TecnologiaFeudo
extends "res://src/balanceamento/catalogo/definicao.gd"

@export_group("Pesquisa")
@export var branch: String
@export_multiline var description: String
@export_group("Efeitos")
@export var extra_housing := 0
@export var extra_wood := 0.0
@export var extra_iron := 0.0
@export var extra_stone := 0.0
@export var extra_food := 0.0
@export_range(0.01, 10.0) var research_factor := 1.0
@export_range(0.01, 10.0) var march_factor := 1.0
@export var military_seconds_saved := 0.0
