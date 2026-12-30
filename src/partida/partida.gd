extends RefCounted

# Limite de integração. Cada sessão recebe uma instância nova.
var token: String
var roster: Dictionary

func _init(room: String, generation: int, players: Dictionary):
	token = "%s/%d" % [room, generation]
	roster = players.duplicate(true)

func accepts(source: int, role: String, match_token: String) -> bool:
	return token == match_token and roster.has(source) and roster[source].role == role
