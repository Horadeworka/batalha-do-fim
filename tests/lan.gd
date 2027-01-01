extends SceneTree

var saw_pause := false

func _initialize():
	create_timer(60).timeout.connect(func(): quit(1))
	run.call_deferred()

func click(ui, title: String):
	for btn in ui.find_children("*","Button",true,false):
		if btn.text.begins_with(title) and not btn.disabled:
			btn.pressed.emit()
			return
	push_error("Botão indisponível: " + title)
	quit(1)

func run():
	change_scene_to_file(ProjectSettings.get_setting("application/run/main_scene"))
	await scene_changed
	var ui = current_scene
	ui.profile = ui.Profile.new("res://.godot/perfil-lan-%d.cfg" % OS.get_process_id())
	ui.nick = ""
	ui.render()
	var s = ui.session
	s.lan.port=39426
	s.port=39427
	s.changed.connect(func():
		if s.room.phase=="paused": saw_pause=true)
	var name_input = OS.get_cmdline_user_args()[0]
	click(ui,"Criar sala")
	assert(ui.page=="menu" and ui.status.text!="")
	var popup=root.get_node("AvisosDeErro")
	assert(popup.visible and "Apelido inválido" in popup.report_text)
	popup.dismiss()
	click(ui,"Ajuda")
	assert(ui.page=="help")
	click(ui,"Voltar")
	var attempt = "Host" if name_input=="Ana" else name_input
	ui.field.text = attempt
	ui.field.text_changed.emit(attempt)
	var server = name_input=="Host"
	if name_input=="Bia":
		click(ui,"Entrar em sala")
		click(ui,"Voltar")
		await create_timer(0.15).timeout
		assert(ui.page=="menu" and not s.searching)
	click(ui,"Criar sala" if server else "Entrar em sala")
	var started := Time.get_ticks_msec()
	var canceled := false
	var retry := false
	var joined := false
	var prepared := false
	var last := ""
	var dropped := false
	var silent := false
	var moves := ["Move","Move","Role","Role"]
	while Time.get_ticks_msec()-started < 52000:
		await process_frame
		var state = str(ui.page," ",s.room.phase," ",s.room.players.size()," ",s.notice)
		if last != state:
			print(name_input," ",state)
			last = state
		if ui.page=="search" and "em uso" in s.notice:
			assert(popup.visible and "em uso" in popup.report_text and "ID da sala" in popup.report_text)
			assert("[SALA-103]" in popup.report_text and "sala.gd • admit" in popup.report_text)
			print("RECUSA CONFIRMADA")
			popup.dismiss()
			click(ui,"Voltar")
			ui.field.text = name_input
			ui.field.text_changed.emit(name_input)
			click(ui,"Entrar em sala")
		if popup.visible and ui.page=="room":
			popup.dismiss()
		if ui.page=="search" and not s.joining and not s.lan.rooms.is_empty():
			click(ui,"Sala de")
		if ui.page=="loading" and name_input=="Caio" and not dropped:
			dropped = true
			ui.room_menu.get_popup().id_pressed.emit(ui.room_menu.Action.EXIT)
			await create_timer(0.5).timeout
			click(ui,"Entrar em sala")
		if ui.page=="room":
			joined = true
			if name_input=="Ana" and s.room.players.size()==4 and not s.pending and s.room.phase=="lobby":
				if not moves.is_empty():
					var move=moves.pop_front()
					var widget=ui.body.find_child(move+str(s.me),true,false)
					if move=="Move": widget.pressed.emit()
					else: widget.item_selected.emit(1-widget.selected)
				elif not silent:
					silent = true
					s.set_process(false)
					await create_timer(s.SILENCE_MS/1000.0+0.6).timeout
					s.set_process(true)
			if server and s.room.complete(s.room.players) and s.room.phase=="lobby":
				if (not retry and s.room.revision>=10) or s.notice=="Início cancelado." or s.room.round_id==2:
					retry = true
					click(ui,"Iniciar")
			if name_input=="Ana" and not canceled and s.room.phase=="countdown":
				canceled = true
				click(ui,"Cancelar")
		if s.game and s.game.running and not prepared:
			prepared = true
			print("PRONTO ",s.game.token)
			var match_view=s.game
			if match_view.manager:
				var feudo=match_view.estate.view
				for pressed in [true,false]:
					var event=InputEventMouseButton.new()
					event.button_index=MOUSE_BUTTON_LEFT
					event.pressed=pressed
					event.position=feudo.map.get_global_transform_with_canvas()*feudo.units[0].pos
					root.push_input(event,true)
				if feudo.selected.is_empty():
					push_error("Clique no mapa não chegou ao Feudo")
					quit(1)
					return
				print("SELEÇÃO OK")
				click(ui,"Enviar")
				click(ui,"Observar combate")
				assert(match_view.battle.view.observer)
			else:
				var battle_view=match_view.battle.view
				battle_view.set_sidebar_tab(battle_view.SidebarTab.ESTATE)
				await process_frame
				assert(battle_view.can_process() and battle_view.allied_report.is_visible_in_tree())
				battle_view.set_sidebar_tab(battle_view.SidebarTab.RECRUIT)
				assert(not battle_view.allied_report.is_visible_in_tree())
			while match_view.battle.model.sides[match_view.team].stock[2]<1 and match_view.battle.model.mine(match_view.team).is_empty():
				if Time.get_ticks_msec()-started>42000:
					push_error("Expedição não recebida")
					quit(1)
					return
				await process_frame
			print("REFORÇO ",match_view.team)
			if not match_view.manager:
				await create_timer(0.45).timeout
				var battle=match_view.battle.view
				battle.clear_draft()
				battle.change(2,1)
				battle.send_to(2)
				await create_timer(0.45).timeout
				if battle.draft or battle.game.mine(battle.team).is_empty() or battle.game.mine(battle.team)[0].dest != 2:
					push_error("Formação não confirmada")
					quit(1)
					return
			await create_timer(1.6).timeout
			print("BATALHÕES ",match_view.battle.model.groups.size())
			if name_input=="Caio":
				var options=match_view.overlay.room_menu
				options.get_popup().id_pressed.emit(options.Action.EXIT)
				await create_timer(0.6).timeout
				click(ui,"Entrar em sala")
				await create_timer(0.4).timeout
				if ui.page!="search" or s.lan.rooms.is_empty():
					quit(1)
					return
				click(ui,"Sala de")
				var restore_deadline := Time.get_ticks_msec()+5000
				while (not s.game or not s.game.running or not s.game.restored) and Time.get_ticks_msec()<restore_deadline:
					await process_frame
				if not s.game or not s.game.running or not s.game.restored or s.game.estate.view.dispatched!=1 or s.game.battle.model.groups.size()!=2:
					push_error("Falha ao restaurar partida")
					quit(1)
					return
				print("REENTRADA OK")
			if server:
				var resume_deadline := Time.get_ticks_msec()+12000
				while (not saw_pause or not match_view.running) and Time.get_ticks_msec()<resume_deadline:
					await process_frame
				await create_timer(1.2).timeout
				if not saw_pause or match_view.battle.model.groups.size()!=2 or not match_view.running:
					push_error("O host não confirmou a pausa e a retomada com os dois batalhões")
					quit(1)
					return
				var options=match_view.overlay.room_menu
				options.get_popup().id_pressed.emit(options.Action.EXIT)
				await create_timer(0.4).timeout
				quit()
				return
		if joined and ui.page=="menu" and prepared:
			print("VOLTOU ",ui.status.text)
			quit(0 if "fechou" in ui.status.text else 1)
			return
	push_error("Tempo esgotado")
	quit(1)
