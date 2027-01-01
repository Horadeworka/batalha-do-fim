extends RefCounted

const Troops = preload("res://src/Combate/modelo/troops.gd")
const SIZE = Vector2(78,38)
var summaries = {}
var hover = null
var anchor = Rect2()
var occupied = []

func begin():
	summaries.clear()
	occupied.clear()
	hover=null

# O mapa e a barra usam a mesma contagem de sobreviventes neste quadro.
func composition(group):
	if summaries.has(group.id): return summaries[group.id]
	var counts=Troops.empty_counts()
	var total=0
	for unit in group.units:
		if unit.hp<=0: continue
		counts[unit.kind]+=1
		total+=1
	var kinds=[]
	for k in counts.size():
		if counts[k]: kinds.append(k)
	kinds.sort_custom(func(a,b): return counts[a]>counts[b] if counts[a]!=counts[b] else a<b)
	var result={total=total,counts=counts,kinds=kinds}
	summaries[group.id]=result
	return result

func track(view,g,rect):
	if view.show_fields or view.game.winner>=0: return false
	if not rect.has_point(view.get_local_mouse_position()): return false
	hover=g
	anchor=rect
	return true

func portrait(view,info,p,color):
	view.soldier_icon(info.kinds[0],p+Vector2(20,19),50)
	view.label(p.x+38,p.y+25,info.total,18,color,36)

func marker(view,g,center):
	var info=composition(g)
	if not info.total: return
	var rect=Rect2((center-SIZE/2).round(),SIZE)
	occupied.append(rect.grow(2))
	var p=rect.position
	var hot=track(view,g,rect)
	var tint=view.TEAM[g.team]
	if view.chosen==g: view.box(p.x-3,p.y-3,84,44,view.GOLD,10)
	view.box(p.x,p.y,78,38,tint,8)
	view.box(p.x+2,p.y+2,74,34,view.Hud.BUTTON if hot else view.INK,6)
	portrait(view,info,p,tint)
	if g.team==view.team and view.origin<0 and not view.observer and not view.draft:
		view.buttons.append([rect,view.toggle.bind(g),view.rally.bind(g)])

func map_groups(view):
	# No Castelo, cada batalhão conserva seu próprio retrato.
	var positions={}
	for g in view.game.groups:
		if g.at<0: continue
		var key=Vector2i(g.at,g.team)
		var index=positions.get(key,0)
		positions[key]=index+1
		var offset=(105 if g.at<2 else 91)+index*86
		marker(view,g,g.pos+Vector2(-offset if g.team==0 else offset,-9))
	for g in view.game.groups:
		if g.at>=0: continue
		var center=g.pos
		# Se duas marchas coincidem, mantenha ambos os retratos acessíveis.
		for step in range(20):
			var dy=ceilf(step/2.0)*44*(1 if step%2 else -1)
			var candidate=g.pos+Vector2(0,dy)
			if candidate.y<83 or candidate.y>811: continue
			var rect=Rect2(candidate-SIZE/2,SIZE)
			if occupied.any(func(other): return other.intersects(rect)): continue
			center=candidate
			break
		if center!=g.pos: view.draw_line(g.pos,center,view.TEAM[g.team],1)
		marker(view,g,center)

func row(view,g):
	var info=composition(g)
	if not info.total: return
	var rect=Rect2(1116,608+(g.slot-1)*45,296,40)
	var p=rect.position
	var hot=track(view,g,rect)
	var active=view.chosen==g
	var bg=view.GOLD if active else view.Hud.BUTTON
	var fg=view.INK if active else view.TEXT
	view.box(p.x,p.y,296,40,bg.lightened(0.12) if hot else bg,6)
	portrait(view,info,p+Vector2(2,1),fg)
	view.draw_line(p+Vector2(83,8),p+Vector2(83,32),Color(fg,0.25))
	var destination=view.game.site_name(g.dest)
	view.label(p.x+96,p.y+26,("→  " if g.at<0 else "")+destination,16,fg)
	if view.origin<0: view.buttons.append([rect,view.toggle.bind(g),view.rally.bind(g)])

func tooltip(view):
	if not hover: return
	var info=composition(hover)
	var width=242
	var height=50+info.kinds.size()*32
	var x=anchor.end.x+12
	if x+width>view.Hud.X: x=anchor.position.x-width-12
	var y=clampf(anchor.get_center().y-height/2.0,70,886-height)
	var tint=view.TEAM[hover.team]
	view.box(x,y,width,height,Color("091522df"),9)
	view.box(x+12,y+38,width-24,1,Color(tint,0.6),0)
	view.label(x+15,y+26,"COMPOSIÇÃO",15,tint)
	view.label(x+181,y+26,info.total,17,tint,48)
	for i in info.kinds.size():
		var k=info.kinds[i]
		var cy=y+58+i*32
		view.soldier_icon(k,Vector2(x+27,cy),43)
		view.label(x+50,cy+5,view.T.definition(k).title,15,view.TEXT)
		view.label(x+181,cy+5,info.counts[k],16,view.TEXT,48)
