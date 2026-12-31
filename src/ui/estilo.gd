extends RefCounted

const Hud = preload("hud.gd")
static var shared: Theme

static func box(fill: String, border: String, pad: int) -> StyleBoxFlat:
	var style := StyleBoxFlat.new()
	style.bg_color=Color(fill)
	style.border_color=Color(border)
	style.set_border_width_all(1)
	style.set_corner_radius_all(5)
	style.set_content_margin_all(pad)
	return style

static func theme() -> Theme:
	if shared: return shared
	shared=Theme.new()
	shared.default_font=Hud.FONT
	shared.default_font_size=17
	shared.set_color("font_color","Label",Hud.TEXT)
	for type in ["Button","OptionButton"]:
		shared.set_stylebox("normal",type,box("203747","516978",8))
		shared.set_stylebox("hover",type,box("304c60","edca84",8))
		shared.set_stylebox("pressed",type,box("142633","efc47b",8))
		shared.set_stylebox("disabled",type,box("142532","354652",8))
		shared.set_color("font_color",type,Hud.TEXT)
		shared.set_color("font_disabled_color",type,Hud.DIM)
	for type in ["LineEdit","ItemList","TextEdit"]:
		shared.set_stylebox("panel" if type=="ItemList" else "normal",type,box("071521","506473",8))
		shared.set_color("font_color",type,Hud.TEXT)
	shared.set_stylebox("read_only","TextEdit",box("071521","506473",10))
	shared.set_stylebox("selected","ItemList",box("35536a","dfa956",3))
	shared.set_stylebox("background","ProgressBar",box("071521","435768",1))
	shared.set_stylebox("fill","ProgressBar",box("cf9849","f4c76b",1))
	return shared
