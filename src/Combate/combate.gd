extends "res://src/Combate/interface/tactics.gd"
const Fields = preload("res://src/Combate/interface/campos.gd")
const EstateReport = preload("../ui/relatorio_feudo.gd")
enum SidebarTab { RECRUIT, BATTALIONS, ESTATE, UTILITIES }
const TAB_LABELS = ["Recrutar","Batalhões","Feudo","Utilitários"]
const TAB_TOP = 10
const TAB_WIDTH = 79
const TAB_STEP = 83
var sidebar_tab := SidebarTab.RECRUIT
var allied_report: EstateReport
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
var chosen=null:
	set(value):
		var previous_id: int = chosen.id if chosen else -1
		var next_id: int = value.id if value else -1
		if previous_id!=next_id: division.reset()
		chosen=value
var origin=-1
var field=-1
var picker=preload("res://src/Combate/interface/batalhao.gd").new()
var utilities := preload("interface/utilitarios.gd").new()
var forming := false
var splitting := false
var draft=[]:
	set(value):
		draft=value
		picker.rebuild(value)
var bot=false
var speed=1
var linked := false
var observer := false
@onready var day_clock := DayView.new()
signal intent(action: Dictionary)
signal ui_clicked

func _ready() -> void:
	day_clock.combat_rules=true
	add_child(day_clock)
	day_clock.hide()
	allied_report=EstateReport.new()
	allied_report.visible=sidebar_tab==SidebarTab.ESTATE
	add_child(allied_report)

func set_sidebar_tab(tab: SidebarTab) -> void:
	picker.cancel_repeat()
	if tab!=SidebarTab.UTILITIES: utilities.selected=-1
	division.held=-1
	sidebar_tab=tab
	if allied_report: allied_report.visible=tab==SidebarTab.ESTATE
	queue_redraw()

func recruiting() -> bool:
	return sidebar_tab==SidebarTab.RECRUIT and not draft.is_empty()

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
	utilities.finish(true)
	day_clock.visible=game!=null
	if game: day_clock.update_time(game.elapsed)
	set_sidebar_tab(SidebarTab.RECRUIT)
	division.reset()
	forming=false
	splitting=false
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
	if game: day_clock.update_time(game.elapsed)
	if game and game.winner<0:
		picker.advance_repeat(self,dt)
		# Suaviza a queda entre os quadros enviados pelo anfitrião a cada 100 ms.
		visual_time=clampf(visual_time+dt*speed,game.elapsed,game.elapsed+0.1)
		var source=origin if origin>=0 else field
		if source>=0:
			selection=selection.filter(func(u): return u.hp>0 and u in game.sites[source].arena.units)
			if origin>=0 and selection.is_empty(): origin=-1
		if chosen and field>=0:
			if division.edited and chosen.at==field:
				selection=division.selected_units(chosen)
			else:
				selection=selection.filter(func(u): return u in chosen.units)
		if field>=0 and is_visible_in_tree():
			visuals.update(game.sites[field],dt*speed)
		elif visuals.arena: visuals.clear()
	else:
		picker.cancel_repeat()
		if visuals.arena and not game: visuals.clear()
	queue_redraw()

func switch():
	if linked: return
	utilities.finish(true)
	origin=-1
	team=1-team
	if team==1: game.auto_enemy=false
	chosen=null
	selection=[]
	drag=null
	draft=[]

func close():
	if recruiting(): draft=[]
	elif origin>=0: watch(origin)
	elif field>=0: watch(-1)
	else: chosen=null

func _notification(what):
	if what==NOTIFICATION_APPLICATION_FOCUS_OUT:
		show_fields=false
		division.held=-1
		picker.cancel_repeat()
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
		set_sidebar_tab(SidebarTab.BATTALIONS)
		return

