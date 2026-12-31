extends "tactics.gd"
const Formation = preload("formation.gd")
const ROW_START = 188
var hud := Hud.new()
var resources := {}
var previous=[[],[]]
var minimum=T.empty_counts()
var profile=-1
var game
var team=0
var chosen=null
var field=-1
var draft=[]
var bot=false
var speed=1
var inputs=[]
var linked := false
var observer := false
signal intent(action: Dictionary)

func attach(model, side: int, read_only: bool):
	linked = true
	game = model
	team = side
	observer = read_only
	reset_ui()

func _ready():
	add_child(hud)
	hud.hide()
	for k in T.COUNT:
		var edit=LineEdit.new()
		edit.theme=preload("ui/estilo.gd").theme()
		edit.add_theme_stylebox_override("normal",preload("ui/estilo.gd").box("071521","506473",3))
		edit.alignment=HORIZONTAL_ALIGNMENT_CENTER
		edit.position=Vector2(1332,ROW_START+k*33)
		edit.size=Vector2(41,32)
		edit.max_length=2
		edit.select_all_on_focus=true
		edit.virtual_keyboard_type=LineEdit.KEYBOARD_TYPE_NUMBER
		edit.text_changed.connect(typed.bind(k))
		edit.text_submitted.connect(func(_value): edit.release_focus())
		edit.hide()
		add_child(edit)
		inputs.append(edit)

func typed(value,k):
	if not draft: return
	var other=0
	for j in T.COUNT:
		if j!=k: other+=draft[j]
	draft[k]=clampi(value.to_int(),0,mini(Game.CAPACITY-other,game.sides[team].stock[k]))
	minimum[k]=draft[k]
	profile=-1
	if value!="" and value!=str(draft[k]):
		inputs[k].text=str(draft[k])
		inputs[k].caret_column=inputs[k].text.length()

func sync_quantity(k):
	var edit=inputs[k]
	if edit.has_focus() and edit.text=="" and draft[k]==0: return
	if edit.text!=str(draft[k]): edit.text=str(draft[k])

var accumulator=0.0

func start():
	previous=[[],[]]
	game=Game.new()
	accumulator=0.0
	game.auto_enemy=bot
	team=0
	speed=1
	reset_ui()

func reset_ui():
	chosen=null
	field=-1
	selection=[]
	drag=null
	draft=[]

func _process(dt):
	hud.visible=game!=null
	if game:
		var side=game.sides[team]
		var data=resources if linked else {stock=[null,null,null,int(side.stone)],gold=int(side.gold),population=side.worker}
		hud.update_data("COMBATE",["Sul","Norte"][team]+(" · Feudo aliado" if linked else " · Simulação"),data,TEAM[team])
	for edit in inputs:
		edit.visible=game!=null and game.winner<0 and not draft.is_empty()
	if game and not linked:
		accumulator+=min(dt,0.25)*speed
		while accumulator>=0.05:
			game.tick(0.05)
			accumulator-=0.05
		if chosen and chosen not in game.groups: chosen=null
	if game and game.winner<0:
		for site in game.sites:
			site.arena.animate(dt*speed*Game.COMBAT_RATE)
	queue_redraw()

func switch():
	if linked: return
	team=1-team
	if team==1: game.auto_enemy=false
	chosen=null
	selection=[]
	drag=null
	draft=[]

func close():
	if draft: draft=[]
	elif field>=0: reset_ui()
	else: chosen=null

func _input(event):
	if linked and (not visible or game.winner >= 0): return
	if event is InputEventKey and event.pressed and not event.echo and game:
		if event.keycode==KEY_TAB:
			switch()
			get_viewport().set_input_as_handled()
		if event.keycode==KEY_ESCAPE: close()
	if event is InputEventMouseButton:
		if event.pressed and event.button_index==1:
			for edit in inputs:
				if edit.visible and edit.get_rect().has_point(event.position): return
				edit.release_focus()
			for i in range(buttons.size()-1,-1,-1):
				if buttons[i][0].has_point(event.position):
					buttons[i][1].call()
					buttons.clear()
					return
		if field>=0 and game and game.winner<0 and (event.position.x<1090 or not event.pressed):
			var arena = game.sites[field].arena
			if linked and event.button_index == MOUSE_BUTTON_RIGHT:
				if event.pressed and not observer and selection:
					var ids = selection.map(func(u): return u.net_id)
					intent.emit({op="order",site=field,ids=ids,cell=order_cell(arena,event.position)})
			else:
				command(event,arena,team)

