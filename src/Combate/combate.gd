extends "res://src/Combate/interface/tactics.gd"
const Fields = preload("res://src/Combate/interface/campos.gd")
var show_fields=false
var badges=preload("res://src/Combate/interface/marcadores.gd").new()
const Formation = preload("res://src/Combate/modelo/formation.gd")
var division=preload("interface/divisao.gd").new()
var mini_map=preload("interface/minimapa.gd").new()
var previous=[[],[]]
var minimum=T.empty_counts()
var profile=-1
var game
var team=0
var chosen=null
var origin=-1
var field=-1
var picker=preload("res://src/Combate/interface/batalhao.gd").new()
var forming := false
var draft=[]:
	set(value):
		draft=value
		picker.rebuild(value)
var bot=false
var speed=1
var linked := false
var observer := false
signal intent(action: Dictionary)
signal ui_clicked

func attach(model, side: int, read_only: bool):
	texture_filter=CanvasItem.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS
	linked = true
	game = model
	team = side
	observer = read_only
	reset_ui()

var accumulator=0.0
var visual_time=0.0

func start():
	visuals.fields.clear()
	texture_filter=CanvasItem.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS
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
	division.reset()
	forming=false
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
		if chosen and field>=0:
			selection=selection.filter(func(u): return u in chosen.units)
		if field>=0 and is_visible_in_tree():
			visuals.update(game.sites[field],dt*speed)
		elif visuals.arena: visuals.clear()
	elif visuals.arena and not game: visuals.clear()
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
	if what==NOTIFICATION_APPLICATION_FOCUS_OUT:
		show_fields=false
		division.held=-1
		drag=null

func select_slot(slot,merge):
	if observer or origin>=0: return
	for g in game.mine(team):
		if g.slot!=slot: continue
		if merge and chosen:
			if g==chosen or g.at<0 or g.at!=chosen.at: return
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
	watch(Fields.destination(self,index))
	return true

func _input(event):
	if forming:
		if event is InputEventKey and event.keycode == KEY_TAB and not event.pressed:
			show_fields = false
		return
	if linked and (not visible or game.winner >= 0): return
	if event is InputEventKey and game and game.winner<0 and shortcut(event):
		get_viewport().set_input_as_handled()
		return
	if event is InputEventMouse and chosen and not observer and not show_fields and game and game.winner<0 and division.handle(event,chosen):
		get_viewport().set_input_as_handled()
		return
	if event is InputEventMouseButton:
		if show_fields and game and game.winner<0:
			if event.pressed and event.button_index==MOUSE_BUTTON_RIGHT:
				if Fields.click(self,event.position): ui_clicked.emit()
			get_viewport().set_input_as_handled()
			return
		if game and game.winner<0 and field>=0 and mini_map.click(self,event):
			ui_clicked.emit()
			drag=null
			get_viewport().set_input_as_handled()
			return
		if event.pressed and game and game.winner<0 and not observer:
			if picker.click(self,event.position,event.button_index):
				ui_clicked.emit()
				get_viewport().set_input_as_handled()
				return
		if event.pressed and event.button_index in [MOUSE_BUTTON_LEFT,MOUSE_BUTTON_RIGHT]:
			for i in range(buttons.size()-1,-1,-1):
				var item=buttons[i]
				if not item[0].has_point(event.position): continue
				# As ações de seleção e de marcha são independentes.
				var action=1 if event.button_index==MOUSE_BUTTON_LEFT else 2
				if action==2 and event.ctrl_pressed and item.size()>3:
					divide(item[3])
					return
				if action<item.size() and item[action].is_valid():
					ui_clicked.emit()
					item[action].call()
					buttons.clear()
				return
		if field>=0 and game and game.winner<0 and (event.position.x<1090 or not event.pressed):
			var arena = game.sites[field].arena
			if event.button_index == MOUSE_BUTTON_RIGHT:
				if not event.pressed or observer: return
				if event.ctrl_pressed:
					var unit=under_cursor(arena,event.position)
					var group=group_for(unit)
					if group: divide(group)
					return
				if not selection or game.sites[field].locked > 0: return
				var target=under_cursor(arena,event.position)
				if target and target.team==team: target=null
				var point=target.location if target else event.position
				if not arena.motion.valid(point): return
				visuals.feedback(point)
				if linked:
					var ids = selection.map(func(u): return u.net_id)
					intent.emit({op="order",site=field,ids=ids,point=point,target=target.net_id if target else 0})
				else:
					arena.order(selection,point,target)
			else:
				var was_selecting=drag!=null
				command(event,arena,team)
				if not event.pressed and event.button_index==MOUSE_BUTTON_LEFT and was_selecting:
					chosen=group_for(selection.front()) if selection else null
					if chosen and not selection.all(func(u): return u in chosen.units): chosen=null

