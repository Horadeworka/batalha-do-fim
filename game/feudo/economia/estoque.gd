extends RefCounted

var stock: Array[int] = [110, 75, 30, 20]
const Settings = preload("res://game/feudo/configuracao.gd")
var sources: Array[Dictionary] = []
var gold := 0

func _init() -> void:
	sources.assign(Settings.SOURCES)

func missing_resource(cost: Array) -> int:
	for index in range(stock.size()):
		if stock[index] < cost[index]:
			return index
	return -1

func spend(cost: Array) -> bool:
	if missing_resource(cost) >= 0:
		return false
	for index in range(stock.size()):
		stock[index] -= cost[index]
	return true

func collect(source_index: int, requested: int) -> int:
	var source := sources[source_index]
	var amount := maxi(requested, 0)
	stock[source.kind] += amount
	return amount


func shortage(cost: Array) -> String:
	var missing := missing_resource(cost)
	if missing < 0:
		return ""
	return "Falta %d de %s" % [cost[missing] - stock[missing], Settings.NAMES[missing].to_lower()]

