extends RefCounted
const C = preload("res://src/Combate/visual/catalogo.gd")
const Kingdom=preload("../interface/reino.gd")
const DayView = preload("../../ui/relogio_dia.gd")
const MEADOW=preload("res://art/batalha/pradaria.png")
const HILLS=preload("res://art/batalha/serra.png")
const Place = preload("../modelo/match.gd").Place
# A estrada encontra o portão nas duas orientações. O relevo é apenas visual.
const THEMES = {
	Place.SOUTH: {land=MEADOW,tint=Color("e7f6ff"),flip=true},
	Place.NORTH: {land=MEADOW,tint=Color("fff1e4"),flip=false},
	Place.MINE: {land=HILLS,tint=Color("fff5df"),flip=false},
	Place.QUARRY: {land=HILLS,tint=Color("d5e7ff"),flip=true},
	Place.FORTRESS: {land=HILLS,tint=Color("efffea"),flip=false},
	Place.SHRINE: {land=MEADOW,tint=Color("cce1ff"),flip=true},
	Place.VILLAGE: {land=MEADOW,tint=Color("fff5dc"),flip=false},
	Place.BARRACKS: {land=MEADOW,tint=Color("ffebdc"),flip=true}
}
var shadow=rect("shadow")
var ring=rect("ring")
var atlas
var mesh
var theme=-1
var details=[]
var landmark:Rect2

func rect(key):
	var r=C.ART[key]
	return Rect2(r[0],r[1],r[2],r[3])

# Os vértices misturam o relevo local com a pintura sem revelar os limites das áreas.
const SOIL=[Color.WHITE,Color("c5e3ce"),Color("e3e3e8"),Color("ffebc7")]
const TRIANGLES=[Vector2i.ZERO,Vector2i.RIGHT,Vector2i.ONE,Vector2i.ZERO,Vector2i.ONE,Vector2i.DOWN]

func landscape(a,style):
	var surface=SurfaceTool.new()
	surface.begin(Mesh.PRIMITIVE_TRIANGLES)
	for col in a.W:
		for row in a.H:
			for corner in TRIANGLES:
				var index=Vector2i(col,row)+corner
				var x=float(index.x)/a.W
				var y=float(index.y)/a.H
				var u=1.0-x if style.flip else x
				# A trilha lateral termina na construção, fora do minimapa.
				if style.flip and theme>=2:
					u+=0.075*sin(PI*u)*(1.0-smoothstep(0.23,0.58,y))
				var gate=smoothstep(0.67,1.0,u) if theme<2 else 0.0
				var v=lerpf(0.065,0.86,y)-0.092*gate*sin(PI*y)
				var color=SOIL[a.terrain.get(index,0)]
				surface.set_color(style.tint*color)
				surface.set_uv(Vector2(u,v))
				surface.add_vertex(Vector3(x*1090,60+y*807,0))
	return surface.commit()

func build(a,kind,texture):
	atlas=texture
	theme=kind
	var style=THEMES[kind]
	mesh=landscape(a,style)
	var rng=RandomNumberGenerator.new()
	rng.seed=3421+kind
	details.clear()
	if kind>=2:
		var x=325 if style.flip else 839
		landmark=Rect2(x-88,81,176,166)
	for cell in a.terrain:
		var p=a.motion.center(cell)
		var k=a.terrain[cell]
		if k==0 or p.x<105 or p.x>985 or landmark.grow(16).has_point(p): continue
		if rng.randf()>0.33: continue
		var key="stones" if k==2 else "flowers"
		p+=Vector2(rng.randf_range(-14,14),rng.randf_range(-10,10))
		details.append([p,key+str(rng.randi()%4),rng.randf_range(14,29),cell])

func sprite(canvas,key,p,w,color=Color.WHITE,rotation=0.0):
	var r=rect(key)
	var size=r.size*w/r.size.x
	if rotation==0:
		canvas.draw_texture_rect_region(atlas,Rect2(p-size/2,size),r,color)
		return
	canvas.draw_set_transform(p,rotation)
	canvas.draw_texture_rect_region(atlas,Rect2(-size/2,size),r,color)
	canvas.draw_set_transform(Vector2.ZERO)

func draw(canvas,a,time,day_time: float):
	var light := DayView.terrain_tint(day_time)
	canvas.draw_mesh(mesh,THEMES[theme].land,Transform2D.IDENTITY,light)
	for item in details:
		var p=item[0]
		var fade=0.18 if a.occupied.has(item[3]) else 0.68
		sprite(canvas,item[1],p,item[2],Color(light,fade),0.016*sin(time*1.8+p.x+p.y))
	if theme<2:
		var x=a.motion.center(a.towers[0].cell).x
		var wall=Rect2(x-(49 if theme==0 else 60),60,109,807)
		canvas.draw_texture_rect_region(Kingdom.FORTS,Rect2(wall.position+Vector2(5,3),wall.size),Kingdom.WALLS[theme],Color("11162260"))
		canvas.draw_texture_rect_region(Kingdom.FORTS,wall,Kingdom.WALLS[theme],light)
	else:
		var center=landmark.get_center()
		sprite(canvas,"shadow",center+Vector2(4,52),174,Color(1,1,1,0.75))
		Kingdom.building(canvas,theme,landmark,light)
		if theme==Place.SHRINE:
			sprite(canvas,"halo"+str(1+int(time*7)%6),center+Vector2(-1,11),48+5*sin(time*3),Color(0.6,0.88,1,0.8))
	DayView.sky_wash(canvas,Rect2(0,60,1090,807),day_time)
	for t in a.towers:
		var pos=a.motion.center(t.cell)+Vector2(-38 if theme==0 else 0,23)
		canvas.draw_rect(Rect2(pos,Vector2(40,4)),canvas.INK)
		canvas.draw_rect(Rect2(pos,Vector2(40*(1-clampf(t.cooldown/a.RELOAD,0,1)),3)),canvas.GOLD)
