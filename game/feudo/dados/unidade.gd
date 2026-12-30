class_name UnidadeFeudo
extends "res://game/feudo/dados/definicao.gd"

@export_group("Unidade")
@export var military := true
@export var sprite: Texture2D
@export_range(1, 1000) var health := 68
@export_range(1, 1000) var speed := 103
@export_range(1, 100) var slots := 1
