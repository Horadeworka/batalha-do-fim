extends CanvasLayer

const Settings = preload("res://src/Gerenciamento/configuracao.gd")

var feudo: Node
const Academy = preload("res://src/Gerenciamento/interface/academia.gd")
const MarketWindow = preload("res://src/Gerenciamento/interface/mercado.gd")
const Gathering = preload("res://src/Gerenciamento/interface/coleta.gd")
const TrainingWindow = preload("res://src/Gerenciamento/interface/treinamento.gd")
var academy: Academy
var barracks: TrainingWindow
var work_post: TrainingWindow
var market_window: MarketWindow
var gathering: Gathering
var status: Label
const Hud = preload("res://src/ui/hud.gd")
const DayView = preload("res://src/ui/relogio_dia.gd")
var day_clock: DayView
var inventory: Hud
var workers := []
var idle_label: Label
var timer: Label
var details: Label
var help: Label
var assignment_menu: OptionButton

func build_ui() -> void:
	academy=Academy.new()
	barracks=TrainingWindow.new()
	work_post=TrainingWindow.new()
	market_window=MarketWindow.new()
	gathering=Gathering.new()
	background(Vector2(Hud.X,0),Vector2(Hud.WIDTH,900))
	background(Vector2.ZERO,Vector2(Hud.X,60))
	background(Vector2(0,834),Vector2(Hud.X,66))
	inventory=Hud.new()
	add_child(inventory)
	make_label(Vector2(76,16),22).text="O Feudo"
	timer=make_label(Vector2(234,18),19,Hud.GOLD)
	status=make_label(Vector2(24,846),17)
	status.size.x=1040
	status.text_overrun_behavior=TextServer.OVERRUN_TRIM_ELLIPSIS
	help=make_label(Vector2(24,871),15,Hud.DIM)
	heading("ALDEÕES",171)
	idle_label=make_label(Vector2(1300,171),16)
	for i in Settings.NAMES.size():
		var icon=TextureRect.new()
		icon.texture=Hud.ICONS[i]
		icon.tooltip_text=Settings.NAMES[i]
		icon.position=Vector2(Hud.LEFT+i*76,204)
		add_child(icon)
		workers.append(make_label(icon.position+Vector2(36,5),17))
	assignment_menu = OptionButton.new()
	assignment_menu.position = Vector2(Hud.LEFT,250)
	assignment_menu.size = Vector2(Hud.INNER,40)
	Hud.style_button(assignment_menu)
	assignment_menu.add_item("Alocar aldeões ociosos")
	add_child(assignment_menu)
	for source in feudo.sources:
		assignment_menu.add_item(source.label)
	assignment_menu.item_selected.connect(on_assignment_selected)
	heading("CONSTRUÇÕES",319)
	make_button("Posto de Trabalho",354,feudo.open_window.bind(work_post))
	make_button("Quartel",402,feudo.open_window.bind(barracks))
	make_button("Academia do Feudo",450,feudo.open_window.bind(academy))
	make_button("Mercado",498,feudo.open_window.bind(market_window))
	make_button("Casa · "+TrainingWindow.resources(Settings.HOUSE),546,feudo.start_house)
	heading("PRODUÇÃO",618)
	details=make_label(Vector2(Hud.LEFT,652),17)
	details.add_theme_constant_override("line_spacing",10)
	make_button("Enviar",837,feudo.dispatch,true)
	var main_panel := Control.new()
	main_panel.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var main_controls := get_children()
	add_child(main_panel)
	for control in main_controls: control.reparent(main_panel, false)
	gathering.visibility_changed.connect(func(): main_panel.visible = not gathering.visible)
	add_child(academy)
	academy.setup(feudo.studies)
	add_child(barracks)
	barracks.setup(feudo.barracks_queue, "Quartel")
	add_child(work_post)
	work_post.setup(feudo.worker_queue, "Posto de Trabalho")
	add_child(gathering)
	gathering.setup(feudo)
	add_child(market_window)
	market_window.setup(feudo.market)
	day_clock=DayView.new()
	add_child(day_clock)

func set_daylight(elapsed: float, light: Color) -> void:
	day_clock.update_time(elapsed)
	gathering.terrain_map.self_modulate=Color.WHITE.lerp(light,0.7)

func background(pos: Vector2, dimensions: Vector2):
	var panel=ColorRect.new()
	panel.position=pos
	panel.size=dimensions
	panel.color=Hud.BG
	add_child(panel)

func heading(title: String, y: int):
	make_label(Vector2(Hud.LEFT,y),16,Hud.GOLD).text=title

func make_label(pos: Vector2, font_size: int, color:=Hud.TEXT) -> Label:
	var label := Label.new()
	label.position = pos
	label.add_theme_font_override("font",Hud.FONT)
	label.add_theme_color_override("font_color",color)
	label.add_theme_font_size_override("font_size", font_size)
	label.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(label)
	return label

func make_button(caption: String, y: int, action: Callable, primary:=false) -> void:
	var button := Button.new()
	button.text = caption
	button.clip_text = true
	button.tooltip_text = caption
	button.position = Vector2(Hud.LEFT,y)
	button.size = Vector2(Hud.INNER,42)
	Hud.style_button(button,primary)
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
			elif feudo.is_idle_worker(unit):
				idle += 1
	inventory.update_data("FEUDO","Estoque",feudo.resource_totals())
	timer.text="%02d:%02d" % [int(feudo.clock_time/60),int(feudo.clock_time)%60]
	idle_label.text="Ociosos   %d" % idle
	for i in counts.size(): workers[i].text=str(counts[i])
	var research="livre" if feudo.studies.active=="" else "Pesquisa %.1f s" % feudo.studies.remaining
	details.text="Posto de Trabalho   ·   %s\nQuartel   ·   %s\nAcademia   ·   %s\n\nExpedição   ·   %d" % [
		queue_status(feudo.worker_queue),queue_status(feudo.barracks_queue),research,feudo.dispatched]
	status.text = feudo.message
	var in_window=has_open_window()
	status.visible=not in_window or feudo.message!=feudo.DEFAULT_MESSAGE
	help.text="Esc para fechar   •   Use o painel à direita para trocar de construção" if in_window else "Clique esquerdo para selecionar   •   Clique direito para mover ou coletar"
	for window in [work_post, barracks, academy, gathering, market_window]:
		if window.is_visible_in_tree():
			window.refresh()

func queue_status(model: TrainingWindow.Production) -> String:
	if model.orders.is_empty():
		return "livre"
	return "%d (%.1fs)" % [model.orders.size(), model.orders[0].left]

func has_open_window() -> bool:
	return work_post.visible or barracks.visible or academy.visible or gathering.visible or market_window.visible

func close_windows() -> void:
	for window in [work_post, barracks, academy, gathering, market_window]:
		window.hide()

func show_window(window: Control) -> void:
	close_windows()
	window.show()
	window.refresh()

func on_assignment_selected(index: int) -> void:
	if index > 0:
		feudo.assign_idle(index - 1)
		assignment_menu.select(0)
