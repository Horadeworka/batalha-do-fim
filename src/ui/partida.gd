extends CanvasLayer

signal exit_requested
signal toggle_requested
var toggle := Button.new()
var exit_button := Button.new()
var banner := Label.new()
var summary := Label.new()
var result := Label.new()
var notice := Label.new()
var manager := false

func _ready():
	layer=6
	for item in [banner,toggle,exit_button,summary,result,notice]:
		add_child(item)
		var style=StyleBoxFlat.new()
		style.bg_color=Color("122332fb")
		style.border_color=Color("95754a")
		style.set_border_width_all(1)
		style.set_corner_radius_all(5)
		style.set_content_margin_all(10)
		item.add_theme_stylebox_override("normal",style)
		item.add_theme_font_size_override("font_size",17)
		item.add_theme_color_override("font_color",Color("f3dfb6"))
		if item is Label: item.mouse_filter=Control.MOUSE_FILTER_IGNORE
	summary.position=Vector2(26,78)
	summary.add_theme_constant_override("line_spacing",8)
	summary.hide()
	result.position=Vector2(315,356)
	result.size=Vector2(810,150)
	result.horizontal_alignment=HORIZONTAL_ALIGNMENT_CENTER
	result.vertical_alignment=VERTICAL_ALIGNMENT_CENTER
	result.add_theme_font_size_override("font_size",24)
	result.hide()
	notice.position=Vector2(30,760)
	notice.hide()
	toggle.pressed.connect(toggle_requested.emit)
	exit_button.pressed.connect(exit_requested.emit)

func layout(team: int, manage: bool, at_home: bool, host: bool):
	manager=manage
	banner.text=["Azul · Sul","Vermelho · Norte"][team]+"   /   "+("Gerenciador" if manage else "Combatente")
	banner.position=Vector2(1130,74) if at_home else Vector2(337,8)
	toggle.position=Vector2(1130,136) if at_home else Vector2(646,8)
	exit_button.position=Vector2(1130,199) if at_home else Vector2(890,8)
	toggle.text=("Observar combate" if at_home else "Voltar ao feudo") if manage else ("Fechar relatório" if summary.visible else "Ver feudo aliado")
	exit_button.text="Fechar sala" if host else "Sair da partida"

func show_status(message: String):
	result.text=message
	result.visible=message!=""
	toggle.disabled=result.visible

func warn(message: String):
	notice.text=message
	notice.show()
	await get_tree().create_timer(2.5).timeout
	notice.hide()
