extends RefCounted
const C=preload("res://src/Combate/visual/catalogo.gd")
const T=preload("res://src/Combate/modelo/troops.gd")
const Field=preload("res://src/Combate/visual/campo.gd")
const SpellArt = preload("pergaminhos.gd")
enum State { IDLE, MOVE, ATTACK_MELEE, ATTACK_RANGED, CAST, HEAL, HIT, DEFEND, DEATH }
# Uma instância por soldado visível. O modelo pode removê-lo antes da queda.
class Actor:
	var unit: T.Unit
	var pos: Vector2
	var advance:=Vector2.ZERO
	var hp: float
	var life: float
	var phase: float
	var state:=State.IDLE
	var attack:=-10.0
	var impact:=-10.0
	var died:=-10.0
	var dir:=Vector2.ZERO
	var from_dir:=Vector2.ZERO
	var action:=State.IDLE
	var heal:=false
	var seen:=0
	var move:=Vector2.ZERO
	var duration:=0.6

	func _init(u: T.Unit,offset: float):
		unit=u
		pos=u.pos
		hp=u.hp
		life=hp
		phase=offset

const Event = preload("res://src/Combate/modelo/arena.gd").Event
static var RATE=preload("res://src/Combate/modelo/match.gd").COMBAT_RATE
var fields={}
var ground:=Field.new()
var arena
var clock:=0.0
var actors:Dictionary[T.Unit,Actor]={}
var by_id:Dictionary[int,Actor]={}
var shots=[]
var strikes=[]
var bodies=[]
var textures={}
var pending={}
var last=0
var generation:=0
var order=null
var until=0.0
var active:Array[Actor]=[]
var rng=RandomNumberGenerator.new()

func clear():
	arena=null
	actors.clear()
	by_id.clear()
	shots.clear()
	strikes.clear()
	bodies.clear()
	active.clear()
	ground=Field.new()
	order=null
	last=0
	clock=0

func request(key):
	if textures.has(key) or pending.has(key): return
	var path="res://art/batalha/%s.png"%key
	if ResourceLoader.load_threaded_request(path)==OK: pending[key]=path

func feedback(point: Vector2):
	order=point
	until=clock+0.18

