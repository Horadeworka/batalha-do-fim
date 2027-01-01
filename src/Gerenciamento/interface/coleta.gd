extends "res://src/Gerenciamento/interface/janela.gd"

var terrain_map := preload("res://src/Gerenciamento/mapa/terreno_coleta.gd").new()
var tile_info := Label.new()
var map_scroll := ScrollContainer.new()
var belt_picker := OptionButton.new()
var manual_button := Button.new()
var build_button := Button.new()
var building_picker := OptionButton.new()
var placement_info := Label.new()
var specialize_button := Button.new()
var tile_terrain := ""
var build_status := Label.new()
var feudo: Node
var source_id := 0
var source_title := Label.new()
var role_picker := OptionButton.new()
var wood_ledger := GridContainer.new()
var controls := TabContainer.new()
var inventory_line := Label.new()
var area_picker := OptionButton.new()
var ledger_values: Array[Label] = []
var wood_status := Label.new()
var workers := ItemList.new()
var assign_button := Button.new()
var release_button := Button.new()
var selected_id := -1
var shown_source := -1

func setup(model: Node) -> void:
	feudo = model
	terrain_map.feudo = model
	theme = Style.theme()
	position = Vector2.ZERO
	size = Vector2(1440, 900)
	color = Style.Hud.BG
	add_child(body)
	body.position = Vector2(24, 20)
	body.size = size - Vector2(48, 40)
	var columns := HBoxContainer.new()
	columns.add_theme_constant_override("separation", 18)
	columns.size_flags_vertical = Control.SIZE_EXPAND_FILL
	body.add_child(columns)

	var atlas := framed_column(columns)
	atlas.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	heading(atlas, "Mapa da coleta", 24)
	atlas.add_child(map_scroll)
	map_scroll.size_flags_vertical = Control.SIZE_EXPAND_FILL
	var center := CenterContainer.new()
	center.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	center.size_flags_vertical = Control.SIZE_EXPAND_FILL
	map_scroll.add_child(center)
	var zoom_frame := Control.new()
	center.add_child(zoom_frame)
	zoom_frame.add_child(terrain_map)
	terrain_map.scale = Vector2.ONE * 1.35
	terrain_map.minimum_size_changed.connect(func():
		terrain_map.size = terrain_map.custom_minimum_size
		zoom_frame.custom_minimum_size = terrain_map.custom_minimum_size * terrain_map.scale)
	terrain_map.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR
	terrain_map.cell_selected.connect(show_tile)

	var sidebar := framed_column(columns, 444)
	var navigation := HBoxContainer.new()
	sidebar.add_child(navigation)
	for source in feudo.sources: area_picker.add_item(source.label)
	navigation.add_child(area_picker)
	area_picker.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	area_picker.item_selected.connect(switch_area)
	var back := Button.new()
	back.text = "Voltar ao feudo"
	back.pressed.connect(hide)
	navigation.add_child(back)
	sidebar.add_child(source_title)
	source_title.add_theme_font_size_override("font_size", 26)
	source_title.add_theme_color_override("font_color", Style.Hud.GOLD)
	sidebar.add_child(inventory_line)
	sidebar.add_child(summary)
	summary.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	sidebar.add_child(wood_ledger)
	wood_ledger.columns = 2
	for caption in ["Toras no corte", "Em transporte", "Para serrar", "Madeira no feudo"]:
		var panel := PanelContainer.new()
		panel.add_theme_stylebox_override("panel", Style.box("22362b","536a48",6))
		panel.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		wood_ledger.add_child(panel)
		var line := HBoxContainer.new()
		panel.add_child(line)
		heading(line, caption, 14)
		var value := Label.new()
		line.add_child(value)
		ledger_values.append(value)
	sidebar.add_child(controls)
	controls.size_flags_vertical = Control.SIZE_EXPAND_FILL
	var team := tab_content("Aldeões")
	var lot := tab_content("Terreno")
	team.add_child(workers)
	workers.custom_minimum_size.y = 150
	workers.size_flags_vertical = Control.SIZE_EXPAND_FILL
	workers.fixed_icon_size = Vector2i(42,42)
	workers.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	workers.item_selected.connect(select_worker)
	workers.add_theme_font_size_override("font_size", 14)
	for role in feudo.wood.ROLES: role_picker.add_item(role)
	team.add_child(role_picker)
	role_picker.item_selected.connect(change_role)
	for button in [assign_button, specialize_button, release_button]: team.add_child(button)
	assign_button.pressed.connect(assign_worker)
	specialize_button.pressed.connect(specialize_worker)
	release_button.text = "Retirar aldeão selecionado"
	release_button.pressed.connect(release_worker)
	heading(lot, "Terreno selecionado", 19)
	lot.add_child(tile_info)
	tile_info.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	for item in [manual_button, belt_picker, building_picker, placement_info, build_status, build_button, wood_status]: lot.add_child(item)
	for item in [placement_info, build_status, build_button, wood_status]:
		item.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	build_status.add_theme_color_override("font_color", Style.Hud.GOLD)
	building_picker.item_selected.connect(on_building_selected)
	for mode in feudo.wood.PORT_MODES: belt_picker.add_item(mode)
	belt_picker.tooltip_text = "Conexões da esteira"
	belt_picker.item_selected.connect(func(mode: int):
		feudo.wood.belt_modes[terrain_map.selected] = mode
		refresh())
	manual_button.pressed.connect(func():
		feudo.wood.set_manual(feudo.worksites, terrain_map.selected)
		refresh())
	build_button.pressed.connect(build_worksite)
	hide()

