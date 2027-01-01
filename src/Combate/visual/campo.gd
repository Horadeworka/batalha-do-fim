extends RefCounted
const C = preload("res://src/Combate/visual/catalogo.gd")
const WALLS=[preload("res://art/reino/muralha0.png"),preload("res://art/reino/muralha1.png")]
const Place = preload("res://src/Combate/modelo/match.gd").Place
const CASTLE = ["keep-tile","castle-convex-l","castle-convex-r","armor"]
const THEMES = {
	Place.SOUTH: {tint=Color("d3dfcf"), layout=CASTLE},
	Place.NORTH: {tint=Color("d3dfcf"), layout=CASTLE},
	Place.MINE: {tint=Color("ffebbc"), layout=["mine-abandoned","rails-n-s","rock2","gold-coins-large"]},
	Place.QUARRY: {tint=Color("e2dfd0"), layout=["rock1","slab1","hammer","anvil"]},
	Place.FORTRESS: {tint=Color("e3ecd7"), layout=CASTLE},
	Place.SHRINE: {tint=Color("cadce9"), layout=["temple-cracked1","castle-ruins","ball-blue","castle-ruins"]},
	Place.VILLAGE: {tint=Color("fff5cf"), layout=["human-city","farm-veg-spring","human","fence-ne","straw-bale1"]},
	Place.BARRACKS: {tint=Color("f6e6ce"), layout=["tent-fancy-red","tent-shop-weapons","dummy","box","armor"]}
}
var shadow=rect("shadow")
var ring=rect("ring")
var atlas
var mesh
var plants=[]
var flags=[]
var shrines=[]
var surface
var theme=-1
var landmarks=[]
var tint=Color.WHITE

func rect(key):
	var r=C.ART[key]
	return Rect2(r[0],r[1],r[2],r[3])

func stamp(key,p,w,c=Color.WHITE):
	var r=rect(key)
	var size=r.size*w/r.size.x
	var start=p-size*0.5
	surface.set_color(c)
	for i in [Vector2.ZERO,Vector2.RIGHT,Vector2.ONE,Vector2.ZERO,Vector2.ONE,Vector2.DOWN]:
		surface.set_uv((r.position+i*r.size)/atlas.get_size())
		surface.add_vertex(Vector3(start.x+i.x*size.x,start.y+i.y*size.y,0))

