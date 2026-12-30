extends RefCounted

const Settings = preload("res://game/feudo/configuracao.gd")
const Economy = preload("res://game/feudo/economia/estoque.gd")
const Prices = preload("res://game/feudo/dados/precos_mercado.gd")

var economy: Economy
var prices: Dictionary
var purchase_prices: Dictionary

func _init(stock: Economy, table: Prices) -> void:
	economy = stock
	prices = {
		Settings.ResourceKind.WOOD: table.madeira,
		Settings.ResourceKind.STONE: table.pedra,
		Settings.ResourceKind.IRON: table.ferro,
		Settings.ResourceKind.FOOD: table.comida
	}
	purchase_prices = {
		Settings.ResourceKind.WOOD: table.compra_madeira,
		Settings.ResourceKind.STONE: table.compra_pedra,
		Settings.ResourceKind.IRON: table.compra_ferro,
		Settings.ResourceKind.FOOD: table.compra_comida
	}

func can_sell(kind: int, quantity: int) -> bool:
	return prices.get(kind, 0) > 0 and quantity > 0 and quantity <= economy.stock[kind]

func sell(kind: int, quantity: int) -> int:
	if not can_sell(kind, quantity):
		return 0
	var earned: int = prices[kind] * quantity
	economy.stock[kind] -= quantity
	economy.gold += earned
	return earned

func can_buy(kind: int, quantity: int) -> bool:
	var price: int = purchase_prices.get(kind, 0)
	return price > 0 and quantity > 0 and quantity <= economy.gold / price

func buy(kind: int, quantity: int) -> int:
	if not can_buy(kind, quantity):
		return 0
	var paid: int = purchase_prices[kind] * quantity
	economy.gold -= paid
	economy.stock[kind] += quantity
	return paid
