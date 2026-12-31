extends "res://game/feudo/interface/janela.gd"

const Market = preload("res://game/feudo/economia/mercado.gd")
var market: Market
var rows := {}
var feedback := Label.new()

func setup(model: Market) -> void:
	market = model
	build("Mercado")
	feedback.add_theme_color_override("font_color", Style.Hud.GOLD)
	for kind in market.prices:
		var panel:=PanelContainer.new()
		panel.custom_minimum_size.y=100
		panel.add_theme_stylebox_override("panel",Style.box("152938","435768",14))
		body.add_child(panel)
		var row := HBoxContainer.new()
		row.add_theme_constant_override("separation", 12)
		panel.add_child(row)
		var icon:=TextureRect.new()
		icon.texture=Style.Hud.ICONS[kind]
		icon.stretch_mode=TextureRect.STRETCH_KEEP_CENTERED
		row.add_child(icon)
		var info := Label.new()
		info.autowrap_mode=TextServer.AUTOWRAP_WORD_SMART
		info.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		row.add_child(info)
		var quantity := SpinBox.new()
		quantity.min_value = 1
		quantity.max_value = 1
		quantity.custom_minimum_size.x = 110
		quantity.tooltip_text = "Quantidade para comprar ou vender"
		row.add_child(quantity)
		var button := Button.new()
		button.custom_minimum_size.x = 215
		row.add_child(button)
		var buy_button := Button.new()
		buy_button.custom_minimum_size.x = 215
		row.add_child(buy_button)
		for control in [quantity,button,buy_button]:
			control.size_flags_vertical=Control.SIZE_SHRINK_CENTER
			control.custom_minimum_size.y=46
		buy_button.pressed.connect(buy.bind(kind))
		rows[kind] = {"info": info, "quantity": quantity, "button": button, "buy": buy_button}
		quantity.value_changed.connect(update_offer.bind(kind))
		button.pressed.connect(sell.bind(kind))
	body.add_child(feedback)

func refresh() -> void:
	summary.text = "Ouro disponível   %d      ·      Defina a quantidade antes de comprar ou vender." % market.economy.gold
	for kind in rows:
		var row: Dictionary = rows[kind]
		var stock: int = market.economy.stock[kind]
		row.info.text = "%s · Estoque %d\nPor unidade · venda %d / compra %d ouro" % [
			Settings.NAMES[kind], stock, market.prices[kind], market.purchase_prices[kind]]
		var price: int = market.purchase_prices[kind]
		var affordable: int = market.economy.gold / price if price > 0 else 0
		row.quantity.max_value = maxi(1, maxi(stock, affordable))
		row.quantity.editable = (stock > 0 and market.prices[kind] > 0) or affordable > 0
		update_offer(row.quantity.value, kind)

func update_offer(amount: float, kind: int) -> void:
	var button: Button = rows[kind].button
	var quantity := int(amount)
	var buy_button: Button = rows[kind].buy
	buy_button.disabled = not market.can_buy(kind, quantity)
	buy_button.text = "Comprar por %d ouro" % (quantity * market.purchase_prices[kind])
	if market.purchase_prices[kind] <= 0:
		buy_button.text = "Compra indisponível"
	elif buy_button.disabled:
		buy_button.text = "Ouro insuficiente"
	button.disabled = not market.can_sell(kind, quantity)
	button.text = "Vender por %d ouro" % (quantity * market.prices[kind])
	if market.prices[kind] <= 0:
		button.text = "Venda indisponível"
	elif market.economy.stock[kind] < quantity:
		button.text = "Estoque insuficiente"

func sell(kind: int) -> void:
	var quantity: int = int(rows[kind].quantity.value)
	var earned := market.sell(kind, quantity)
	feedback.text = "%d de %s vendidos por %d ouro." % [
		quantity, Settings.NAMES[kind].to_lower(), earned] if earned > 0 else "Venda indisponível."
	if earned<=0: trade_error("FEUDO-205",kind,quantity)
	refresh()

func buy(kind: int) -> void:
	var quantity: int = int(rows[kind].quantity.value)
	var paid := market.buy(kind, quantity)
	feedback.text = "Compra de %d de %s por %d ouro." % [
		quantity, Settings.NAMES[kind].to_lower(), paid] if paid > 0 else "Compra indisponível."
	if paid<=0: trade_error("FEUDO-204",kind,quantity)
	refresh()

func trade_error(error_id: String, kind: int, quantity: int):
	var log_text := "Recurso: %s\nQuantidade: %d" % [Settings.NAMES[kind],quantity]
	preload("res://src/ui/erro.gd").present(self,error_id,"Falha no mercado",feedback.text,log_text)
