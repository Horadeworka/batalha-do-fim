extends RefCounted

const VALLEY=preload("res://art/reino/vale_pintado.png")
const FORTS=preload("res://art/reino/fortificacoes.png")
const SITES=preload("res://art/reino/locais.png")
const WALLS=[Rect2(54,25,202,1200),Rect2(998,25,202,1200)]
const CASTLES=[Rect2(310,0,640,600),Rect2(310,616,640,612)]

static func building(canvas,kind:int,area:Rect2,color:=Color.WHITE):
	var source: Rect2
	if kind<2:
		source=CASTLES[kind]
	else:
		var index=kind-2
		source=Rect2(index%3*512,index/3*512,512,512)
	canvas.draw_texture_rect_region(FORTS if kind<2 else SITES,area,source,color)

const BRASS=Color("ba9356")
const DARK=Color("101b20f5")
const EDGE=Color("352614")

static func place(v,id):
	var game=v.game
	var site=game.sites[id]
	var p=game.POS[id]
	var castle=id<2
	var locked=site.locked>0
	var tint=v.TEAM[id] if castle else (v.DIM if locked else v.GOLD)
	var rect=Rect2(p-Vector2(96,76),Vector2(192,160))
	var hot=rect.has_point(v.get_local_mouse_position()) and not v.show_fields
	var sending=v.chosen!=null or v.origin>=0 or not v.draft.is_empty()
	var age=v.visual_time-site.spawned if site.spawned>=0 else 1.0
	var lift=clampf(1-age/0.45,0,1)
	var size=Vector2(122,103) if castle else Vector2(128,116)
	var center=p-Vector2(0,size.y/2-26+lift*lift*46)
	var color=Color("969998") if locked else (Color(1.18,1.18,1.12) if hot else Color.WHITE)
	building(v,site.kind,Rect2(center-size*0.5,size),color)
	var key="D" if castle else game.FIELD_KEYS[id-2]
	var x=p.x-96
	var y=p.y+26
	var rim=v.GOLD if hot or sending else (tint if castle else BRASS)
	v.box(x-2,y,196,58,EDGE,9)
	v.box(x-1,y-1,194,57,rim,8)
	v.box(x,y,192,55,Color("21313a") if hot else DARK,7)
	if not castle or v.team!=id:
		v.box(x+7,y+7,23,23,rim,4)
		v.box(x+8,y+8,21,21,EDGE,4)
		v.label(x+7,y+24,key,15,v.GOLD,23)
	v.label(x+27,y+23,game.places[site.kind].title,17,tint,144)
	var detail="%d / %d PV"%[ceili(game.health[id]),game.CASTLE_HP] if castle else game.places[site.kind].bonus
	if locked: detail="Renovação em %d s"%ceili(site.locked)
	elif site.contested and not castle: detail="Em disputa"
	elif site.progress>0: detail="Captura em %d s"%ceili(game.CAPTURE_SECONDS-site.progress)
	v.label(x,y+43,detail,15,v.TEXT,192)
	if castle or locked or site.progress>0:
		var f=game.health[id]/game.CASTLE_HP if castle else (1-site.locked/game.RESET_SECONDS if locked else site.progress/game.CAPTURE_SECONDS)
		v.box(x+9,y+48,174,4,Color("050a0c"),2)
		v.box(x+9,y+48,174*clampf(f,0,1),4,v.TEAM[site.claim] if site.progress>0 else tint,2)
	v.buttons.append([rect,v.watch.bind(id),v.send_to.bind(id)])
	var sides=0
	for g in game.groups:
		if g.dest==id: sides|=1<<g.team
	if sides==3:
		var eye=p+Vector2(69,-47)
		v.draw_circle(eye,20,EDGE)
		v.draw_arc(eye,19,0,TAU,32,v.GOLD,2,true)
		v.diamond(eye,15,10,v.TEXT)
		v.draw_circle(eye,7,Color.ORANGE_RED if site.contested else v.DIM)
		v.draw_circle(eye,4,v.INK)
		v.buttons.append([Rect2(eye-Vector2.ONE*22,Vector2.ONE*44),v.watch.bind(id),v.send_to.bind(id)])