func framed_column(parent: Control, width := 0) -> VBoxContainer:
	var panel := PanelContainer.new()
	panel.custom_minimum_size.x = width
	if width == 0: panel.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	panel.add_theme_stylebox_override("panel", Style.box("132632","51636a",14))
	parent.add_child(panel)
	var column := VBoxContainer.new()
	column.add_theme_constant_override("separation", 10)
	panel.add_child(column)
	return column

func tab_content(caption: String) -> VBoxContainer:
	var scroll := ScrollContainer.new()
	scroll.name = caption
	scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	controls.add_child(scroll)
	var column := VBoxContainer.new()
	column.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	column.size_flags_vertical = Control.SIZE_EXPAND_FILL
	column.add_theme_constant_override("separation", 8)
	scroll.add_child(column)
	return column

func switch_area(index: int) -> void:
	source_id = index
	refresh()

func refresh() -> void:
	if shown_source != source_id:
		selected_id = -1
		tile_terrain = ""
		shown_source = source_id
		area_picker.select(source_id)
		controls.current_tab = 0
		terrain_map.occupied = feudo.worksites.sites(source_id)
		building_picker.clear()
		for option in feudo.worksites.options(source_id):
			building_picker.add_item(option.titulo)
		building_picker.select(0)
		terrain_map.show_source(feudo.sources[source_id].label)
		map_scroll.scroll_horizontal = 0
		map_scroll.scroll_vertical = 0
		tile_info.text = "Selecione um hexágono para inspecionar o terreno."
	var source: Dictionary = feudo.sources[source_id]
	terrain_map.occupied = feudo.worksites.sites(source_id)
	var tile := terrain_map.selected
	var in_worksite := showing_worksite()
	var config: Resource = feudo.worksites.definition_at(source_id, tile) if in_worksite else selected_blueprint()
	var is_wood: bool = source.kind == Settings.ResourceKind.WOOD
	var counts := [0, 0, 0]
	terrain_map.show_wood = is_wood
	wood_ledger.visible = is_wood
	if is_wood:
		terrain_map.preview_kind = feudo.worksites.options(source_id).find(config) if in_worksite or tile_terrain == "G" else -1
	terrain_map.queue_redraw()
	var total := 0.0
	var selected_is_specialized := false
	var collecting := 0
	var idle := 0
	var row := 0
	var cargo := 0.0
	var selected_row := -1
	for unit in feudo.units:
		if feudo.is_idle_worker(unit):
			idle += 1
		if is_wood and unit.source == source_id and unit.cell == null and unit.hp > 0:
			var role: int = unit.get("wood_active_role", unit.get("wood_role", 0))
			counts[role] += 1
			cargo += unit.get("wood_cargo", 0.0)
		if unit.hp <= 0 or unit.source != source_id or (in_worksite and unit.worksite != tile):
			continue
		var arrived: bool = unit.cell==null
		var assigned_config: Resource = feudo.worksites.definition_at(source_id, unit.worksite)
		var rate: float = feudo.worker_rate(unit)
		if arrived:
			collecting += 1
			total += rate
		var caption := "%s #%d     ·     %s     ·     %.1f/s     ·     %d" % [
			assigned_config.especialidade if unit.specialized else ("Operador" if unit.worksite.x >= 0 else unit.definition.title), unit.id, "Coletando" if arrived else "A caminho",
			rate if arrived else 0.0, unit.gathered]
		if is_wood:
			var role_name: String = feudo.wood.ROLES[unit.get("wood_active_role", unit.get("wood_role", 0))]
			caption = "#%d · %s · %s · %d" % [unit.id, role_name, unit.get("wood_activity", "Chegando") if arrived else "A caminho", unit.gathered]
			if unit.id == selected_id:
				role_picker.select(unit.get("wood_role", 0))
		if row == workers.item_count:
			workers.add_item(caption, unit.definition.sprite)
		elif workers.get_item_text(row) != caption:
			workers.set_item_text(row, caption)
		if workers.get_item_metadata(row) != unit.id:
			workers.set_item_icon(row, unit.definition.sprite)
			workers.set_item_metadata(row, unit.id)
		if selected_id == unit.id:
			selected_row = row
			selected_is_specialized = unit.specialized
		row += 1
	while workers.item_count > row:
		workers.remove_item(workers.item_count - 1)
	if selected_row >= 0:
		workers.select(selected_row)
	else:
		selected_id = -1
		workers.deselect_all()
	source_title.text = "%s · %s" % [source.label, Settings.NAMES[source.kind]] if source.label != Settings.NAMES[source.kind] else source.label
	summary.text = "Fonte infinita   ·   %d alocados (%d coletando)   ·   %.1f/s no total   ·   %d ociosos no feudo" % [
		row, collecting, total, idle]
	if in_worksite:
		source_title.text = "%s · %s" % [config.titulo, source.label]
		summary.text = "%d/%d vagas ocupadas · %d produzindo · %.1f/s · %d ociosos" % [
			row, config.vagas, collecting, total, idle]
	inventory_line.text = "%s no feudo: %d   ·   Ociosos: %d" % [Settings.NAMES[source.kind], feudo.stock[source.kind], idle]
	wood_status.visible = is_wood
	role_picker.visible = is_wood
	role_picker.disabled = selected_id < 0
	if is_wood:
		summary.text = "Equipe ativa: %d no corte · %d no transporte · %d no processamento" % counts
		if counts[0] + counts[1] + counts[2] == 1:
			summary.text = "Um aldeão · alterna entre corte, transporte e serragem"
		elif counts[0] + counts[1] + counts[2] == 2:
			summary.text = "Dupla · um corta e o outro transporta e serra"
		for shipment in feudo.wood.shipments: cargo += shipment.load
		var amounts := [feudo.wood.logs, cargo, feudo.wood.delivered, feudo.stock[source.kind]]
		for index in amounts.size(): ledger_values[index].text = str(floori(amounts[index]))
		wood_status.text = "Conecte esteiras do corte à serra. Junto à borda da serra, cada tipo de estação acrescenta +25% de tábuas por tora."
		var stations: Array = feudo.worksites.sites(0).values()
		var needs_cut: bool = feudo.wood.manual_cut == feudo.wood.NONE and not stations.any(func(site): return site.id == "posto-de-lenhadores")
		var needs_saw: bool = feudo.wood.manual_saw == feudo.wood.NONE and not stations.any(feudo.wood.is_mill)
		if needs_cut or needs_saw:
			summary.text = "Selecione uma floresta para marcar o corte e um gramado para marcar a serragem na aba Terreno."
		if selected_id < 0:
			role_picker.select(-1)
	assign_button.text = "Alocar aldeão ocioso na construção" if in_worksite else "Alocar 1 aldeão ocioso"
	assign_button.disabled = idle == 0 or (in_worksite and row >= config.vagas)
	specialize_button.visible = in_worksite
	specialize_button.text = "Especializar como %s" % config.especialidade
	specialize_button.disabled = selected_id < 0 or selected_is_specialized
	belt_picker.visible = is_wood and in_worksite and config.id == "esteira"
	if belt_picker.visible: belt_picker.select(feudo.wood.belt_modes.get(tile,0))
	manual_button.visible = is_wood and not in_worksite and ((tile_terrain == "F" and feudo.wood.manual_cut == feudo.wood.NONE) or (tile_terrain == "G" and feudo.wood.manual_saw == feudo.wood.NONE))
	manual_button.text = "Marcar corte manual" if tile_terrain == "F" else "Marcar serragem manual"
	build_button.visible = (not in_worksite and (tile_terrain == "G" or is_wood and tile_terrain == "F"))
	if build_button.visible: config = selected_blueprint()
	building_picker.visible = build_button.visible
	placement_info.visible = build_button.visible or in_worksite
	if placement_info.visible:
		placement_info.text = feudo.worksites.placement_hint(source_id, tile, config)
	build_status.visible = build_button.visible or in_worksite
	if build_button.visible:
		var reason: String = feudo.worksites.construction_block(source_id, tile, config)
		build_button.text = "Construir %s · %s" % [config.titulo, resources(config.cost())]
		build_button.disabled = not reason.is_empty()
		build_status.text = reason
		if is_wood:
			if config.id == feudo.worksites.MILL_ID:
				placement_info.text = "Reserva o centro e os seis gramados vizinhos. Recebe toras por qualquer lado."
			elif config.id in feudo.worksites.MODULES:
				placement_info.text = "Construa junto à borda da serra. Bônus de +25% por tipo de estação."
			elif config.id == "esteira":
				placement_info.text = "Conecta lados vizinhos e transporta toras automaticamente. Clique na esteira construída para orientar suas conexões."
	elif in_worksite:
		build_status.text = "+%.1f/s por operador · +%.1f/s ao especializar" % [
			config.bonus_por_aldeao, config.bonus_especializacao]
	if is_wood and in_worksite and config.id == feudo.worksites.MILL_ID:
		placement_info.text = "Estações adjacentes: %d/3 · %.2f tábuas por tora" % [feudo.worksites.module_count(0,tile),feudo.wood.saw_yield(feudo.worksites,tile)]
	release_button.disabled = selected_id < 0

