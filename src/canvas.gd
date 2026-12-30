extends Node2D
const T = preload("troops.gd")
const Game = preload("match.gd")
const FONT = preload("res://art/Lato-Bold.ttf")
const INK = Color("101a24")
const PANEL = Color("192936")
const TEXT = Color("f5f1dc")
const DIM = Color("a7b9bc")
const GOLD = Color("f4c76b")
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

func extra_icon(path):
	var file = "res://assets/data/core/images/units/"+path+".png"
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
	var bg = GOLD if active else Color("304756")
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
	for pair in [[1,2],[1,3],[2,4],[3,5],[2,6],[3,7],[6,7],[4,6],[5,7],[6,0],[7,0]]:
		var a=Game.POS[pair[0]]
		var b=Game.POS[pair[1]]
		draw_line(a,b,Color("657658"),20,true)
		draw_dashed_line(a,b,Color("c2af79"),3,10,true)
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