func update(site,dt:float):
	var a=site.arena
	var fresh=arena!=a or (ground.theme!=-1 and ground.theme!=site.kind)
	if fresh:
		clear()
		arena=a
		last=a.serial
		request("campo")
	clock+=dt
	generation+=1
	for key in pending.keys():
		if ResourceLoader.load_threaded_get_status(pending[key])==ResourceLoader.THREAD_LOAD_LOADED:
			textures[key]=ResourceLoader.load_threaded_get(pending[key])
			pending.erase(key)
	if not ground.mesh and textures.has("campo"):
		if fields.has(a) and fields[a].theme==site.kind:
			ground=fields[a]
		else:
			if fields.size()>=8 and not fields.has(a): fields.erase(fields.keys()[0])
			ground.build(a,site.kind,textures.campo)
			fields[a]=ground
	for u:T.Unit in a.units:
		if not actors.has(u):
			request(u.kind)
			u.pos=u.location
			var actor:=Actor.new(u,rng.randf()*10)
			active.append(actor)
			actors[u]=actor
			by_id[u.net_id]=actor
		actors[u].seen=generation
	a.animate(dt*RATE)
	for e in a.events:
		if e[Event.SERIAL]<=last: continue
		last=e[Event.SERIAL]
		var source=by_id.get(e[Event.SOURCE])
		var target=by_id.get(e[Event.TARGET]) if e[Event.TARGET]!=0 else null
		var animation = C.CLASSES[source.unit.definition.id if source else "bowman"]
		var start=source.pos if source else e[Event.ORIGIN]
		var end=target.pos if target else e[Event.DESTINATION]
		var action=State.ATTACK_MELEE
		if animation.style=="bow" or (animation.style=="spear" and start.distance_to(end)>a.Motion.SCALE): action=State.ATTACK_RANGED
		if animation.style=="magic": action=State.HEAL if e[Event.HEAL] else State.CAST
		var travel=clampf(start.distance_to(end)/420.0,0.18,0.57)
		var duration=animation.duration
		var release=duration*animation.contact
		var hit=clock+release
		if source:
			source.attack=clock
			source.duration=duration
			source.action=action
			source.dir=end-start
		if action!=State.ATTACK_MELEE:
			if shots.size()>=96: shots.pop_front()
			shots.append({spear=animation.style=="spear",start=start,end=end,target=target,action=action,launch=hit,travel=travel})
			hit+=travel
		if e[Event.TARGET]==0:
			if strikes.size()>=48: strikes.pop_front()
			strikes.append({point=end,time=hit})
		if target and (target.impact<=clock or hit<target.impact):
			target.impact=hit
			target.heal=e[Event.HEAL]
			target.from_dir=(end-start).normalized()
	for i in range(active.size()-1,-1,-1):
		var s:=active[i]
		var u:=s.unit
		if s.died>=0:
			if clock-s.died>2.4:
				bodies.erase(s)
				active.remove_at(i)
			continue
		if s.seen!=generation:
			actors.erase(u)
			by_id.erase(u.net_id)
			if u.hp<=0 or s.impact>=clock:
				s.died=maxf(clock,s.impact)
				s.life=0.0
				bodies.append(s)
			else:
				active.remove_at(i)
			continue
		if u.marching: s.move=u.pos-s.pos
		s.pos=u.pos
		s.life=u.hp
	while bodies.size()>32: active.erase(bodies.pop_front())
	for i in range(strikes.size()-1,-1,-1):
		if clock-strikes[i].time>0.36: strikes.remove_at(i)
	for i in range(shots.size()-1,-1,-1):
		var shot=shots[i]
		if clock>shot.launch+shot.travel+(0.0 if shot.action==State.ATTACK_RANGED else 0.45): shots.remove_at(i)
	for s in active:
		if clock>=s.impact: s.hp=lerpf(s.hp,s.life,1-exp(-dt*13))
		if s.died>=0 and clock>=s.died: s.state=State.DEATH
		elif not s.heal and clock>=s.impact and clock-s.impact<0.14: s.state=State.HIT
		elif s.unit.marching and clock-s.attack>0.1: s.state=State.MOVE
		elif clock-s.attack<s.duration: s.state=s.action
		elif not s.heal and clock>=s.impact and clock-s.impact<0.32: s.state=State.DEFEND
		else: s.state=State.MOVE if s.unit.marching else State.IDLE
		s.advance=Vector2.ZERO
		if s.state==State.ATTACK_MELEE:
			var t:float=(clock-s.attack)/s.duration
			s.advance=s.dir.normalized()*minf(10,s.dir.length()*0.22)*pow(sin(PI*t),3)
	# Mantém a ordem do quadro anterior. Só os cruzamentos exigem trocas.
	for i in range(1,active.size()):
		var item:=active[i]
		var j:=i
		while j>0 and active[j-1].pos.y>item.pos.y:
			active[j]=active[j-1]
			j-=1
		if j!=i: active[j]=item

func frame(s:Actor) -> int:
	var u:=s.unit
	var d=C.CLASSES[u.definition.id]
	var key="idle"
	var t=0.0
	match s.state:
		State.MOVE:
			var row=2 if s.move.y<0 else 0
			if abs(s.move.x)<0.01: row+=1
			return d.walk+row*16+int(u.stride/TAU*16)%16
		State.ATTACK_RANGED:
			if d.has("throw"):
				key="throw"
				t=(clock-s.attack)/s.duration
			else:
				return attack_frame(s,d)
		State.IDLE:
			t=fmod(clock+s.phase,4.0+s.phase*0.24)
			if t>1.5: return 0
			t=sin(PI*t/1.5)
		State.DEATH:
			key="death" if d.has("death") else "guard"
			t=(clock-s.died)/d.death_time
		State.HIT,State.DEFEND:
			key="guard"
			t=sin(PI*(clock-s.impact)/0.32)
		_:
			return attack_frame(s,d)
	if not d.has(key): return 0
	return d[key][0]+clampi(int(t*d[key][1]),0,d[key][1]-1)

