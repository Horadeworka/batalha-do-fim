extends SceneTree

func _initialize():
	run.call_deferred()

func click_cell(cell: Rect2, mouse:=MOUSE_BUTTON_LEFT):
	for pressed in [true,false]:
		var event=InputEventMouseButton.new()
		event.button_index=mouse
		event.position=cell.get_center()
		event.pressed=pressed
		root.push_input(event,true)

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
		var estate=ui.feudo_test.view
		estate.stock[0]+=7
		await process_frame
		await process_frame
		var header=estate.hud.inventory
		assert(header.amounts()[0]==estate.stock[0])
		assert(header.ICONS.size()==6)
		var gathering = estate.hud.gathering
		estate.open_window(gathering)
		for area in estate.sources.size():
			gathering.switch_area(area)
			await process_frame
			await process_frame
			assert(not header.is_visible_in_tree() and gathering.area_picker.selected == area)
			assert(gathering.terrain_map.layout.size() == 10)
			for row in gathering.terrain_map.layout: assert(row.length() == (12 if area == 0 else 10))
			assert(gathering.terrain_map.scale.x > 1 and gathering.terrain_map.size.x > 0)
			assert(gathering.map_scroll.get_global_rect().end.x <= gathering.controls.global_position.x)
			assert(gathering.get_global_rect().encloses(gathering.controls.get_global_rect()))
			assert(gathering.assign_button.is_visible_in_tree())
		gathering.hide()
		assert(header.is_visible_in_tree())
		estate.dispatch()
		for i in 100: ui.feudo_test.view.advance(0.1)
		ui.test_toggle.pressed.emit()
		assert(ui.combat_visible and ui.combat_test.view.visible)
		var battle=ui.combat_test.view
		await process_frame
		await process_frame
		assert(not header.is_visible_in_tree())
		battle.clear_draft()
		var kind=ui.combat_test.TROOPS.spearman
		var cell=battle.picker.reserve_cell(kind)
		click_cell(cell)
		click_cell(cell)
		assert(battle.draft[kind]==1)
		click_cell(cell,MOUSE_BUTTON_RIGHT)
		assert(battle.picker.selected.is_empty())
		click_cell(cell)
		click_cell(battle.picker.member_cell(0))
		assert(battle.draft.is_empty() and battle.picker.selected.is_empty())
		click_cell(cell)
		click_cell(Rect2(battle.Game.POS[2], Vector2.ONE), MOUSE_BUTTON_RIGHT)
		assert(battle.draft.is_empty() and battle.picker.selected.is_empty())
		assert(ui.combat_test.model.groups[0].dest==2)
		ui.test_back.pressed.emit()
		assert(ui.panel.visible and not ui.feudo_test)
		ui.body.find_children("*","Button",false,false)[3].pressed.emit()
		assert(ui.page=="help" and ui.backdrop.texture!=wallpaper)
		await process_frame
		var tabs=ui.body.find_children("*","TabContainer",false,false)[0]
		assert(tabs.get_tab_count()==2)
		for index in [0,1,0]:
			tabs.current_tab=index
			await process_frame
			var scroll=tabs.get_current_tab_control()
			assert(scroll.name==["Recursos","Personagens"][index])
			assert(scroll.get_child(0).get_child_count()>0)
			assert(ui.panel.get_rect().size.y<=ui.size.y)
		ui.home()
		assert(ui.backdrop.texture==wallpaper)
	ui.page="search"
	for populated in [false,true]:
		if populated: ui.session.lan.rooms["0123456789abcdef"]={nick="Anfitriao"}
		ui.render()
		await process_frame
		await process_frame
		assert(Rect2(Vector2.ZERO,ui.size).encloses(ui.panel.get_rect()))
		assert(ui.status.text!="")
	ui.session.lan.rooms.clear()
	var room=ui.session.room
	room.join(1,"Host","local")
	for i in 3: assert(room.edit_bot(1,"add",0,room.revision))
	room.phase="loading"
	room.ready={1:true,-1:true}
	ui.page="loading"
	ui.render()
	await process_frame
	var bar=ui.body.find_children("*","ProgressBar",false,false)[0]
	assert(bar.value==2 and bar.max_value==4 and ui.room_menu.visible)
	assert(ui.room_menu.get_popup().get_item_text(0)=="Sair da sala")
	ui.session.host=true
	ui.render()
	assert(ui.room_menu.get_popup().get_item_text(0)=="Fechar sala")
	print("MENU OK")
	quit()