func group_for(unit):
	if not unit or observer: return null
	for g in game.mine(team):
		if g.at==field and unit in g.units: return g
	return null

func divide(g):
	if observer or g not in game.groups or g.team!=team or g.at<0: return
	chosen=g
	selection=g.units.duplicate() if field==g.at else []
	var ids=division.picked(g)
	if ids.is_empty() or ids.size()>=g.units.size() or game.mine(team).size()>=game.sides[team].limit(): return
	if linked: intent.emit({op="split",site=g.at,group=g.id,ids=ids})
	else: game.split(team,g.id,g.at,ids)
	division.reset()
	if field==g.at: selection=g.units.duplicate()

func transfer(source,id,ids):
	if linked: intent.emit({op="dispatch",origin=source,site=id,ids=ids})
	elif not game.dispatch(team,source,id,ids):
		game.news="Sem vaga para dividir o batalhão. Junte dois batalhões primeiro."
		return
	if origin>=0: reset_ui()
	else:
		chosen=null
		selection=[]

func menu():
	draw_texture_rect(preload("res://art/sala.png"),Rect2(0,0,1440,900),false)
	const LEFT = 440
	const WIDTH = 560
	box(LEFT-37,186,WIDTH+74,528,GOLD,8)
	box(LEFT-36,187,WIDTH+72,526,Color("0c1924"),8)
	label(LEFT,239,"BATALHÕES     /     2 × 2",16,GOLD,WIDTH)
	label(LEFT,302,"Batalha do Fim",48,TEXT,WIDTH)
	label(LEFT,346,"Forme batalhões, dispute recursos e destrua o Castelo.",19,TEXT,WIDTH)
	label(LEFT,418,"CONTROLE DO NORTE",16,DIM,WIDTH)
	button(LEFT,438,274,50,"Manual  ·  F6",func(): bot=false,not bot)
	button(LEFT+286,438,274,50,"Automático",func(): bot=true,bot)
	button(LEFT,539,WIDTH,62,"Iniciar batalha    →",start,true)
	label(LEFT,658,"Economia simulada   ·   Reforços a cada %d segundos" % Game.Economy.Sim.INTERVAL,17,DIM,WIDTH)

func choose_destination():
	if observer or selection.is_empty(): return
	origin=field
	field=-1
	chosen=null
	drag=null

func send_to(id):
	if observer or forming or not game or game.winner>=0 or not game.valid_destination(id): return
	if draft:
		if not can_form(): return
		if linked:
			forming = true
			intent.emit({op="form", counts=draft.duplicate(), site=id})
		elif game.form(team, draft, id):
			confirm_formation(draft)
		return
	if origin>=0:
		if id==origin:
			watch(id)
			return
		var ids=selection.map(func(u): return u.net_id)
		transfer(origin,id,ids)
	elif chosen:
		if linked: intent.emit({op="send",group=chosen.id,site=id})
		else: game.send(chosen,id)
		chosen=null

const Kingdom=preload("res://src/Combate/interface/reino.gd")

