extends "tactics.gd"
const Fields = preload("ui/campos.gd")
var show_fields=false
var badges=preload("ui/marcadores.gd").new()
const Formation = preload("formation.gd")
const ROW_START = 96
const ROW_HEIGHT = 41
var previous=[[],[]]
var minimum=T.empty_counts()
var profile=-1
var game
var team=0
var chosen=null
var origin=-1
var ctrl_click=false
var field=-1
var picker=preload("ui/batalhao.gd").new()
var draft=[]:
	set(value):
		draft=value
		picker.rebuild(value)
var bot=false
var speed=1
var linked := false
var observer := false
signal intent(action: Dictionary)

func attach(model, side: int, read_only: bool):
	linked = true
	game = model
	team = side
	observer = read_only
	reset_ui()

var accumulator=0.0
var visual_time=0.0

func start():
	show_fields=false
	previous=[[],[]]
	game=Game.new()
	accumulator=0.0
	visual_time=0.0
	game.auto_enemy=bot
	team=0
	speed=1
	reset_ui()

func reset_ui():
	origin=-1
	chosen=null
	field=-1
	selection=[]
	drag=null
	draft=[]

func _process(dt):
	if game and not linked:
		accumulator+=min(dt,0.25)*speed
		while accumulator>=0.05:
			game.tick(0.05)
			accumulator-=0.05
		if chosen and chosen not in game.groups: chosen=null
	if game and game.winner<0:
		# Suaviza a queda entre os quadros enviados pelo anfitrião a cada 100 ms.
		visual_time=clampf(visual_time+dt*speed,game.elapsed,game.elapsed+0.1)
		var source=origin if origin>=0 else field
		if source>=0:
			selection=selection.filter(func(u): return u.hp>0 and u in game.sites[source].arena.units)
			if origin>=0 and selection.is_empty(): origin=-1
		for site in game.sites:
			site.arena.animate(dt*speed*Game.COMBAT_RATE)
	queue_redraw()

func switch():
	if linked: return
	origin=-1
	team=1-team
	if team==1: game.auto_enemy=false
	chosen=null
	selection=[]
	drag=null
	draft=[]

func close():
	if draft: draft=[]
	elif origin>=0: watch(origin)
	elif field>=0: reset_ui()
	else: chosen=null

func _notification(what):
	if what==NOTIFICATION_APPLICATION_FOCUS_OUT: show_fields=false

func select_slot(slot,merge):
	if observer or origin>=0: return
	for g in game.mine(team):
		if g.slot!=slot: continue
		if merge and chosen:
			if g==chosen: return
			if linked: intent.emit({op="merge",group=g.id,target=chosen.id})
			else: game.join_groups(team,g.id,chosen.id)
			return
		field=-1
		drag=null
		selection=[]
		chosen=g
		return

func shortcut(event):
	if event.keycode==KEY_TAB:
		show_fields=event.pressed
		drag=null
		return true
	if not event.pressed or event.echo: return false
	if event.keycode==KEY_ESCAPE:
		if show_fields: show_fields=false
		else: close()
		return true
	if draft or event.alt_pressed or event.meta_pressed: return false
	if event.keycode==KEY_F6 and not linked:
		switch()
		return true
	if event.keycode>=KEY_1 and event.keycode<=KEY_5:
		select_slot(event.keycode-KEY_0,event.ctrl_pressed)
		return true
	if event.ctrl_pressed: return false
	var index=Game.FIELD_KEYS.find(OS.get_keycode_string(event.keycode))
	if index<0: return false
	drag=null
	visit(Fields.destination(self,index))
	return true

func _input(event):
	if linked and (not visible or game.winner >= 0): return
	if event is InputEventKey and game and game.winner<0 and shortcut(event):
		get_viewport().set_input_as_handled()
		return
	if event is InputEventMouseButton:
		if show_fields and game and game.winner<0:
			if event.pressed and event.button_index==MOUSE_BUTTON_LEFT:
				Fields.click(self,event.position)
			get_viewport().set_input_as_handled()
			return
		if event.pressed and draft and game and game.winner<0 and not observer:
			if picker.click(self,event.position,event.button_index):
				get_viewport().set_input_as_handled()
				return
		if event.pressed and event.button_index==MOUSE_BUTTON_LEFT:
			for i in range(buttons.size()-1,-1,-1):
				if buttons[i][0].has_point(event.position):
					ctrl_click=event.ctrl_pressed
					buttons[i][1].call()
					ctrl_click=false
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
	button(LEFT,438,274,50,"Manual  ·  F6",func(): bot=false,not bot)
	button(LEFT+286,438,274,50,"Automático",func(): bot=true,bot)
	button(LEFT,539,WIDTH,62,"Iniciar batalha    →",start,true)
	label(LEFT,658,"Economia simulada   ·   Reforços a cada 4 segundos",17,DIM,WIDTH)

