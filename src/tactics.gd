extends "canvas.gd"
const March = preload("movimento/marcha.gd")
const TEXTURES = [preload("res://art/green.png"),preload("res://art/green.png"),preload("res://art/regular.png"),preload("res://art/dry.png")]
const TREES = preload("res://art/pine-tile.png")
const LAND = ["Pradaria","Mata","Colina","Estepe"]
var selection = []
var drag = null

func cell_at(arena,pos):
	return arena.grid.cell_at(pos)

func under_cursor(arena,pos):
	var nearest=null
	var best=arena.grid.height*0.5
	for u in arena.units:
		var d=u.pos.distance_to(pos)
		if d<best:
			nearest=u
			best=d
	return nearest

func order_cell(arena,pos):
	var unit=under_cursor(arena,pos)
	return unit.cell if unit else cell_at(arena,pos)

func command(event,arena,team):
	if event.button_index==MOUSE_BUTTON_RIGHT and event.pressed:
		arena.order(selection,order_cell(arena,event.position))
	elif event.button_index==MOUSE_BUTTON_LEFT:
		if event.pressed:
			drag=event.position
		elif drag!=null:
			var area=Rect2(drag,event.position-drag).abs().grow(3)
			var clicked=under_cursor(arena,event.position)
			if not event.shift_pressed: selection.clear()
			for u in arena.units:
				if u.team==team and (area.has_point(u.pos) or clicked==u) and u not in selection:
					selection.append(u)
			drag=null

func fortress(arena):
	var c=TEAM[arena.gate_team]
	var x=arena.grid.center(arena.towers[0].cell).x
	box(x-22,76,44,789,Color("475663"),2)
	for i in 33:
		box(x-20,80+i*24,40,21,Color("77838a"),2)
	box(x-22,391,44,134,INK,5)
	for i in 5:
		box(x-18+i*8,396,6,124,Color("996345"),1)
	for y in [410,457,504]:
		box(x-20,y,40,6,c,1)
	for t in arena.towers:
		var a=arena.grid.center(t.cell)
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
	var shape=arena.grid.polygon
	var uv=PackedVector2Array()
	for v in shape:
		uv.append(Vector2.ONE*0.5+v*0.40/arena.grid.radius)
	for p in arena.terrain:
		var a=arena.grid.center(p)
		var k=arena.terrain[p]
		draw_set_transform(a)
		draw_polygon(shape,PackedColorArray([Color.WHITE]),uv,TEXTURES[k])
		draw_polyline(arena.grid.outline,Color("10232e65"),1.0,true)
		if k==1: draw_texture_rect(TREES,Rect2(-20,-22,40,42),false)
		if k==2: draw_colored_polygon(shape,Color("8e675355"))
		if hover==p: draw_colored_polygon(shape,Color("ffffff66"))
	draw_set_transform(Vector2.ZERO)
	if arena.gate_team>=0: fortress(arena)
	for u in arena.units:
		var a=u.pos
		if u in selection:
			draw_arc(a,20,0,TAU,32,GOLD,3,true)
			if u.goal!=null: draw_dashed_line(a,arena.grid.center(u.goal),GOLD,2)
		draw_circle(a,15,TEAM[u.team])
		draw_circle(a,13,INK)
		March.draw_sprite(self,u,troop_icons[u.kind],Rect2(-23,-23,46,46),Color(2,2,2) if u.hit>0 else Color.WHITE)
		draw_rect(Rect2(a-Vector2(14,19),Vector2(28,4)),INK)
		draw_rect(Rect2(a-Vector2(14,19),Vector2(28*u.hp/T.HP[u.kind],4)),TEAM[u.team])
	for e in arena.effects:
		draw_line(arena.grid.center(e.a),arena.grid.center(e.b),Color.GREEN_YELLOW if e.heal else GOLD,2,true)
	if drag!=null: draw_rect(Rect2(drag,get_local_mouse_position()-drag).abs(),GOLD,false,2)
	var info="Selecione suas unidades • Arraste para selecionar várias"
	if arena.gate_team>=0: info="Portão • duas torres defensivas   /   Cerco nas cinco colunas junto à muralha"
	if hover!=null:
		var kind=arena.terrain[hover]
		info=LAND[kind]
		var u=under_cursor(arena,get_local_mouse_position())
		if not u and selection: u=selection.front()
		if u: info+="   /   %s   %d PV   /   Defesa neste terreno +%d%%" % [troop_names[u.kind],ceil(u.hp),T.DEF[u.kind][kind]]
	label(34,892,info,16,GOLD)
	label(795,892,"Botão direito • mover ou atacar",16,DIM)
