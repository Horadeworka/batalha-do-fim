extends RefCounted

const Scrolls = preload("../modelo/pergaminhos.gd")
const COLORS = [Color("90deff"),Color("ff9963"),Color("d0f5c7")]

static func icon(view, p: Vector2, kind: int, alpha := 1.0) -> void:
	var color: Color = COLORS[kind]
	view.box(p.x-17,p.y-15,37,35,Color("080f17a0"),5)
	view.box(p.x-15,p.y-17,31,33,Color(Color("b5834d"),alpha),3)
	view.box(p.x-12,p.y-15,25,28,Color(Color("ead6a5"),alpha),3)
	view.box(p.x-18,p.y-19,38,6,Color(Color("ffeecc"),alpha),3)
	view.box(p.x-17,p.y+12,36,5,Color(Color("b5834d"),alpha),3)
	view.draw_circle(p,9,Color("263445"),true,-1,true)
	match kind:
		Scrolls.Kind.FREEZE:
			for i in 3:
				var axis := Vector2.from_angle(i*PI/3.0)*6
				view.draw_line(p-axis,p+axis,Color(color,alpha),1.4,true)
		Scrolls.Kind.BURN:
			view.poly([p+Vector2(-4,4),p+Vector2(-5,0),p+Vector2(1,-7),p+Vector2(5,0),p+Vector2(3,4)],Color(color,alpha))
		Scrolls.Kind.WIND:
			view.draw_arc(p,5,0.0,TAU*0.82,16,Color(color,alpha),1.6,true)
			view.draw_arc(p,2.5,0.9,TAU*0.90,13,Color(color,alpha),1.3,true)

static func aim(view, point: Vector2, kind: int, time: float) -> void:
	var radius: float = Scrolls.DEFINITIONS[kind].radius
	var color: Color = COLORS[kind]
	view.draw_circle(point,radius,Color(color,0.13),true,-1,true)
	view.draw_arc(point,radius,0,TAU,80,Color("10202a"),5,true)
	view.draw_arc(point,radius,0,TAU,80,Color(color,0.90),2,true)
	for i in 8:
		var angle := i*TAU/8+time*0.32
		view.draw_arc(point,radius-7,angle,angle+0.37,8,Color(color,0.70),2,true)
	view.diamond(point,5,5,color)
	for i in 4:
		var axis := Vector2.from_angle(i*PI/2)
		view.draw_line(point+axis*9,point+axis*18,color,1.4,true)

static func draw_zones(view, active: Array, time: float) -> void:
	for effect in active:
		var kind: int = effect.kind
		var p: Vector2 = effect.point
		var duration: float = Scrolls.DEFINITIONS[kind].duration
		var t := clampf(time-effect.started,0,duration)
		var fraction := t/duration
		var radius: float = Scrolls.DEFINITIONS[kind].radius
		var color: Color = COLORS[kind]
		var fade := 1.0-smoothstep(0.70,1.0,fraction)
		match kind:
			Scrolls.Kind.FREEZE:
				view.draw_circle(p,radius,Color(color,0.18*fade),true,-1,true)
				view.draw_arc(p,radius,0,TAU,56,Color(color,0.65*fade),2,true)
				view.draw_arc(p,radius*smoothstep(0.0,0.25,t),0,TAU,56,Color("e3f9ff").lerp(Color.TRANSPARENT,smoothstep(0.05,0.42,t)),2,true)
				for i in 14:
					var angle := i*2.39996
					var shard := p+Vector2.from_angle(angle)*radius*(0.28+0.66*fmod(i*0.618,1.0))
					var height := (7.0+i%5*2.0)*smoothstep(0.03,0.27,t)
					view.poly([shard+Vector2(-3,1),shard+Vector2(1,-height),shard+Vector2(4,0),shard+Vector2(1,4)],Color(color,fade*0.79))
			Scrolls.Kind.BURN:
				view.draw_circle(p,radius,Color(color,0.17*fade),true,-1,true)
				view.draw_arc(p,radius,0,TAU,56,Color(color,0.65*fade),2,true)
				for i in 18:
					var base := p+Vector2.from_angle(i*2.39996)*radius*(0.20+0.73*fmod(i*0.618,1.0))
					var rise := fmod(t*1.9+i*0.23,1.0)
					var tip := base+Vector2(sin(i+t*4)*6,-9.0-20.0*rise)
					var opacity := fade*(1.0-rise)
					view.poly([base+Vector2(-5,0),tip,base+Vector2(6,0)],Color(color,opacity))
					view.diamond(tip+Vector2(0,-4),2,3,Color("ffe1a0").lerp(Color.TRANSPARENT,1.0-opacity))
			Scrolls.Kind.WIND:
				var swept := radius*lerpf(0.18,1.35,smoothstep(0.0,1.0,fraction))
				view.draw_circle(p,swept,Color(color,0.14*(1.0-fraction)),true,-1,true)
				for i in 7:
					var angle := i*TAU/7+t*3
					view.draw_arc(p,swept,angle,angle+0.68,12,Color(color,fade*(1.0-fraction)),4,true)
					view.draw_arc(p,swept*0.74,angle-0.22,angle+0.17,9,Color(color,0.42*fade),2,true)
					view.draw_line(p+Vector2.from_angle(angle)*swept*0.69,p+Vector2.from_angle(angle)*swept,Color(color,0.44*fade),1,true)

static func frozen(view, p: Vector2) -> void:
	var ice := COLORS[Scrolls.Kind.FREEZE]
	view.draw_circle(p+Vector2(0,3),15,Color(ice,0.30),true,-1,true)
	for i in 3:
		var foot := p+Vector2(-11+i*10,9)
		view.poly([foot+Vector2(-4,1),foot+Vector2(i*2-2,-14-i%2*7),foot+Vector2(5,1)],Color(ice,0.85))
