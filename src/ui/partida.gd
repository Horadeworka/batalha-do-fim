extends CanvasLayer

const Style=preload("estilo.gd")

signal exit_requested
signal toggle_requested
var toggle := Button.new()
var room_menu := preload("menu_sala.gd").new()
var banner := Label.new()
var result := Label.new()

func _ready():
	layer=6
	for item in [banner,toggle,result]:
		add_child(item)
		item.theme=Style.theme()
		item.add_theme_stylebox_override("normal",Style.box("122332fb","95754a",10))
		item.add_theme_font_size_override("font_size",17)
		item.add_theme_color_override("font_color",Color("f3dfb6"))
		if item is Label: item.mouse_filter=Control.MOUSE_FILTER_IGNORE
	result.position=Vector2(140,356)
	result.autowrap_mode=TextServer.AUTOWRAP_WORD_SMART
	result.add_theme_stylebox_override("normal",Style.box("0a1927fa","d6ad69",20))
	result.size=Vector2(810,150)
	result.horizontal_alignment=HORIZONTAL_ALIGNMENT_CENTER
	result.vertical_alignment=VERTICAL_ALIGNMENT_CENTER
	result.add_theme_font_size_override("font_size",24)
	result.hide()
	add_child(room_menu)
	toggle.pressed.connect(toggle_requested.emit)
	room_menu.exit_requested.connect(exit_requested.emit)

func layout(team: int, manage: bool, at_home: bool, host: bool):
	banner.add_theme_color_override("font_color",[Color("85caff"),Color("ff9788")][team])
	banner.text=["Azul · Sul","Vermelho · Norte"][team]+"   /   "+("Gerenciador" if manage else "Combatente")
	banner.position=Vector2(337,8)
	toggle.position=Vector2(646,8)
	toggle.visible=manage
	toggle.text="Observar combate" if at_home else "Voltar ao feudo"
	room_menu.set_exit_label("Fechar sala" if host else "Sair da partida")

func show_status(message: String):
	result.text=message
	result.visible=message!=""
	toggle.disabled=result.visible

func warn(error_id: String, message: String):
	preload("erro.gd").present(self,error_id,"Ordem de combate recusada",message)
