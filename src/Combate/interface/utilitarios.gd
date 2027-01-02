extends RefCounted

const Scrolls = preload("../modelo/pergaminhos.gd")
const Art = preload("../visual/pergaminhos.gd")
const Hud = preload("../../ui/hud.gd")
const ARENA_RECT = Rect2(0,60,Hud.X,807)
const LEFT = Hud.X+19
const WIDTH = 312
var selected := -1
var pending := false

func choose(view, kind: int) -> void:
	if view.observer or pending or view.game.scroll_stock[view.team][kind]<=0: return
	selected=-1 if selected==kind else kind
	view.drag=null
	view.queue_redraw()

func finish(accepted: bool) -> void:
	pending=false
	if accepted: selected=-1

func aiming(view, point: Vector2) -> bool:
	return selected>=0 and view.field>=0 and ARENA_RECT.has_point(point) and not view.mini_map.blocks(point)

func handle_click(view, event: InputEventMouseButton) -> bool:
	if selected<0 or event.button_index not in [MOUSE_BUTTON_LEFT,MOUSE_BUTTON_RIGHT]: return false
	if event.button_index==MOUSE_BUTTON_RIGHT:
		if event.pressed:
			selected=-1
			view.queue_redraw()
		return true
	if view.field<0 or not ARENA_RECT.has_point(event.position): return false
	if event.pressed and not pending and aiming(view,event.position):
		var site: Dictionary = view.game.sites[view.field]
		if site.locked<=0 and site.arena.motion.valid(event.position):
			view.launch_scroll(selected,event.position)
	return true

func draw_aim(view, point: Vector2) -> void:
	if pending or not aiming(view,point): return
	var site: Dictionary = view.game.sites[view.field]
	if site.locked<=0 and site.arena.motion.valid(point): Art.aim(view,point,selected,view.visual_time)

func draw(view) -> void:
	view.label(LEFT,83,"PERGAMINHOS",16,Hud.GOLD)
	var stock: Array = view.game.scroll_stock[view.team]
	var pointer: Vector2 = view.get_local_mouse_position()
	for kind in Scrolls.DEFINITIONS.size():
		var definition: Dictionary = Scrolls.DEFINITIONS[kind]
		var rect := Rect2(LEFT,98+kind*96,WIDTH,86)
		var p := rect.position
		var color: Color = Art.COLORS[kind]
		var active := kind==selected
		var enabled: bool = not view.observer and not pending and stock[kind]>0
		if active: view.box(p.x-2,p.y-2,WIDTH+4,90,color,9)
		view.box(p.x,p.y,WIDTH,86,Hud.BUTTON if active or (enabled and rect.has_point(pointer)) else Hud.PANEL,8)
		Art.icon(view,p+Vector2(33,43),kind,1.0 if stock[kind]>0 else 0.45)
		view.label(p.x+65,p.y+25,definition.title,18,color if stock[kind]>0 else Hud.DIM)
		view.label(p.x+65,p.y+48,definition.description,15,Hud.TEXT if stock[kind]>0 else Hud.DIM)
		var detail: String
		match kind:
			Scrolls.Kind.FREEZE: detail="%d s" % definition.duration
			Scrolls.Kind.BURN: detail="%d s  ·  até %d de dano/s" % [definition.duration,Scrolls.BURN_RATE]
			_: detail="Efeito imediato"
		view.label(p.x+65,p.y+69,detail,14,Hud.DIM)
		view.box(p.x+270,p.y+10,29,24,Hud.BG,5)
		view.label(p.x+270,p.y+28,stock[kind],16,color if stock[kind]>0 else Hud.DIM,29)
		if enabled: view.buttons.append([rect,choose.bind(view,kind)])
	var status := "Escolha um pergaminho"
	if view.observer: status="Disponível apenas ao Combatente"
	elif pending: status="Aguardando confirmação…"
	elif selected>=0:
		if view.field<0: status="Abra um campo para mirar"
		elif view.game.sites[view.field].locked>0: status="Campo em renovação"
		else: status="Esquerdo lança  ·  Direito cancela"
	elif not stock.any(func(count): return count>0): status="Pergaminhos esgotados"
	view.label(LEFT,411,status,17,Hud.GOLD)
	if not view.observer: view.label(LEFT,436,"A área afeta aliados e inimigos.",15,Hud.DIM)
