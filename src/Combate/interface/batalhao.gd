extends RefCounted

const Hud = preload("res://src/ui/hud.gd")
const LEFT = Hud.X+18
const WIDTH = 314
const HOLD_DELAY := 0.32
const FIRST_REPEAT_INTERVAL := 0.16
const FASTEST_REPEAT_INTERVAL := 0.045
const REPEAT_ACCELERATION := 0.82
var selected: Array[int] = []
var gray := {}
var _held_kind := -1
var _repeat_in := 0.0
var _repeat_interval := 0.0

# Perfis e repetição entregam totais por classe. Cliques manuais preservam a ordem.
func rebuild(counts: Array):
	cancel_repeat()
	selected.clear()
	for kind in counts.size():
		for i in counts[kind]: selected.append(kind)

func reserve_cell(i: int) -> Rect2:
	return Rect2(LEFT+i%5*64,101+i/5*82,58,76)

func member_cell(i: int) -> Rect2:
	return Rect2(LEFT+i%6*53,341+i/6*52,49,48)

func click(view, pos: Vector2, mouse: int) -> bool:
	if mouse not in [MOUSE_BUTTON_LEFT,MOUSE_BUTTON_RIGHT]: return false
	for k in view.T.COUNT:
		if reserve_cell(k).has_point(pos):
			if mouse==MOUSE_BUTTON_LEFT:
				if view.change(k,1):
					_held_kind=k
					_repeat_in=HOLD_DELAY
					_repeat_interval=FIRST_REPEAT_INTERVAL
			else:
				view.change(k,-1)
			return true
	for i in selected.size():
		if member_cell(i).has_point(pos):
			view.change(selected[i],-1,i)
			return true
	return false

func track_pointer(event: InputEventMouse) -> void:
	if _held_kind<0: return
	if event is InputEventMouseButton or not reserve_cell(_held_kind).has_point(event.position):
		cancel_repeat()

func advance_repeat(view, delta: float) -> void:
	if _held_kind<0: return
	_repeat_in-=delta
	while _repeat_in<=0.0:
		if not view.change(_held_kind,1):
			cancel_repeat()
			return
		_repeat_in+=_repeat_interval
		_repeat_interval=maxf(FASTEST_REPEAT_INTERVAL,_repeat_interval*REPEAT_ACCELERATION)

func cancel_repeat() -> void:
	_held_kind=-1

func grayscale(texture: Texture2D) -> Texture2D:
	if not gray.has(texture):
		var image=texture.get_image()
		if image.is_compressed(): image.decompress()
		image.convert(Image.FORMAT_LA8)
		gray[texture]=ImageTexture.create_from_image(image)
	return gray[texture]

func draw(view, stock: Array, available: bool):
	var pointer=view.get_local_mouse_position()
	var total=selected.size()
	var capacity=view.formation_capacity()
	var hint="Segure para adicionar   ·   Direito remove"
	for k in view.T.COUNT:
		var cell=reserve_cell(k)
		var left=maxi(stock[k]-(view.draft[k] if view.draft else 0),0)
		var hover=cell.has_point(pointer)
		var icon=view.T.definition(k).sprite
		if hover: hint=view.T.definition(k).title+"   ·   "+str(left)+" na reserva"
		view.box(cell.position.x,cell.position.y,58,76,Hud.BUTTON if hover else Hud.PANEL,5)
		var center=cell.get_center()+Vector2(0,6)
		var sprite=Rect2(center-Vector2(35,35),Vector2(70,70))
		if left>0:
			view.draw_texture_rect(icon,sprite,false)
		else:
			view.draw_texture_rect(grayscale(icon),sprite,false,Color(1,1,1,0.58))
		var badge=cell.position+Vector2(2,2)
		var width=maxi(22,str(left).length()*10+6)
		view.box(badge.x,badge.y,width,19,Hud.BG,4)
		view.label(badge.x,badge.y+15,left,15,Hud.GOLD if left else Hud.DIM,width)
	view.label(LEFT,324,"BATALHÃO",16,Hud.GOLD)
	view.label(LEFT+234,324,"%d / %d" % [total,capacity],17,Hud.TEXT,80)
	if total==0:
		view.label(LEFT,388,"Escolha tropas na reserva",17,Hud.DIM,WIDTH)
	for i in total:
		var cell=member_cell(i)
		var hover=cell.has_point(pointer)
		if hover: hint="Remover   ·   "+view.T.definition(selected[i]).title
		view.box(cell.position.x,cell.position.y,49,48,Color("754138") if hover else Hud.PANEL,4)
		view.soldier_icon(selected[i],cell.get_center(),55)
	view.label(LEFT,285,hint,15,Hud.DIM,WIDTH)
	view.draw_line(Vector2(LEFT,666),Vector2(LEFT+WIDTH,666),Hud.BUTTON)
	if view.observer:
		view.label(LEFT,819,"Somente observação",16,Hud.GOLD,WIDTH)
		view.button(LEFT,837,WIDTH,42,"Voltar ao mapa   ·   Esc",view.close,false,view.field>=0)
		return
	view.label(LEFT,691,"PREENCHIMENTO RÁPIDO",16,Hud.GOLD)
	for i in view.Formation.Catalog.formations.size():
		view.button(LEFT+i*106,703,102,37,view.Formation.Catalog.formations[i].title,view.compose.bind(i),view.draft.size()>0 and view.profile==i)
	view.button(LEFT,748,208,37,"Repetir último",view.repeat_group,false,not view.previous[view.team].is_empty())
	view.button(LEFT+212,748,102,37,"Limpar",view.clear_draft,false,total>0)
	var status = "Clique direito no destino" if total else "Escolha suas tropas"
	if not available: status = "Limite atingido"
	if view.origin>=0 or view.chosen: status="Clique direito no destino"
	if view.field>=0 and (view.selection or (total and available)): status="Botão direito no minimapa para enviar"
	if view.forming: status = "Aguardando confirmação…"
	view.label(LEFT,819,status,16,Hud.GOLD,WIDTH)
	if total:
		view.button(LEFT,837,WIDTH,42,"Cancelar   ·   Esc",view.close,false,not view.forming)
	elif view.field>=0 and view.selection:
		view.button(LEFT,837,WIDTH,42,"Enviar seleção (%d) →"%view.selection.size(),view.choose_destination)
	elif view.field>=0:
		view.button(LEFT,837,WIDTH,42,"Voltar ao mapa   ·   Esc",view.close)
	else:
		view.button(LEFT,837,WIDTH,42,"Cancelar   ·   Esc",view.close,false,not view.forming and (total>0 or view.origin>=0 or view.chosen!=null))
