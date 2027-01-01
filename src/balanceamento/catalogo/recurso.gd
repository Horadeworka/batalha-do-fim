extends Resource
@export var id: String
@export var title: String
@export_multiline var description: String
@export var icon: Texture2D
@export_range(0,100000) var initial_stock: int

@export_group("Mercado")
@export_range(1, 1000, 1, "or_greater") var sell_price: int
@export_range(1, 1000, 1, "or_greater") var buy_price: int
