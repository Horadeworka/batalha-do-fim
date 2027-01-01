extends RefCounted
static var Balance = preload("res://src/balanceamento/catalogo.tres").madeira

const ROLES := ["Corte", "Transporte", "Processamento"]
const DEPOT := 1
const CARPENTRY := 2
const NURSERY := 3
static var REACH = Balance.REACH
static var EXTRA_LOAD = Balance.EXTRA_LOAD
static var YIELD_GAIN = Balance.YIELD_GAIN
static var CUT_GAIN = Balance.CUT_GAIN
static var EFFECTS := ["Serra toras em madeira", "+%d toras por viagem" % EXTRA_LOAD, "+%d%% madeira por tora" % roundi(YIELD_GAIN*100), "+%d%% no corte" % roundi(CUT_GAIN*100), "Acelera o corte"]
var routes := preload("res://src/Gerenciamento/mapa/caminhos_madeira.gd").new()

func supports(sites, source: int, kind: int, target: Vector2i) -> bool:
	var local: Dictionary = sites.sites(source)
	var blueprint = sites.options(source)[kind]
	for tile in local:
		if local[tile] == blueprint and grid.distance(tile, target) <= REACH:
			return true
	return false

const POST := 4
const MILL := 0
static var LOAD = Balance.LOAD
const MANUAL_CUT := Vector2i(2, 2) # Floresta
const MANUAL_SAW := Vector2i(6, 3) # Caminho livre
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
	if local.get(worker.worksite) == definition: return worker.worksite
	var nearest := NONE
	var best := INF
	var pos: Vector2 = worker.get("wood_pos", grid.center(Vector2i(5, 3)))
	for tile in local:
		if local[tile] != definition: continue
		var distance := pos.distance_to(grid.center(tile))
		if not inventory.is_empty() and inventory.get(tile, 0.0) <= 0: distance += 100000
		if distance < best:
			best = distance
			nearest = tile
	if nearest != NONE: return nearest
	return MANUAL_CUT if kind == POST else MANUAL_SAW

func advance(feudo: Node, delta: float) -> void:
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
		# Ao abrir a instalação, leve para ela as reservas do trabalho manual.
		if post != MANUAL_CUT and piles.has(MANUAL_CUT):
			piles[post] = piles.get(post, 0.0) + piles[MANUAL_CUT]
			piles.erase(MANUAL_CUT)
		if mill != MANUAL_SAW and bins.has(MANUAL_SAW):
			bins[mill] = bins.get(mill, 0.0) + bins[MANUAL_SAW]
			bins.erase(MANUAL_SAW)
		var load_limit: float = LOAD + (Balance.BUILDING_LOAD if post != MANUAL_CUT else 0.0) + (Balance.BUILDING_LOAD if mill != MANUAL_SAW else 0.0)
		if supports(feudo.worksites, w.source, DEPOT, post) or supports(feudo.worksites, w.source, DEPOT, mill): load_limit += EXTRA_LOAD
		if workers.size() == 1:
			if cargo > 0: role = 1
			elif bins.get(mill, 0.0) > 0: role = 2
			elif piles.get(post, 0.0) >= load_limit: role = 1
			else: role = 0
		elif cargo > 0: role = 1
		elif workers.size() == 2 and role == 1 and bins.get(mill, 0.0) > 0: role = 2
		w.wood_active_role = role
		var target := mill if role == 2 or cargo > 0 else post
		var remaining := routes.travel(w, grid, feudo.worksites.sites(w.source), post, target, delta, w.definition.movement_speed(grid.height))
		w.wood_activity = ["Cortando", "Buscando toras" if cargo == 0 else "Levando toras", "Serrando"][role]
		if remaining <= 0:
			if role != 1: w.wood_activity = "Indo ao corte" if role == 0 else "Indo serrar"
			continue
		var amount: float = feudo.worker_rate(w) * remaining
		match role:
			0:
				if post == MANUAL_CUT: amount *= MANUAL_RATE
				if supports(feudo.worksites, w.source, NURSERY, post): amount *= 1.0 + CUT_GAIN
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
				if mill == MANUAL_SAW: amount *= MANUAL_RATE
				amount = minf(amount, bins.get(mill, 0.0))
				bins[mill] = bins.get(mill, 0.0) - amount
				if supports(feudo.worksites, w.source, CARPENTRY, mill): amount *= 1.0 + YIELD_GAIN
				finished += amount
				finished -= feudo.economy.collect(w.source, floori(finished))
		w.carry += amount
		w.gathered += floori(w.carry)
		w.carry -= floori(w.carry)