func build(a,kind,texture):
	atlas=texture
	theme=kind
	flags.clear()
	shrines.clear()
	plants.clear()
	surface=SurfaceTool.new()
	surface.begin(Mesh.PRIMITIVE_TRIANGLES)
	var rng=RandomNumberGenerator.new()
	rng.seed=3421+kind
	tint=THEMES[kind].tint
	for x in range(-1,29):
		for y in range(-1,20):
			var cell=Vector2i(x,y)
			var p=a.grid.center(cell)
			stamp("green"+str(rng.randi()%4),p,79,tint*Color(0.81,0.84,0.78))
	for cell in a.terrain:
		var p=a.grid.center(cell)
		var k=a.terrain[cell]
		var v=str(rng.randi()%4)
		var key=["green","green","hill","dry"][k]
		if k==0 and rng.randf()<0.15: key="soil"
		stamp(key+v,p,58,tint if k!=1 else Color("9eb593"))
		if k==1:
			plants.append([p+Vector2(rng.randf_range(-6,6),-3),"pine"+v,rng.randf_range(30,46),cell])
		elif rng.randf()<0.46:
			stamp(("flowers" if k==0 else "stones")+v,p+Vector2(rng.randf_range(-7,7),0),rng.randf_range(15,34),Color(1,1,1,0.74))
		elif k==3:
			stamp("desert-plant-small",p,9)
	# A vegetação mais alta fica fora das casas jogáveis.
	for side in 2:
		if side==kind: continue
		for j in 23:
			var p=Vector2(7 if side==0 else 1081,75+36*j)
			var v=str(rng.randi()%4)
			stamp("pine"+v,p,rng.randf_range(52,77),Color("9bb198"))
	var anchors=[Vector2i(4,2),Vector2i(22,14),Vector2i(20,3),Vector2i(6,15)]
	if kind<2:
		anchors=[Vector2i(2 if kind==Place.SOUTH else 24,2),Vector2i(2 if kind==Place.SOUTH else 24,15)]
	for n in anchors.size():
		var p=a.grid.center(anchors[n])
		var layout=THEMES[kind].layout
		var offsets=[Vector2.ZERO,Vector2(0,38),Vector2(-41,20),Vector2(38,13),Vector2(22,41)]
		var widths=[73,34,32,25,22]
		if kind in [Place.SOUTH, Place.NORTH, Place.FORTRESS]:
			offsets=[Vector2.ZERO,Vector2(-32,9),Vector2(32,9),Vector2(15,32)]
			widths=[66,35,35,18]
		if kind==Place.QUARRY and n==1: layout=["rock3","rock2","slab1","hammer"]
		if kind==Place.SHRINE: widths=[62,40,14,30]
		if kind==Place.VILLAGE: widths=[65,48,45,32,22]
		if n==1 and kind>=2 and kind!=Place.FORTRESS:
			offsets[2].x=45
			offsets[3].x=-32
		if n>=2:
			layout=layout.slice(2)
			widths=[31,25,19]
			offsets=[Vector2.ZERO,Vector2(24,12),Vector2(-15,16)]
		if kind==Place.MINE and n==1: layout=["rock1","rock2","rock4","gold-coins-large"]
		landmarks.append(p)
		for j in layout.size():
			stamp("soil"+str(j%4),p+offsets[j],75,Color(1,1,1,0.8))
		for j in range(layout.size()-1,-1,-1):
			var q=p+offsets[j]
			stamp("shadow",q+Vector2(0,widths[j]*0.27),widths[j])
			stamp(layout[j],q,widths[j])
		if n<2 and kind in [Place.SOUTH, Place.NORTH, Place.FORTRESS, Place.BARRACKS]: flags.append(p+Vector2(5,-38))
		if kind==Place.SHRINE: shrines.append(p+offsets[2 if n<2 else 0])
	for item in plants:
		for p in landmarks:
			if p.distance_squared_to(item[0])<3600:
				# Mantém um sinal da mata mesmo perto dos marcos.
				item[2]=17
				item[0]+=Vector2(-15,10)
				break
	if kind<2:
		for t in a.towers:
			flags.append(a.grid.center(t.cell)+Vector2(5,-58))
	for cell in a.terrain:
		stamp("grid",a.grid.center(cell),50,Color("15221246"))
	mesh=surface.commit()
	surface=null
	landmarks.clear()

func sprite(canvas,key,p,w,color=Color.WHITE,rotation=0.0):
	var r=rect(key)
	var size=r.size*w/r.size.x
	if rotation==0:
		canvas.draw_texture_rect_region(atlas,Rect2(p-size/2,size),r,color)
		return
	canvas.draw_set_transform(p,rotation)
	canvas.draw_texture_rect_region(atlas,Rect2(-size/2,size),r,color)
	canvas.draw_set_transform(Vector2.ZERO)

func draw(canvas,a,time,hover):
	canvas.draw_mesh(mesh,atlas)
	for item in plants:
		var p=item[0]
		var fade=0.34 if a.occupied.has(item[3]) else 0.9
		sprite(canvas,item[1],p,item[2],Color(1,1,1,fade),0.022*sin(time*1.8+p.x+p.y))
	if theme<2:
		var x=a.grid.center(a.towers[0].cell).x
		canvas.draw_texture(WALLS[theme],Vector2(x-45,73))
	for p in flags:
		sprite(canvas,"flag-"+str(1+int(time*7+p.x)%4),p,16)
	for p in shrines:
		sprite(canvas,"halo"+str(1+int(time*7)%6),p,44+5*sin(time*3),Color(0.65,0.7,1,0.75))
	for t in a.towers:
		var pos=a.grid.center(t.cell)+Vector2(-20,23)
		canvas.draw_rect(Rect2(pos,Vector2(40,4)),canvas.INK)
		canvas.draw_rect(Rect2(pos,Vector2(40*(1-clampf(t.cooldown/a.RELOAD,0,1)),3)),canvas.GOLD)
	if hover!=null:
		canvas.draw_set_transform(a.grid.center(hover))
		canvas.draw_colored_polygon(a.grid.polygon,Color("fff3b337"))
		canvas.draw_polyline(a.grid.outline,canvas.GOLD,1.5)
		canvas.draw_set_transform(Vector2.ZERO)
