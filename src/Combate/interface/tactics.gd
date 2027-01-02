extends "res://src/Combate/interface/canvas.gd"
const DayView = preload("../../ui/relogio_dia.gd")
var visuals=preload("res://src/Combate/visual/combate_visual.gd").new()
var selection = []
var drag = null

func _exit_tree():
	# Fecha os pedidos ainda em voo se a cena sair antes do primeiro desenho.
	for key in visuals.pending:
		visuals.textures[key]=ResourceLoader.load_threaded_get(visuals.pending[key])
	visuals.pending.clear()

func cell_at(arena,pos):
	return arena.motion.sample(pos) if arena.motion.valid(pos) else null

func under_cursor(arena,pos):
	var nearest=null
	var best=arena.Motion.SCALE*0.5
	for u in arena.units:
		var d=u.pos.distance_to(pos)
		if d<best:
			nearest=u
			best=d
	return nearest

func command(event,arena,team):
	if event.button_index==MOUSE_BUTTON_LEFT:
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

func tactics(arena,team,day_time: float,effect_time: float,utilities,show_aim: bool):
	selection=selection.filter(func(u): return u in arena.units)
	var hover=cell_at(arena,get_local_mouse_position())
	visuals.draw(self,hover,day_time,effect_time)
	if show_aim: utilities.draw_aim(self,get_local_mouse_position())
	if drag!=null: draw_rect(Rect2(drag,get_local_mouse_position()-drag).abs(),GOLD,false,2)
	var info="Selecione suas unidades • Arraste para selecionar várias"
	if arena.gate_team>=0: info="Duas torres defensivas   /   As tropas atacam a muralha após vencer a guarnição."
	if hover!=null:
		var kind=arena.terrain[hover]
		info=T.CATALOG.terrains[kind].title
		var u=under_cursor(arena,get_local_mouse_position())
		if not u and selection: u=selection.front()
		if u:
			var cycle := DayView.Cycle.damage_bonus(day_time)
			var bonus: float = u.stats.day_damage_multiplier(cycle)-1.0
			info+="   /   %s   %d PV   /   Defesa +%d%%   /   Dano %+d%%" % [u.definition.title,ceil(u.hp),u.stats.defense_at(kind),roundi(bonus*100)]
	draw_rect(Rect2(0,867,1090,33),INK)
	label(34,892,info,16,GOLD)
	var actions := "Espaço · Mapa    •    Botão direito · Mover ou atacar"
	if utilities.selected>=0: actions="Esquerdo · Lançar    •    Direito · Cancelar mira"
	label(674,892,actions,16,DIM)
