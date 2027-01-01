extends ColorRect

const Style = preload("res://src/ui/estilo.gd")
const Settings = preload("res://src/Gerenciamento/configuracao.gd")
var body := VBoxContainer.new()
var summary := Label.new()

func build(title: String) -> void:
	position = Vector2(0,60)
	size = Vector2(1090,774)
	theme=Style.theme()
	color=Color("081521f8")
	body.position=Vector2(27,24)
	body.size=Vector2(1036,726)
	body.add_theme_constant_override("separation", 12)
	add_child(body)
	var header := HBoxContainer.new()
	body.add_child(header)
	heading(header, title, 30)
	var close := Button.new()
	close.custom_minimum_size.x=154
	close.text = "Fechar  [Esc]"
	close.pressed.connect(hide)
	header.add_child(close)
	summary.add_theme_stylebox_override("normal",Style.box("162a39","415565",10))
	summary.add_theme_color_override("font_color",Style.Hud.TEXT)
	summary.autowrap_mode=TextServer.AUTOWRAP_WORD_SMART
	body.add_child(summary)
	hide()

func heading(parent: Control, caption: String, font_size := 21) -> void:
	var item := Label.new()
	item.text = caption
	item.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	item.add_theme_font_size_override("font_size", font_size)
	item.add_theme_color_override("font_color", Style.Hud.GOLD)
	parent.add_child(item)

func scroll_area(parent: Control) -> ScrollContainer:
	var scroll := ScrollContainer.new()
	scroll.size_flags_vertical = Control.SIZE_EXPAND_FILL
	scroll.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	parent.add_child(scroll)
	return scroll

static func resources(values: Array, show_zero := false) -> String:
	var parts := PackedStringArray()
	for i in range(values.size()):
		if show_zero or values[i] > 0:
			parts.append("%d %s" % [values[i], Settings.NAMES[i].to_lower()])
	return " · ".join(parts) if not parts.is_empty() else "Grátis"

func card(parent: Control, action: Callable) -> Button:
	var button := Button.new()
	button.custom_minimum_size = Vector2(320, 148)
	button.add_theme_font_size_override("font_size", 16)
	button.add_theme_color_override("font_disabled_color", Color("#afbcbf"))
	button.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	button.pressed.connect(action)
	parent.add_child(button)
	return button
