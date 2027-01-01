extends RefCounted

const Settings = preload("res://src/Gerenciamento/configuracao.gd")
const Economy = preload("res://src/Gerenciamento/economia/estoque.gd")
const Good = preload("res://src/balanceamento/catalogo/recurso.gd")
const DISPLAY_ORDER = [
	Settings.ResourceKind.WOOD, Settings.ResourceKind.STONE,
	Settings.ResourceKind.IRON, Settings.ResourceKind.FOOD
]

var economy: Economy
var goods: Array[Good]

func _init(stock: Economy, definitions: Array[Good]) -> void:
	economy = stock
	goods = definitions

func affordable(kind: int) -> int:
	if kind < 0 or kind >= goods.size() or goods[kind].buy_price <= 0:
		return 0
	return economy.gold / goods[kind].buy_price

func can_sell(kind: int, quantity: int) -> bool:
	return kind >= 0 and kind < goods.size() and goods[kind].sell_price > 0 and quantity > 0 and quantity <= economy.stock[kind]

func sell(kind: int, quantity: int) -> int:
	if not can_sell(kind, quantity):
		return 0
	var earned: int = goods[kind].sell_price * quantity
	economy.stock[kind] -= quantity
	economy.gold += earned
	return earned

func can_buy(kind: int, quantity: int) -> bool:
	return quantity > 0 and quantity <= affordable(kind)

func buy(kind: int, quantity: int) -> int:
	if not can_buy(kind, quantity):
		return 0
	var paid: int = goods[kind].buy_price * quantity
	economy.gold -= paid
	economy.stock[kind] += quantity
	return paid
