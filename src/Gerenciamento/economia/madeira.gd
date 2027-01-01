extends RefCounted
static var Balance = preload("res://src/balanceamento/catalogo.tres").madeira

const ROLES := ["Corte", "Transporte", "Processamento"]
const POST := 0
const MILL := 2
var routes := preload("res://src/Gerenciamento/mapa/caminhos_madeira.gd").new()
static var LOAD = Balance.LOAD
var manual_cut := Vector2i(-1,-1)
var manual_saw := Vector2i(-1,-1)
static var MANUAL_RATE = Balance.MANUAL_RATE
const NONE := Vector2i(-1, -1)
var grid := preload("res://src/movimento/grade.gd").new(Vector2(50,40),32)
var piles := {}
var bins := {}
var logs: float:
	get: return total(piles)
var delivered: float:
	get: return total(bins)
var finished := 0.0
var shipments: Array = []
var belt_modes := {}
const PORT_MODES := ["Automática","Vertical","Diagonal ↘","Diagonal ↗"]
# A mesma lista de portas alimenta o desenho, a busca de caminhos e o movimento das toras.
func allows(cell: Vector2i, other: Vector2i) -> bool:
	var mode: int = belt_modes.get(cell,0)
	if mode == 0: return true
	var delta := grid.center(other) - grid.center(cell)
	if mode == 1: return is_zero_approx(delta.x)
	return not is_zero_approx(delta.x) and (delta.x * delta.y > 0 if mode == 2 else delta.x * delta.y < 0)

func ports(cell: Vector2i, worksites) -> Array:
	var result := []
	for neighbor in grid.neighbors(cell):
		if not allows(cell,neighbor): continue
		var config = worksites.definition_at(0,neighbor)
		if config and config.id == "esteira":
			if allows(neighbor,cell): result.append(neighbor)
		elif (config and (is_mill(config) or config.id == "posto-de-lenhadores")) or neighbor == manual_cut or neighbor == manual_saw:
			if neighbor != NONE: result.append(neighbor)
	return result

func set_manual(sites, tile: Vector2i) -> bool:
	if sites.definition_at(0,tile): return false
	match sites.terrain_at(0,tile):
		"F":
			if manual_cut != NONE: return false
			manual_cut = tile
		"G":
			if manual_saw != NONE: return false
			manual_saw = tile
		_: return false
	return true

func is_mill(config) -> bool:
	return config != null and config.id == "serra-longitudinal"

func advance_machines(feudo, delta: float) -> void:
	var sites: Dictionary = feudo.worksites.sites(0)
	for load in shipments.duplicate():
		# Uma mudança de orientação devolve à pilha as toras cuja rota foi interrompida.
		var interrupted := false
		for i in range(1,load.path.size()-1):
			var links := ports(load.path[i],feudo.worksites)
			if load.path[i-1] not in links or load.path[i+1] not in links:
				interrupted = true
				break
		if interrupted:
			var origin: Vector2i = load.path.front()
			piles[origin] = piles.get(origin,0.0) + load.load
			shipments.erase(load)
			continue
		load.progress += delta * Balance.BELT_SPEED
		if load.progress >= load.path.size()-1:
			var end: Vector2i = feudo.worksites.anchor(0,load.path.back())
			bins[end] = bins.get(end,0.0) + load.load
			shipments.erase(load)
	for tile in sites:
		if is_mill(sites[tile]):
			var processed := minf(bins.get(tile,0.0), delta * Balance.AUTO_RATE)
			bins[tile] = bins.get(tile,0.0) - processed
			finished += processed * saw_yield(feudo.worksites,tile)
	for origin in piles:
		if piles[origin] < 1 or shipments.any(func(item): return item.path.front()==origin and item.progress<1): continue
		var path := belt_path(origin, feudo.worksites)
		if path.is_empty(): continue
		piles[origin] -= 1.0
		shipments.append({"path":path,"load":1.0,"progress":0.0})
	if finished >= 1: finished -= feudo.economy.collect(0, floori(finished))

func saw_yield(worksites, tile: Vector2i) -> float:
	return Balance.ADVANCED_YIELD + Balance.MODULE_GAIN * worksites.module_count(0,tile)

func belt_path(origin: Vector2i, worksites) -> Array:
	var queue := [origin]
	var previous := {origin:origin}
	var cursor := 0
	while cursor < queue.size():
		var cell: Vector2i = queue[cursor]
		cursor += 1
		var adjacent: Array = grid.neighbors(cell) if cell == origin else ports(cell,worksites)
		for neighbor in adjacent:
			if previous.has(neighbor): continue
			var config = worksites.definition_at(0,neighbor)
			if cell != origin and (is_mill(config) or neighbor == manual_saw and neighbor != NONE):
				var path := [neighbor,cell]
				while cell != origin:
					cell = previous[cell]
					path.append(cell)
				path.reverse()
				return path
			if config and config.id == "esteira" and allows(neighbor,cell):
				previous[neighbor] = cell
				queue.append(neighbor)
	return []

