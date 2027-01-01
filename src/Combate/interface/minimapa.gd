extends RefCounted

const Kingdom=preload("reino.gd")
const AREA=Rect2(12,70,216,170)
const BAR=Rect2(12,70,216,26)
var folded=false

func point(p: Vector2) -> Vector2:
	return Vector2(12,84)+p*Vector2(0.198,0.188)

func site_at(game,pos: Vector2) -> int:
	var best=18.0
	var id=-1
	for i in game.POS.size():
		var d=point(game.POS[i]).distance_to(pos)
		if d<best:
			best=d
			id=i
	return id

func click(v,event) -> bool:
	if not event.pressed or event.button_index not in [MOUSE_BUTTON_LEFT,MOUSE_BUTTON_RIGHT]: return false
	if BAR.has_point(event.position):
		folded=not folded
		return true
	if folded or not AREA.has_point(event.position): return false
	var id=site_at(v.game,event.position)
	if id<0: return true
	if v.draft:
		v.send_to(id)
	elif v.observer or (not v.selection and not v.chosen):
		v.watch(id)
	elif not v.selection:
		v.send_to(id)
	elif id!=v.field:
		var ids=v.selection.map(func(u): return u.net_id)
		v.transfer(v.field,id,ids)
	return true

func draw(v):
	var rect=BAR if folded else AREA
	v.draw_rect(rect.grow(2),Kingdom.BRASS)
	var hot=-1
	if not folded:
		v.draw_texture_rect(Kingdom.VALLEY,AREA,false,Color("878f89"))
		for g in v.game.groups:
			if g.at>=0: continue
			var start=point(g.pos)
			var end=point(v.game.POS[g.dest])
			var tint=v.TEAM[g.team]
			v.draw_line(start,end,v.INK,4,true)
			v.draw_dashed_line(start,end,tint,2,5)
			v.draw_circle(start,5,v.INK)
			v.draw_circle(start,4,tint)
			var dir=(end-start).normalized()
			var tip=end-dir*14
			v.poly([tip,tip-dir*8+dir.orthogonal()*4,tip-dir*8-dir.orthogonal()*4],tint)
		hot=site_at(v.game,v.get_local_mouse_position())
		for i in v.game.POS.size():
			var p=point(v.game.POS[i])
			var color=v.TEAM[i] if i<2 else v.GOLD
			v.draw_circle(p,13,color if i==v.field or i==hot else Kingdom.BRASS)
			v.draw_circle(p,11,v.INK if i!=hot else v.Hud.BUTTON)
			if i<2:
				Kingdom.building(v,i,Rect2(p-Vector2(10,9),Vector2(20,18)))
				v.draw_arc(p,12,0,TAU,28,color,2,true)
			else:
				v.label(p.x-11,p.y+5,v.game.FIELD_KEYS[i-2],13,color,22)
			if i==v.field: v.draw_arc(p,15,0,TAU,32,Color.WHITE,1.5,true)
			for g in v.game.groups:
				if g.at==i:
					v.draw_circle(p+Vector2(-12 if g.team==0 else 12,7),4,v.TEAM[g.team])
	v.draw_rect(BAR,v.INK)
	var caption="Enviar tropas" if v.draft or v.selection or v.chosen else "Observar campo"
	if hot>=0: caption=v.game.site_name(hot)
	v.label(21,88,"REINO" if folded else caption,14,v.GOLD)
	v.label(201,89,"+" if folded else "−",17,v.TEXT)
