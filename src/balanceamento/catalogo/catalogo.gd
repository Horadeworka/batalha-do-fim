class_name CatalogoFeudo
extends Resource

const Technology = preload("res://src/balanceamento/catalogo/tecnologia.gd")
@export var technologies: Array[Technology] = []
const Unit = preload("res://src/balanceamento/catalogo/unidade.gd")
@export var units: Array[Unit] = []
@export var special: Array[Unit] = []
const Terrain = preload("res://src/balanceamento/catalogo/terreno.gd")
@export var terrains: Array[Terrain] = []
const Good = preload("res://src/balanceamento/catalogo/recurso.gd")
@export var goods: Array[Good] = []
const Building = preload("res://src/balanceamento/gerenciamento/construcao_coleta.gd")
@export var buildings: Array[Building] = []
const Formation = preload("res://src/balanceamento/combate/formacoes.gd")
@export var formations: Array[Formation] = []
const Beneficios = preload("res://src/balanceamento/beneficios.gd")
@export var beneficios: Beneficios
const Bots = preload("res://src/balanceamento/bots.gd")
@export var bots: Bots
const Partida = preload("res://src/balanceamento/combate/partida.gd")
@export var partida: Partida
const Cerco = preload("res://src/balanceamento/combate/cerco.gd")
@export var cerco: Cerco
const Simulacao = preload("res://src/balanceamento/combate/simulacao.gd")
@export var simulacao: Simulacao
const Feudo = preload("res://src/balanceamento/gerenciamento/feudo.gd")
@export var feudo: Feudo
const Madeira = preload("res://src/balanceamento/gerenciamento/madeira.gd")
@export var madeira: Madeira
const Coleta = preload("res://src/balanceamento/gerenciamento/coleta.gd")
@export var coleta: Coleta
const Skills = preload("../habilidades.gd")

# A ordem é parte do protocolo, do atlas e das habilidades especiais.
const CLASSES = ["fencer","bowman","spearman","cavalryman","mage","healer","guardian","heavyinfantry","sergeant","horseman"]
const GOODS = ["comida","madeira","ferro","pedra"]
const SOURCES = ["Madeira","Pedra","Ferro","Plantação","Pecuária"]

