extends RefCounted

const Economy = preload("res://game/feudo/economia/estoque.gd")
const Config = preload("res://game/feudo/dados/construcao_coleta.gd")
const Terrain = preload("res://game/feudo/dados/terrenos_coleta.gd")
const Variants = preload("res://game/feudo/dados/variantes_coleta.json")

const TERRAIN_NAMES = {"F": "floresta", "M": "rocha", "H": "colina", "I": "serra",
	"A": "cultivo", "P": "pastagem", "S": "pastagem seca", "G": "grama livre", "R": "estrada"}
const MAX_TERRAIN_NEIGHBORS := 3
const LINK_BONUS := 0.8

var economy: Economy
var catalogs := {}
var rules := {}
var buildings := {}
var placement_bonuses := {}

func _init(stock: Economy, definitions: Dictionary) -> void:
	economy = stock
	for source in economy.sources:
		var options: Array[Config] = [definitions[source.label]]
		var entries: Array = Variants.data[source.label]
		for entry in entries.slice(1):
			var config := Config.new()
			config.titulo = entry.title
			config.especialidade = entry.role
			config.madeira = int(entry.madeira)
			config.pedra = int(entry.pedra)
			config.ferro = int(entry.ferro)
			config.vagas = int(entry.vagas)
			config.bonus_por_aldeao = entry.base
			config.bonus_especializacao = entry.esp
			options.append(config)
		catalogs[source.label] = options
		for i in range(options.size()):
			var sprite_path: String = entries[i].get("sprite", "")
			if not options[i].sprite and not sprite_path.is_empty():
				options[i].sprite = load(sprite_path) as Texture2D
			rules[options[i]] = {"terrain": entries[i].terrain, "bonus": entries[i].bonus,
				"partner": options[int(entries[i].partner)]}

func options(source_id: int) -> Array[Config]:
	return catalogs[economy.sources[source_id].label]

func definition_at(source_id: int, tile: Vector2i) -> Config:
	return sites(source_id).get(tile)

func sites(source_id: int) -> Dictionary:
	return buildings.get(source_id, {})

func terrain_at(source_id: int, tile: Vector2i) -> String:
	var rows: Array = Terrain.LAYOUTS[economy.sources[source_id].label]
	if tile.y < 0 or tile.y >= rows.size() or tile.x < 0 or tile.x >= rows[tile.y].length():
		return ""
	return rows[tile.y][tile.x]

func neighbors(tile: Vector2i) -> Array[Vector2i]:
	var offset := -1 if tile.x % 2 == 0 else 1
	return [tile + Vector2i(0, -1), tile + Vector2i(0, 1), tile + Vector2i(-1, 0),
		tile + Vector2i(1, 0), tile + Vector2i(-1, offset), tile + Vector2i(1, offset)]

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
	if terrain_at(source_id, tile) != "G":
		return "Escolha um hexágono de grama livre."
	if sites(source_id).has(tile):
		return "Já existe uma construção neste lote."
	if config not in options(source_id):
		return "Construção indisponível nesta área."
	return economy.shortage(config.cost())

func build(source_id: int, tile: Vector2i, config: Config) -> bool:
	if not construction_block(source_id, tile, config).is_empty() or not economy.spend(config.cost()):
		return false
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
	return true

func bonus(unit: Dictionary) -> float:
	var config := definition_at(unit.source, unit.worksite)
	if not config:
		return 0.0
	return config.bonus_por_aldeao + placement_bonuses[unit.source][unit.worksite] + (
		config.bonus_especializacao if unit.specialized else 0.0)