func choose_destination():
	if observer or selection.is_empty(): return
	origin=field
	field=-1
	chosen=null
	drag=null

func visit(id):
	if origin>=0 and not observer:
		if id==origin:
			watch(id)
			return
		if game.sites[id].locked>0: return
		var ids=selection.map(func(u): return u.net_id)
		if linked: intent.emit({op="dispatch",origin=origin,site=id,ids=ids})
		elif not game.dispatch(team,origin,id,ids):
			game.news="Sem vaga para dividir o batalhão. Junte dois batalhões primeiro."
			return
		reset_ui()
	elif chosen and not observer:
		if game.sites[id].locked>0: return
		if linked: intent.emit({op="send",group=chosen.id,site=id})
		else: game.send(chosen,id)
		chosen=null
	else:
		field=id
		selection=[]

func world():
	ground()
	for g in game.groups:
		if g.at>=0: continue
		draw_dashed_line(g.pos,Game.POS[g.dest],TEAM[g.team],2,7)
	for id in Game.POS.size():
		var site=game.sites[id]
		var p=Game.POS[id]
		var c=TEAM[id] if id<2 else (DIM if site.locked>0 else GOLD)
		if id<2: tower(p,c,true)
		else: field_marker(p,site,visual_time)
		var x=p.x-96
		var y=p.y+28
		box(x,y,192,56,INK)
		label(x,y+21,game.site_name(id) if site.locked<=0 else "Campo %s · inativo" % Game.FIELD_KEYS[id-2],18,c,192)
		var desc="%d / 1000 PV" % ceil(game.health[id]) if id<2 else Game.BONUS[site.kind]
		if site.locked>0: desc="Novo evento em %ds" % ceili(site.locked)
		if site.progress>0: desc="Captura • %d s" % ceil(Game.CAPTURE_SECONDS-site.progress)
		label(x,y+43,desc,15,TEXT,192)
		if site.progress>0: box(x,y+52,192*site.progress/Game.CAPTURE_SECONDS,4,TEAM[site.claim],1)
		if (chosen or origin>=0) and site.locked<=0: draw_rect(Rect2(x,y,192,56),GOLD,false,2)
		buttons.append([Rect2(x,y-85,192,141),visit.bind(id)])
		var counts=[0,0]
		for g in game.groups:
			if g.dest==id: counts[g.team]+=1
		if counts[0] and counts[1]:
			var eye=p-Vector2(0,52)
			draw_circle(eye,22,INK)
			diamond(eye,18,11,TEXT)
			draw_circle(eye,7,GOLD if site.contested else DIM)
			draw_circle(eye,4,INK)
			buttons.append([Rect2(eye-Vector2.ONE*22,Vector2.ONE*44),watch.bind(id)])
	for c in game.carts:
		var p=c.pos
		box(p.x-17,p.y-12,34,22,Color("a77142"),3)
		for dx in [-10,10]: draw_circle(p+Vector2(dx,10),6,INK)
		label(p.x-17,p.y+5,"$" if c.cargo==2 else "+",18,GOLD,34)
		draw_line(p-Vector2(17,13),p+Vector2(17,-13),TEAM[c.team],4)
	badges.map_groups(self)
	box(0,834,1090,66,INK,0)
	label(25,861,game.news,18,GOLD)
	var hint="1–5  Selecionar batalhão    ·    Tab  Campos    ·    Q W E R A S  Observar    ·    D  Nexus inimigo"
	if origin>=0: hint="Escolha o destino de %d unidades. Esc para cancelar." % selection.size()
	elif chosen: hint="%d unidades  •  Ctrl + 1–5  Reunir    ·    Tab  Campos    ·    Q W E R A S D  Enviar." % badges.composition(chosen).total
	label(25,886,hint,16,DIM)

func watch(id):
	drag=null
	origin=-1
	chosen=null
	field=id
	selection=[]

