extends Control

const ErrorDialog = preload("erro.gd")

const Catalog = preload("../balanceamento/catalogo.gd")
const GOLD = Color("efc47b")
const PAPER = Color("f5ead3")
const MUTED = Color("b6c7cf")
const TEAMS = ["Time Azul","Time Vermelho"]
const COLORS = [Color("85caff"),Color("ff9788")]
const ROLES = {"CombatPlayer":"Combatente","MngPlayer":"Gerenciador"}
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
var field: LineEdit
var body := VBoxContainer.new()
var panel := PanelContainer.new()
var status: Label
var art := {}
var leave_room: Button
var backdrop := TextureRect.new()
var shade := ColorRect.new()

func _ready():
	mouse_filter=Control.MOUSE_FILTER_IGNORE
	get_tree().auto_accept_quit = false
	add_child(session)
	session.changed.connect(render)
	session.problem.connect(func(id,subject,reason,log_text): ErrorDialog.present(self,id,subject,reason,log_text))
	session.opened.connect(show_room)
	session.closed.connect(home)
	backdrop.mouse_filter=Control.MOUSE_FILTER_IGNORE
	backdrop.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	backdrop.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_COVERED
	add_child(backdrop)
	backdrop.set_anchors_and_offsets_preset(PRESET_FULL_RECT)
	shade.mouse_filter=Control.MOUSE_FILTER_IGNORE
	shade.color = Color("09152254")
	add_child(shade)
	shade.set_anchors_and_offsets_preset(PRESET_FULL_RECT)
	leave_room=button(self,"Fechar sala",home)
	leave_room.set_anchors_and_offsets_preset(PRESET_TOP_RIGHT,PRESET_MODE_MINSIZE,20)
	leave_room.grow_horizontal=GROW_DIRECTION_BEGIN
	add_child(panel)
	panel.add_child(body)
	body.add_theme_constant_override("separation",10)
	render()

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

func box(fill: String, border: String, pad: int) -> StyleBoxFlat:
	var style := StyleBoxFlat.new()
	style.bg_color = Color(fill)
	style.border_color = Color(border)
	style.set_border_width_all(1)
	style.set_corner_radius_all(5)
	style.set_content_margin_all(pad)
	return style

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
	btn.add_theme_stylebox_override("normal",box("805022" if primary else "203442","d6ad69" if primary else "536573",9))
	btn.add_theme_stylebox_override("hover",box("94632b" if primary else "324c5d","edca84",9))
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
	panel.visible=page!="match"
	for child in body.get_children():
		body.remove_child(child)
		child.queue_free()
	var in_room := page in ["room","loading"]
	leave_room.visible=in_room
	leave_room.text="Fechar sala" if session.host else "Sair da sala"
	var initial := page=="menu"
	var background="data/campaigns/Liberty/images/story/Halstead.webp"
	if initial: background="res://art/menu_batalha_do_fim.png"
	elif in_room: background="res://art/sala.png"
	elif page=="help": background="res://art/ajuda.png"
	backdrop.texture=texture(background)
	shade.visible=page=="search"
	if page=="match": return
	var frame := box("091824de" if initial or in_room else "0c1924f5","bc9455" if initial else "b18c53",26)
	if initial:
		frame.shadow_color=Color("050a10ab")
		frame.shadow_size=16
	panel.add_theme_stylebox_override("panel",frame)
	body.add_theme_constant_override("separation",14 if initial else 10)
	panel.custom_minimum_size.x = {"menu":408,"help":820,"search":680,"room":942,"loading":600}[page]
	if page=="search": label(body,"B A T A L H A   D O   F I M     /     LAN   2 × 2",14,GOLD)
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
	status.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	status.custom_minimum_size.y = 42

func menu():
	label(body,"Seu apelido",19,GOLD).horizontal_alignment=HORIZONTAL_ALIGNMENT_CENTER
	field = LineEdit.new()
	field.alignment=HORIZONTAL_ALIGNMENT_CENTER
	field.add_theme_font_size_override("font_size",19)
	field.add_theme_color_override("font_color",PAPER)
	field.add_theme_color_override("font_placeholder_color",MUTED)
	field.add_theme_stylebox_override("normal",box("07121cf0","687779",10))
	field.add_theme_stylebox_override("focus",box("0b1925","efc47b",10))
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
		btn.add_theme_stylebox_override("pressed",box("101d28","efc47b",9))

