extends Control

const ErrorDialog = preload("erro.gd")
const Nickname = preload("../perfil/apelido.gd")
const Profile = preload("../perfil/perfil.gd")
const Skills = preload("../balanceamento/habilidades.gd")
const SkillsPreview = preload("arvore_resumo.gd")
const SkillsEditor = preload("arvore_habilidades.gd")

const Catalog = preload("../balanceamento/catalogo.gd")
const GOLD = Color("efc47b")
const PAPER = Color("f5ead3")
const MUTED = Color("b6c7cf")
const TEAMS = ["Time Azul","Time Vermelho"]
const COLORS = [Color("85caff"),Color("ff9788")]
const ROLES = {"CombatPlayer":"Combatente","MngPlayer":"Gerenciador"}
const SWITCH_TEAM_ICON = preload("res://art/hud/trocar_time.svg")
const EstateTest = preload("../partida/feudo.gd")
const CombatTest = preload("res://src/partida/combate.gd")
var feudo_test: EstateTest
var combat_test: CombatTest
var combat_visible := false
var test_toggle: Button
var test_back: Button
var session := preload("../sessao/sessao.gd").new()
var page := "menu"
var nick := ""
var profile := Profile.new()
var _saved_nick := ""
var field: LineEdit
var body := VBoxContainer.new()
var panel := PanelContainer.new()
var volume := preload("volume.gd").new()
var status: Label
var art := {}
var room_menu := preload("menu_sala.gd").new()
@onready var skills_editor := SkillsEditor.new()
var backdrop := TextureRect.new()
const Style = preload("estilo.gd")

func _ready():
	mouse_filter=Control.MOUSE_FILTER_IGNORE
	get_tree().auto_accept_quit = false
	nick = profile.load_nickname()
	session.preferred_skills=profile.load_skills()
	_saved_nick = nick
	add_child(session)
	session.changed.connect(render)
	session.problem.connect(show_problem)
	session.opened.connect(show_room)
	session.closed.connect(home)
	backdrop.mouse_filter=Control.MOUSE_FILTER_IGNORE
	backdrop.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	backdrop.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_COVERED
	add_child(backdrop)
	backdrop.set_anchors_and_offsets_preset(PRESET_FULL_RECT)
	add_child(panel)
	add_child(volume)
	add_child(room_menu)
	skills_editor.hide()
	add_child(skills_editor)
	skills_editor.applied.connect(func(role: String,ranks: Dictionary):
		session.act("skills",{role=role,ranks=ranks}))
	room_menu.exit_requested.connect(home)
	panel.add_child(body)
	body.add_theme_constant_override("separation",10)
	render()

func show_problem(id: String, subject: String, reason: String, log_text: String) -> void:
	if skills_editor.visible and skills_editor.waiting and id in ["SALA-402","SALA-403"]:
		skills_editor.rejected(reason)
	else:
		ErrorDialog.present(self,id,subject,reason,log_text)

func texture(path: String) -> Texture2D:
	if not art.has(path):
		var file := path if path.begins_with("res://") else "res://assets/"+path
		if ResourceLoader.exists(file):
			art[path] = load(file)
		else:
			var image := Image.new()
			var bytes := FileAccess.get_file_as_bytes(file)
			if path.ends_with(".png"):
				image.load_png_from_buffer(bytes)
			else:
				image.load_webp_from_buffer(bytes)
			art[path] = ImageTexture.create_from_image(image)
	return art[path]

func label(parent: Control, value: String, size_px := 17, color := PAPER) -> Label:
	var item := Label.new()
	item.text = value
	item.add_theme_font_size_override("font_size",size_px)
	item.add_theme_color_override("font_color",color)
	parent.add_child(item)
	return item

func row(parent: Control) -> HBoxContainer:
	var line := HBoxContainer.new()
	line.add_theme_constant_override("separation",12)
	parent.add_child(line)
	return line

