extends PanelContainer

const Mixer = preload("audio.gd")
@onready var audio: Mixer = get_node("/root/AudioUI")

const Style = preload("estilo.gd")
const GOLD := Color("efc47b")

class SoundButton extends Button:
	var music := false
	var silent := false

	func _draw() -> void:
		var ink := Color("ff9380") if silent else GOLD
		draw_set_transform(size * 0.5)
		if music:
			draw_circle(Vector2(-6, 6), 3.6, ink)
			draw_circle(Vector2(6, 3), 3.6, ink)
			draw_polyline([Vector2(-3, 6), Vector2(-3, -7), Vector2(9, -10), Vector2(9, 3)], ink, 2.6, true)
		else:
			draw_colored_polygon([Vector2(-11,-4), Vector2(-7,-4), Vector2(-1,-9),
				Vector2(-1,9), Vector2(-7,4), Vector2(-11,4)], ink)
			if not silent:
				for radius in [6, 10]:
					draw_arc(Vector2.ZERO, radius, -0.79, 0.79, 16, ink, 2, true)
		if silent:
			draw_line(Vector2(-10,-10),Vector2(11,10),Color("091824"),5,true)
			draw_line(Vector2(-10,-10),Vector2(11,10),ink,2.5,true)

func _ready() -> void:
	name = "Volume"
	theme = Style.theme()
	add_theme_stylebox_override("panel", Style.box("091824ed", "bc9455", 14))
	var rows := VBoxContainer.new()
	rows.add_theme_constant_override("separation", 9)
	add_child(rows)
	add_channel(rows, Mixer.MASTER, "Geral")
	add_channel(rows, Mixer.MUSIC, "Música")
	reset_size()
	set_anchors_and_offsets_preset(PRESET_BOTTOM_LEFT, PRESET_MODE_MINSIZE, 24)
	grow_vertical = GROW_DIRECTION_BEGIN

func add_channel(rows: VBoxContainer, bus: StringName, title: String) -> void:
	var row := HBoxContainer.new()
	row.name = bus
	row.add_theme_constant_override("separation", 10)
	rows.add_child(row)
	var icon := SoundButton.new()
	icon.name = "Mute"
	icon.music = bus == Mixer.MUSIC
	icon.custom_minimum_size = Vector2(40, 38)
	icon.mouse_default_cursor_shape = CURSOR_POINTING_HAND
	icon.add_theme_stylebox_override("normal", Style.box("142935", "536573", 2))
	var label := Label.new()
	label.text = title
	label.custom_minimum_size.x = 60
	var slider := HSlider.new()
	slider.name = "Level"
	slider.custom_minimum_size.x = 148
	slider.size_flags_vertical = SIZE_SHRINK_CENTER
	slider.max_value = 100
	slider.step = 1
	slider.value = audio.volume(bus)
	slider.tooltip_text = "Volume " + ("geral" if bus == Mixer.MASTER else "da música")
	slider.add_theme_stylebox_override("slider", Style.box("08141e", "556b79", 3))
	for state in ["grabber_area", "grabber_area_highlight"]:
		slider.add_theme_stylebox_override(state, Style.box("ce984f", "efc47b", 3))
	var value := Label.new()
	value.name = "Percent"
	value.custom_minimum_size.x = 55
	value.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	value.add_theme_font_size_override("font_size", 15)
	var refresh := func():
		icon.silent = audio.muted(bus) or audio.volume(bus) == 0
		icon.tooltip_text = ("Ativar" if icon.silent else "Silenciar") + (" som" if bus == Mixer.MASTER else " música")
		icon.queue_redraw()
		slider.set_value_no_signal(audio.volume(bus))
		value.text = "Mudo" if icon.silent else "%d%%" % audio.volume(bus)
		value.add_theme_color_override("font_color", Color("ff9380") if icon.silent else GOLD)
	icon.pressed.connect(func():
		audio.toggle_mute(bus)
		refresh.call())
	slider.value_changed.connect(func(level):
		audio.set_volume(bus, int(level))
		refresh.call())
	for control in [icon, label, slider, value]:
		row.add_child(control)
	refresh.call()