func menu():
	draw_texture_rect(preload("res://art/sala.png"),Rect2(0,0,1440,900),false)
	const LEFT = 440
	const WIDTH = 560
	box(LEFT-37,186,WIDTH+74,528,GOLD,8)
	box(LEFT-36,187,WIDTH+72,526,Color("0c1924"),8)
	label(LEFT,239,"BATALHÕES     /     2 × 2",16,GOLD,WIDTH)
	label(LEFT,302,"Batalha do Fim",48,TEXT,WIDTH)
	label(LEFT,346,"Forme batalhões, dispute recursos e destrua o Nexus.",19,TEXT,WIDTH)
	label(LEFT,418,"CONTROLE DO NORTE",16,DIM,WIDTH)
	button(LEFT,438,274,50,"Manual  ·  Tab",func(): bot=false,not bot)
	button(LEFT+286,438,274,50,"Automático",func(): bot=true,bot)
	button(LEFT,539,WIDTH,62,"Iniciar batalha    →",start,true)
	label(LEFT,658,"Economia simulada   ·   Reforços a cada 4 segundos",17,DIM,WIDTH)

func visit(id):
	if chosen and not observer:
		if linked: intent.emit({op="send",group=chosen.id,site=id})
		else: game.send(chosen,id)
		chosen=null
	else:
		field=id
		selection=[]

func world():
	ground()
	for id in Game.POS.size():
		var site=game.sites[id]
		var p=Game.POS[id]
		var c=TEAM[id] if id<2 else (TEAM[site.owner] if site.owner>=0 else GOLD)
		tower(p,c,id<2)
		var x=p.x-96
		var y=p.y+28
		box(x,y,192,56,INK)
		label(x,y+21,Game.NAMES[id],18,c,192)
		var desc="%d / 1000 PV" % ceil(game.health[id]) if id<2 else Game.BONUS[id]
		if site.locked>0 and id not in [3,5]: desc+=" · %ds" % ceil(site.locked)
		if site.progress>0: desc="Captura • %d s" % ceil(Game.CAPTURE_SECONDS-site.progress)
		label(x,y+43,desc,15,TEXT,192)
		if site.progress>0: box(x,y+52,192*site.progress/Game.CAPTURE_SECONDS,4,TEAM[site.claim],1)
		if chosen: draw_rect(Rect2(x,y,192,56),GOLD,false,2)
		buttons.append([Rect2(x,y-85,192,141),visit.bind(id)])
		var counts=[0,0]
		for g in game.groups:
			if g.dest==id: counts[g.team]+=1
		for t in 2:
			if counts[t]:
				var a=p.x-87+t*144
				box(a,p.y-20,30,30,TEAM[t])
				label(a,p.y+1,counts[t],17,INK,30)
		if counts[0] and counts[1]:
			var eye=p-Vector2(0,52)
			draw_circle(eye,22,INK)
			diamond(eye,18,11,TEXT)
			draw_circle(eye,7,GOLD if site.contested else DIM)
			draw_circle(eye,4,INK)
			buttons.append([Rect2(eye-Vector2.ONE*22,Vector2.ONE*44),watch.bind(id)])
	for g in game.groups:
		if g.at>=0: continue
		draw_dashed_line(g.pos,Game.POS[g.dest],TEAM[g.team],2,7)
		box(g.pos.x-18,g.pos.y-16,36,32,TEAM[g.team])
		label(g.pos.x-18,g.pos.y+6,g.id,16,INK,36)
	for c in game.carts:
		var p=c.pos
		box(p.x-17,p.y-12,34,22,Color("a77142"),3)
		for dx in [-10,10]: draw_circle(p+Vector2(dx,10),6,INK)
		label(p.x-17,p.y+5,"$" if c.cargo==2 else "+",18,GOLD,34)
		draw_line(p-Vector2(17,13),p+Vector2(17,-13),TEAM[c.team],4)
	box(0,834,1090,66,INK,0)
	label(25,861,game.news,18,GOLD)
	label(25,886,"Escolha um batalhão e clique no destino. Sem seleção, clique no campo para observar.",16,DIM)

func watch(id):
	chosen=null
	field=id
	selection=[]

func toggle(g):
	if observer:
		if g.at >= 0: watch(g.at)
		return
	if field>=0 and g.at==field:
		selection=g.units.duplicate()
	else:
		field=-1
		chosen=null if chosen==g else g

