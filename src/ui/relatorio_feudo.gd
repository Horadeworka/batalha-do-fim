extends VBoxContainer

const Style = preload("estilo.gd")
const Hud = Style.Hud

var inventory := Hud.new()
var summary := Label.new()

func _ready() -> void:
	position=Vector2(Hud.X,68)
	size=Vector2(Hud.WIDTH,812)
	mouse_filter=MOUSE_FILTER_IGNORE
	theme=Style.theme()
	add_theme_constant_override("separation",16)
	inventory.embedded=true
	inventory.custom_minimum_size.y=154
	inventory.update_data("FEUDO ALIADO","Estoque",{})
	add_child(inventory)

	var margins := MarginContainer.new()
	margins.size_flags_vertical=SIZE_EXPAND_FILL
	margins.add_theme_constant_override("margin_left",20)
	margins.add_theme_constant_override("margin_right",20)
	add_child(margins)
	var scroll := ScrollContainer.new()
	scroll.horizontal_scroll_mode=ScrollContainer.SCROLL_MODE_DISABLED
	margins.add_child(scroll)
	summary.size_flags_horizontal=SIZE_EXPAND_FILL
	summary.autowrap_mode=TextServer.AUTOWRAP_WORD_SMART
	summary.add_theme_constant_override("line_spacing",6)
	summary.add_theme_font_size_override("font_size",16)
	summary.text="Dados do feudo indisponíveis."
	scroll.add_child(summary)

func update_report(details: String, resources: Dictionary) -> void:
	if summary.text!=details:
		summary.text=details
	inventory.update_data("FEUDO ALIADO","Estoque",resources)