func toggle(g):
	if origin>=0 or g not in game.groups: return
	if field<0 and ctrl_click and chosen and chosen!=g and not observer:
		if linked: intent.emit({op="merge",group=chosen.id,target=g.id})
		elif not game.join_groups(team,chosen.id,g.id): return
		chosen=g
		return
	if observer:
		if g.at >= 0: watch(g.at)
		return
	if field>=0 and g.at==field:
		selection=g.units.duplicate()
	else:
		field=-1
		chosen=null if chosen==g else g

func change(k,n,index:=-1):
	if not draft or observer: return
	if n==1:
		if picker.selected.size()>=formation_capacity() or draft[k]>=game.sides[team].stock[k]: return
		picker.selected.append(k)
	elif n==-1:
		if draft[k]<=0: return
		if index<0: index=picker.selected.rfind(k)
		picker.selected.remove_at(index)
	else: return
	draft[k]+=n
	minimum[k]=draft[k]
	profile=-1

func clear_draft():
	profile=-1
	minimum.fill(0)
	draft=minimum.duplicate()

func formation_capacity():
	return mini(Game.CAPACITY,Game.MAX_UNITS-game.strength(team))

func compose(index):
	profile=index
	draft=Formation.fill(index,minimum,game.sides[team].stock,formation_capacity())

func repeat_group():
	clear_draft()
	var counts=Formation.repeat_last(previous[team],game.sides[team].stock)
	var space=formation_capacity()
	for k in counts.size():
		counts[k]=mini(counts[k],space)
		space-=counts[k]
	draft=counts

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
	groups.sort_custom(func(a,b): return a.slot<b.slot)
	box(Hud.X,0,Hud.WIDTH,900,INK,0)
	label(1116,36,"COMBATE",21,TEAM[team])
	label(1346,36,["Sul","Norte"][team],17,DIM)
	draw_line(Vector2(1116,54),Vector2(1414,54),Color("8e774e"))
	label(1116,82,"RESERVA",16,GOLD)
	if not linked:
		label(1350,82,"+ %ds" % ceil(side.countdown),16,GOLD)
		box(1116,88,298*(1-side.countdown/4),3,GOLD,1)
	var available=groups.size()<side.limit() and game.strength(team)<Game.MAX_UNITS
	if draft:
		picker.draw(self,side.stock,available)
		return
	for k in T.COUNT:
		var y=ROW_START+k*ROW_HEIGHT
		soldier_icon(k,Vector2(1125,y+16),46)
		label(1147,y+21,troop_names[k],12 if troop_names[k].length()>15 else 14)
		label(1264,y+21,"×%d" % side.stock[k],14,DIM)
	if observer: label(1116,545,"Somente observação",17,GOLD)
	elif origin>=0: label(1116,545,"Selecione o destino no mapa",17,GOLD)
	elif field>=0 and selection:
		button(1116,525,296,45,"Enviar seleção (%d) →" % selection.size(),choose_destination,true)
	else: button(1116,525,296,45,"+   Novo batalhão" if available else "Limite atingido",clear_draft,true,available)
	label(1116,599,"BATALHÕES    %d / %d" % [groups.size(),side.limit()],16)
	if side.extra>0: label(1350,599,"%ds" % ceil(side.extra),16,GOLD)
	for g in groups: badges.row(self,g)
	if chosen: button(1116,837,296,42,"Defender Nexus",visit.bind(team))
	elif origin>=0: button(1116,837,296,42,"Cancelar envio   ·   Esc",close,true)
	elif field>=0: button(1116,837,296,42,"Voltar ao mapa   ·   Esc",close,true)

func _draw():
	badges.begin()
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
	label(24,38,game.site_name(field) if field>=0 else "Batalha do Fim",22)
	label(234,38,"%02d:%02d" % [int(game.elapsed/60),int(game.elapsed)%60],19,GOLD)
	badges.tooltip(self)
	if show_fields and game.winner<0: Fields.draw(self)
	if linked: return
	button(345,10,196,40,"Trocar lado   ·   F6",switch)
	button(552,10,180,40,"Norte automático" if game.auto_enemy else "Norte manual",func(): game.auto_enemy=not game.auto_enemy,game.auto_enemy,team==0)
	button(744,10,152,40,"Velocidade %d×" % speed,func(): speed=3-speed)
	button(910,10,155,40,"Menu",func(): game=null; field=-1)
	if game.winner>=0:
		buttons.clear()
		box(450,340,540,220,INK)
		label(450,425,"Vitória do "+["Sul","Norte"][game.winner],38,GOLD,540)
		button(550,475,340,52,"Voltar ao menu",func(): game=null; field=-1)