func attack_frame(s:Actor,d:Dictionary) -> int:
	var key="attack"
	var t=(clock-s.attack)/s.duration
	var angle="up" if s.dir.y<0 else "attack"
	if abs(s.dir.x)<3: angle="north" if s.dir.y<0 else "south"
	if d.has(angle): key=angle
	if key=="attack":
		var left=t*d.total_ms
		for i in d.ms.size():
			left-=d.ms[i]
			if left<=0: return d.attack[0]+i
	return d[key][0]+clampi(int(t*d[key][1]),0,d[key][1]-1)

func ellipse(c,p,r,color):
	ground.sprite(c,"ring",p,2*r,color)

func draw(c,hover,day_time: float,effect_time: float):
	if not ground.mesh: return
	ground.draw(c,arena,clock,day_time)
	SpellArt.draw_zones(c,arena.scrolls.active,effect_time)
	var mouse=c.under_cursor(arena,c.get_local_mouse_position())
	for s in active:
		var u:=s.unit
		var feet=s.pos+s.advance+Vector2(0,14)
		var dead=s.state==State.DEATH
		if not dead:
			c.draw_texture_rect_region(ground.atlas,Rect2(feet-Vector2(20,10),Vector2(40,20)),ground.shadow)
			c.draw_texture_rect_region(ground.atlas,Rect2(feet-Vector2(16,8),Vector2(32,16)),ground.ring,c.TEAM[u.team])
			if u in c.selection or mouse==u:
				ellipse(c,feet,21,c.GOLD if u in c.selection else Color.WHITE)
			if u in c.selection and u.goal!=null:
				ellipse(c,u.goal,13,c.GOLD)
			if u in c.selection and u.target: ellipse(c,u.target.pos,22,Color.ORANGE_RED)
	for s in active:
		soldier(c,s,mouse)
		if s.state!=State.DEATH and s.unit.frozen_until>day_time: SpellArt.frozen(c,s.pos+s.advance)
	for shot in shots: projectile(c,shot)
	for hit in strikes:
		var t=(clock-hit.time)/0.36
		if t<0: continue
		ground.sprite(c,"fireball-impact-"+str(1+int(t*15)),hit.point,33+17*t,Color(1,0.91,0.72,1-t))
		for j in 5:
			var offset=Vector2.from_angle(j*2.4)*t*26+Vector2(0,22*t*t)
			c.draw_rect(Rect2(hit.point+offset,Vector2(3,3)),Color(1,0.8,0.38,1-t))
	if order!=null and clock<until:
		var center=order
		for i in 4:
			var dir=Vector2.from_angle(PI*0.5*i+PI*0.25)
			c.draw_line(center+dir*5,center+dir*14,Color(c.GOLD,(until-clock)/0.18),2,true)

