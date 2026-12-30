class_name CatalogoFeudo
extends Resource

const Technology = preload("res://game/feudo/dados/tecnologia.gd")
const Unit = preload("res://game/feudo/dados/unidade.gd")

@export var technologies: Array[Technology] = []
@export var units: Array[Unit] = []

func validate() -> String:
	var dependencies := {}
	for tech in technologies:
		if not tech or tech.branch.is_empty() or tech.id.is_empty() or dependencies.has(tech.id):
			return "Pesquisa inválida ou repetida."
		dependencies[tech.id] = tech.requires
	var seen := {}
	for unit in units:
		if not unit or not unit.sprite or unit.id.is_empty() or seen.has(unit.id):
			return "Unidade inválida ou repetida."
		seen[unit.id] = true
		for required in unit.requires:
			if not dependencies.has(required):
				return "Pré-requisito ausente em " + unit.id
	if not seen.has("worker") or not seen.has("spearman"):
		return "Faltam unidades iniciais do feudo."
	var unlocked := {}
	while not dependencies.is_empty():
		var previous := dependencies.size()
		for id in dependencies.keys():
			if dependencies[id].all(func(required: String): return unlocked.has(required)):
				unlocked[id] = true
				dependencies.erase(id)
		if previous == dependencies.size():
			return "Pré-requisitos ausentes ou circulares em " + str(dependencies.keys())
	return ""