func shortcut(event):
	if event.keycode==KEY_TAB:
		show_fields=event.pressed
		picker.cancel_repeat()
		drag=null
		return true
	if not event.pressed or event.echo: return false
	if event.keycode==KEY_SPACE and field>=0:
		show_fields=false
		watch(-1)
		return true
	if event.keycode==KEY_ESCAPE:
		if show_fields: show_fields=false
		elif utilities.selected>=0: utilities.selected=-1
		elif recruiting() or field<0: close()
		return true
	if recruiting() or event.alt_pressed or event.meta_pressed: return false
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
	if event is InputEventMouse: picker.track_pointer(event)
	if forming or splitting:
		if event is InputEventKey and event.keycode == KEY_TAB and not event.pressed:
			show_fields = false
		return
	if linked and (not visible or game.winner >= 0): return
	if event is InputEventKey and game and game.winner<0 and shortcut(event):
		get_viewport().set_input_as_handled()
		return
	if event is InputEventMouse and sidebar_tab==SidebarTab.BATTALIONS and chosen and not observer and not show_fields and game and game.winner<0 and division.handle(event,chosen):
		if division.edited and chosen.at==field and field>=0:
			selection=division.selected_units(chosen)
		get_viewport().set_input_as_handled()
		return
	if event is InputEventMouseButton:
		if game and game.winner<0 and (not show_fields or event.button_index==MOUSE_BUTTON_RIGHT) and utilities.handle_click(self,event):
			get_viewport().set_input_as_handled()
			return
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
		if event.pressed and game and game.winner<0 and not observer and sidebar_tab==SidebarTab.RECRUIT:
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
					toggle(item[3])
					return
				if action<item.size() and item[action].is_valid():
					ui_clicked.emit()
					item[action].call()
					buttons.clear()
				return
		var on_field: bool = Rect2(0,60,Hud.X,840).has_point(event.position)
		if field>=0 and game and game.winner<0 and (on_field or (not event.pressed and drag!=null)):
			var arena = game.sites[field].arena
			if event.button_index == MOUSE_BUTTON_RIGHT:
				if not event.pressed or observer: return
				if event.ctrl_pressed:
					var unit=under_cursor(arena,event.position)
					var group=group_for(unit)
					if group: toggle(group)
					return
				order_troops(arena,event.position)
			else:
				var was_selecting=drag!=null
				command(event,arena,team)
				if not event.pressed and event.button_index==MOUSE_BUTTON_LEFT and was_selecting:
					division.reset()
					chosen=group_for(selection.front()) if selection else null
					if chosen and not selection.all(func(u): return u in chosen.units): chosen=null

func group_for(unit):
	if not unit or observer: return null
	for g in game.mine(team):
		if g.at==field and unit in g.units: return g
	return null

func order_troops(arena, destination: Vector2) -> void:
	var split_group: int = 0
	var troops: Array = selection
	if chosen and division.has_subset(chosen):
		if not split_slot_available(): return
		troops=division.selected_units(chosen)
		split_group=chosen.id
	if troops.is_empty(): return
	var target=under_cursor(arena,destination) if game.sites[field].locked<=0 else null
	if target and target.team==team: target=null
	var point=target.location if target else destination
	if not arena.motion.valid(point): return
	var ids=troops.map(func(u): return u.net_id)
	var target_id: int = target.net_id if target else 0
	if linked:
		var action={op="order",site=field,ids=ids,point=point,target=target_id}
		if split_group!=0:
			action.op="split_order"
			action.group=split_group
			splitting=true
		intent.emit(action)
	elif not game.order(team,field,ids,point,target_id,split_group):
		return
	elif split_group!=0:
		splitting=true
		finish_split(true)
	visuals.feedback(point)

func launch_scroll(kind: int, point: Vector2) -> void:
	if observer or utilities.pending or field<0: return
	if linked:
		utilities.pending=true
		ui_clicked.emit()
		intent.emit({op="scroll",site=field,kind=kind,point=point})
	elif game.cast_scroll(team,field,kind,point):
		ui_clicked.emit()
		utilities.finish(true)

