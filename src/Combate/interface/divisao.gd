extends RefCounted

const T=preload("../modelo/troops.gd")
const Hud=preload("../../ui/hud.gd")
const PANEL_X=Hud.X+16
const LIST_TOP=110
const LIST_STEP=62
const ROWS=4
const Y=490
const STEP=59
const TRACK=Rect2(Hud.X+308,Y,12,STEP*ROWS)
const LEFT=Hud.X+70
const WIDTH=224
var group_id=-1
var totals=[]
var kinds=[]
var amounts=[]
var scroll=0
var held=-1
var edited=false

func reset():
	group_id=-1
	held=-1
	edited=false

func sync(g):
	var counts=T.empty_counts()
	for u in g.units:
		if u.hp>0: counts[u.kind]+=1
	if group_id==g.id and totals==counts and (g.at>=0 or not edited): return
	if group_id!=g.id:
		scroll=0
		edited=false
	if g.at<0: edited=false
	if edited:
		for k in counts.size(): amounts[k]=maxi(0,counts[k]-(totals[k]-amounts[k]))
	else: amounts=counts.duplicate()
	group_id=g.id
	held=-1
	totals=counts
	kinds.clear()
	for k in counts.size():
		if counts[k]: kinds.append(k)
	scroll=mini(scroll,maxi(0,kinds.size()-ROWS))

func has_subset(g) -> bool:
	sync(g)
	return amounts!=totals

func selected_units(g) -> Array:
	sync(g)
	var remaining=amounts.duplicate()
	var units=[]
	for u in g.units:
		if u.hp>0 and remaining[u.kind]>0:
			remaining[u.kind]-=1
			units.append(u)
	return units

func adjust(pos: Vector2):
	if held==-2:
		scroll=clampi(roundi((pos.y-Y)/STEP/ROWS*kinds.size()-ROWS*0.5),0,kinds.size()-ROWS)
	elif held>=0:
		edited=true
		amounts[held]=roundi(clampf((pos.x-LEFT)/WIDTH,0,1)*totals[held])

func handle(event,g) -> bool:
	if held==-1 and event is InputEventMouseMotion: return false
	sync(g)
	if held!=-1:
		if event is InputEventMouseMotion:
			adjust(event.position)
			return true
		if event is InputEventMouseButton and not event.pressed:
			held=-1
			return true
	if not event is InputEventMouseButton or not event.pressed: return false
	var pos=event.position
	if not Rect2(Hud.X+20,Y,310,STEP*ROWS).has_point(pos): return false
	if event.button_index in [MOUSE_BUTTON_WHEEL_DOWN,MOUSE_BUTTON_WHEEL_UP]:
		scroll=clampi(scroll+(1 if event.button_index==MOUSE_BUTTON_WHEEL_DOWN else -1),0,maxi(0,kinds.size()-ROWS))
	elif event.button_index==MOUSE_BUTTON_LEFT:
		var row=floori((pos.y-Y)/STEP)
		if TRACK.has_point(pos) and kinds.size()>ROWS: held=-2
		elif g.at>=0 and row+scroll<kinds.size() and pos.x>=LEFT-9 and pos.x<=LEFT+WIDTH+9 and pos.y-Y-row*STEP>=26:
			held=kinds[row+scroll]
		adjust(pos)
	return true

func draw_groups(view) -> void:
	var groups: Array = view.game.mine(view.team)
	groups.sort_custom(func(first,second): return first.slot<second.slot)
	view.label(PANEL_X+6,90,"BATALHÕES ALIADOS",18,view.GOLD)
	view.label(PANEL_X+256,90,"%d / %d" % [groups.size(),view.game.sides[view.team].limit()],16,view.DIM,62)
	if groups.is_empty():
		view.label(PANEL_X+6,134,"Nenhum batalhão ativo",16,view.DIM)
		return
	for i in groups.size():
		var group=groups[i]
		var info=view.badges.composition(group)
		if info.total==0: continue
		var rect=Rect2(PANEL_X,LIST_TOP+i*LIST_STEP,318,54)
		var active: bool = view.chosen==group
		var highlighted: bool = rect.has_point(view.get_local_mouse_position())
		view.box(rect.position.x,rect.position.y,rect.size.x,rect.size.y,view.Hud.BUTTON if active or highlighted else view.PANEL,7)
		if active: view.box(rect.position.x,rect.position.y+7,3,40,view.GOLD,2)
		view.soldier_icon(info.kinds[0],rect.position+Vector2(26,28),45)
		var title="Batalhão %d" % group.slot
		view.label(PANEL_X+52,rect.position.y+21,title,17,view.GOLD if active else view.TEXT)
		view.label(PANEL_X+227,rect.position.y+21,"%d tropas" % info.total,15,view.DIM,84)
		var location: String = view.game.site_name(group.dest if group.at<0 else group.at)
		if group.at<0: location="Em marcha → "+location
		view.label(PANEL_X+52,rect.position.y+42,location,14,view.DIM)
		view.buttons.append([rect,view.manage_battalion.bind(group),Callable()])

func draw(v,g):
	sync(g)
	var n=0
	var total=0
	for k in kinds:
		total+=totals[k]
		n+=amounts[k]
	v.box(PANEL_X,444,318,330,v.PANEL,8)
	v.label(PANEL_X+15,473,"BATALHÃO %d" % g.slot,17,v.GOLD)
	v.label(PANEL_X+158,473,"%d tropas"%total,15,v.DIM,110)
	v.box(PANEL_X+15,482,287,1,Color("806638"),0)
	for i in mini(ROWS,kinds.size()-scroll):
		var k=kinds[i+scroll]
		var y=Y+i*STEP
		v.soldier_icon(k,Vector2(Hud.X+42,y+25),53)
		v.label(LEFT,y+20,T.definition(k).title,14)
		v.label(Hud.X+233,y+20,"%d / %d"%[amounts[k],totals[k]],14,v.GOLD,70)
		var x=LEFT+float(amounts[k])/totals[k]*WIDTH
		v.box(LEFT,y+40,WIDTH,1,Color("9a7942"),0)
		v.box(LEFT,y+40,x-LEFT,2,v.GOLD,0)
		v.box(x-7,y+29,14,22,v.GOLD,2)
		v.box(x-6,y+30,12,20,Color("0d4254") if held==k else v.INK,2)
	v.draw_rect(TRACK,v.INK)
	var step=float(TRACK.size.y)/maxi(ROWS,kinds.size())
	v.box(TRACK.position.x+2,Y+scroll*step,8,ROWS*step,v.GOLD if kinds.size()>ROWS else v.DIM,3)
	var allowed=g.at>=0 and v.split_slot_available()
	var hint="Escolha as tropas e clique no destino"
	if v.observer: hint="Somente observação"
	elif g.at<0: hint="Aguarde a chegada para dividir"
	elif n==0: hint="Selecione pelo menos uma tropa"
	elif n<total and not allowed: hint="Sem vaga para outro batalhão"
	elif n<total: hint="%d vão ao destino · %d ficam" % [n,total-n]
	v.label(Hud.X+20,751,hint,14,v.DIM,308)
