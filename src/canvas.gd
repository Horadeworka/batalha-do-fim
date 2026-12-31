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

func field_marker(p,site,elapsed):
	var inactive=site.locked>0
	var tint=DIM if inactive else Color(EMBLEMS[site.kind][1])
	diamond(p+Vector2(0,9),56,22,Color("203b36"))
	diamond(p+Vector2(0,5),52,21,tint)
	diamond(p+Vector2(0,5),47,18,INK)
	if inactive:
		draw_arc(p,21,-PI/2,TAU*site.locked/Game.RESET_SECONDS-PI/2,48,DIM,3,true)
		label(p.x-24,p.y+6,ceili(site.locked),17,TEXT,48)
		return
	var age=elapsed-site.spawned if site.spawned>=0 else 1.0
	var fall=1.0-clampf(age/0.35,0,1)
	var bounce=clampf((age-0.35)/0.22,0,1)
	var center=p-Vector2(0,13+86*fall*(2-fall)+7*sin(PI*bounce))
	if age>=0.35 and age<0.57:
		draw_arc(p,26+bounce*22,0,TAU,48,Color(tint,1-bounce),3,true)
	draw_circle(center,35,INK)
	draw_circle(center,32,tint)
	draw_circle(center,29,PANEL)
	draw_texture_rect(field_icon(site.kind),Rect2(center-Vector2.ONE*25,Vector2.ONE*50),false)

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

func button(x,y,w,h,s,action,active=false,enabled=true):
	var rect = Rect2(x,y,w,h)
	var bg = GOLD if active else Hud.BUTTON
	if enabled:
		buttons.append([rect,action])
		if rect.has_point(get_local_mouse_position()): bg=bg.lightened(0.16)
	box(x,y,w,h,bg if enabled else PANEL,6)
	label(x,y+h/2.0+6,s,17,(INK if active else TEXT) if enabled else DIM,w)

func poly(points,c):
	draw_colored_polygon(PackedVector2Array(points),c)

func diamond(p,w,h,c):
	poly([p+Vector2(-w,0),p+Vector2(0,-h),p+Vector2(w,0),p+Vector2(0,h)],c)

func ground():
	draw_rect(Rect2(0,0,1440,900),Color("375e52"))
	var rng=RandomNumberGenerator.new()
	rng.seed=123
	for j in 25:
		for i in 11:
			var p=Vector2(i*160+(j%2)*80,j*40)
			diamond(p,81,41,Color("416957").lightened(rng.randf_range(-0.07,0.07)))
			for k in 5:
				draw_circle(p+Vector2(rng.randf_range(-50,50),rng.randf_range(-16,16)),2,Color("638466"))
	for i in 190:
		var p=Vector2(rng.randf_range(0,1090),rng.randf_range(50,828))
		if abs(p.x-545)+abs(p.y-440)*0.79<575: continue
		var h=rng.randf_range(16,50)
		diamond(p,15,7,Color("294c44"))
		for j in 2:
			var a=p-Vector2(0,j*h*0.32)
			poly([a+Vector2(-h*0.34,0),a-Vector2(0,h),a+Vector2(h*0.34,0)],Color("214b42"))
			poly([a,a-Vector2(0,h),a+Vector2(h*0.34,0)],Color("34705a"))

func tower(p,c,nexus):
	var h=52 if nexus else 28
	diamond(p+Vector2(0,8),64,30,Color("25463f"))
	diamond(p,60,28,c)
	diamond(p,54,24,Color("50616a"))
	for i in ([-24,24,0] if nexus else [0]):
		var b=p+Vector2(i,4 if i else 10)
		var a=b-Vector2(0,h if not i else 28)
		poly([b+Vector2(-15,0),a+Vector2(-15,0),a,b+Vector2(0,7)],Color("adb5ab"))
		poly([b+Vector2(15,0),a+Vector2(15,0),a,b+Vector2(0,7)],Color("657685"))
		diamond(a,17,8,c)
		diamond(a-Vector2(0,8),10,14,c.lightened(0.25))
		draw_line(a-Vector2(0,8),a-Vector2(0,19),TEXT,2)
