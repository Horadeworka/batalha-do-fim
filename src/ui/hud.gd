extends Control

# Painel comum. Os dados recebidos aqui são apenas de leitura.
const X = 1090
const WIDTH = 350
const LEFT = X+26
const INNER = WIDTH-52
const BG = Color("101a24")
const PANEL = Color("192936")
const BUTTON = Color("304756")
const GOLD = Color("f4c76b")
const TEXT = Color("f5f1dc")
const DIM = Color("b3c4cc")
const FONT = preload("res://art/Lato-Bold.ttf")
const RESOURCES = preload("res://src/recursos.gd").NAMES
const ICONS = [
	preload("res://art/hud/comida.svg"),preload("res://art/hud/madeira.svg"),
	preload("res://art/hud/ferro.svg"),preload("res://art/hud/pedra.svg"),
	preload("res://art/hud/ouro.svg"),preload("res://art/hud/aldeoes.svg")
]
var embedded := false
var caption := ""
var context := ""
var values := {}
var accent := GOLD

func _ready():
	if not embedded: position=Vector2(X,0)
	size=Vector2(WIDTH,154)
	mouse_filter=MOUSE_FILTER_IGNORE if embedded else MOUSE_FILTER_PASS
	texture_filter=CanvasItem.TEXTURE_FILTER_LINEAR

func update_data(title: String, subtitle: String, data: Dictionary, color:=GOLD):
	if caption==title and context==subtitle and data==values and accent==color: return
	caption=title
	context=subtitle
	values=data.duplicate(true)
	accent=color
	queue_redraw()

func amounts() -> Array:
	var stock=values.get("stock",[null,null,null,null])
	return [stock[0],stock[1],stock[2],stock[3],values.get("gold"),values.get("population")]

func _draw():
	if not embedded: draw_rect(Rect2(Vector2.ZERO,size),BG)
	draw_string(FONT,Vector2(20,32),caption,HORIZONTAL_ALIGNMENT_LEFT,150,21,accent)
	draw_string(FONT,Vector2(158,31),context,HORIZONTAL_ALIGNMENT_RIGHT,171,15,DIM)
	var names=RESOURCES+["Ouro","Aldeões"]
	var numbers=amounts()
	for i in ICONS.size():
		var origin=Vector2(15+(i%3)*108,45+(i/3)*51)
		draw_rect(Rect2(origin,Vector2(104,47)),Color(PANEL,0.76) if embedded else PANEL)
		draw_texture_rect(ICONS[i],Rect2(origin+Vector2(5,9),Vector2(29,29)),false)
		draw_string(FONT,origin+Vector2(37,17),names[i],HORIZONTAL_ALIGNMENT_LEFT,66,14,DIM)
		var number="—" if numbers[i]==null else str(numbers[i])
		if i==5 and values.has("capacity"): number+="/"+str(values.capacity)
		var font_size=17
		while font_size>11 and FONT.get_string_size(number,HORIZONTAL_ALIGNMENT_LEFT,-1,font_size).x>64: font_size-=1
		draw_string(FONT,origin+Vector2(37,37),number,HORIZONTAL_ALIGNMENT_LEFT,66,font_size,TEXT)
	draw_line(Vector2(17,153),Vector2(333,153),Color("8e774e"),1)

static func style_button(btn: Button, primary:=false):
	btn.add_theme_font_override("font",FONT)
	btn.add_theme_font_size_override("font_size",17)
	for key in ["font_color","font_hover_color","font_focus_color","font_pressed_color","font_hover_pressed_color"]:
		btn.add_theme_color_override(key,BG if primary else TEXT)
	for state in ["normal","hover","pressed"]:
		var style=StyleBoxFlat.new()
		var color=GOLD if primary else BUTTON
		style.content_margin_left=10
		style.content_margin_right=10
		style.bg_color=color.lightened(0.16) if state=="hover" else (color.darkened(0.18) if state=="pressed" else color)
		style.set_corner_radius_all(6)
		btn.add_theme_stylebox_override(state,style)