func button(parent: Node, title: String, callback: Callable, disabled := false, primary := false) -> Button:
	var btn := Button.new()
	btn.text = title
	btn.disabled = disabled
	btn.size_flags_horizontal = SIZE_EXPAND_FILL
	btn.custom_minimum_size.y = 46
	btn.add_theme_font_size_override("font_size",18)
	btn.add_theme_stylebox_override("normal",Style.box("805022" if primary else "203442","d6ad69" if primary else "536573",9))
	btn.add_theme_stylebox_override("hover",Style.box("94632b" if primary else "324c5d","edca84",9))
	btn.add_theme_color_override("font_color",PAPER)
	btn.pressed.connect(callback)
	parent.add_child(btn)
	return btn

func home(msg := ""):
	if session.leaving:
		return
	await session.leave()
	session.notice = msg
	page = "menu"
	render()

func show_room():
	page = "room"
	render()

func render():
	if is_instance_valid(feudo_test):
		return
	if page in ["room","loading","match"]:
		page = "loading" if session.room.phase=="loading" else "room"
		if session.room.phase in ["playing","paused"]: page="match"
	if page!="room" or session.room.phase!="lobby" or session.lost: skills_editor.hide()
	panel.visible=page!="match"
	for child in body.get_children():
		body.remove_child(child)
		child.queue_free()
	var in_room := page in ["room","loading"]
	room_menu.visible=in_room
	room_menu.set_exit_label("Fechar sala" if session.host else "Sair da sala")
	if not in_room: room_menu.get_popup().hide()
	var initial := page=="menu"
	volume.visible = initial
	var background="res://art/travessia.png"
	if initial: background="res://art/menu_batalha_do_fim.png"
	elif page=="room": background="res://art/sala.png"
	elif page=="help": background="res://art/ajuda.png"
	backdrop.texture=texture(background)
	panel.theme=Style.theme() if page in ["search","loading"] else null
	if page=="match": return
	var frame := Style.box("091824de" if initial or in_room else "0c1924f5","bc9455" if initial else "b18c53",26)
	if initial:
		frame.shadow_color=Color("050a10ab")
		frame.shadow_size=16
	panel.add_theme_stylebox_override("panel",frame)
	body.add_theme_constant_override("separation",14 if initial else 10)
	panel.custom_minimum_size.x = {"menu":408,"help":820,"search":720,"room":1210,"loading":600}[page]
	match page:
		"menu": menu()
		"help": help_page()
		"search": search_page()
		"room": lobby()
		"loading": loading()
	panel.reset_size()
	panel.set_anchors_and_offsets_preset(PRESET_CENTER,PRESET_MODE_MINSIZE)
	panel.grow_horizontal=GROW_DIRECTION_BOTH
	panel.grow_vertical=GROW_DIRECTION_BOTH

func message():
	status = label(body,session.notice,16,GOLD)
	status.size.x=panel.custom_minimum_size.x-54
	status.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	status.custom_minimum_size.y = 42
	status.vertical_alignment=VERTICAL_ALIGNMENT_CENTER

func menu():
	label(body,"Seu apelido",19,GOLD).horizontal_alignment=HORIZONTAL_ALIGNMENT_CENTER
	field = LineEdit.new()
	field.alignment=HORIZONTAL_ALIGNMENT_CENTER
	field.add_theme_font_size_override("font_size",19)
	field.add_theme_color_override("font_color",PAPER)
	field.add_theme_color_override("font_placeholder_color",MUTED)
	field.add_theme_stylebox_override("normal",Style.box("07121cf0","687779",10))
	field.add_theme_stylebox_override("focus",Style.box("0b1925","efc47b",10))
	field.placeholder_text = "3 a 16 letras ou números"
	field.custom_minimum_size.y = 50
	field.text = nick
	field.text_changed.connect(func(value): nick = value)
	body.add_child(field)
	message()
	status.horizontal_alignment=HORIZONTAL_ALIGNMENT_CENTER
	status.visible=not status.text.is_empty()
	var create := button(body,"Criar sala",choose.bind(true),false,true)
	var join := button(body,"Entrar em sala",choose.bind(false))
	var test := button(body,"Testar gerenciamento",open_feudo_test)
	var help := button(body,"Ajuda",func():
		page = "help"
		render())
	for btn in [create,join,test,help]:
		btn.custom_minimum_size.y=48
		btn.add_theme_font_size_override("font_size",21)
		btn.add_theme_stylebox_override("pressed",Style.box("101d28","efc47b",9))

