extends SceneTree

func _initialize():
	run.call_deferred()

func click(rect: Rect2):
	for pressed in [true, false]:
		var event := InputEventMouseButton.new()
		event.button_index = MOUSE_BUTTON_LEFT
		event.position = rect.get_center()
		event.pressed = pressed
		root.push_input(event, true)

func run():
	var mixer = root.get_node("AudioUI")
	mixer.settings_path = "res://.godot/audio-test.cfg"
	mixer.set_volume(mixer.MASTER, 100)
	mixer.set_volume(mixer.MUSIC, 100)
	var master := AudioServer.get_bus_index(mixer.MASTER)
	var music := AudioServer.get_bus_index(mixer.MUSIC)
	assert(master == 0 and music > 0 and AudioServer.get_bus_send(music) == mixer.MASTER)
	assert(mixer.player.stream.resource_path == "res://recursos_oficiais/audio/interface/button.wav")
	assert(mixer.player.stream.get_length() > 0)
	change_scene_to_file(ProjectSettings.get_setting("application/run/main_scene"))
	await scene_changed
	await process_frame
	await process_frame
	var menu = current_scene
	var controls = menu.volume
	assert(controls.is_visible_in_tree() and not controls.get_global_rect().intersects(menu.panel.get_global_rect()))
	assert(menu.get_global_rect().encloses(controls.get_global_rect()))
	var general = controls.find_child("Master", true, false)
	var track = controls.find_child("Music", true, false)
	general.get_node("Level").value = 64
	track.get_node("Level").value = 31
	assert(is_equal_approx(db_to_linear(AudioServer.get_bus_volume_db(master)), 0.64))
	assert(is_equal_approx(db_to_linear(AudioServer.get_bus_volume_db(music)), 0.31))
	click(track.get_node("Mute").get_global_rect())
	assert(AudioServer.is_bus_mute(music) and not AudioServer.is_bus_mute(master))
	assert(mixer.player.playing)
	mixer.player.stop()
	click(general.get_node("Mute").get_global_rect())
	assert(AudioServer.is_bus_mute(master) and not mixer.player.playing)
	click(general.get_node("Mute").get_global_rect())
	assert(not AudioServer.is_bus_mute(master) and AudioServer.is_bus_mute(music))
	assert(general.get_node("Level").value == 64 and mixer.player.playing)
	await create_timer(0.45).timeout
	var saved := ConfigFile.new()
	assert(saved.load(mixer.settings_path) == OK)
	assert(saved.get_value("Master","volume") == 64 and saved.get_value("Music","muted"))
	mixer.player.stop()
	var help = menu.body.find_children("*","Button",false,false)[3]
	click(help.get_global_rect())
	assert(menu.page=="help" and not controls.visible and mixer.player.playing)
	menu.page="menu"
	menu.render()
	assert(controls.visible and track.get_node("Percent").text == "Mudo")
	track.get_node("Level").value = 45
	assert(not AudioServer.is_bus_mute(music))
	general.get_node("Level").value = 0
	assert(AudioServer.is_bus_mute(master))
	general.get_node("Level").value = 50
	menu.open_feudo_test()
	assert(not controls.visible)
	menu.test_toggle.pressed.emit()
	var battle = menu.combat_test.view
	await process_frame
	await process_frame
	mixer.player.stop()
	battle.game.sides[battle.team].stock[0]=1
	click(battle.picker.reserve_cell(0))
	assert(not battle.draft.is_empty() and mixer.player.playing)
	mixer.player.stop()
	click(Rect2(15,125,5,5))
	assert(not mixer.player.playing)
	menu.close_feudo_test()
	assert(controls.visible)
	# Deixe o servidor de áudio liberar as vozes interrompidas antes de sair.
	await create_timer(0.2).timeout
	print("ÁUDIO OK")
	quit()
