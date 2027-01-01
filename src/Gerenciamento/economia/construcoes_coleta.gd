extends RefCounted
static var Balance = preload("res://src/balanceamento/catalogo.tres").coleta

const Economy = preload("res://src/Gerenciamento/economia/estoque.gd")
const Config = preload("res://src/balanceamento/gerenciamento/construcao_coleta.gd")
const Terrain = preload("res://src/Gerenciamento/mapa/terrenos_coleta.gd")


const TERRAIN_NAMES = {"F": "floresta", "M": "rocha", "H": "colina", "I": "serra",
	"A": "cultivo", "P": "pastagem", "S": "pastagem seca", "G": "grama livre", "R": "estrada"}
static var MAX_TERRAIN_NEIGHBORS = Balance.MAX_TERRAIN_NEIGHBORS
static var LINK_BONUS = Balance.LINK_BONUS

var economy: Economy
var catalogs := {}
var rules := {}
var buildings := {}
var placement_bonuses := {}

func _init(stock: Economy, buildings_data: Array) -> void:
	economy = stock
	for source in economy.sources:
		var options: Array[Config] = []
		var base = buildings_data.filter(func(item): return item.source==source.label)
		var by_id := {}
		for entry in base:
			options.append(entry)
			by_id[entry.id] = entry
		catalogs[source.label] = options
		for i in options.size():
			var entry = base[i]
			rules[options[i]] = {"terrain":entry.terrain,"bonus":entry.bonus,"partner":by_id[entry.partner_id]}

func options(source_id: int) -> Array[Config]:
	return catalogs[economy.sources[source_id].label]

const MILL_ID := "serra-longitudinal"
const MODULES := ["refilamento","estufa","tratamento"]

func anchor(source: int, cell: Vector2i) -> Vector2i:
	var local := sites(source)
	if source == 0 and not local.has(cell):
		for adjacent in neighbors(cell):
			if local.has(adjacent) and local[adjacent].id == MILL_ID: return adjacent
	return cell

func footprint(cell: Vector2i, config: Config) -> Array[Vector2i]:
	var result: Array[Vector2i] = [cell]
	if config.id == MILL_ID: result.append_array(neighbors(cell))
	return result

func adjacent_mills(source: int, tile: Vector2i) -> Array:
	var result := []
	var local := sites(source)
	for cell in local:
		if local[cell].id == MILL_ID and preload("res://src/movimento/grade.gd").distance(cell,tile)==2: result.append(cell)
	return result

func module_count(source: int, center: Vector2i) -> int:
	var types := {}
	var local := sites(source)
	for cell in local:
		if local[cell].id in MODULES and preload("res://src/movimento/grade.gd").distance(center,cell)==2:
			types[local[cell].id] = true
	return types.size()

func definition_at(source_id: int, tile: Vector2i) -> Config:
	return sites(source_id).get(anchor(source_id,tile))

func sites(source_id: int) -> Dictionary:
	return buildings.get(source_id, {})

func terrain_at(source_id: int, tile: Vector2i) -> String:
	var rows: Array = Terrain.LAYOUTS[economy.sources[source_id].label]
	if tile.y < 0 or tile.y >= rows.size() or tile.x < 0 or tile.x >= rows[tile.y].length():
		return ""
	return rows[tile.y][tile.x]

func neighbors(tile: Vector2i) -> Array[Vector2i]:
	return preload("res://src/movimento/grade.gd").neighbors(tile)

func placement(source_id: int, tile: Vector2i, config: Config) -> Dictionary:
	var rule: Dictionary = rules[config]
	var local := sites(source_id)
	var matching := 0
	var linked := false
	for adjacent in neighbors(tile):
		if terrain_at(source_id, adjacent) == rule.terrain and not local.has(adjacent):
			matching += 1
		if local.get(adjacent) == rule.partner:
			linked = true
	return {"terrain": mini(matching, MAX_TERRAIN_NEIGHBORS) * rule.bonus,
		"link": LINK_BONUS if linked else 0.0}

func placement_hint(source_id: int, tile: Vector2i, config: Config) -> String:
	var rule: Dictionary = rules[config]
	var effect := placement(source_id, tile, config)
	return "%s: +%.2f/s (até %d vizinhos) · %s: +%.2f/s\nNeste lote: terreno +%.2f/s e parceria +%.2f/s" % [
		TERRAIN_NAMES[rule.terrain], rule.bonus, MAX_TERRAIN_NEIGHBORS,
		rule.partner.titulo, LINK_BONUS, effect.terrain, effect.link]

func construction_block(source_id: int, tile: Vector2i, config: Config) -> String:
	if config.id == "posto-de-lenhadores":
		if terrain_at(source_id, tile) != "F": return "O posto de corte exige floresta."
	elif terrain_at(source_id, tile) != "G":
		return "Escolha um hexágono de grama livre."
	for cell in footprint(tile,config):
		if config.id == MILL_ID and terrain_at(source_id,cell) != "G":
			return "A serra precisa de sete gramados: o centro e os seis vizinhos."
		if definition_at(source_id,cell): return "O espaço já está ocupado."
	if config.id in MODULES and adjacent_mills(source_id,tile).is_empty():
		return "Encoste a estação na borda de uma serra de toras."
	if config not in options(source_id):
		return "Construção indisponível nesta área."
	return economy.shortage(config.cost())

func build(source_id: int, tile: Vector2i, config: Config) -> bool:
	if not construction_block(source_id, tile, config).is_empty() or not economy.spend(config.cost()):
		return false
	place(source_id, tile, config)
	return true

func place(source_id: int, tile: Vector2i, config: Config) -> void:
	if not buildings.has(source_id):
		buildings[source_id] = {}
		placement_bonuses[source_id] = {}
	var local := sites(source_id)
	local[tile] = config
	var affected := neighbors(tile)
	affected.append(tile)
	for cell in affected:
		if local.has(cell):
			var effect := placement(source_id, cell, local[cell])
			placement_bonuses[source_id][cell] = effect.terrain + effect.link

func bonus(unit: Dictionary) -> float:
	var config := definition_at(unit.source, unit.worksite)
	if not config:
		return 0.0
	return config.bonus_por_aldeao + placement_bonuses[unit.source][unit.worksite] + (
		config.bonus_especializacao if unit.specialized else 0.0)
