extends CanvasLayer

const Style=preload("estilo.gd")

signal exit_requested
signal toggle_requested
var toggle := Button.new()
var exit_button := Button.new()
var banner := Label.new()
var summary := Label.new()
var inventory := Style.Hud.new()
var result := Label.new()
var manager := false

func _ready():
	layer=6
	for item in [banner,toggle,exit_button,summary,result]:
		add_child(item)
		item.theme=Style.theme()
		item.add_theme_stylebox_override("normal",Style.box("122332fb","95754a",10))
		item.add_theme_font_size_override("font_size",17)
		item.add_theme_color_override("font_color",Color("f3dfb6"))
		if item is Label: item.mouse_filter=Control.MOUSE_FILTER_IGNORE
	summary.position=Vector2(26,78)
	var background=Style.box("091824c9","95754acc",16)
	background.content_margin_top=166
	summary.add_theme_stylebox_override("normal",background)
	summary.custom_minimum_size.x=Style.Hud.WIDTH
	summary.add_theme_constant_override("line_spacing",6)
	summary.add_theme_color_override("font_color",Style.Hud.TEXT)
	summary.add_theme_color_override("font_shadow_color",Color.BLACK)
	summary.add_theme_font_size_override("font_size",16)
	inventory.embedded=true
	summary.add_child(inventory)
	show_resources({})
	summary.hide()
	result.position=Vector2(140,356)
	result.autowrap_mode=TextServer.AUTOWRAP_WORD_SMART
	result.add_theme_stylebox_override("normal",Style.box("0a1927fa","d6ad69",20))
	result.size=Vector2(810,150)
	result.horizontal_alignment=HORIZONTAL_ALIGNMENT_CENTER
	result.vertical_alignment=VERTICAL_ALIGNMENT_CENTER
	result.add_theme_font_size_override("font_size",24)
	result.hide()
	toggle.pressed.connect(toggle_requested.emit)
	exit_button.pressed.connect(exit_requested.emit)

func show_resources(data: Dictionary):
	inventory.update_data("FEUDO ALIADO","Estoque",data)

func layout(team: int, manage: bool, at_home: bool, host: bool):
	manager=manage
	banner.add_theme_color_override("font_color",[Color("85caff"),Color("ff9788")][team])
	banner.text=["Azul · Sul","Vermelho · Norte"][team]+"   /   "+("Gerenciador" if manage else "Combatente")
	banner.position=Vector2(337,8)
	toggle.position=Vector2(646,8)
	exit_button.position=Vector2(890,8)
	toggle.text=("Observar combate" if at_home else "Voltar ao feudo") if manage else ("Fechar relatório" if summary.visible else "Ver feudo aliado")
	exit_button.text="Fechar sala" if host else "Sair da partida"

func show_status(message: String):
	result.text=message
	result.visible=message!=""
	toggle.disabled=result.visible

func warn(error_id: String, message: String):
	preload("erro.gd").present(self,error_id,"Ordem de combate recusada",message)
