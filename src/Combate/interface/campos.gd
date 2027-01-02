extends RefCounted

const X = 418
const Y = 152
const WIDTH = 504
const STEP = 62

static func destination(view,index):
	return index+2 if index<6 else (1-view.team if index==6 else view.team)

static func row(index):
	return Rect2(X+14,Y+66+STEP*index,WIDTH-28,58)

static func gate(index):
	var rect=row(index)
	return Rect2(rect.end.x-53,rect.position.y+7,45,44)

static func available(view,id):
	if view.observer: return false
	if view.recruiting(): return view.can_form()
	if view.chosen: return view.chosen.dest!=id
	var source=view.origin if view.origin>=0 else view.field
	return source>=0 and source!=id and not view.selection.is_empty()

static func click(view,pos) -> bool:
	for i in 8:
		if not gate(i).has_point(pos): continue
		var id=destination(view,i)
		if available(view,id):
			if not view.recruiting() and view.field>=0 and view.selection and not view.division.edited: view.choose_destination()
			view.send_to(id)
			return true
		return false
	return false

static func draw_gate(view,rect,enabled):
	var c=view.GOLD if enabled else Color("53687a")
	var bg=view.Hud.BUTTON if enabled else view.INK
	if enabled and rect.has_point(view.get_local_mouse_position()):
		bg=view.GOLD
		c=view.INK
	view.box(rect.position.x,rect.position.y,rect.size.x,rect.size.y,bg,6)
	var p=rect.get_center()
	view.draw_rect(Rect2(p-Vector2(12,12),Vector2(15,24)),c,false,2)
	view.draw_line(p-Vector2(4,0),p+Vector2(13,0),c,3)
	view.poly([p+Vector2(7,-6),p+Vector2(14,0),p+Vector2(7,6)],c)

static func draw(view):
	view.draw_rect(Rect2(0,60,1090,840),Color("07111983"))
	view.box(X-2,Y-2,WIDTH+4,608,Color("90774b"),12)
	view.box(X,Y,WIDTH,604,view.INK,11)
	view.label(X+21,Y+37,"CAMPOS",21,view.GOLD)
	var caption="Selecione um batalhão  ·  1–5"
	if view.observer: caption="Somente observação"
	elif view.recruiting(): caption="Formação em andamento"
	elif view.chosen: caption="Batalhão  ·  %d unidades" % view.badges.composition(view.chosen).total
	elif view.selection: caption="Seleção  ·  %d unidades" % view.selection.size()
	view.label(X+202,Y+36,caption,16,view.TEXT)
	var game=view.game
	var pointer: Vector2 = view.get_local_mouse_position()
	var hovered := -1
	for i in 8:
		var id=destination(view,i)
		var site=game.sites[id]
		var rect=row(i)
		if rect.has_point(pointer): hovered=id
		var p=rect.position
		var locked=site.locked>0
		var c=view.DIM if locked else view.TEXT
		view.box(p.x,p.y,rect.size.x,rect.size.y,view.PANEL,6)
		var key=game.FIELD_KEYS[i] if i<7 else "–"
		view.box(p.x+10,p.y+14,30,30,view.INK,5)
		view.label(p.x+10,p.y+35,key,16,view.GOLD,30)
		var title=game.places[site.kind].title
		var detail=game.places[site.kind].bonus
		var state="Ativo"
		var tint=Color("95d9ad")
		if id<2:
			tint=view.TEAM[id]
			view.Kingdom.building(view,id,Rect2(p+Vector2(50,6),Vector2(49,46)))
			detail="Aliado" if id==view.team else "Inimigo"
			state="%d PV" % ceili(game.health[id])
		else:
			view.Kingdom.building(view,site.kind,Rect2(p+Vector2(50,5),Vector2(50,48)),Color("ffffff66") if locked else Color.WHITE)
			if locked:
				detail="Renovação · movimento livre"
				state="%d s" % ceili(site.locked)
				tint=view.GOLD
				view.box(p.x+300,p.y+45,100*site.locked/game.RESET_SECONDS,3,tint,1)
			elif site.contested:
				state="Em disputa"
				tint=view.GOLD
			elif site.progress>0:
				state="Captura · %d s" % ceili(game.CAPTURE_SECONDS-site.progress)
				tint=view.TEAM[site.claim]
		view.label(p.x+106,p.y+24,title,17,c)
		view.label(p.x+106,p.y+45,detail,14,view.DIM)
		view.label(p.x+285,p.y+35,state,15,tint,130)
		draw_gate(view,gate(i),available(view,id))
	view.label(X,Y+586,"Clique direito na porta para enviar  ·  Solte Tab para fechar",15,view.DIM,WIDTH)
	view.Kingdom.draw_forecast(view,hovered,pointer)