func balance_ready() -> bool:
	var problem=Catalog.DATA.validate()
	if problem.is_empty(): return true
	ErrorDialog.present(self,"MENU-104","Balanceamento inválido",problem,Catalog.FILE)
	return false

func open_feudo_test() -> void:
	if not balance_ready(): return
	if is_instance_valid(feudo_test):
		return
	feudo_test = EstateTest.new()
	panel.hide()
	volume.hide()
	feudo_test.mount(self)
	combat_test = CombatTest.new()
	combat_test.mount(self, 0, false, submit_test_combat)
	feudo_test.view.troop_departed.connect(reinforce_test_combat)
	var controls := CanvasLayer.new()
	controls.layer = 8
	feudo_test.view.add_child(controls)
	test_toggle = button(controls, "Ir para o combate", toggle_test_view)
	test_back = button(controls, "Voltar ao menu", close_feudo_test)
	show_test_view(false)

func show_test_view(show_combat: bool) -> void:
	combat_visible = show_combat
	feudo_test.present(not show_combat,true)
	combat_test.present(show_combat, show_combat)
	test_toggle.text = "Voltar ao feudo" if show_combat else "Ir para o combate"
	test_toggle.position = Vector2(740 if show_combat else 646, 8)
	test_back.position = Vector2(890, 8)

func toggle_test_view() -> void:
	show_test_view(not combat_visible)

func submit_test_combat(command: Dictionary) -> void:
	if not combat_test.execute(0, command):
		if command.op=="form": combat_test.cancel_pending_formation()
		if command.op=="split_order": combat_test.finish_split(false)
		if command.op=="scroll": combat_test.finish_scroll(false)
		ErrorDialog.present(self,CombatTest.error_id(command),"Ordem de combate recusada",CombatTest.REJECTED)
	elif command.op=="form":
		combat_test.formed(combat_test.last_group,command.counts)
	elif command.op=="split_order":
		combat_test.finish_split(true)
	elif command.op=="scroll":
		combat_test.finish_scroll(true)

func reinforce_test_combat(kind: String) -> void:
	combat_test.reinforce(0, kind, 1)

func _process(delta: float) -> void:
	if combat_test:
		combat_test.advance(delta)
		feudo_test.sync_day_time(combat_test.model.elapsed)
		feudo_test.rewards(combat_test.benefits(0))
		if combat_test.view.allied_report.is_visible_in_tree():
			combat_test.show_estate(feudo_test.summary(),feudo_test.view.resource_totals())

func close_feudo_test() -> void:
	remove_child(combat_test.view)
	combat_test.view.queue_free()
	combat_test = null
	remove_child(feudo_test.view)
	feudo_test.view.queue_free()
	feudo_test = null
	render()

func choose(create: bool):
	if not Nickname.valid(nick):
		status.text = "Use de 3 a 16 letras ou números, sem espaços."
		status.show()
		field.grab_focus()
		field.select_all()
		ErrorDialog.present(self,"MENU-101","Apelido inválido",status.text)
		return
	save_nickname()
	if not balance_ready(): return
	session.preferred_skills=profile.load_skills()
	if create:
		session.create(nick)
	else:
		page = "search"
		session.search(nick)

func save_nickname() -> void:
	if nick == _saved_nick:
		return
	var result := profile.save_nickname(nick)
	if result == OK:
		_saved_nick = nick
	elif result != ERR_INVALID_PARAMETER:
		push_warning("Não foi possível salvar o apelido no perfil local: %s" % error_string(result))

func save_confirmed_skills(builds: Dictionary) -> void:
	var allocations := Skills.profile_allocations(builds)
	if allocations==session.preferred_skills: return
	var result := profile.save_skills(allocations)
	if result==OK:
		session.preferred_skills=allocations
	else:
		push_warning("Não foi possível salvar as árvores no perfil local: %s" % error_string(result))

func scroll_list(height: int) -> VBoxContainer:
	var frame:=PanelContainer.new()
	frame.add_theme_stylebox_override("panel",Style.box("071521","415463",10))
	body.add_child(frame)
	var scroll := ScrollContainer.new()
	scroll.custom_minimum_size.y = height
	frame.add_child(scroll)
	var list := VBoxContainer.new()
	list.size_flags_horizontal = SIZE_EXPAND_FILL
	list.add_theme_constant_override("separation",8)
	scroll.add_child(list)
	return list

