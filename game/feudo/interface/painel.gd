extends CanvasLayer

const Settings = preload("res://game/feudo/configuracao.gd")

var feudo: Node
const Academy = preload("res://game/feudo/interface/academia.gd")
const MarketWindow = preload("res://game/feudo/interface/mercado.gd")
const Gathering = preload("res://game/feudo/interface/coleta.gd")
const TrainingWindow = preload("res://game/feudo/interface/treinamento.gd")
var academy: Academy
var barracks: TrainingWindow
var castle: TrainingWindow
var market_window: MarketWindow
var gathering: Gathering
var status: Label
var inventory: Label
var details: Label
var help: Label
var assignment_menu: OptionButton

func build_ui() -> void:
	academy=Academy.new()
	barracks=TrainingWindow.new()
	castle=TrainingWindow.new()
	market_window=MarketWindow.new()
	gathering=Gathering.new()
	inventory = make_label(Vector2(28, 54), 18)
	details = make_label(Vector2(28, 614), 16)
	status = make_label(Vector2(28, 685), 15)
	help = make_label(Vector2(595, 614), 15)
	assignment_menu = OptionButton.new()
	assignment_menu.position = Vector2(785, 55)
	assignment_menu.size = Vector2(305, 32)
	assignment_menu.add_item("Alocar aldeões ociosos")
	add_child(assignment_menu)
	for source in feudo.sources:
		assignment_menu.add_item(source.label)
	assignment_menu.item_selected.connect(on_assignment_selected)
	make_button("Castelo", 28, 207, feudo.open_window.bind(castle))
	make_button("Quartel", 244, 240, feudo.open_window.bind(barracks))
	make_button("Casa · 45 madeira + 15 pedra", 493, 235, feudo.start_house)
	make_button("Academia do Feudo", 737, 254, feudo.open_window.bind(academy))
	make_button("Enviar", 999, 95, feudo.dispatch)
	add_child(academy)
	academy.setup(feudo.studies)
	add_child(barracks)
	barracks.setup(feudo.barracks_queue, "Quartel")
	add_child(castle)
	castle.setup(feudo.castle_queue, "Castelo")
	add_child(gathering)
	gathering.setup(feudo)
	add_child(market_window)
	market_window.setup(feudo.market)

func make_label(pos: Vector2, font_size: int) -> Label:
	var label := Label.new()
	label.position = pos
	label.add_theme_font_size_override("font_size", font_size)
	label.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(label)
	return label

func make_button(caption: String, x: int, width: int, action: Callable) -> void:
	var button := Button.new()
	button.text = caption
	button.position = Vector2(x, 646)
	button.size = Vector2(width, 32)
	button.focus_mode = Control.FOCUS_NONE
	button.pressed.connect(action)
	add_child(button)

func update_ui() -> void:
	var counts := [0, 0, 0, 0]
	var idle := 0
	for unit in feudo.units:
		if unit.hp > 0 and not unit.soldier:
			if unit.source >= 0:
				counts[feudo.sources[unit.source].kind] += 1
			elif unit.pos.distance_to(unit.goal) < 3:
				idle += 1
	var parts := PackedStringArray()
	for i in range(feudo.stock.size()):
		parts.append("%s %d  [%d]" % [Settings.NAMES[i], feudo.stock[i], counts[i]])
	inventory.text = "   ".join(parts) + "   Ouro %d   •   Aldeões %d/%d" % [feudo.economy.gold, feudo.population(), feudo.capacity()]
	var queue := "Castelo %s   Quartel %s" % [queue_status(feudo.castle_queue), queue_status(feudo.barracks_queue)]
	var research := "Academia livre" if feudo.studies.active == "" else "Pesquisa %.1f s" % feudo.studies.remaining
	details.text = "%s   |   Ociosos %d   |   Expedição %d   |   %s" % [queue, idle, feudo.dispatched, research]
	help.text = "Esquerdo: selecionar / arrastar   •   Direito: dar ordem"
	status.text = feudo.message
	for window in [castle, barracks, academy, gathering, market_window]:
		if window.visible:
			window.refresh()

func queue_status(model: TrainingWindow.Production) -> String:
	if model.orders.is_empty():
		return "livre"
	return "%d (%.1fs)" % [model.orders.size(), model.orders[0].left]

func has_open_window() -> bool:
	return castle.visible or barracks.visible or academy.visible or gathering.visible or market_window.visible

func close_windows() -> void:
	for window in [castle, barracks, academy, gathering, market_window]:
		window.hide()

func show_window(window: Control) -> void:
	close_windows()
	window.show()
	window.refresh()

func on_assignment_selected(index: int) -> void:
	if index > 0:
		feudo.assign_idle(index - 1)
		assignment_menu.select(0)
