extends RefCounted

# Coordenadas em pixels. A amostragem serve ao terreno e às posições iniciais.
const SPACING=Vector2(37.5,43.3)
const SCALE=43.3
const ORIGIN=Vector2(54,99)
const GAP=28.0
var low=Vector2(36,79)
var high=Vector2(1047,856)

func configure(owner: int):
	if owner==0: low.x=ORIGIN.x+SPACING.x*0.55
	if owner==1: high.x=center(Vector2i(26,0)).x-SPACING.x*0.55

func center(index: Vector2i) -> Vector2:
	return ORIGIN+Vector2(index)*SPACING

func sample(point: Vector2) -> Vector2i:
	return Vector2i(((point-ORIGIN)/SPACING).round())

func valid(point: Vector2) -> bool:
	return point.is_finite() and point==point.clamp(low,high)

func formation(units: Array,point: Vector2) -> Dictionary:
	var result={}
	var columns=ceili(sqrt(units.size()))
	var rows=ceili(float(units.size())/columns)
	var half=Vector2(columns-1,rows-1)*17
	var origin=point.clamp(low+half,high-half)-half
	var available=[]
	for i in units.size():
		available.append(origin+Vector2(i%columns,i/columns)*34)
	# A retaguarda ocupa as vagas de trás para evitar que as fileiras se cruzem.
	var group=units.duplicate()
	group.sort_custom(func(a,b): return a.location.distance_squared_to(point)>b.location.distance_squared_to(point))
	for u in group:
		var best=0
		var score=INF
		for i in available.size():
			var d=u.location.distance_squared_to(available[i])
			if d<score:
				best=i
				score=d
		result[u]=available.pop_at(best)
	return result

func advance(u,point: Vector2,dt: float,reach:=0.0):
	var budget=u.definition.movement_speed(SCALE)*dt
	var distance=maxf(0,u.location.distance_to(point)-reach)
	u.location=u.location.move_toward(point,minf(distance,budget)).clamp(low,high)

# Afasta pares próximos sem quantizar a posição ou a direção de marcha.
func separate(units: Array):
	var buckets={}
	for u in units:
		var key=Vector2i((u.location/GAP).floor())
		for x in range(key.x-1,key.x+2):
			for y in range(key.y-1,key.y+2):
				var k=Vector2i(x,y)
				if not buckets.has(k): continue
				for other in buckets[k]:
					var offset: Vector2=u.location-other.location
					if offset.length_squared()>=GAP*GAP: continue
					var direction=offset.normalized() if offset!=Vector2.ZERO else Vector2.DOWN
					var push=direction*(GAP-offset.length())*0.5
					u.location=(u.location+push).clamp(low,high)
					other.location=(other.location-push).clamp(low,high)
		if not buckets.has(key): buckets[key]=[]
		buckets[key].append(u)

func interpolate(u,dt: float):
	var before: Vector2=u.pos
	var speed=u.definition.movement_speed(SCALE)
	u.pos=before.move_toward(u.location,dt*maxf(speed,before.distance_to(u.location)*12))
	var delta: Vector2=u.pos-before
	u.marching=delta.length_squared()>0.000001
	if absf(delta.x)>0.001: u.facing_left=delta.x<0
	u.stride=fmod(u.stride+delta.length()*13.0/103.0,TAU)