func help_page():
	label(body,"Guia do Feudo",32,GOLD).horizontal_alignment=HORIZONTAL_ALIGNMENT_CENTER
	var issues := []
	var data := Catalog.read_catalog(issues)
	if data.is_empty() or not issues.is_empty():
		var reason := "O catálogo está vazio ou indisponível." if data.is_empty() else "Algumas entradas do catálogo não puderam ser exibidas."
		ErrorDialog.present(self,"MENU-102" if data.is_empty() else "MENU-103","Erro ao abrir a ajuda",reason,"\n".join([Catalog.FILE]+issues))
	if data.is_empty():
		label(body,"Catálogo indisponível.")
		button(body,"Voltar",home)
		return
	var tabs := TabContainer.new()
	tabs.custom_minimum_size.y=432
	tabs.tab_alignment=TabBar.ALIGNMENT_CENTER
	tabs.add_theme_stylebox_override("panel",Style.box("07131f","485769",10))
	tabs.add_theme_stylebox_override("tab_selected",Style.box("704621","d6ad69",11))
	tabs.add_theme_stylebox_override("tab_unselected",Style.box("182d3c","485769",11))
	tabs.add_theme_stylebox_override("tab_hovered",Style.box("304756","d6ad69",11))
	tabs.add_theme_font_size_override("font_size",19)
	tabs.add_theme_color_override("font_selected_color",PAPER)
	tabs.add_theme_color_override("font_unselected_color",MUTED)
	body.add_child(tabs)
	for units in [false,true]:
		var scroll := ScrollContainer.new()
		scroll.name="Personagens" if units else "Recursos"
		scroll.horizontal_scroll_mode=ScrollContainer.SCROLL_MODE_DISABLED
		tabs.add_child(scroll)
		var list := VBoxContainer.new()
		list.size_flags_horizontal=SIZE_EXPAND_FILL
		list.add_theme_constant_override("separation",8)
		scroll.add_child(list)
		for id in data:
			var entry=data[id]
			if (entry.size()>2)==units: help_entry(list,id,entry)
		if not list.get_child_count(): label(list,"Nenhuma entrada disponível.",17,MUTED)
	button(body,"Voltar ao menu",home)

func help_entry(list: Control, id: String, entry: Array):
	var card := PanelContainer.new()
	card.add_theme_stylebox_override("panel",Style.box("152938","2d4453",10))
	list.add_child(card)
	var line := row(card)
	var icon := TextureRect.new()
	icon.custom_minimum_size=Vector2(62,62)
	icon.expand_mode=TextureRect.EXPAND_IGNORE_SIZE
	icon.stretch_mode=TextureRect.STRETCH_KEEP_CENTERED
	if entry.size()>2:
		icon.texture=entry[2]
		icon.texture_filter=TEXTURE_FILTER_NEAREST
	else:
		for item in Catalog.DATA.goods:
			if item and item.id==id: icon.texture=item.icon
	line.add_child(icon)
	var column := VBoxContainer.new()
	column.size_flags_horizontal=SIZE_EXPAND_FILL
	column.alignment=BoxContainer.ALIGNMENT_CENTER
	line.add_child(column)
	label(column,entry[0],20,GOLD).autowrap_mode=TextServer.AUTOWRAP_WORD_SMART
	label(column,entry[1],17,PAPER).autowrap_mode=TextServer.AUTOWRAP_WORD_SMART