func validate() -> String:
	for field in ["beneficios","bots","partida","cerco","simulacao","feudo","madeira","coleta"]:
		if not get(field): return "Configuração ausente: "+field
	if partida.CAPACITY not in range(1,33) or partida.NORMAL_GROUPS<1 or partida.EXTRA_GROUPS<partida.NORMAL_GROUPS or partida.EXTRA_GROUPS>5:
		return "Capacidade inválida para a interface de batalhões."
	for id in CLASSES:
		if partida.SIM_BOT_COUNTS.get(id,-1)<0: return "Composição inválida na simulação: "+id
	for value in [partida.CAPTURE_SECONDS,partida.RESET_SECONDS,partida.COMBAT_RATE,partida.MARCH_STEP_PIXELS,partida.CART_SPEED,partida.SIM_BOT_INTERVAL,cerco.CASTLE_HP,cerco.RELOAD,simulacao.INTERVAL,bots.DECISION_INTERVAL,madeira.LOAD]:
		if value<=0 or not is_finite(value): return "Velocidade, duração ou capacidade inválida nas configurações."
	if goods.size()!=GOODS.size() or not feudo.house or feudo.house.vagas<1:
		return "Estoque e custos devem conter os quatro recursos."
	if feudo.house.cost().min()<0 or feudo.INITIAL_WORKERS<0 or feudo.INITIAL_GOLD<0:
		return "Custo ou quantidade inicial negativa no Feudo."
	for i in goods.size():
		if not goods[i] or goods[i].id!=GOODS[i] or goods[i].initial_stock<0 or not goods[i].icon: return "Recurso inválido: "+GOODS[i]
		if goods[i].sell_price <= 0 or goods[i].buy_price <= 0:
			return "Preço inválido no mercado: " + goods[i].id
	var terrain_ids := {}
	if terrains.size()!=4: return "O mapa requer quatro terrenos."
	for i in terrains.size():
		var terrain=terrains[i]
		if not terrain or terrain.index!=i or terrain.id.is_empty() or terrain_ids.has(terrain.id):
			return "Terreno inválido ou repetido na posição %d." % i
		terrain_ids[terrain.id]=true
	var found := {}
	for unit in units+special:
		if not unit or unit.id.is_empty() or found.has(unit.id) or not unit.sprite:
			return "Unidade ausente, repetida ou sem imagem."
		found[unit.id]=true
		if unit.seconds<=0 or unit.health<=0 or unit.step_seconds<=0 or not is_finite(unit.step_seconds) or unit.cost().min()<0:
			return "Custo, duração, vida ou velocidade inválida em "+unit.id
		if not unit.military:
			if unit.combat or unit in special: return "Unidade civil inválida: "+unit.id
			continue
		var stats=unit.combat
		if not stats or stats.index<0 or stats.index>=CLASSES.size() or CLASSES[stats.index]!=unit.id:
			return "Índice de combate inválido em "+unit.id
		if stats.reach<=0 or stats.power<0 or stats.attack_delay<=0 or stats.damage_factor<0 or stats.against_mounted<0:
			return "Atributos de combate inválidos em "+unit.id
		if stats.alignment not in stats.Day.Alignment.values(): return "Alinhamento inválido em "+unit.id
		var covered := {}
		for defense in stats.defenses:
			if not defense or defense.terrain not in terrains or covered.has(defense.terrain) or defense.percent<0 or defense.percent>100:
				return "Defesa inválida ou repetida em "+unit.id
			covered[defense.terrain]=true
		if covered.size()!=terrains.size(): return "Faltam defesas em "+unit.id
	for id in CLASSES:
		if not found.has(id): return "Classe ausente: "+id
	for id in [bots.MILITARY_UNIT,feudo.INITIAL_SOLDIER]:
		if not units.any(func(u): return u.id==id and u.military): return "Tropa não recrutável: "+id
	for kind in bots.WORKER_PRIORITIES:
		if kind<0 or kind>=goods.size(): return "Prioridade de coleta inválida."
	if formations.size()!=3: return "A interface requer três perfis de formação."
	for profile in formations:
		if not profile or profile.weights.size()!=CLASSES.size(): return "Formação incompleta."
		for id in CLASSES:
			if profile.weights.get(id,-1)<0: return "Peso inválido para "+id
	var sites := {}
	for building in buildings:
		if not building or not building.sprite or building.id.is_empty() or sites.has(building.id):
			return "Construção ausente, repetida ou sem imagem."
		if building.source not in SOURCES or building.cost().min()<0 or building.vagas<1:
			return "Fonte, custo ou vagas inválidas em "+building.id
		sites[building.id]=building.source
	for building in buildings:
		if sites.get(building.partner_id)!=building.source: return "Parceiro inválido em "+building.id
	for source in SOURCES:
		if feudo.RATES.get(source,-1)<0 or sites.values().count(source)<5:
			return "Taxa ou construções inválidas em "+source
	return validate_dependencies()

# Somente dados exportados. UIDs locais e IDs de instância não entram no protocolo.
func signature() -> String:
	var rules := {catalog=_snapshot(self),skills=Skills.TREES,bridges=Skills.BRIDGES,points=Skills.POINTS,prerequisite=Skills.REQUIRED_RANK}
	return JSON.stringify(rules,"",true,true).sha256_text()

static func _snapshot(value: Variant) -> Variant:
	if value is Texture2D: return null
	if value is Resource:
		var fields := {}
		for property in value.get_property_list():
			if property.usage & PROPERTY_USAGE_SCRIPT_VARIABLE and property.usage & PROPERTY_USAGE_STORAGE:
				fields[property.name]=_snapshot(value.get(property.name))
		return fields
	if value is Array:
		var items := []
		for item in value: items.append(_snapshot(item))
		return items
	return value

func validate_dependencies() -> String:
	var dependencies := {}
	for tech in technologies:
		if not tech or tech.seconds<=0 or tech.cost().min()<0 or tech.branch.is_empty() or tech.id.is_empty() or dependencies.has(tech.id):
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
