extends SceneTree

func _initialize():
	create_timer(32).timeout.connect(func(): quit(1))
	run.call_deferred()

func run():
	change_scene_to_file(ProjectSettings.get_setting("application/run/main_scene"))
	await scene_changed
	var ui=current_scene
	ui.profile=ui.Profile.new("res://.godot/perfil-bots-%d.cfg" % OS.get_process_id())
	var s=ui.session
	s.lan.port=39430
	s.port=39431
	s.changed.connect(func(): print(s.room.phase," ",s.room.players.size()," ",s.notice))
	if "client" in OS.get_cmdline_user_args():
		s.problem.connect(func(_error_id, subject, _reason, details):
			if subject=="Conexão interrompida":
				push_error(details)
				quit(1)
		)
		ui.nick="Visitante"
		ui.choose(false)
		var version=s.balance_version
		for attempt in 2:
			while s.lan.rooms.is_empty(): await process_frame
			s.balance_version="divergente" if attempt==0 else version
			for key in s.lan.rooms:
				if s.lan.rooms[key].nick=="HostBots":
					s.connect_room(key)
					break
			if attempt==0:
				while s.joining: await process_frame
				var popup=root.get_node("AvisosDeErro")
				assert(popup.visible and "SALA-107" in popup.report_text and ui.page=="search")
				popup.dismiss()
				print("VERSÃO RECUSADA OK")
		while s.room.players.size()!=4: await process_frame
		for btn in ui.body.find_children("*","Button",true,false):
			assert(btn.text not in ["+","Remover"] and not btn.name.begins_with("Move-") and not btn.name.begins_with("Role-"))
		assert(s.room.players[-1].bot and s.room.players[-2].bot)
		while not s.game or not s.game.running: await process_frame
		assert(not s.game.bots)
		await create_timer(4.0).timeout
		assert(s.game.running and not s.lost)
		while s.game.battle.model.sides[1].stock[2]==0: await process_frame
		print("CLIENTE OK")
		await s.leave()
		quit()
		return
	ui.nick="HostBots"
	ui.choose(true)
	var pid=OS.create_process(OS.get_executable_path(),["--headless","--log-file",".godot/bots-client.log","-s","tests/bots_lan.gd","--","client"])
	assert(pid>0)
	while s.room.players.size()<2: await process_frame
	for i in 2: s.edit_bot("add",0,s.room.revision)
	s.edit_bot("team",-1,s.room.revision)
	s.edit_bot("team",-2,s.room.revision)
	await create_timer(0.3).timeout
	s.act("start")
	while not s.game or not s.game.running: await process_frame
	# A partida continua enviando quadros mesmo sem os pulsos da sessão.
	s.set_process(false)
	await create_timer(3.5).timeout
	s.set_process(true)
	while s.room.phase!="paused": await process_frame
	var elapsed=s.game.bots.estates[-1].view.clock_time
	await create_timer(0.4).timeout
	assert(s.game.bots.estates[-1].view.clock_time==elapsed)
	assert("CLIENTE OK" in FileAccess.get_file_as_string("res://.godot/bots-client.log"))
	print("SALA MISTA OK")
	await s.leave()
	quit()
