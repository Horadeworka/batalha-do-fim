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
var ip := Label.new()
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
	add_child(ip)
	ip.add_theme_stylebox_override("normal",box("0a1620df","574a34",10))
	ip.set_anchors_and_offsets_preset(PRESET_TOP_RIGHT,PRESET_MODE_MINSIZE,20)
	ip.grow_horizontal = GROW_DIRECTION_BEGIN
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

func sprite(parent: Control, key: String):
	var icon := TextureRect.new()
	icon.texture = texture("data/core/images/units/human-loyalists/"+key+".png")
	icon.texture_filter = TEXTURE_FILTER_NEAREST
	parent.add_child(icon)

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
	ip.visible = page == "menu"
	var initial := page=="menu"
	backdrop.texture=texture("res://art/menu_batalha_do_fim.png" if initial else "data/campaigns/Liberty/images/story/Halstead.webp")
	shade.visible=not initial
	if page=="match": return
	ip.text = "IP local   " + session.lan.ip if session.lan.ip else "Rede indisponível"
	var frame := box("091824de" if initial else "0c1924f5","bc9455" if initial else "b18c53",26)
	if initial:
		frame.shadow_color=Color("050a10ab")
		frame.shadow_size=16
	panel.add_theme_stylebox_override("panel",frame)
	body.add_theme_constant_override("separation",14 if initial else 10)
	panel.custom_minimum_size.x = {"menu":408,"help":740,"search":680,"room":1000,"loading":600}[page]
	if not initial: label(body,"B A T A L H A   D O   F I M     /     LAN   2 × 2",14,GOLD)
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
	ip.hide()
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
	test_toggle.position = Vector2(337, 8) if show_combat else Vector2(1140, 32)
	test_back.position = Vector2(520, 8) if show_combat else Vector2(1140, 92)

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
	label(body,"Guia do feudo",32)
	var list := scroll_list(400)
	var issues := []
	var data := Catalog.read_catalog(issues)
	if data.is_empty() or not issues.is_empty():
		var reason := "O catálogo está vazio ou indisponível." if data.is_empty() else "Algumas entradas do catálogo não puderam ser exibidas."
		ErrorDialog.present(self,"MENU-102" if data.is_empty() else "MENU-103","Erro ao abrir a ajuda",reason,"\n".join([Catalog.FILE]+issues))
	if data.is_empty():
		label(list,"Catálogo indisponível.")
		button(body,"Voltar",home)
		return
	for units in [false,true]:
		label(list,"Personagens" if units else "Recursos",21,GOLD)
		for entry in data.values():
			if (entry.size()>2) != units:
				continue
			var line := row(list)
			if units:
				sprite(line,entry[2])
			var column := VBoxContainer.new()
			column.size_flags_horizontal = SIZE_EXPAND_FILL
			line.add_child(column)
			label(column,entry[0])
			label(column,entry[1],16,MUTED).autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	button(body,"Voltar",home)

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

func lobby():
	var room = session.room
	label(body,"Sala de "+session.host_nick,30)
	label(body,"ID   "+session.code+"     •     %d / 4 jogadores" % room.players.size(),16,MUTED)
	var teams := row(body)
	for t in 2:
		var column := VBoxContainer.new()
		teams.add_child(column)
		column.size_flags_horizontal = SIZE_EXPAND_FILL
		column.custom_minimum_size.y = 260
		label(column,TEAMS[t],22,COLORS[t])
		column.add_child(HSeparator.new())
		for id in room.players:
			var p = room.players[id]
			if p.team != t:
				continue
			var suffix := "   •   Você" if id == session.me else ""
			if id == 1:
				suffix += "   •   Anfitrião"
			if p.get("bot",false):
				label(column,p.nick+"   •   "+ROLES[p.role]+"   •   Bot",17,GOLD)
				if session.host and room.phase=="lobby":
					var controls := row(column)
					for item in [["Mudar time","team"],["Mudar função","role"],["Remover","remove"]]:
						var btn := button(controls,item[0],session.edit_bot.bind(item[1],id,room.revision))
						btn.custom_minimum_size.y=34
						btn.add_theme_font_size_override("font_size",15)
						btn.tooltip_text=item[0]+" · "+p.nick
			else:
				label(column,p.nick+suffix,17,PAPER)
				label(column,ROLES[p.role]+"    "+p.ip+("   •   Sem resposta" if p.offline else ""),15,GOLD if p.offline else MUTED)
	message()
	var locked = session.pending or session.lost
	if room.phase == "countdown":
		label(body,"Início em %d segundos" % session.countdown,21,GOLD)
		button(body,"Cancelar início",session.act.bind("cancel"),locked,true)
	else:
		label(body,"Cada time precisa de um Combatente e um Gerenciador.",16,MUTED)
		var actions := row(body)
		button(actions,"Trocar time",session.act.bind("team"),locked)
		button(actions,"Trocar função",session.act.bind("role"),locked)
		if session.host:
			button(actions,"Adicionar bot",session.edit_bot.bind("add",0,room.revision),room.players.size()>=4)
			button(actions,"Iniciar partida",session.act.bind("start"),not room.complete(room.players),true)
	button(body,"Fechar sala" if session.host else "Sair da sala",home)

func loading():
	label(body,"Carregando partida…",32)
	var bar := ProgressBar.new()
	bar.max_value = 4
	bar.value = session.room.ready.size()
	body.add_child(bar)
	label(body,"%d de 4 confirmações" % session.room.ready.size(),18,GOLD)
	message()
	button(body,"Fechar sala" if session.host else "Sair da sala",home)

func _notification(what):
	if what == NOTIFICATION_WM_CLOSE_REQUEST:
		await session.leave()
		get_tree().quit()
