extends SceneTree

func _initialize():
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
	var s = ui.session
	var name_input = OS.get_cmdline_user_args()[0]
	click(ui,"Criar sala")
	assert(ui.page=="menu" and ui.status.text!="")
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
	var moves := ["Trocar time","Trocar time","Trocar função","Trocar função"]
	while Time.get_ticks_msec()-started < 35000:
		await process_frame
		var state = str(ui.page," ",s.room.phase," ",s.room.players.size()," ",s.notice)
		if last != state:
			print(name_input," ",state)
			last = state
		if ui.page=="search" and "em uso" in s.notice:
			click(ui,"Voltar")
			ui.field.text = name_input
			ui.field.text_changed.emit(name_input)
			click(ui,"Entrar em sala")
		if ui.page=="search" and not s.joining and not s.lan.rooms.is_empty():
			click(ui,"Sala de")
		if ui.page=="loading" and name_input=="Caio" and not dropped:
			dropped = true
			click(ui,"Sair")
			await create_timer(0.5).timeout
			click(ui,"Entrar em sala")
		if ui.page=="room":
			joined = true
			if name_input=="Ana" and s.room.players.size()==4 and not s.pending and s.room.phase=="lobby":
				if not moves.is_empty():
					click(ui,moves.pop_front())
				elif not silent:
					silent = true
					s.set_process(false)
					await create_timer(1.8).timeout
					s.set_process(true)
			if server and s.room.complete(s.room.players) and s.room.phase=="lobby":
				if (not retry and s.room.revision>=10) or s.notice=="Início cancelado." or s.room.round_id==2:
					retry = true
					click(ui,"Iniciar")
			if name_input=="Ana" and not canceled and s.room.phase=="countdown":
				canceled = true
				click(ui,"Cancelar")
		if s.game and not prepared:
			prepared = true
			print("PRONTO ",s.game.token)
			if server:
				await create_timer(0.8).timeout
				click(ui,"Fechar")
				await create_timer(0.4).timeout
				quit()
				return
		if joined and ui.page=="menu" and prepared:
			print("VOLTOU ",ui.status.text)
			quit(0 if "fechou" in ui.status.text else 1)
			return
	push_error("Tempo esgotado")
	quit(1)
