extends Window

# Um diálogo por janela principal. Não pertence à página que originou o erro.
const Style=preload("estilo.gd")
const NODE_NAME = "AvisosDeErro"
const Codes = preload("codigos_erro.gd")
class Shortcuts extends Node:
	func _input(event: InputEvent):
		get_parent()._shortcut(event)

var pending: Array[Dictionary] = []
var current := {}
var report_text := ""
var heading := Label.new()
var details := TextEdit.new()
var feedback := Label.new()
var copy_button := Button.new()
var close_button := Button.new()

static func present(source: Node, error_id: String, heading_text: String, reason: String, log_text := ""):
	var root := source.get_tree().root
	var dialog = root.get_node_or_null(NODE_NAME)
	if not dialog:
		dialog = new()
		dialog.name = NODE_NAME
		dialog.visible = false
		root.add_child(dialog)
	dialog.enqueue(error_id,heading_text,reason,log_text)

func _ready():
	title="Batalha do Fim  •  Erro"
	transient=true
	exclusive=true
	unresizable=true
	size=Vector2i(680,404)
	close_requested.connect(dismiss)
	add_child(Shortcuts.new())
	var panel := PanelContainer.new()
	add_child(panel)
	panel.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	panel.theme=Style.theme()
	panel.add_theme_stylebox_override("panel",Style.box("101f2c","b18c53",22))
	var column := VBoxContainer.new()
	panel.add_child(column)
	column.add_theme_constant_override("separation",12)
	column.add_child(heading)
	heading.add_theme_font_size_override("font_size",24)
	heading.add_theme_color_override("font_color",Color("ffba91"))
	heading.autowrap_mode=TextServer.AUTOWRAP_WORD_SMART
	column.add_child(details)
	details.editable=false
	details.wrap_mode=TextEdit.LINE_WRAPPING_BOUNDARY
	details.size_flags_vertical=Control.SIZE_EXPAND_FILL
	details.add_theme_font_size_override("font_size",17)
	details.add_theme_color_override("font_readonly_color",Color("f6ecdb"))
	column.add_child(feedback)
	feedback.add_theme_color_override("font_color",Color("efc47b"))
	var actions := HBoxContainer.new()
	column.add_child(actions)
	actions.add_theme_constant_override("separation",12)
	for button in [copy_button,close_button]:
		actions.add_child(button)
		button.custom_minimum_size.y=44
		button.size_flags_horizontal=Control.SIZE_EXPAND_FILL
	Style.Hud.style_button(copy_button,true)
	copy_button.text="Copiar relatório  ·  Ctrl+C"
	close_button.text="Fechar  ·  Esc"
	copy_button.pressed.connect(copy_report)
	close_button.pressed.connect(dismiss)

func enqueue(error_id: String, subject: String, reason: String, log_text: String):
	var item := {id=error_id,subject=subject, reason=reason, log=log_text}
	for other in [current]+pending:
		if other.get("id")==error_id and other.subject==subject and other.reason==reason and other.log==log_text: return
	item.time=Time.get_datetime_string_from_system(false,true)
	pending.append(item)
	if current.is_empty(): _next()

func _next():
	current=pending.pop_front()
	heading.text="[%s] %s" % [current.id,current.subject]
	var origin:String=Codes.ORIGINS.get(current.id,"Código desconhecido nesta versão do jogo")
	details.text=current.reason+"\n\nOrigem: "+origin+"\nData e hora local: "+current.time
	if current.log!="": details.text+="\n"+current.log
	details.scroll_vertical=0
	report_text=heading.text+"\n\n"+details.text
	feedback.text="O relatório inclui os detalhes exibidos acima."
	if not visible: popup_centered()
	copy_button.grab_focus()

func dismiss():
	if pending.is_empty():
		hide()
		current={}
		report_text=""
	else:
		_next()

func copy_report():
	if not DisplayServer.has_feature(DisplayServer.FEATURE_CLIPBOARD):
		feedback.text="[UI-101] Área de transferência indisponível neste ambiente."
		return
	DisplayServer.clipboard_set(report_text)
	feedback.text="Relatório copiado." if DisplayServer.clipboard_get().replace("\r\n","\n")==report_text else "[UI-102] Não foi possível confirmar a cópia. Tente novamente."

func _shortcut(event: InputEvent):
	if visible and event is InputEventKey and event.pressed and not event.echo:
		if event.keycode==KEY_C and (event.ctrl_pressed or event.meta_pressed):
			set_input_as_handled()
			copy_report()
		elif event.keycode==KEY_ESCAPE:
			set_input_as_handled()
			dismiss()
