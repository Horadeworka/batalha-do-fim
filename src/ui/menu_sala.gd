extends MenuButton

signal exit_requested

const Style = preload("estilo.gd")
enum Action { EXIT }

func _ready() -> void:
	position=Vector2(16,8)
	size=Vector2(44,44)
	flat=false
	text="⚙"
	tooltip_text="Opções da sala"
	add_theme_font_size_override("font_size",24)
	add_theme_color_override("font_color",Style.Hud.GOLD)
	add_theme_stylebox_override("normal",Style.box("203747","516978",4))
	add_theme_stylebox_override("hover",Style.box("304c60","edca84",4))
	add_theme_stylebox_override("pressed",Style.box("142633","efc47b",4))
	var popup := get_popup()
	popup.theme=Style.theme()
	popup.min_size=Vector2i(190,0)
	popup.add_theme_stylebox_override("panel",Style.box("122332","95754a",8))
	popup.add_item("Fechar sala",Action.EXIT)
	popup.id_pressed.connect(_activate)

func set_exit_label(value: String) -> void:
	var popup := get_popup()
	popup.set_item_text(popup.get_item_index(Action.EXIT),value)

func _activate(id: int) -> void:
	if id==Action.EXIT:
		exit_requested.emit()
