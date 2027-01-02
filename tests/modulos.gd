extends SceneTree

const ROOT = "res://src/"
const MODULES = ["Combate", "Gerenciamento", "balanceamento"]

func check_folder(path: String, module: String):
	for folder in DirAccess.get_directories_at(path):
		check_folder(path.path_join(folder),module)
	for file in DirAccess.get_files_at(path):
		if file.get_extension() not in ["gd","tscn","tres"]: continue
		var source=path.path_join(file)
		for dependency in ResourceLoader.get_dependencies(source):
			var target=dependency.split("::")[-1]
			if not target.begins_with(ROOT): continue
			var other=target.trim_prefix(ROOT).get_slice("/",0)
			assert(other==module or other=="balanceamento" or (module!="balanceamento" and other in ["ui","movimento"]),source+" -> "+target)

func _initialize():
	for module in MODULES:
		assert(DirAccess.dir_exists_absolute(ROOT+module))
		check_folder(ROOT+module,module)
	var troops=preload("res://src/Combate/modelo/troops.gd")
	var scene=preload("res://src/Gerenciamento/feudo.tscn")
	var estate=scene.instantiate()
	root.add_child(estate)
	await process_frame
	var catalog=preload("res://src/balanceamento/catalogo.tres")
	assert(catalog.validate().is_empty())
	var copy=catalog.duplicate_deep(Resource.DEEP_DUPLICATE_ALL)
	assert(copy.signature()==catalog.signature())
	var sample = copy.units.filter(func(unit): return unit.id == "spearman").front()
	sample.health+=1
	assert(copy.signature()!=catalog.signature())
	assert(sample.health!=troops.definition(sample.combat.index).health)
	sample.combat.defenses.reverse()
	for defense in sample.combat.defenses:
		assert(sample.combat.defense_at(defense.terrain.index) == defense.percent)
	sample.combat.defenses.pop_back()
	assert(not copy.validate().is_empty())
	for unit in catalog.units+catalog.special:
		if not unit.combat: continue
		var stats=unit.combat
		assert(troops.definition(stats.index)==unit)
		var fighter=troops.create(stats.index,0)
		assert(fighter.hp==unit.health)
		if unit in catalog.units:
			assert(estate.barracks_queue.definitions[unit.id]==unit)
			var before=estate.units.size()
			estate.add_unit(unit,Vector2(420,275))
			assert(estate.units.size()==before+1)
			assert(estate.units.back().hp==fighter.hp)
		for defense in stats.defenses:
			assert(fighter.stats.defense_at(defense.terrain.index)==defense.percent)
	test_market(estate.market, catalog)
	test_combat(troops)
	test_visuals(catalog)
	for i in estate.sources.size():
		var entries=catalog.buildings.filter(func(entry): return entry.source==estate.sources[i].label)
		var options=estate.worksites.options(i)
		assert(options.size()==entries.size())
		for j in entries.size():
			var entry=entries[j]
			assert(options[j].cost()==[entry.comida,int(entry.madeira),int(entry.ferro),int(entry.pedra)])
	estate.free()
	print("MÓDULOS OK")
	quit()

func test_market(market, catalog):
	var economy = market.economy
	economy.gold = 100
	for kind in catalog.goods.size():
		var good = catalog.goods[kind]
		assert(market.goods[kind] == good)
		var gold = economy.gold
		var stock = economy.stock[kind]
		assert(market.buy(kind, market.affordable(kind) + 1) == 0)
		assert(market.sell(kind, stock + 1) == 0)
		assert(market.buy(kind, 2) == 2 * good.buy_price)
		assert(economy.stock[kind] == stock + 2)
		assert(market.sell(kind, 2) == 2 * good.sell_price)
		assert(economy.stock[kind] == stock)
		assert(economy.gold == gold - 2 * (good.buy_price - good.sell_price))
	assert(not market.can_sell(-1, 1) and not market.can_buy(catalog.goods.size(), 1))

func test_combat(troops):
	var lancer = troops.create(troops.TROOPS.spearman, 0)
	var rider = troops.create(troops.TROOPS.horseman, 1)
	var healer = troops.create(troops.CATALOG.CLASSES.find("healer"), 1)
	var terrain = troops.CATALOG.terrains.front().index
	var expected = lancer.stats.power * lancer.stats.against_mounted * lancer.stats.damage_factor
	expected *= 1.0 - rider.stats.defense_at(terrain) / 100.0
	lancer.apply_attack(rider, terrain)
	assert(is_equal_approx(rider.hp, rider.definition.health - expected))
	var injured = rider.hp
	healer.apply_attack(rider, terrain,0.25)
	assert(rider.hp==minf(rider.definition.health,injured+healer.stats.power))
	rider.hp = rider.definition.health - 1
	healer.apply_attack(rider, terrain)
	assert(rider.hp == rider.definition.health)
	assert(troops.create(rider.kind, 1).hp == rider.definition.health)

func test_visuals(catalog):
	var visuals = preload("res://src/Combate/visual/catalogo.gd")
	var field = preload("res://src/Combate/visual/campo.gd")
	var game = preload("res://src/Combate/modelo/match.gd")
	for id in catalog.CLASSES:
		var animation = visuals.CLASSES[id]
		assert(animation.ms.size() == animation.attack[1])
		assert(animation.total_ms == animation.ms.reduce(func(a,b): return a+b, 0))
		assert(animation.duration > 0 and animation.contact >= 0 and animation.contact <= 1)
	for kind in game.Place.values():
		assert(field.THEMES.has(kind) and not game.places[kind].title.is_empty())
		if kind in game.CAPTURABLE: assert(not game.places[kind].bonus.is_empty())
