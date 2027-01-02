extends RefCounted

const POINTS := 20
const REQUIRED_RANK := 2
const BRIDGES = {2:-1,3:1}
const LABELS = {"CombatPlayer":"Combate","MngPlayer":"Gerenciamento"}
const TREES = {
	"CombatPlayer": [
		{title="Mobilidade", nodes=[
			{id="march", title="Marcha ágil", max_rank=5, amount=4, effect="+%d%% na marcha e no campo"},
			{id="maneuver", title="Manobra tática", max_rank=4, amount=3, effect="+%d%% de velocidade na arena"},
			{id="cavalry", title="Cavalaria pronta", max_rank=3, amount=1, effect="+%d cavaleiro(s) na reserva inicial"},
			{id="route", title="Passo forçado", max_rank=2, amount=4, effect="+%d%% de velocidade entre campos"},
			{id="formation_drill", title="Manobra coordenada", max_rank=1, amount=8, stat="maneuver", effect="+%d%% de velocidade na arena"}
		]},
		{title="Defesa", nodes=[
			{id="vitality", title="Tropas robustas", max_rank=5, amount=4, effect="+%d%% de vida máxima das tropas"},
			{id="towers", title="Torres reforçadas", max_rank=4, amount=8, effect="+%d%% de dano das torres"},
			{id="gate", title="Portão fortificado", max_rank=3, amount=6, effect="+%d%% de vida máxima do portão"},
			{id="reinforced_gate", title="Bastião", max_rank=2, amount=6, stat="gate", effect="+%d%% de vida máxima do portão"},
			{id="watchtower", title="Torres de vigia", max_rank=1, amount=15, stat="towers", effect="+%d%% de dano das torres"}
		]},
		{title="Ofensiva", nodes=[
			{id="offense", title="Golpes fortes", max_rank=5, amount=4, effect="+%d%% de dano das tropas"},
			{id="vanguard", title="Vanguarda", max_rank=4, amount=2, effect="+%d lanceiro(s) na reserva inicial"},
			{id="archers", title="Arqueiros prontos", max_rank=3, amount=1, effect="+%d arqueiro(s) na reserva inicial"},
			{id="tempered_steel", title="Aço temperado", max_rank=2, amount=4, stat="offense", effect="+%d%% de dano das tropas"},
			{id="guard", title="Guarda veterana", max_rank=1, amount=2, effect="+%d guardiões na reserva inicial"}
		]}
	],
	"MngPlayer": [
		{title="Suprimentos", nodes=[
			{id="supplies", title="Estoque abastecido", max_rank=5, amount=12, effect="+%d de cada recurso inicial"},
			{id="treasury", title="Tesouro do Feudo", max_rank=4, amount=14, effect="+%d de ouro inicial"},
			{id="settlers", title="Povoamento", max_rank=3, amount=1, effect="+%d aldeão(ões) no início"},
			{id="granary", title="Celeiro de reserva", max_rank=2, amount=16, stat="supplies", effect="+%d de cada recurso inicial"},
			{id="patronage", title="Patrocínio real", max_rank=1, amount=35, stat="treasury", effect="+%d de ouro inicial"}
		]},
		{title="Coleta", nodes=[
			{id="gathering", title="Coleta eficiente", max_rank=5, amount=4, effect="+%d%% à taxa de coleta"},
			{id="logging", title="Corte produtivo", max_rank=4, amount=6, effect="+%d%% à coleta de madeira"},
			{id="mining", title="Extração avançada", max_rank=3, amount=7, effect="+%d%% à coleta de pedra e ferro"},
			{id="tools", title="Ferramentas aprimoradas", max_rank=2, amount=4, stat="gathering", effect="+%d%% à taxa de coleta"},
			{id="lumber_workshop", title="Oficina florestal", max_rank=1, amount=12, stat="logging", effect="+%d%% à coleta de madeira"}
		]},
		{title="Desenvolvimento", nodes=[
			{id="training", title="Treino militar", max_rank=5, amount=3, effect="−%d%% de tempo no quartel"},
			{id="research", title="Academia eficiente", max_rank=4, amount=4, effect="−%d%% de tempo de pesquisa"},
			{id="housing", title="Moradias ampliadas", max_rank=3, amount=2, effect="+%d vagas de população"},
			{id="library", title="Biblioteca real", max_rank=2, amount=4, stat="research", effect="−%d%% de tempo de pesquisa"},
			{id="war_college", title="Escola militar", max_rank=1, amount=8, stat="training", effect="−%d%% de tempo no quartel"}
		]}
	]
}

static func spent(ranks: Dictionary) -> int:
	var points := 0
	for rank in ranks.values(): points+=rank
	return points

static func parents(role: String, branch: int, tier: int) -> Array:
	if tier==0: return []
	var tree: Array = TREES[role]
	var nodes: Array = [tree[branch].nodes[tier-1]]
	var offset: int = BRIDGES.get(tier,0)
	var adjacent := branch+offset
	if offset!=0 and adjacent>=0 and adjacent<tree.size():
		nodes.append(tree[adjacent].nodes[tier-1])
	return nodes

static func unlocked(requirements: Array, ranks: Dictionary) -> bool:
	return requirements.is_empty() or requirements.any(func(node): return ranks.get(node.id,0)>=REQUIRED_RANK)

static func valid(role: String, ranks: Variant) -> bool:
	if not TREES.has(role) or not ranks is Dictionary: return false
	var checked := 0
	var points := 0
	var tree: Array = TREES[role]
	for branch in tree.size():
		for tier in tree[branch].nodes.size():
			var node: Dictionary = tree[branch].nodes[tier]
			var rank = ranks.get(node.id,0)
			if not rank is int or rank<0 or rank>node.max_rank: return false
			if rank>0 and not unlocked(parents(role,branch,tier),ranks): return false
			if ranks.has(node.id): checked+=1
			points+=rank
	return checked==ranks.size() and points<=POINTS

static func ranks_for(player: Dictionary, role: String) -> Dictionary:
	return player.get("skills",{}).get(role,{})

static func profile_allocations(value: Variant) -> Dictionary:
	var result := {}
	if not value is Dictionary: return result
	for role in TREES:
		var ranks = value.get(role,{})
		if valid(role,ranks) and spent(ranks)>0: result[role]=ranks.duplicate()
	return result

static func effects(player: Dictionary) -> Dictionary:
	var role: String = player.role
	var ranks := ranks_for(player,role)
	var result := {}
	for branch in TREES[role]:
		for node in branch.nodes:
			var rank: int = ranks.get(node.id,0)
			if rank>0:
				var stat: String = node.get("stat",node.id)
				result[stat]=result.get(stat,0)+rank*node.amount
	return result

static func factor(effects_by_id: Dictionary, id: String, direction := 1.0) -> float:
	return 1.0+direction*effects_by_id.get(id,0)/100.0
