extends Node

# Um reprodutor por aplicação, independente da página e da partida.
const MASTER := &"Master"
const MUSIC := &"Music"
const CLICK_PATH := "res://recursos_oficiais/audio/interface/button.wav"
const SETTINGS := "user://audio.cfg"
const ErrorDialog = preload("erro.gd")

var player := AudioStreamPlayer.new()
var preferences := ConfigFile.new()
var save_timer := Timer.new()
var unsaved := false
var settings_path := SETTINGS

func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	preferences.load(settings_path)
	for bus in [MASTER, MUSIC]:
		apply_volume(bus)
	player.stream = load(CLICK_PATH)
	player.bus = MASTER
	player.max_polyphony = 4
	player.volume_db = -6.0
	add_child(player)
	save_timer.one_shot = true
	save_timer.wait_time = 0.35
	save_timer.timeout.connect(save_preferences)
	add_child(save_timer)
	get_tree().node_added.connect(bind_control)

func bind_control(node: Node) -> void:
	var activation: Signal
	if node is BaseButton:
		activation = node.pressed
	elif node is TabBar:
		activation = node.tab_clicked
	elif node is PopupMenu:
		activation = node.id_pressed
	elif node.has_signal(&"ui_clicked"):
		activation = Signal(node, &"ui_clicked")
	else:
		return
	if not activation.is_connected(play_click):
		activation.connect(play_click)

func play_click(_item := -1) -> void:
	if not muted(MASTER) and volume(MASTER) > 0:
		player.play()

func volume(bus: StringName) -> int:
	var value = preferences.get_value(bus, "volume", 100)
	return clampi(value, 0, 100) if value is int else 100

func muted(bus: StringName) -> bool:
	return preferences.get_value(bus, "muted", false) == true

func apply_volume(bus: StringName) -> void:
	var index := AudioServer.get_bus_index(bus)
	var level := volume(bus)
	AudioServer.set_bus_volume_db(index, linear_to_db(maxf(level / 100.0, 0.0001)))
	AudioServer.set_bus_mute(index, muted(bus) or level == 0)

func set_volume(bus: StringName, level: int) -> void:
	preferences.set_value(bus, "volume", clampi(level, 0, 100))
	preferences.set_value(bus, "muted", false)
	commit_volume(bus)

func toggle_mute(bus: StringName) -> void:
	if volume(bus) == 0:
		set_volume(bus, 100)
		return
	preferences.set_value(bus, "muted", not muted(bus))
	commit_volume(bus)

func commit_volume(bus: StringName) -> void:
	apply_volume(bus)
	unsaved = true
	save_timer.start()

func save_preferences() -> void:
	var result := preferences.save(settings_path)
	unsaved = result != OK
	if result != OK:
		ErrorDialog.present(self, "AUDIO-101", "Falha ao salvar o volume",
			"O ajuste vale nesta sessão. Confira se a pasta do jogo permite gravação.", error_string(result))

func _exit_tree() -> void:
	if unsaved:
		preferences.save(settings_path)
