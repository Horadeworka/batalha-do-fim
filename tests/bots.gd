extends SceneTree

func _initialize():
	create_timer(35).timeout.connect(func(): quit(1))
	run.call_deferred()

func click(ui, caption: String):
	for btn in ui.body.find_children("*","Button",true,false):
		if btn.text==caption and not btn.disabled:
			btn.pressed.emit()
			return
	push_error("Botão indisponível: "+caption)
	quit(1)

func run():
	change_scene_to_file(ProjectSettings.get_setting("application/run/main_scene"))
	await scene_changed
	var ui=current_scene
	var s=ui.session
	s.lan.port=39428
	s.port=39429
	for manager in [false,true]:
		ui.field.text="Host"
		ui.field.text_changed.emit("Host")
		click(ui,"Criar sala")
		if manager: ui.body.find_child("Role1",true,false).item_selected.emit(1)
		ui.body.find_child("Add3",true,false).pressed.emit()
		assert(s.room.occupant(1,1)==-1)
		ui.body.find_child("Role-1",true,false).item_selected.emit(0)
		ui.body.find_child("Move-1",true,false).pressed.emit()
		assert(s.room.players[-1].team==0)
		assert(s.room.players[-1].role=="CombatPlayer")
		click(ui,"Remover")
		for i in 3: click(ui,"+")
		assert(s.room.complete(s.room.players))
		click(ui,"Iniciar partida")
		while ui.page!="match": await process_frame
		var game=s.game
		assert(game.running and game.manager==manager and s.room.ready.size()==4)
		assert(game.bots.teams.size()==3)
		if manager: game.estate.view.dispatch()
		# Avança os mesmos relógios sem aguardar vários minutos em tempo real.
		var moved := false
		for i in 2500:
			if manager: game.estate.view.advance(0.1)
			game._process(0.1)
			if game.battle.model.mine(1).any(func(g): return g.dest==0): moved=true
			if not game.running: break
		assert(moved)
		if manager: assert(game.battle.model.serial>=2)
		else:
			assert(game.battle.model.sides[0].stock[2]>2)
			print("Portão azul ",game.battle.model.health[0])
			assert(game.battle.model.health[0]<1000)
		for id in game.bots.estates:
			var f=game.bots.estates[id].view
			print("Bot ",id," • enviados ",f.dispatched," • casas ",f.houses.size()," • pesquisas ",f.studies.completed.size())
			assert(f.dispatched>=4 and f.houses.size()>1 and f.studies.completed.size()>0)
		print("HOST ",s.room.players[1].role," OK")
		var options=game.overlay.room_menu
		options.get_popup().id_pressed.emit(options.Action.EXIT)
		while ui.page!="menu": await process_frame
	var click_player=root.get_node("AudioUI").player
	if click_player.playing: await click_player.finished
	print("BOTS OK")
	quit()
