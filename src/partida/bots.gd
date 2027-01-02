extends RefCounted
static var Rules = preload("res://src/balanceamento/catalogo.tres").bots

# Somente o anfitrião mantém estes controladores. O relógio vem da partida.
const Estate = preload("feudo.gd")
const Battle = preload("combate.gd")
const Skills = preload("../balanceamento/habilidades.gd")
var teams := {}
var estates := {}
var decision_in := 0.0

func _init(parent: Node, players: Dictionary):
	for id in players:
		var p=players[id]
		if not p.get("bot",false): continue
		teams[id]=p.team
		if p.role=="MngPlayer":
			var estate=Estate.new()
			estate.mount(parent,true,Skills.effects(p))
			estates[id]=estate

func controls(id: int) -> bool:
	return teams.has(id)

func advance(delta: float, battle: Battle, submit: Callable):
	if teams.is_empty(): return
	for id in estates:
		var estate: Estate=estates[id]
		estate.rewards(battle.benefits(teams[id]))
		estate.view.advance(delta)
	decision_in-=delta
	if decision_in>0: return
	decision_in=Rules.DECISION_INTERVAL
	for id in estates:
		var estate: Estate=estates[id]
		estate.manage_for_bot()
		submit.call(id,{op="estate",data=estate.save()})
	for id in teams:
		if estates.has(id): continue
		for command in battle.orders_for_bot(teams[id]):
			submit.call(id,command)
