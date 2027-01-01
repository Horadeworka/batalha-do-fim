extends Resource

@export var CAPACITY: int
@export var RESET_SECONDS: float
@export var CAPTURE_SECONDS: float
@export var COMBAT_RATE: float
@export var NORMAL_GROUPS: int
@export var EXTRA_GROUPS: int
@export var MARCH_SPEED: int
@export var CART_SPEED: int
@export var SIM_BOT_INTERVAL: int
@export var SIM_BOT_COUNTS: Dictionary[String,int] = {}

var MAX_UNITS: int:
	get: return CAPACITY * EXTRA_GROUPS