func soldier(c:CanvasItem,s:Actor,mouse):
	var u:=s.unit
	var p:=s.pos+s.advance
	var elapsed:=clock-s.attack
	var t:=elapsed/s.duration
	var flip=-1 if u.facing_left else 1
	var rotation=0.0
	var color=Color("fff4df") if u.team==1 else Color("e6faff")
	var dead=s.state==State.DEATH
	if s.state==State.IDLE:
		p.y+=sin(clock*3+s.phase)*0.75
	if s.state==State.MOVE:
		for i in (1 if active.size()>140 else 3):
			var f=fmod(u.stride/TAU+i/3.0,1.0)
			c.draw_circle(p+Vector2(i*4-4,15)-s.move.normalized()*f*12,1+f*2,Color(0.84,0.73,0.5,(1-f)*0.43))
	if t<1 and not dead and s.state!=State.MOVE:
		if abs(s.dir.x)>1: flip=sign(s.dir.x)
		if s.action in [State.CAST,State.HEAL] and t<0.6:
			var glow=Color.GREEN_YELLOW if s.action==State.HEAL else Color.ORANGE
			ground.sprite(c,"halo"+str(1+int(t*10)%6),p+Vector2(flip*12,-13),12+45*t,glow)
	if dead:
		var age=clock-s.died
		color.a=clampf(2.4-age,0,1)
		if not C.CLASSES[u.definition.id].has("death"):
			rotation=flip*1.48*smoothstep(0,0.42,age)
			p.y+=10*smoothstep(0,0.42,age)
	var impact=clock-s.impact
	if not s.heal and impact>=0 and impact<0.18:
		p+=s.from_dir*5*sin(impact*PI/0.18)
		color=Color(1.8,1.45,1.35)
	var anchor:=p
	if rotation!=0:
		c.draw_set_transform(anchor,rotation)
		anchor=Vector2.ZERO
	if textures.has(u.kind):
		var tex=textures[u.kind]
		var i=frame(s)
		c.draw_texture_rect_region(tex,Rect2(anchor-Vector2(36,36),Vector2(flip*72,72)),Rect2(i%16*96,int(i/16)*96+u.team*tex.get_height()/2,96,96),color)
	else:
		c.draw_texture_rect(u.definition.sprite,Rect2(anchor-Vector2(27,27),Vector2(flip*54,54)),false,color)
	if rotation!=0: c.draw_set_transform(Vector2.ZERO)
	if impact>=0 and impact<0.4:
		var f=impact/0.4
		if s.heal: ground.sprite(c,"halo"+str(1+int(f*6)),p,56,Color(0.6,1,0.48,1-f))
		for j in (4 if active.size()>140 else 7):
			var point=p+Vector2.from_angle(j*2.4)*f*21-Vector2(0,24*f if s.heal else 12*f*(1-f))
			c.draw_circle(point,1.6,Color(Color.GREEN_YELLOW if s.heal else Color.GOLD,1-f))
	if not dead and (u in c.selection or s.hp<u.max_health or u==mouse):
		var bar=(s.pos+s.advance).round()-Vector2(13,23)
		c.draw_rect(Rect2(bar,Vector2(26,5)),Color("191817"))
		c.draw_rect(Rect2(bar+Vector2.ONE,Vector2(24*s.hp/u.max_health,3)),c.TEAM[u.team])

func projectile(c,b):
	var t=(clock-b.launch)/b.travel
	if t<0: return
	var end=b.target.pos if b.target else b.end
	if t>=1:
		if b.action!=State.ATTACK_RANGED:
			var f=clampf((clock-b.launch-b.travel)/0.45,0,0.999)
			var holy=b.action==State.HEAL
			var key=("whitemissile-impact-" if holy else "fireball-impact-")+str(1+int(f*(8 if holy else 16)))
			ground.sprite(c,key,end,50 if holy else 59,Color(0.55,1,0.45,1-f) if holy else Color(1,1,1,1-f))
		return
	var delta=end-b.start
	var p=b.start.lerp(end,t)-Vector2(0,64*t*(1-t))
	var angle=(delta+Vector2(0,128*t-64)).angle()+PI/2
	if b.action==State.ATTACK_RANGED:
		ground.sprite(c,"spear-n" if b.spear else "missile-n",p,8 if b.spear else 6,Color.WHITE,angle)
	else:
		var heal=b.action==State.HEAL
		for i in 6:
			var f=maxf(0,t-i*0.035)
			var point=b.start.lerp(end,f)-Vector2(0,64*f*(1-f))
			c.draw_circle(point,4-i*0.5,Color(Color.GREEN_YELLOW if heal else Color.ORANGE,0.6-i*0.08))
		ground.sprite(c,"whitemissile-n" if heal else "fireball-n",p,29,Color(0.5,1,0.4) if heal else Color.WHITE,angle)
