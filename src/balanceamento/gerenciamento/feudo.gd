extends Resource

const House = preload("../catalogo/casa.gd")
@export var house: House
@export var INITIAL_GOLD: int
@export var INITIAL_WORKERS: int
@export var INITIAL_SOLDIER: String
@export var BASE_HOUSING: int
@export var RATES: Dictionary[String, float] = {}
