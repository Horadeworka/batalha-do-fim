extends "res://src/Gerenciamento/interface/janela.gd"

var terrain_map := preload("res://src/Gerenciamento/mapa/terreno_coleta.gd").new()
var tile_info := Label.new()
var map_scroll := ScrollContainer.new()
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
var wood_ledger := HBoxContainer.new()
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
	build("Gestão de coleta")
	source_title.add_theme_font_size_override("font_size", 22)
	source_title.add_theme_color_override("font_color",Style.Hud.GOLD)
	build_status.add_theme_color_override("font_color",Style.Hud.GOLD)
	for item in [build_status,placement_info,build_button]:
		item.autowrap_mode=TextServer.AUTOWRAP_WORD_SMART

	body.add_child(source_title)
	body.move_child(source_title, summary.get_index())
	var columns := HBoxContainer.new()
	columns.size_flags_vertical = Control.SIZE_EXPAND_FILL
	columns.add_theme_constant_override("separation", 24)
	body.add_child(wood_ledger)
	wood_ledger.add_theme_constant_override("separation", 8)
	for caption in ["Toras no corte", "Em transporte", "Para serrar", "Madeira no feudo"]:
		var panel := PanelContainer.new()
		panel.add_theme_stylebox_override("panel", Style.box("22362b","536a48",7))
		panel.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		wood_ledger.add_child(panel)
		var line := HBoxContainer.new()
		panel.add_child(line)
		heading(line, caption, 15)
		var value := Label.new()
		line.add_child(value)
		ledger_values.append(value)
	body.add_child(columns)
	var map_column := VBoxContainer.new()
	map_column.custom_minimum_size.x = 540
	columns.add_child(map_column)
	map_scroll.custom_minimum_size = Vector2(540, 320)
	map_scroll.size_flags_vertical = Control.SIZE_EXPAND_FILL
	map_column.add_child(map_scroll)
	terrain_map.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	map_scroll.add_child(terrain_map)
	map_column.add_child(tile_info)
	placement_info.add_theme_font_size_override("font_size", 15)
	map_column.add_child(placement_info)
	map_column.add_child(building_picker)
	building_picker.item_selected.connect(on_building_selected)
	map_column.add_child(build_status)
	build_button.pressed.connect(build_worksite)
	map_column.add_child(build_button)
	terrain_map.cell_selected.connect(show_tile)
	var sidebar := VBoxContainer.new()
	sidebar.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	columns.add_child(sidebar)
	heading(sidebar, "Aldeão · situação · taxa · entregue", 17)
	workers.fixed_icon_size = Vector2i(32, 32)
	workers.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	workers.size_flags_vertical = Control.SIZE_EXPAND_FILL
	workers.item_selected.connect(select_worker)
	sidebar.add_child(workers)
	sidebar.add_child(wood_status)
	wood_status.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	for role in feudo.wood.ROLES:
		role_picker.add_item(role)
	sidebar.add_child(role_picker)
	role_picker.item_selected.connect(change_role)
	workers.add_theme_font_size_override("font_size", 14)
	var actions := VBoxContainer.new()
	actions.add_theme_constant_override("separation",8)
	sidebar.add_child(actions)
	assign_button.text = "Alocar 1 aldeão ocioso"
	assign_button.pressed.connect(assign_worker)
	actions.add_child(assign_button)
	release_button.text = "Retirar aldeão selecionado"
	release_button.pressed.connect(release_worker)
	actions.add_child(release_button)
	specialize_button.text = "Especializar aldeão"
	specialize_button.pressed.connect(specialize_worker)
	actions.add_child(specialize_button)

func refresh() -> void:
	if shown_source != source_id:
		selected_id = -1
		tile_terrain = ""
		shown_source = source_id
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
	map_scroll.custom_minimum_size.x = 585 if is_wood else 540
	color = Color("#15241dfc") if is_wood else Color("081521f8")
	var header: Label = body.get_child(0).get_child(0)
	header.text = "Bosque do feudo" if is_wood else "Gestão de coleta"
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
	wood_status.visible = is_wood
	role_picker.visible = is_wood
	role_picker.disabled = selected_id < 0
	if is_wood:
		summary.text = "Equipe ativa: %d no corte · %d no transporte · %d no processamento" % counts
		if counts[0] + counts[1] + counts[2] == 1:
			summary.text = "Um aldeão · alterna entre corte, transporte e serragem"
		elif counts[0] + counts[1] + counts[2] == 2:
			summary.text = "Dupla · um corta e o outro transporta e serra"
		var amounts := [feudo.wood.logs, cargo, feudo.wood.delivered, feudo.stock[source.kind]]
		for index in amounts.size(): ledger_values[index].text = str(floori(amounts[index]))
		wood_status.text = "Depósito · +4 toras por viagem\nCarpintaria · +25% de madeira por tora\nViveiro · +35% na velocidade de corte"
		if selected_id < 0:
			role_picker.select(-1)
	assign_button.text = "Alocar aldeão ocioso na construção" if in_worksite else "Alocar 1 aldeão ocioso"
	assign_button.disabled = idle == 0 or (in_worksite and row >= config.vagas)
	specialize_button.visible = in_worksite
	specialize_button.text = "Especializar como %s" % config.especialidade
	specialize_button.disabled = selected_id < 0 or selected_is_specialized
	build_button.visible = tile_terrain == "G" and not in_worksite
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
	elif in_worksite:
		build_status.text = "+%.1f/s por operador · +%.1f/s ao especializar" % [
			config.bonus_por_aldeao, config.bonus_especializacao]
	if is_wood and (in_worksite or build_button.visible):
		var kind: int = feudo.worksites.options(source_id).find(config)
		if kind in [1, 2, 3]:
			var affected: Array = []
			var endpoints := [feudo.wood.POST, feudo.wood.MILL] if kind == 1 else ([feudo.wood.MILL] if kind == 2 else [feudo.wood.POST])
			for endpoint in endpoints:
				var stations: Array = feudo.worksites.sites(source_id).keys().filter(func(cell): return feudo.worksites.definition_at(source_id, cell) == feudo.worksites.options(source_id)[endpoint])
				if stations.is_empty(): stations.append(feudo.wood.MANUAL_CUT if endpoint == feudo.wood.POST else feudo.wood.MANUAL_SAW)
				for cell in stations:
					if terrain_map.grid.distance(tile, cell) <= feudo.wood.REACH:
						affected.append("corte" if endpoint == feudo.wood.POST else "serragem")
						break
			placement_info.text = "%s · raio de %d hexágonos\n%s" % [feudo.wood.EFFECTS[kind], feudo.wood.REACH, "Alcança: " + ", ".join(affected) if not affected.is_empty() else "Nenhuma etapa no alcance deste lote"]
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
	tile_terrain = terrain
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