func open_feudo_test() -> void:
	if is_instance_valid(feudo_test):
		return
	feudo_test = EstateTest.new()
	panel.hide()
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
	test_toggle.position = Vector2(646, 8)
	test_back.position = Vector2(890, 8)

func toggle_test_view() -> void:
	show_test_view(not combat_visible)

func submit_test_combat(command: Dictionary) -> void:
	if not combat_test.execute(0, command):
		ErrorDialog.present(self,CombatTest.error_id(command),"Ordem de combate recusada",CombatTest.REJECTED)
	elif command.op=="form":
		combat_test.formed(combat_test.last_group,command.counts)

func reinforce_test_combat(kind: String) -> void:
	combat_test.reinforce(0, kind, 1)

func _process(delta: float) -> void:
	if combat_test:
		combat_test.advance(delta)
		feudo_test.rewards(combat_test.benefits(0))
		combat_test.show_resources(feudo_test.view.resource_totals())

func close_feudo_test() -> void:
	remove_child(combat_test.view)
	combat_test.view.queue_free()
	combat_test = null
	remove_child(feudo_test.view)
	feudo_test.view.queue_free()
	feudo_test = null
	render()

func choose(create: bool):
	if not session.Sala.valid(nick):
		status.text = "Use de 3 a 16 letras ou números, sem espaços."
		status.show()
		field.grab_focus()
		field.select_all()
		ErrorDialog.present(self,"MENU-101","Apelido inválido",status.text)
	elif create:
		session.create(nick)
	else:
		page = "search"
		session.search(nick)

func scroll_list(height: int) -> VBoxContainer:
	var scroll := ScrollContainer.new()
	scroll.custom_minimum_size.y = height
	body.add_child(scroll)
	var list := VBoxContainer.new()
	list.size_flags_horizontal = SIZE_EXPAND_FILL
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
	tabs.add_theme_stylebox_override("panel",box("07131f","485769",10))
	tabs.add_theme_stylebox_override("tab_selected",box("704621","d6ad69",11))
	tabs.add_theme_stylebox_override("tab_unselected",box("182d3c","485769",11))
	tabs.add_theme_stylebox_override("tab_hovered",box("304756","d6ad69",11))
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
	card.add_theme_stylebox_override("panel",box("152938","2d4453",10))
	list.add_child(card)
	var line := row(card)
	var icon := TextureRect.new()
	icon.custom_minimum_size=Vector2(62,62)
	icon.expand_mode=TextureRect.EXPAND_IGNORE_SIZE
	icon.stretch_mode=TextureRect.STRETCH_KEEP_CENTERED
	if entry.size()>2:
		icon.texture=texture("data/core/images/units/human-loyalists/"+entry[2]+".png")
		icon.texture_filter=TEXTURE_FILTER_NEAREST
	else:
		var path="res://art/hud/"+id+".svg"
		if ResourceLoader.exists(path): icon.texture=texture(path)
	line.add_child(icon)
	var column := VBoxContainer.new()
	column.size_flags_horizontal=SIZE_EXPAND_FILL
	column.alignment=BoxContainer.ALIGNMENT_CENTER
	line.add_child(column)
	label(column,entry[0],20,GOLD).autowrap_mode=TextServer.AUTOWRAP_WORD_SMART
	label(column,entry[1],17,PAPER).autowrap_mode=TextServer.AUTOWRAP_WORD_SMART

func search_page():
	label(body,"Salas na rede",32)
	message()
	var list := scroll_list(270)
	for key in session.lan.rooms:
		var item = session.lan.rooms[key]
		button(list,"Sala de %s    •    %s    ›" % [item.nick,key],session.connect_room.bind(key),session.joining)
	var actions := row(body)
	button(actions,"Voltar",home)
	button(actions,"Atualizar",session.search.bind(nick),session.joining,true)