func change_role(role: int) -> void:
	for worker in feudo.units:
		if worker.id == selected_id and worker.source == source_id and worker.get("wood_role", 0) != role:
			worker.wood_role = role
			worker.carry = 0.0
			worker.gathered = 0
			break
	refresh()

func select_worker(index: int) -> void:
	selected_id = workers.get_item_metadata(index)
	refresh()

func assign_worker() -> void:
	if showing_worksite():
		feudo.assign_worksite(source_id, terrain_map.selected)
	else:
		feudo.assign_idle(source_id, 1)
	refresh()

func release_worker() -> void:
	feudo.release_worker(source_id, selected_id)
	refresh()

func show_tile(cell: Vector2i, terrain: String) -> void:
	if source_id == 0:
		cell = feudo.worksites.anchor(0,cell)
		terrain_map.selected = cell
	tile_terrain = terrain
	if source_id == 0:
		var options: Array = feudo.worksites.options(source_id)
		var current = feudo.worksites.definition_at(source_id,cell)
		for i in options.size():
			var id: String = options[i].id
			var enabled: bool = not current and ((id == "posto-de-lenhadores") == (terrain == "F"))
			building_picker.set_item_disabled(i, not enabled)
		for i in options.size():
			if not building_picker.is_item_disabled(i):
				building_picker.select(i)
				break
	controls.current_tab = 0 if showing_worksite() and not (source_id == 0 and feudo.worksites.definition_at(0,cell).id == "esteira") else 1
	selected_id = -1
	var labels := {"F": "Floresta", "G": "Gramado livre", "S": "Pastagem seca", "H": "Colina",
		"D": "Terreno limpo para futuras construções", "R": "Caminho",
		"M": "Monte rochoso", "I": "Serra seca", "A": "Cultivo", "P": "Pastagem"}
	tile_info.text = "Coluna %d · Linha %d   |   %s" % [cell.x + 1, cell.y + 1, labels[terrain]]

	refresh()

func showing_worksite() -> bool:
	return feudo.worksites.sites(source_id).has(terrain_map.selected)

func build_worksite() -> void:
	var tile := terrain_map.selected
	if feudo.worksites.build(source_id, tile, selected_blueprint()):
		terrain_map.occupied = feudo.worksites.sites(source_id)
		show_tile(tile,tile_terrain)
		terrain_map.queue_redraw()
	else:
		feudo.action_error("FEUDO-203",feudo.worksites.construction_block(source_id,tile,selected_blueprint()))
	refresh()

func specialize_worker() -> void:
	feudo.specialize_worker(source_id, terrain_map.selected, selected_id)
	refresh()

func selected_blueprint() -> Resource:
	return feudo.worksites.options(source_id)[building_picker.selected]

func on_building_selected(_index: int) -> void:
	refresh()