func finish_split(accepted: bool) -> void:
	if splitting and accepted:
		chosen=null
		selection=[]
	splitting=false

func split_slot_available() -> bool:
	return game.mine(team).size()<game.sides[team].limit()

func transfer(source,id,ids):
	if linked: intent.emit({op="dispatch",origin=source,site=id,ids=ids})
	elif not game.dispatch(team,source,id,ids):
		game.news="Sem vaga para dividir o batalhão. Junte dois batalhões primeiro."
		return
	if origin>=0: watch(-1)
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
	if recruiting():
		if not can_form(): return
		picker.cancel_repeat()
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
	elif chosen and division.has_subset(chosen):
		if chosen.at==id or not split_slot_available(): return
		var ids=division.selected_units(chosen).map(func(u): return u.net_id)
		if not ids.is_empty(): transfer(chosen.at,id,ids)
	elif field>=0 and selection:
		if id!=field: transfer(field,id,selection.map(func(u): return u.net_id))
	elif chosen:
		if linked: intent.emit({op="send",group=chosen.id,site=id})
		else: game.send(chosen,id)
		chosen=null

const Kingdom=preload("res://src/Combate/interface/reino.gd")

func world():
	var landscape := Rect2(0,0,1090,900)
	var light := DayView.terrain_tint(game.elapsed)
	draw_texture_rect(Kingdom.VALLEY,landscape,false,light)
	DayView.sky_wash(self,landscape,game.elapsed)
	for g in game.groups:
		if g.at>=0: continue
		draw_dashed_line(g.pos,Game.POS[g.dest],TEAM[g.team],2,7)
	for id in Game.POS.size():
		Kingdom.place(self,id,light)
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
	if recruiting(): hint="Clique direito no destino para formar e enviar. Escolha seu castelo para defender. Esc cancela."
	elif origin>=0: hint="Clique direito no destino para enviar %d unidades. Esc para cancelar." % selection.size()
	elif chosen and division.has_subset(chosen): hint="Clique direito em um campo para enviar as tropas selecionadas."
	elif chosen: hint="%d unidades  •  Esquerdo para observar    ·    Direito para enviar ao campo ou reunir com outro batalhão" % badges.composition(chosen).total
	label(25,886,hint,16,DIM)

func watch(id):
	if id>=0 and recruiting(): return
	if field>=0 and id!=field: utilities.selected=-1
	drag=null
	origin=-1
	chosen=null
	field=id
	selection=[]

func rally(g):
	if field>=0 or origin>=0 or observer or recruiting() or not chosen or chosen==g: return
	if division.has_subset(chosen): return
	if g not in game.groups or g.team!=team: return
	if linked: intent.emit({op="merge",group=chosen.id,target=g.id})
	elif not game.join_groups(team,chosen.id,g.id): return
	chosen=g

func toggle(g):
	if recruiting() or origin>=0 or g not in game.groups: return
	if observer:
		if g.at >= 0: watch(g.at)
		return
	if field>=0 and g.at==field:
		division.reset()
		chosen=g
		selection=g.units.duplicate()
	else:
		selection=[]
		chosen=null if chosen==g else g
	if chosen: set_sidebar_tab(SidebarTab.BATTALIONS)

func manage_battalion(group: Dictionary) -> void:
	if group not in game.groups or group.team!=team: return
	if group.at>=0 and (observer or (field>=0 and field!=group.at)):
		watch(group.at)
	origin=-1
	drag=null
	if chosen!=group:
		chosen=group
		selection=group.units.duplicate() if not observer and field>=0 and group.at==field else []

