extends SceneTree

func _initialize():
	create_timer(15).timeout.connect(func(): quit(1))
	run.call_deferred()

func key(dialog, code, ctrl:=false):
	var event:=InputEventKey.new()
	event.keycode=code
	event.pressed=true
	event.ctrl_pressed=ctrl
	dialog.push_input(event,true)

func run():
	change_scene_to_file(ProjectSettings.get_setting("application/run/main_scene"))
	await scene_changed
	var ui=current_scene
	ui.choose(false)
	var popup=root.get_node("AvisosDeErro")
	assert(popup.visible and "Apelido inválido" in popup.report_text)
	key(popup,KEY_ESCAPE)
	assert(not popup.visible)
	ui.nick="Visitante"
	ui.choose(false)
	var s=ui.session
	if not s.searching:
		popup.dismiss()
		s.searching=true
		s.lan.ip="127.0.0.1"
	var code="1234567890abcdef"
	s.lan.rooms[code]={nick="Teste",ip=s.lan.ip,seen=Time.get_ticks_msec()}
	s.connect_room(code)
	while s.joining: await process_frame
	var report=popup.report_text
	print(report)
	assert(popup.visible and "5 segundos" in report and code in report and "38427" in report)
	assert(Time.get_ticks_msec()-s.attempt_started>=5000)
	assert(not s.joining and ui.page=="search")
	await create_timer(3.0).timeout
	assert(report==popup.report_text and popup.visible)
	if DisplayServer.get_name()=="headless":
		key(popup,KEY_C,true)
		assert("indisponível" in popup.feedback.text)
		assert(popup.visible)
	s.problem.emit("Outro erro","Falha de teste","Detalhes")
	s.problem.emit("Outro erro","Falha de teste","Detalhes")
	assert(popup.pending.size()==1 and popup.report_text==report)
	popup.close_button.pressed.emit()
	assert(popup.visible and "Outro erro" in popup.report_text)
	popup.close_requested.emit()
	assert(not popup.visible)
	ui.home()
	assert(ui.page=="menu")
	print("ERROS OK")
	quit()
