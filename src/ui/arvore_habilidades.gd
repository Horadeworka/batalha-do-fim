extends Window

signal applied(role: String, ranks: Dictionary)

const Skills = preload("../balanceamento/habilidades.gd")
const Style = preload("estilo.gd")
const Hud = Style.Hud
const Map = preload("arvore_mapa.gd")
var role := ""
var draft := {}
var confirmed := {}
var submitted := {}
var waiting := false
var locked := false
var points: Label
var message: Label
var graph: Map
var apply_button: Button
var reset_button: Button

func _ready() -> void:
	title="Árvore de habilidades"
	transient=true
	exclusive=true
	close_requested.connect(hide)
	var frame := PanelContainer.new()
	add_child(frame)
	frame.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	frame.theme=Style.theme()
	frame.add_theme_stylebox_override("panel",Style.box("0e1d2b","a58558",20))
	var body := VBoxContainer.new()
	body.add_theme_constant_override("separation",12)
	frame.add_child(body)
	var header := HBoxContainer.new()
	body.add_child(header)
	var heading := label(header,"Árvore de habilidades",25,Hud.GOLD)
	heading.size_flags_horizontal=Control.SIZE_EXPAND_FILL
	points=label(header,"",17,Hud.TEXT)
	graph=Map.new()
	graph.size_flags_vertical=Control.SIZE_EXPAND_FILL
	graph.custom_minimum_size=Vector2(590,286)
	body.add_child(graph)
	graph.rank_requested.connect(change_rank)
	label(body,"Ligação tracejada: passagem entre ramos  ·  Clique para investir  ·  Clique direito ou Backspace para devolver",15,Hud.DIM)
	message=label(body,"",15,Color("ffc18c"))
	message.autowrap_mode=TextServer.AUTOWRAP_WORD_SMART
	message.hide()
	var actions := HBoxContainer.new()
	actions.add_theme_constant_override("separation",10)
	body.add_child(actions)
	reset_button=button(actions,"Limpar pontos",reset_draft)
	var gap := Control.new()
	gap.size_flags_horizontal=Control.SIZE_EXPAND_FILL
	actions.add_child(gap)
	button(actions,"Cancelar",hide)
	apply_button=button(actions,"Aplicar",apply_draft)
	Hud.style_button(apply_button,true)

func _unhandled_key_input(event: InputEvent) -> void:
	if event.is_action_pressed("ui_cancel"):
		set_input_as_handled()
		hide()

func label(parent: Node, value: String, font_size: int, color: Color) -> Label:
	var node := Label.new()
	node.text=value
	node.add_theme_font_size_override("font_size",font_size)
	node.add_theme_color_override("font_color",color)
	parent.add_child(node)
	return node

func button(parent: Node, text: String, action: Callable) -> Button:
	var node := Button.new()
	node.text=text
	node.custom_minimum_size.y=32
	node.pressed.connect(action)
	parent.add_child(node)
	return node

func open(current_role: String, current_ranks: Dictionary) -> void:
	role=current_role
	confirmed=current_ranks.duplicate()
	draft=confirmed.duplicate()
	waiting=false
	locked=false
	message.hide()
	refresh()
	popup_centered_clamped(Vector2i(1000,625),0.92)

func with_rank(id: String, delta: int) -> Dictionary:
	var result := draft.duplicate()
	var next: int = result.get(id,0)+delta
	if next==0: result.erase(id)
	else: result[id]=next
	return result

func refresh() -> void:
	points.text="%s   •   %d / %d pontos disponíveis" % [Skills.LABELS[role],Skills.POINTS-Skills.spent(draft),Skills.POINTS]
	var busy := waiting or locked
	graph.set_allocation(role,draft)
	apply_button.disabled=busy or draft==confirmed
	reset_button.disabled=busy or draft.is_empty()

func change_rank(id: String, delta: int) -> void:
	var next := with_rank(id,delta)
	if not waiting and not locked and Skills.valid(role,next):
		draft=next
		message.hide()
		refresh()

func reset_draft() -> void:
	draft={}
	message.hide()
	refresh()

func apply_draft() -> void:
	if apply_button.disabled: return
	waiting=true
	submitted=draft.duplicate()
	message.text="Aguardando confirmação do anfitrião…"
	message.show()
	refresh()
	applied.emit(role,submitted)

func rejected(reason: String) -> void:
	waiting=false
	message.text=reason
	message.show()
	refresh()

func sync(current_role: String, current_ranks: Dictionary, busy: bool) -> void:
	if not visible: return
	if role!=current_role:
		hide()
		return
	if waiting and current_ranks==submitted:
		waiting=false
		hide()
		return
	confirmed=current_ranks.duplicate()
	locked=busy
	if waiting and not busy:
		rejected("A sala mudou. Revise a distribuição e tente novamente.")
		return
	refresh()
