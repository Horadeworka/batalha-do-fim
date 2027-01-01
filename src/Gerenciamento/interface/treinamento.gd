extends "res://src/Gerenciamento/interface/janela.gd"

const Production = preload("res://src/Gerenciamento/producao/fila.gd")
var production: Production
var cards := {}
var current := Label.new()
var progress := ProgressBar.new()
var waiting := ItemList.new()

func setup(model: Production, title: String) -> void:
	production = model
	build(title)
	var columns := HBoxContainer.new()
	columns.size_flags_vertical = Control.SIZE_EXPAND_FILL
	columns.add_theme_constant_override("separation", 32)
	body.add_child(columns)
	var choices := VBoxContainer.new()
	choices.add_theme_constant_override("separation",10)
	choices.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	scroll_area(columns).add_child(choices)
	heading(choices, "Unidades disponíveis")
	for unit in production.definitions.values():
		var button := card(choices, train.bind(unit.id))
		button.alignment=HORIZONTAL_ALIGNMENT_LEFT
		button.icon = unit.sprite
		button.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
		button.add_theme_constant_override("icon_max_width", 72)
		cards[unit.id] = button
	var queue := VBoxContainer.new()
	queue.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	queue.add_theme_constant_override("separation", 16)
	columns.add_child(queue)
	heading(queue, "Fila de produção")
	current.add_theme_stylebox_override("normal",Style.box("152938","435768",14))
	current.autowrap_mode=TextServer.AUTOWRAP_WORD_SMART
	queue.add_child(current)
	progress.show_percentage = false
	progress.custom_minimum_size.y = 16
	queue.add_child(progress)
	waiting.size_flags_vertical = Control.SIZE_EXPAND_FILL
	queue.add_child(waiting)

func train(id: String):
	var reason := production.enqueue(id)
	if reason!="": preload("res://src/ui/erro.gd").present(self,"FEUDO-202","Falha ao treinar unidade",reason,"Unidade: "+id)

func refresh() -> void:
	summary.text = "Selecione uma unidade para treinar."
	if production.uses_population:
		summary.text += "       Vagas de aldeão   %d" % production.free_slots.call()
	for id in cards:
		var unit: Production.Catalog.Unit = production.definitions[id]
		var reason := production.blocked_reason(id)
		var action := reason if not reason.is_empty() else "Treinar"
		cards[id].disabled = not reason.is_empty()
		cards[id].text = "%s\n%s\n%.1f s · População %d\n\n%s" % [
		unit.title, resources(unit.cost()), production.duration(unit), unit.slots, action]
	refresh_queue()

func refresh_queue() -> void:
	var orders := production.orders
	current.text = "Nenhuma unidade em treinamento."
	progress.visible = not orders.is_empty()
	waiting.visible = orders.size() > 1
	if orders.is_empty():
		waiting.clear()
		return
	var first := orders[0]
	current.text = "%s  ·  %.1f s restantes" % [first.unit.title, first.left]
	progress.value = 100.0 * (1.0 - first.left / first.duration)
	while waiting.item_count > orders.size() - 1:
		waiting.remove_item(waiting.item_count - 1)
	for i in range(1, orders.size()):
		var order := orders[i]
		var caption := "%d.  %s  ·  %.1f s" % [i + 1, order.unit.title, order.duration]
		if waiting.item_count < i:
			waiting.add_item(caption, null, false)
		elif waiting.get_item_text(i - 1) != caption:
			waiting.set_item_text(i - 1, caption)