func change(k: int,n: int,index:=-1) -> bool:
	if observer: return false
	if not draft:
		if n!=1 or game.sides[team].stock[k]<=0 or formation_capacity()<=0: return false
		clear_draft()
		draft=minimum.duplicate()
	if n==1:
		if picker.selected.size()>=formation_capacity() or draft[k]>=game.sides[team].stock[k]: return false
		picker.selected.append(k)
	elif n==-1:
		if draft[k]<=0: return false
		if index<0: index=picker.selected.rfind(k)
		picker.selected.remove_at(index)
	else: return false
	draft[k]+=n
	minimum[k]=draft[k]
	profile=-1
	if picker.selected.is_empty(): draft=[]
	return true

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
	box(Hud.X,0,Hud.WIDTH,900,INK,0)
	for tab in TAB_LABELS.size():
		button(Hud.X+11+tab*TAB_STEP,TAB_TOP,TAB_WIDTH,38,TAB_LABELS[tab],set_sidebar_tab.bind(tab),sidebar_tab==tab)
	draw_line(Vector2(1109,59),Vector2(1431,59),Color("8e774e"))
	match sidebar_tab:
		SidebarTab.RECRUIT:
			var side=game.sides[team]
			label(1116,82,"RESERVA",16,GOLD)
			if not linked: label(1350,82,"+ %ds" % ceil(side.countdown),16,GOLD)
			picker.draw(self,side.stock,formation_available(game.mine(team).size()))
		SidebarTab.BATTALIONS:
			division.draw_groups(self)
			if chosen: division.draw(self,chosen)
			if not observer and field>=0 and not selection.is_empty():
				button(Hud.X+18,837,314,42,"Enviar seleção (%d) →" % selection.size(),choose_destination)
		SidebarTab.UTILITIES:
			utilities.draw(self)

func return_to_menu() -> void:
	game=null
	reset_ui()

func _draw():
	badges.begin()
	buttons.clear()
	if not game:
		menu()
		return
	if field<0: world()
	else:
		draw_rect(Rect2(0,0,1440,900),INK)
		tactics(game.sites[field].arena,team,game.elapsed,visual_time,utilities,not show_fields)
		mini_map.draw(self,DayView.terrain_tint(game.elapsed))
		if field<2:
			box(367,63,348,28,INK,5)
			label(374,82,"Muralha",15,GOLD)
			box(450,73,166,8,PANEL,3)
			box(450,73,166*game.health[field]/game.max_gate_health[field],8,TEAM[field],3)
			label(622,82,"%d PV"%ceili(game.health[field]),15,TEXT,86)
	sidebar()
	box(0,0,1090,60,INK,0)
	label(76,38,game.site_name(field) if field>=0 else "Batalha do Fim",22)
	label(273,38,"%02d:%02d" % [int(game.elapsed/60),int(game.elapsed)%60],19,GOLD)
	if field>=0 and game.winner<0:
		var map_x := 825 if observer else 580
		if not linked: map_x=921
		button(map_x,10,150,40,"Voltar ao mapa",watch.bind(-1),false,not forming and not splitting)
	badges.tooltip(self)
	if show_fields and game.winner<0:
		Fields.draw(self)
	else:
		var pointer := get_local_mouse_position()
		var site := mini_map.hovered_site(game,pointer) if field>=0 else Kingdom.hovered_site(pointer)
		Kingdom.draw_forecast(self,site,pointer)
	if linked: return
	button(345,10,150,40,"Trocar lado   ·   F6",switch)
	button(505,10,158,40,"Norte automático" if game.auto_enemy else "Norte manual",func(): game.auto_enemy=not game.auto_enemy,game.auto_enemy,team==0)
	button(673,10,140,40,"Velocidade %d×" % speed,func(): speed=3-speed)
	button(823,10,88,40,"Menu",return_to_menu)
	if game.winner>=0:
		buttons.clear()
		box(450,340,540,220,INK)
		label(450,425,"Vitória do "+["Sul","Norte"][game.winner],38,GOLD,540)
		button(550,475,340,52,"Voltar ao menu",return_to_menu)
