extends RefCounted

const T=preload("../modelo/troops.gd")
const ROWS=4
const Y=490
const STEP=59
const TRACK=Rect2(308,Y,12,STEP*ROWS)
const LEFT=70
const WIDTH=224
var group_id=-1
var totals=[]
var kinds=[]
var amounts=[]
var scroll=0
var held=-1
var edited=false
var folded=false

func reset():
	group_id=-1
	held=-1

func sync(g):
	var counts=T.empty_counts()
	for u in g.units:
		if u.hp>0: counts[u.kind]+=1
	if group_id==g.id and totals==counts: return
	if group_id!=g.id:
		folded=false
		scroll=0
		edited=false
	if edited:
		for k in counts.size(): amounts[k]=mini(counts[k],amounts[k])
	else: apply_half(counts)
	group_id=g.id
	held=-1
	totals=counts
	kinds.clear()
	for k in counts.size():
		if counts[k]: kinds.append(k)
	scroll=mini(scroll,maxi(0,kinds.size()-ROWS))

func apply_half(counts):
	amounts=T.empty_counts()
	var odd=false
	for k in counts.size():
		amounts[k]=counts[k]/2
		if counts[k]%2:
			if odd: amounts[k]+=1
			odd=not odd

func picked(g) -> Array:
	sync(g)
	var remaining=amounts.duplicate()
	var ids=[]
	for u in g.units:
		if u.hp>0 and remaining[u.kind]>0:
			remaining[u.kind]-=1
			ids.append(u.net_id)
	return ids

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
	if folded: return false
	if not Rect2(20,Y,310,STEP*ROWS).has_point(pos): return false
	if event.button_index in [MOUSE_BUTTON_WHEEL_DOWN,MOUSE_BUTTON_WHEEL_UP]:
		scroll=clampi(scroll+(1 if event.button_index==MOUSE_BUTTON_WHEEL_DOWN else -1),0,maxi(0,kinds.size()-ROWS))
	elif event.button_index==MOUSE_BUTTON_LEFT:
		var row=floori((pos.y-Y)/STEP)
		if TRACK.has_point(pos) and kinds.size()>ROWS: held=-2
		elif row+scroll<kinds.size() and pos.x>=LEFT-9 and pos.x<=LEFT+WIDTH+9 and pos.y-Y-row*STEP>=26:
			held=kinds[row+scroll]
		adjust(pos)
	return true

func draw(v,g):
	sync(g)
	var n=0
	var total=0
	for k in kinds:
		total+=totals[k]
		n+=amounts[k]
	if folded:
		v.button(16,776,210,46,"Batalhão %d   +"%g.slot,unfold)
		return
	v.buttons.append([Rect2(16,444,318,378),Callable(),Callable()])
	v.box(16,444,318,378,v.PANEL,8)
	v.button(292,450,34,28,"−",fold)
	v.label(31,473,"BATALHÃO %d" % g.slot,17,v.GOLD)
	v.label(174,473,"%d tropas"%total,15,v.DIM,110)
	v.box(31,482,287,1,Color("806638"),0)
	for i in mini(ROWS,kinds.size()-scroll):
		var k=kinds[i+scroll]
		var y=Y+i*STEP
		v.soldier_icon(k,Vector2(42,y+25),53)
		v.label(LEFT,y+20,T.definition(k).title,14)
		v.label(233,y+20,"%d / %d"%[amounts[k],totals[k]],14,v.GOLD,70)
		var x=LEFT+float(amounts[k])/totals[k]*WIDTH
		v.box(LEFT,y+40,WIDTH,1,Color("9a7942"),0)
		v.box(LEFT,y+40,x-LEFT,2,v.GOLD,0)
		v.box(x-7,y+29,14,22,v.GOLD,2)
		v.box(x-6,y+30,12,20,Color("0d4254") if held==k else v.INK,2)
	v.draw_rect(TRACK,v.INK)
	var step=float(TRACK.size.y)/maxi(ROWS,kinds.size())
	v.box(TRACK.position.x+2,Y+scroll*step,8,ROWS*step,v.GOLD if kinds.size()>ROWS else v.DIM,3)
	var allowed=g.at>=0 and v.game.mine(v.team).size()<v.game.sides[v.team].limit()
	var hint="Ctrl + direito na tropa ou no retrato"
	if g.at<0: hint="Aguarde a chegada para dividir"
	elif not allowed: hint="Sem vaga para outro batalhão"
	elif n==0 or n==total: hint="Deixe tropas nos dois batalhões"
	v.label(20,751,hint,14,v.DIM,308)
	v.button(30,764,290,42,"Dividir   ·   %d + %d"%[total-n,n],v.divide.bind(g),true,allowed and n>0 and n<total)

func fold():
	folded=true

func unfold():
	folded=false