func search_page():
	label(body,"Salas na rede",32,GOLD).horizontal_alignment=HORIZONTAL_ALIGNMENT_CENTER
	var rooms=session.lan.rooms
	message()
	status.horizontal_alignment=HORIZONTAL_ALIGNMENT_CENTER
	if status.text.is_empty():
		status.text="Escolha uma sala para entrar." if rooms else "Nenhuma sala encontrada."
		status.add_theme_color_override("font_color",MUTED)
	var list := scroll_list(260)
	if rooms.is_empty():
		var hint=label(list,"Verifique se o anfitrião está na mesma rede local.",17,MUTED)
		hint.custom_minimum_size.y=250
		hint.vertical_alignment=VERTICAL_ALIGNMENT_CENTER
		hint.horizontal_alignment=HORIZONTAL_ALIGNMENT_CENTER
	for key in rooms:
		var join=button(list,"Sala de %s    ·    %s    →" % [rooms[key].nick,key],session.connect_room.bind(key),session.joining)
		join.custom_minimum_size.y=54
		join.tooltip_text="Entrar na sala de "+rooms[key].nick
	var actions := row(body)
	button(actions,"Voltar",home)
	button(actions,"Atualizar",session.search.bind(nick),session.joining,true)

func player_slot(column: Control, team: int, seat: int, locked: bool):
	var room=session.room
	var id=room.occupant(team,seat)
	var card=PanelContainer.new()
	card.custom_minimum_size.y=108
	card.add_theme_stylebox_override("panel",Style.box("102639ef" if team==0 else "321e29ef","496783" if team==0 else "854f50",12))
	column.add_child(card)
	if not id:
		if session.host and room.phase=="lobby" and room.players.size()<4:
			var add=button(card,"+",session.edit_bot.bind("add",0,room.revision,team+seat*2),locked)
			add.name="Add%d" % (team+seat*2)
			add.tooltip_text="Adicionar bot · "+TEAMS[team]
			add.add_theme_font_size_override("font_size",32)
			add.add_theme_stylebox_override("normal",Style.box("07121c55","00000000",4))
		else:
			label(card,"Vaga livre",17,MUTED).horizontal_alignment=HORIZONTAL_ALIGNMENT_CENTER
		return
	var p=room.players[id]
	var bot=p.get("bot",false)
	var editable=(id==session.me or (session.host and bot)) and room.phase=="lobby"
	var info=VBoxContainer.new()
	card.add_child(info)
	var title=row(info)
	var name_label=label(title,p.nick,20,Color("ffdf52") if id==session.me else PAPER)
	name_label.size_flags_horizontal=SIZE_EXPAND_FILL
	name_label.text_overrun_behavior=TextServer.OVERRUN_TRIM_ELLIPSIS
	if not bot:
		name_label.mouse_filter=MOUSE_FILTER_STOP
		name_label.tooltip_text=p.nick+"  ·  IP "+p.ip
	if p.offline or bot or id==1:
		label(title,"Sem resposta" if p.offline else ("Bot" if bot else "Anfitrião"),15,MUTED)
	var controls=row(info)
	if editable:
		var roles=OptionButton.new()
		roles.name="Role"+str(id)
		roles.size_flags_horizontal=SIZE_EXPAND_FILL
		roles.custom_minimum_size.y=40
		roles.add_theme_stylebox_override("normal",Style.box("091824cc","536573",8))
		for role in room.ROLES: roles.add_item(ROLES[role])
		roles.select(room.ROLES.find(p.role))
		roles.disabled=locked
		var change=session.edit_bot.bind("role",id,room.revision) if bot else session.act.bind("role")
		roles.item_selected.connect(func(index):
			if room.ROLES[index]!=p.role: change.call())
		controls.add_child(roles)
		if bot:
			var remove=button(controls,"Remover",session.edit_bot.bind("remove",id,room.revision),locked)
			remove.size_flags_horizontal=SIZE_SHRINK_END
			remove.custom_minimum_size.y=40
			remove.add_theme_font_size_override("font_size",15)
		var move=session.edit_bot.bind("team",id,room.revision) if bot else session.act.bind("team")
		var arrow=button(controls,"",move,locked)
		arrow.name="Move"+str(id)
		arrow.tooltip_text="Mover para "+TEAMS[1-team]
		arrow.theme=Style.theme()
		arrow.icon=SWITCH_TEAM_ICON
		arrow.icon_alignment=HORIZONTAL_ALIGNMENT_CENTER
		arrow.size_flags_horizontal=SIZE_SHRINK_END
		arrow.custom_minimum_size=Vector2(44,40)
		arrow.add_theme_color_override("icon_normal_color",COLORS[1-team])
		arrow.add_theme_stylebox_override("normal",Style.box("3d2832" if team==0 else "19374e","854f50" if team==0 else "496783",8))
		arrow.add_theme_stylebox_override("hover",Style.box("623943" if team==0 else "29516e","edca84",8))
	else:
		label(controls,ROLES[p.role],17,MUTED)

