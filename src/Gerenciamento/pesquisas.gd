extends RefCounted

const Catalog = preload("res://src/balanceamento/catalogo/catalogo.gd")
const Economy = preload("res://src/Gerenciamento/economia/estoque.gd")

var technologies := {}
var completed: Array[String] = []
var active := ""
var remaining := 0.0
var economy: Economy

var extra_housing := 0
var research_factor := 1.0
var march_factor := 1.0
var military_seconds_saved := 0.0
var gathering_bonus := [0.0, 0.0, 0.0, 0.0]

func _init(catalog: Catalog, stock: Economy) -> void:
	economy = stock
	for tech in catalog.technologies:
		technologies[tech.id] = tech

func duration(id: String) -> float:
	return technologies[id].seconds * research_factor

func prerequisite_error(requirements: Array[String]) -> String:
	var missing := PackedStringArray()
	for id in requirements:
		if id not in completed:
			missing.append(technologies[id].title)
	return "" if missing.is_empty() else "Requer " + ", ".join(missing)

func blocked_reason(id: String) -> String:
	if not technologies.has(id):
		return "Pesquisa desconhecida"
	if id in completed:
		return "Concluída"
	if active == id:
		return "Em estudo · %.1f s" % remaining
	var tech: Catalog.Technology = technologies[id]
	var reason := prerequisite_error(tech.requires)
	if not reason.is_empty():
		return reason
	if not active.is_empty():
		return "Academia ocupada"
	return economy.shortage(tech.cost())

func start(id: String) -> void:
	if not blocked_reason(id).is_empty():
		return
	if economy.spend(technologies[id].cost()):
		active = id
		remaining = duration(id)

func advance(delta: float) -> String:
	if active.is_empty():
		return ""
	remaining = maxf(remaining - delta, 0)
	if remaining > 0:
		return ""
	var tech: Catalog.Technology = technologies[active]
	completed.append(active)
	active = ""
	extra_housing += tech.extra_housing
	research_factor *= tech.research_factor
	march_factor *= tech.march_factor
	military_seconds_saved += tech.military_seconds_saved
	var bonuses := [tech.extra_food, tech.extra_wood, tech.extra_iron, tech.extra_stone]
	for i in range(bonuses.size()):
		gathering_bonus[i] += bonuses[i]
	return tech.title
