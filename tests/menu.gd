extends SceneTree

func _initialize():
	run.call_deferred()

func run():
	change_scene_to_file(ProjectSettings.get_setting("application/run/main_scene"))
	await scene_changed
	var ui=current_scene
	var wallpaper=ui.backdrop.texture
	assert(wallpaper.get_width()>0)
	for pass_index in 2:
		await process_frame
		await process_frame
		var center=ui.size/2
		var bounds=ui.panel.get_rect()
		print("Menu ",ui.size," painel ",bounds)
		assert(bounds.get_center().distance_to(center)<2)
		assert(bounds.position.y>ui.size.y*0.26)
		assert(ui.field.alignment==HORIZONTAL_ALIGNMENT_CENTER)
		var buttons=ui.body.find_children("*","Button",false,false)
		assert(buttons.size()==4)
		for control in buttons+[ui.field]:
			assert(absf(control.get_global_rect().get_center().x-center.x)<1)
		buttons[2].pressed.emit()
		await process_frame
		assert(ui.feudo_test and not ui.panel.visible)
		ui.feudo_test.view.dispatch()
		for i in 100: ui.feudo_test.view.advance(0.1)
		ui.test_toggle.pressed.emit()
		assert(ui.combat_visible and ui.combat_test.view.visible)
		var battle=ui.combat_test.view
		battle.clear_draft()
		battle.change(ui.combat_test.TROOPS.spearman,1)
		battle.create_group()
		assert(battle.chosen and battle.draft.is_empty())
		battle.visit(2)
		assert(ui.combat_test.model.groups[0].dest==2)
		ui.test_back.pressed.emit()
		assert(ui.panel.visible and not ui.feudo_test)
		ui.body.find_children("*","Button",false,false)[3].pressed.emit()
		assert(ui.page=="help" and ui.backdrop.texture!=wallpaper)
		await process_frame
		ui.home()
		assert(ui.backdrop.texture==wallpaper)
	print("MENU OK")
	quit()