func player_slot(column: Control, team: int, seat: int, locked: bool):
	var room=session.room
	var id=room.occupant(team,seat)
	var card=PanelContainer.new()
	card.custom_minimum_size.y=108
	card.add_theme_stylebox_override("panel",box("102639ef" if team==0 else "321e29ef","496783" if team==0 else "854f50",12))
	column.add_child(card)
	if not id:
		if session.host and room.phase=="lobby" and room.players.size()<4:
			var add=button(card,"+",session.edit_bot.bind("add",0,room.revision,team+seat*2),locked)
			add.name="Add%d" % (team+seat*2)
			add.tooltip_text="Adicionar bot · "+TEAMS[team]
			add.add_theme_font_size_override("font_size",32)
			add.add_theme_stylebox_override("normal",box("07121c55","00000000",4))
		else:
			label(card,"Vaga livre",17,MUTED).horizontal_alignment=HORIZONTAL_ALIGNMENT_CENTER
		return
	var p=room.players[id]
	var bot=p.get("bot",false)
	var editable=(id==session.me or (session.host and bot)) and room.phase=="lobby"
	var line=row(card)
	var info=VBoxContainer.new()
	info.size_flags_horizontal=SIZE_EXPAND_FILL
	line.add_child(info)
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
		roles.add_theme_stylebox_override("normal",box("091824cc","536573",8))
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
		var arrow=button(line,"→" if team==0 else "←",move,locked)
		arrow.name="Move"+str(id)
		arrow.tooltip_text="Mover para "+TEAMS[1-team]
		arrow.size_flags_horizontal=SIZE_SHRINK_CENTER
		arrow.size_flags_vertical=SIZE_SHRINK_CENTER
		arrow.add_theme_font_size_override("font_size",26)
		if team==1: line.move_child(arrow,0)
	else:
		label(controls,ROLES[p.role],17,MUTED)

func lobby():
	var room=session.room
	var locked=session.pending or session.lost
	label(body,"Sala de "+session.host_nick,30,GOLD).horizontal_alignment=HORIZONTAL_ALIGNMENT_CENTER
	label(body,"ID   "+session.code+"     •     %d / 4 jogadores" % room.players.size(),16,MUTED).horizontal_alignment=HORIZONTAL_ALIGNMENT_CENTER
	var teams=row(body)
	for team in 2:
		var column=VBoxContainer.new()
		teams.add_child(column)
		column.size_flags_horizontal=SIZE_EXPAND_FILL
		column.add_theme_constant_override("separation",10)
		label(column,TEAMS[team],22,COLORS[team]).horizontal_alignment=HORIZONTAL_ALIGNMENT_CENTER
		# Trocas temporárias podem concentrar mais de dois jogadores no mesmo time.
		for seat in 4:
			if seat<2 or room.occupant(team,seat): player_slot(column,team,seat,locked)
	message()
	status.visible=not session.notice.is_empty()
	status.horizontal_alignment=HORIZONTAL_ALIGNMENT_CENTER
	if room.phase=="countdown":
		label(body,"Início em %d segundos" % session.countdown,21,GOLD).horizontal_alignment=HORIZONTAL_ALIGNMENT_CENTER
		button(body,"Cancelar início",session.act.bind("cancel"),locked,true)
	else:
		label(body,"Cada time precisa de um Combatente e um Gerenciador.",16,MUTED).horizontal_alignment=HORIZONTAL_ALIGNMENT_CENTER
		if session.host:
			button(body,"Iniciar partida",session.act.bind("start"),locked or not room.complete(room.players),true)

func loading():

	label(body,"Carregando partida…",32)
	var bar := ProgressBar.new()
	bar.max_value = 4
	bar.value = session.room.ready.size()
	body.add_child(bar)
	label(body,"%d de 4 confirmações" % session.room.ready.size(),18,GOLD)
	message()

func _notification(what):
	if what == NOTIFICATION_WM_CLOSE_REQUEST:
		await session.leave()
		get_tree().quit()
