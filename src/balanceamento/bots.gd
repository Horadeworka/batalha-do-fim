extends Resource

@export var DECISION_INTERVAL: float
@export var MINIMUM_GROUP: int
enum Priority { COMIDA, MADEIRA, FERRO, PEDRA }
@export var WORKER_PRIORITIES: Array[Priority] = []
@export var MILITARY_UNIT: String