func lobby():
	var room=session.room
	var locked=session.pending or session.lost
	label(body,"Sala de "+session.host_nick,30,GOLD).horizontal_alignment=HORIZONTAL_ALIGNMENT_CENTER
	label(body,"ID   "+session.code+"     •     %d / 4 jogadores" % room.players.size(),16,MUTED).horizontal_alignment=HORIZONTAL_ALIGNMENT_CENTER
	var layout=row(body)
	var teams=row(layout)
	teams.size_flags_horizontal=SIZE_EXPAND_FILL
	for team in 2:
		var column=VBoxContainer.new()
		teams.add_child(column)
		column.size_flags_horizontal=SIZE_EXPAND_FILL
		column.add_theme_constant_override("separation",10)
		label(column,TEAMS[team],22,COLORS[team]).horizontal_alignment=HORIZONTAL_ALIGNMENT_CENTER
		# Trocas temporárias podem concentrar mais de dois jogadores no mesmo time.
		for seat in 4:
			if seat<2 or room.occupant(team,seat): player_slot(column,team,seat,locked)
	if room.players.has(session.me):
		var player: Dictionary = room.players[session.me]
		var current_role: String = player.role
		var builds: Dictionary = player.get("skills",{})
		if session.active: save_confirmed_skills(builds)
		var preview := SkillsPreview.new()
		preview.name="SkillTreePreview"
		var ranks: Dictionary = builds.get(current_role,{})
		preview.setup(current_role,ranks,locked or player.offline or room.phase!="lobby")
		layout.add_child(preview)
		preview.pressed.connect(func(): skills_editor.open(current_role,ranks))
		skills_editor.sync(current_role,ranks,locked or player.offline)
	message()
	status.visible=not session.notice.is_empty()
	status.horizontal_alignment=HORIZONTAL_ALIGNMENT_CENTER
	if room.phase=="countdown":
		label(body,"Início em %d segundos" % session.countdown,21,GOLD).horizontal_alignment=HORIZONTAL_ALIGNMENT_CENTER
		button(body,"Cancelar início",session.act.bind("cancel"),locked,true)
	else:
		if not room.has_required_roles(room.players):
			label(body,"Cada time precisa de um Combatente e um Gerenciador.",16,MUTED).horizontal_alignment=HORIZONTAL_ALIGNMENT_CENTER
		if session.host:
			button(body,"Iniciar partida",session.act.bind("start"),locked or not room.complete(room.players),true)

func loading():
	var room=session.room
	label(body,"Preparando a partida",32,GOLD).horizontal_alignment=HORIZONTAL_ALIGNMENT_CENTER
	label(body,"%d de 4 confirmações" % room.ready.size(),18,MUTED).horizontal_alignment=HORIZONTAL_ALIGNMENT_CENTER
	var bar := ProgressBar.new()
	bar.max_value=4
	bar.value=room.ready.size()
	bar.custom_minimum_size.y=16
	bar.show_percentage=false
	body.add_child(bar)
	for team in 2:
		label(body,TEAMS[team],20,COLORS[team])
		for id in room.players:
			var p=room.players[id]
			if p.team!=team: continue
			var line=row(body)
			var player=label(line,p.nick,18,Color("ffdf52") if id==session.me else PAPER)
			player.size_flags_horizontal=SIZE_EXPAND_FILL
			player.text_overrun_behavior=TextServer.OVERRUN_TRIM_ELLIPSIS
			label(line,ROLES[p.role],16,MUTED)
			var ready=room.ready.has(id)
			var state=label(line,"Pronto" if ready else "Aguardando…",17,Color("91debc") if ready else GOLD)
			state.custom_minimum_size.x=118
			state.horizontal_alignment=HORIZONTAL_ALIGNMENT_RIGHT
	message()
	status.visible=not session.notice.is_empty()

func _notification(what):
	if what == NOTIFICATION_WM_CLOSE_REQUEST:
		save_nickname()
		await session.leave()
		get_tree().quit()