func world():
	draw_texture_rect(Kingdom.VALLEY,Rect2(0,0,1090,900),false)
	for g in game.groups:
		if g.at>=0: continue
		draw_dashed_line(g.pos,Game.POS[g.dest],TEAM[g.team],2,7)
	for id in Game.POS.size():
		Kingdom.place(self,id)
	for c in game.carts:
		var p=c.pos
		box(p.x-17,p.y-12,34,22,Color("a77142"),3)
		for dx in [-10,10]: draw_circle(p+Vector2(dx,10),6,INK)
		label(p.x-17,p.y+5,"$" if c.cargo==Game.Place.MINE else "+",18,GOLD,34)
		draw_line(p-Vector2(17,13),p+Vector2(17,-13),TEAM[c.team],4)
	badges.map_groups(self)
	box(0,834,1090,66,INK,0)
	label(25,861,game.news,18,GOLD)
	var hint="1–5  Selecionar batalhão    ·    Tab  Campos    ·    Q W E R A S  Observar    ·    D  Castelo inimigo"
	if draft: hint="Clique direito no destino para formar e enviar. Escolha seu castelo para defender. Esc cancela."
	elif origin>=0: hint="Clique direito no destino para enviar %d unidades. Esc para cancelar." % selection.size()
	elif chosen: hint="%d unidades  •  Esquerdo para observar    ·    Direito para enviar ao campo ou reunir com outro batalhão" % badges.composition(chosen).total
	label(25,886,hint,16,DIM)

func watch(id):
	if draft: return
	drag=null
	origin=-1
	chosen=null
	field=id
	selection=[]

func rally(g):
	if field>=0 or origin>=0 or observer or draft or not chosen or chosen==g: return
	if g not in game.groups or g.team!=team: return
	if linked: intent.emit({op="merge",group=chosen.id,target=g.id})
	elif not game.join_groups(team,chosen.id,g.id): return
	chosen=g

func toggle(g):
	if draft or origin>=0 or g not in game.groups: return
	if observer:
		if g.at >= 0: watch(g.at)
		return
	if field>=0 and g.at==field:
		chosen=g
		selection=g.units.duplicate()
	else:
		selection=[]
		chosen=null if chosen==g else g

func change(k,n,index:=-1):
	if observer: return
	if not draft:
		if n!=1 or game.sides[team].stock[k]<=0 or formation_capacity()<=0: return
		clear_draft()
		draft=minimum.duplicate()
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
	if picker.selected.is_empty(): draft=[]

func clear_draft():
	origin = -1
	chosen = null
	selection.clear()
	drag = null
	profile=-1
	minimum.fill(0)
	draft=[]

func formation_capacity():
	return mini(Game.CAPACITY,Game.MAX_UNITS-game.strength(team))

func compose(index):
	if not draft: clear_draft()
	profile=index
	draft=Formation.fill(index,minimum,game.sides[team].stock,formation_capacity())
	if picker.selected.is_empty(): draft=[]

func repeat_group():
	clear_draft()
	var counts=Formation.repeat_last(previous[team],game.sides[team].stock)
	var space=formation_capacity()
	for k in counts.size():
		counts[k]=mini(counts[k],space)
		space-=counts[k]
	draft=counts
	if picker.selected.is_empty(): draft=[]

func formation_available(group_count: int) -> bool:
	return group_count < game.sides[team].limit() and formation_capacity() > 0

func can_form() -> bool:
	return not forming and not picker.selected.is_empty() and formation_available(game.mine(team).size())

func confirm_formation(counts: Array):
	previous[team] = counts.duplicate()
	forming=false
	clear_draft()

func sidebar():
	var side=game.sides[team]
	box(Hud.X,0,Hud.WIDTH,900,INK,0)
	label(1116,36,"COMBATE",21,TEAM[team])
	label(1346,36,["Sul","Norte"][team],17,DIM)
	draw_line(Vector2(1116,54),Vector2(1414,54),Color("8e774e"))
	label(1116,82,"RESERVA",16,GOLD)
	if not linked: label(1350,82,"+ %ds" % ceil(side.countdown),16,GOLD)
	picker.draw(self,side.stock,formation_available(game.mine(team).size()))
	if chosen and not observer: division.draw(self,chosen)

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
		mini_map.draw(self)
		if field<2:
			box(367,63,348,28,INK,5)
			label(374,82,"Muralha",15,GOLD)
			box(450,73,166,8,PANEL,3)
			box(450,73,166*game.health[field]/Game.CASTLE_HP,8,TEAM[field],3)
			label(622,82,"%d PV"%ceili(game.health[field]),15,TEXT,86)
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
