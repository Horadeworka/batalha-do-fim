extends Node2D
const T = preload("troops.gd")
const Game = preload("match.gd")
const Hud = preload("ui/hud.gd")
const FONT = Hud.FONT
const INK = Hud.BG
const PANEL = Hud.PANEL
const TEXT = Hud.TEXT
const DIM = Hud.DIM
const GOLD = Hud.GOLD
const TEAM = [Color("46dfdf"),Color("ff796d")]
var buttons = []
var troop_names = T.empty_counts()
var troop_icons = T.empty_counts()

func _init():
	for unit in T.CATALOG.units:
		if T.TROOPS.has(unit.id):
			var k = T.TROOPS[unit.id]
			troop_names[k] = unit.title
			troop_icons[k] = unit.sprite
	troop_names[5] = "Curandeiro"
	troop_names[6] = "Guardião"
	troop_icons[5] = extra_icon("human-magi/white-mage")
	troop_icons[6] = extra_icon("human-loyalists/shocktrooper")

var markers = {}
const EMBLEMS = {
	2:["items/gold-coins-large","ffca55"], 3:["attacks/pick-axe","b0c8dc"],
	4:["icons/shield_tower","75afff"], 5:["items/sword-holy","cda1ff"],
	6:["terrain/village/human-city-tile","a2db78"], 7:["icons/helmet_crested","ff9170"]
}

func field_icon(kind):
	if not markers.has(kind): markers[kind]=art_icon(EMBLEMS[kind][0])
	return markers[kind]

func extra_icon(path):
	return art_icon("units/"+path)

func art_icon(path):
	var file = "res://assets/data/core/images/"+path+".png"
	if ResourceLoader.exists(file): return load(file)
	var image = Image.new()
	image.load_png_from_buffer(FileAccess.get_file_as_bytes(file))
	return ImageTexture.create_from_image(image)

func soldier_icon(k, pos, size, flash=false):
	var extent = Vector2.ONE*size
	draw_texture_rect(troop_icons[k],Rect2(pos-extent/2,extent),false,Color(2,2,2) if flash else Color.WHITE)

func box(x,y,w,h,color,r=8):
	var style = StyleBoxFlat.new()
	style.bg_color=color
	style.set_corner_radius_all(r)
	draw_style_box(style,Rect2(x,y,w,h))

func label(x,y,s,sz=17,c=TEXT,w=0):
	draw_string(FONT,Vector2(x,y),str(s),HORIZONTAL_ALIGNMENT_CENTER if w else HORIZONTAL_ALIGNMENT_LEFT,w if w else -1,sz,c)

func button(x,y,w,h,s,action,active=false,enabled=true,right_action=Callable()):
	var rect = Rect2(x,y,w,h)
	var bg = GOLD if active else Hud.BUTTON
	if enabled:
		buttons.append([rect,action,right_action])
		if rect.has_point(get_local_mouse_position()): bg=bg.lightened(0.16)
	box(x,y,w,h,bg if enabled else PANEL,6)
	label(x,y+h/2.0+6,s,17,(INK if active else TEXT) if enabled else DIM,w)

func poly(points,c):
	draw_colored_polygon(PackedVector2Array(points),c)

func diamond(p,w,h,c):
	poly([p+Vector2(-w,0),p+Vector2(0,-h),p+Vector2(w,0),p+Vector2(0,h)],c)