func total(buffers: Dictionary) -> float:
	var sum := 0.0
	for amount in buffers.values(): sum += amount
	return sum

func next_role(units: Array, source: int) -> int:
	var counts := [0, 0, 0]
	for worker in units:
		if worker.source == source and worker.hp > 0:
			counts[worker.get("wood_role", 0)] += 1
	return counts.find(counts.min())

func station(worker: Dictionary, sites, kind: int, inventory: Dictionary = {}) -> Vector2i:
	var local: Dictionary = sites.sites(worker.source)
	var definition = sites.options(worker.source)[kind]
	if local.get(worker.worksite) == definition or (kind == MILL and is_mill(local.get(worker.worksite))): return worker.worksite
	var nearest := NONE
	var best := INF
	var pos: Vector2 = worker.get("wood_pos", grid.center(Vector2i(5, 3)))
	for tile in local:
		if local[tile] != definition and not (kind == MILL and is_mill(local[tile])): continue
		var distance := pos.distance_to(grid.center(tile))
		if not inventory.is_empty() and inventory.get(tile, 0.0) <= 0: distance += 100000
		if distance < best:
			best = distance
			nearest = tile
	if nearest != NONE: return nearest
	return manual_cut if kind == POST else manual_saw

func advance(feudo: Node, delta: float) -> void:
	advance_machines(feudo, delta)
	var workers := []
	for w in feudo.units:
		if w.source >= 0 and w.cell == null and w.hp > 0 and feudo.sources[w.source].kind == feudo.Settings.ResourceKind.WOOD:
			workers.append(w)
	var teams := [[], [], []]
	for w in workers:
		teams[w.get("wood_role", 0)].append(w)
	# Mantém as preferências e cobre funções vagas com quem está em uma equipe duplicada.
	for stage in mini(3, workers.size()):
		if not teams[stage].is_empty(): continue
		for other in 3:
			if teams[other].size() > 1 or (workers.size() == 2 and other == 2):
				teams[stage].append(teams[other].pop_back())
				break
	for w in workers:
		var role := 0 if w in teams[0] else (1 if w in teams[1] else 2)
		var cargo: float = w.get("wood_cargo", 0.0)
		var post := station(w, feudo.worksites, POST, piles)
		var mill := station(w, feudo.worksites, MILL, bins if cargo == 0 else {})
		if post == NONE or mill == NONE:
			w.wood_activity = "Aguardando pontos de trabalho"
			continue
		var manual_felling: bool = not feudo.worksites.sites(w.source).has(post) or feudo.worksites.sites(w.source)[post].id != "posto-de-lenhadores"
		var manual_sawing := not is_mill(feudo.worksites.definition_at(w.source,mill))
		# Ao abrir a instalação, leve para ela as reservas do trabalho manual.
		if post != manual_cut and piles.has(manual_cut):
			piles[post] = piles.get(post, 0.0) + piles[manual_cut]
			piles.erase(manual_cut)
		if mill != manual_saw and bins.has(manual_saw):
			bins[mill] = bins.get(mill, 0.0) + bins[manual_saw]
			bins.erase(manual_saw)
		var load_limit: float = LOAD + (Balance.BUILDING_LOAD if not manual_felling else 0.0) + (Balance.BUILDING_LOAD if not manual_sawing else 0.0)
		if workers.size() == 1:
			if cargo > 0: role = 1
			elif bins.get(mill, 0.0) > 0: role = 2
			elif piles.get(post, 0.0) >= load_limit: role = 1
			else: role = 0
		elif cargo > 0: role = 1
		elif workers.size() == 2 and role == 1 and bins.get(mill, 0.0) > 0: role = 2
		w.wood_active_role = role
		var target := mill if role == 2 or cargo > 0 else post
		var remaining := routes.travel(w, grid, feudo.worksites.sites(w.source), post, target, delta, w.definition.movement_speed(grid.height), self)
		w.wood_activity = ["Cortando", "Buscando toras" if cargo == 0 else "Levando toras", "Serrando"][role]
		if remaining <= 0:
			if role != 1: w.wood_activity = "Indo ao corte" if role == 0 else "Indo serrar"
			continue
		var amount: float = feudo.worker_rate(w) * remaining
		match role:
			0:
				if manual_felling: amount *= MANUAL_RATE
				piles[post] = piles.get(post, 0.0) + amount
			1:
				if cargo > 0:
					bins[mill] = bins.get(mill, 0.0) + cargo
					w.wood_cargo = 0.0
					amount = cargo
				else:
					var load_size := minf(load_limit, piles.get(post, 0.0))
					if load_size < 1: continue
					w.wood_cargo = load_size
					piles[post] -= load_size
					continue
			2:
				if manual_sawing: amount *= MANUAL_RATE
				amount = minf(amount, bins.get(mill, 0.0))
				bins[mill] = bins.get(mill, 0.0) - amount
				if not manual_sawing: amount *= saw_yield(feudo.worksites,mill)
				finished += amount
				finished -= feudo.economy.collect(w.source, floori(finished))
		w.carry += amount
		w.gathered += floori(w.carry)
		w.carry -= floori(w.carry)
