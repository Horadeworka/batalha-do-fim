extends SceneTree

const Skills = preload("../src/balanceamento/habilidades.gd")
const Room = preload("../src/sessao/sala.gd")
const Match = preload("../src/partida/partida.gd")
const COMBAT = {march=2,maneuver=2,cavalry=1,vitality=2,towers=2,gate=1,offense=2,vanguard=2,archers=1}
const ESTATE = {supplies=2,treasury=2,settlers=1,gathering=2,logging=2,mining=1,training=2,research=2,housing=1}

func _initialize() -> void:
	run.call_deferred()

func run() -> void:
	for role in Skills.TREES:
		for path in Skills.TREES[role]: assert(path.nodes.size()==5)
	var deep := {march=2,maneuver=2,cavalry=2,route=2,formation_drill=1}
	assert(Skills.valid("CombatPlayer",deep))
	var travel := Skills.effects({role="CombatPlayer",skills={"CombatPlayer":deep}})
	assert(travel=={march=8,maneuver=14,cavalry=2,route=8})
	deep.route=1
	assert(not Skills.valid("CombatPlayer",deep))
	var estate_deep := {training=2,research=2,housing=2,library=2,war_college=1}
	assert(Skills.valid("MngPlayer",estate_deep))
	assert(Skills.effects({role="MngPlayer",skills={"MngPlayer":estate_deep}})=={training=14,research=16,housing=4})
	var crossing := {march=2,maneuver=2,gate=1}
	assert(Skills.valid("CombatPlayer",crossing))
	crossing.maneuver=1
	assert(not Skills.valid("CombatPlayer",crossing))
	crossing.vitality=2
	crossing.towers=2
	assert(Skills.valid("CombatPlayer",crossing))
	assert(Skills.valid("MngPlayer",{supplies=2,treasury=2,mining=1}))
	var room := Room.new()
	for id in range(1,5):
		assert(room.join(id,"Jogador%d"%id,"local")=="")
	var exact := {march=5,maneuver=4,cavalry=3,offense=5,vanguard=3}
	assert(Skills.spent(exact)==20 and Skills.valid("CombatPlayer",exact))
	exact.vanguard=4
	assert(not Skills.valid("CombatPlayer",exact))
	for invalid in [{march=6},{march=1,maneuver=1},{gate=1},{offense=-1},{vitality=2.0},{unknown=1},ESTATE]:
		assert(not room.act(1,"skills",room.revision,{role="CombatPlayer",ranks=invalid}))
	assert(not room.players[1].has("skills"))
	assert(room.act(1,"skills",room.revision,{role="CombatPlayer",ranks=COMBAT}))
	assert(not room.act(1,"skills",room.revision-1,{role="CombatPlayer",ranks={}}))
	assert(room.act(1,"role",room.revision))
	assert(not room.act(1,"skills",room.revision,{role="CombatPlayer",ranks={}}))
	assert(room.act(1,"skills",room.revision,{role="MngPlayer",ranks=ESTATE}))
	assert(room.act(3,"role",room.revision))
	assert(room.act(3,"skills",room.revision,{role="CombatPlayer",ranks=COMBAT}))
	assert(Skills.ranks_for(room.players[1],"CombatPlayer")==COMBAT)
	assert(room.act(1,"start",room.revision))
	assert(not room.act(3,"skills",room.revision,{role="CombatPlayer",ranks={}}))

	var host := Match.new("skills",1,room.players,1)
	var remote := Match.new("skills",1,room.players,2)
	root.add_child(host)
	root.add_child(remote)
	var model = host.battle.model
	var kinds = model.T.TROOPS
	assert(model.health[0]==model.CASTLE_HP*1.06 and model.health[1]==model.CASTLE_HP)
	assert(model.sites[0].arena.tower_damage_factor==1.16)
	assert(model.sides[0].stock[kinds.spearman]==4)
	assert(model.sides[0].stock[kinds.bowman]==1 and model.sides[0].stock[kinds.cavalryman]==1)
	var counts: Array = model.T.empty_counts()
	counts[kinds.spearman]=1
	var soldier = model.form(0,counts).units[0]
	var opponent = model.create_soldier(kinds.spearman,1)
	assert(is_equal_approx(soldier.max_health,opponent.max_health*1.08))
	assert(is_equal_approx(soldier.movement_speed(1.0),opponent.movement_speed(1.0)*1.08*1.06))
	assert(is_equal_approx(model.march_speed([soldier]),model.march_speed([opponent])*1.08))
	soldier.apply_attack(opponent,0)
	var damage: float = soldier.stats.power*soldier.stats.damage_factor*(1.0-opponent.stats.defense_at(0)/100.0)
	assert(is_equal_approx(opponent.max_health-opponent.hp,damage*1.08))
	remote.consume({frame=host.battle.snapshot(true)})
	assert(is_equal_approx(remote.battle.model.groups[0].units[0].max_health,soldier.max_health))

	var base = Match.Estate.new()
	base.mount(root)
	var feudo = host.estate.view
	for i in feudo.stock.size(): assert(feudo.stock[i]==base.view.stock[i]+24)
	assert(feudo.economy.gold==base.view.economy.gold+28)
	assert(feudo.population()==base.view.population()+1 and feudo.capacity()==base.view.capacity()+2)
	var worker: Dictionary = feudo.units[0].duplicate()
	worker.source=0
	assert(is_equal_approx(feudo.worker_rate(worker),base.view.worker_rate(worker)*1.20))
	var definition = feudo.barracks_queue.definitions.spearman
	assert(is_equal_approx(feudo.barracks_queue.duration(definition),base.view.barracks_queue.duration(definition)*0.94))
	assert(is_equal_approx(feudo.studies.duration("axes"),base.view.studies.duration("axes")*0.92))
	var saved: Dictionary = host.estate.save()
	host.estate.restore(saved)
	assert(feudo.stock==saved.stock and feudo.economy.gold==saved.gold)
	base.view.free()
	remote.free()
	host.free()
	print("ÁRVORES, VALIDAÇÃO E BÔNUS OK")
	quit()
