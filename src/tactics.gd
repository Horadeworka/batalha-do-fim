extends "canvas.gd"
const TEXTURES = [preload("res://art/green.png"),preload("res://art/green.png"),preload("res://art/regular.png"),preload("res://art/dry.png")]
const TREES = preload("res://art/pine-tile.png")
const LAND = ["Pradaria","Mata","Colina","Estepe"]
var selection = []
var drag = null

func center(p):
	return Vector2(54+p.x*37.5,99+(p.y+0.5*(p.x%2))*43.30127)

func cell_at(arena,pos):
	for p in arena.terrain:
		if center(p).distance_to(pos)<=25:
			var d=(center(p)-pos).abs()
			if d.y<=21.66 and d.x+d.y/1.732<=25: return p
	return null

func command(event,arena,team):
	if event.button_index==MOUSE_BUTTON_RIGHT and event.pressed:
		arena.order(selection,cell_at(arena,event.position))
	elif event.button_index==MOUSE_BUTTON_LEFT:
		if event.pressed:
			drag=event.position
		elif drag!=null:
			var area=Rect2(drag,event.position-drag).abs().grow(3)
			var p=cell_at(arena,event.position)
			if not event.shift_pressed: selection.clear()
			for u in arena.units:
				if u.team==team and (area.has_point(center(u.cell)) or p==u.cell) and u not in selection:
					selection.append(u)
			drag=null

func fortress(arena):
	var c=TEAM[arena.gate_team]
	var x=center(arena.towers[0].cell).x
	box(x-22,76,44,789,Color("475663"),2)
	for i in 33:
		box(x-20,80+i*24,40,21,Color("77838a"),2)
	box(x-22,391,44,134,INK,5)
	for i in 5:
		box(x-18+i*8,396,6,124,Color("996345"),1)
	for y in [410,457,504]:
		box(x-20,y,40,6,c,1)
	for t in arena.towers:
		var a=center(t.cell)
		box(x-25,a.y-32,50,64,INK,5)
		box(x-21,a.y-28,42,56,Color("89969f"),4)
		for i in 3:
			box(x-21+i*16,a.y-35,10,14,Color("c2caca"),1)
		diamond(a,18,19,c)
		draw_circle(a,8,INK)
		box(x-20,a.y+23,40*(1-clampf(t.cooldown/arena.RELOAD,0,1)),4,GOLD,1)

func tactics(arena,team):
	selection=selection.filter(func(u): return u in arena.units)
	var hover=cell_at(arena,get_local_mouse_position())
	var shape=PackedVector2Array()
	var uv=PackedVector2Array()
	for i in 6:
		var v=Vector2.from_angle(i*PI/3)
		shape.append(v*24.5)
		uv.append(Vector2.ONE*0.5+v*0.40)
	for p in arena.terrain:
		var a=center(p)
		var k=arena.terrain[p]
		draw_set_transform(a)
		draw_polygon(shape,PackedColorArray([Color.WHITE]),uv,TEXTURES[k])
		if k==1: draw_texture_rect(TREES,Rect2(-20,-22,40,42),false)
		if k==2: draw_colored_polygon(shape,Color("8e675355"))
		if hover==p: draw_colored_polygon(shape,Color("ffffff66"))
	draw_set_transform(Vector2.ZERO)
	if arena.gate_team>=0: fortress(arena)
	for u in arena.units:
		var a=center(u.cell)
		if u in selection:
			draw_arc(a,20,0,TAU,32,GOLD,3,true)
			if u.goal!=null: draw_dashed_line(a,center(u.goal),GOLD,2)
		draw_rect(Rect2(a-Vector2.ONE*14,Vector2.ONE*28),TEAM[u.team])
		draw_rect(Rect2(a-Vector2.ONE*11,Vector2.ONE*22),INK)
		draw_rect(Rect2(a-Vector2.ONE*9,Vector2.ONE*18),Color.WHITE if u.hit>0 else Color(T.COLORS[u.kind]))
		draw_rect(Rect2(a-Vector2(14,19),Vector2(28,4)),INK)
		draw_rect(Rect2(a-Vector2(14,19),Vector2(28*u.hp/T.HP[u.kind],4)),TEAM[u.team])
	for e in arena.effects:
		draw_line(center(e.a),center(e.b),Color.GREEN_YELLOW if e.heal else GOLD,2,true)
	if drag!=null: draw_rect(Rect2(drag,get_local_mouse_position()-drag).abs(),GOLD,false,2)
	var info="Selecione suas unidades • Arraste para selecionar várias"
	if arena.gate_team>=0: info="Portão • duas torres defensivas   /   Cerco nas cinco colunas junto à muralha"
	if hover!=null:
		var kind=arena.terrain[hover]
		info=LAND[kind]
		var u=arena.occupied.get(hover,selection.front() if selection else null)
		if u: info+="   /   %s   %d PV   /   Defesa neste terreno +%d%%" % [T.NAMES[u.kind],ceil(u.hp),T.DEF[u.kind][kind]]
	label(34,892,info,16,GOLD)
	label(795,892,"Botão direito • mover ou atacar",16,DIM)