func change(k,n):
	draft[k]+=n
	minimum[k]=draft[k]
	profile=-1

func clear_draft():
	profile=-1
	minimum.fill(0)
	draft=minimum.duplicate()

func compose(index):
	profile=index
	draft=Formation.fill(index,minimum,game.sides[team].stock,Game.CAPACITY)

func repeat_group():
	clear_draft()
	draft=Formation.repeat_last(previous[team],game.sides[team].stock)

func create_group():
	if linked:
		if not observer: intent.emit({op="form",counts=draft.duplicate()})
		return
	chosen=game.form(team,draft)
	if not chosen: return
	previous[team]=draft.duplicate()
	draft=[]
	field=-1

func sidebar():
	var side=game.sides[team]
	var groups=game.mine(team)
	box(Hud.X,0,Hud.WIDTH,900,INK,0)
	label(1116,178,"RESERVA",16,GOLD)
	if side.quarry: label(1220,178,"Pedra +10%",15,DIM)
	if not linked:
		label(1350,178,"+ %ds" % ceil(side.countdown),16,GOLD)
		box(1116,183,298*(1-side.countdown/4),3,GOLD,1)
	var total=draft.reduce(func(a,b): return a+b,0)
	for k in T.COUNT:
		var y=ROW_START+k*33
		soldier_icon(k,Vector2(1125,y+16),46)
		label(1147,y+21,troop_names[k],12 if troop_names[k].length()>15 else 14)
		label(1264,y+21,"×%d" % side.stock[k],14,DIM)
		if draft:
			button(1298,y,32,32,"−",change.bind(k,-1),false,draft[k]>0)
			sync_quantity(k)
			button(1375,y,32,32,"+",change.bind(k,1),false,total<Game.CAPACITY and draft[k]<side.stock[k])
	var available=groups.size()<side.limit()
	if draft:
		button(1116,525,193,45,"Formar  %d / %d" % [total,Game.CAPACITY],create_group,true,total>0 and available)
		button(1318,525,94,45,"Cancelar",close)
		label(1116,606,"FORMAÇÃO",16,GOLD)
		for i in Formation.NAMES.size():
			button(1116+i*100,620,96,34,Formation.NAMES[i],compose.bind(i),profile==i)
		button(1116,662,189,34,"Repetir último",repeat_group,false,not previous[team].is_empty())
		button(1312,662,100,34,"Limpar",clear_draft)
		return
	else:
		if observer: label(1116,545,"Somente observação",17,GOLD)
		else: button(1116,525,296,45,"+   Novo batalhão" if available else "Limite atingido",clear_draft,true,available)
	label(1116,599,"BATALHÕES    %d / %d" % [groups.size(),side.limit()],16)
	if side.extra>0: label(1350,599,"%ds" % ceil(side.extra),16,GOLD)
	for i in groups.size():
		var g=groups[i]
		var s="#%d    %d un.    %s %s" % [g.id,g.units.size(),"→" if g.at<0 else "·",Game.NAMES[g.dest]]
		button(1116,608+i*45,296,40,s,toggle.bind(g),chosen==g)
	if chosen: button(1116,837,296,42,"Defender Nexus",visit.bind(team))
	elif field>=0: button(1116,837,296,42,"Voltar ao mapa   ·   Esc",close,true)

func _draw():
	buttons.clear()
	if not game:
		menu()
		return
	if field<0: world()
	else:
		draw_rect(Rect2(0,0,1440,900),INK)
		tactics(game.sites[field].arena,team)
	sidebar()
	box(0,0,1090,60,INK,0)
	label(24,38,Game.NAMES[field] if field>=0 else "Batalha do Fim",22)
	label(234,38,"%02d:%02d" % [int(game.elapsed/60),int(game.elapsed)%60],19,GOLD)
	if linked: return
	button(345,10,196,40,"Trocar lado   ·   Tab",switch)
	button(552,10,180,40,"Norte automático" if game.auto_enemy else "Norte manual",func(): game.auto_enemy=not game.auto_enemy,game.auto_enemy,team==0)
	button(744,10,152,40,"Velocidade %d×" % speed,func(): speed=3-speed)
	button(910,10,155,40,"Menu",func(): game=null; field=-1)
	if game.winner>=0:
		buttons.clear()
		box(450,340,540,220,INK)
		label(450,425,"Vitória do "+["Sul","Norte"][game.winner],38,GOLD,540)
		button(550,475,340,52,"Voltar ao menu",func(): game=null; field=-1)
