extends RefCounted

# Coordenadas em pixels. A amostragem serve ao terreno e às posições iniciais.
const SPACING=Vector2(37.5,43.3)
const SCALE=43.3
const ORIGIN=Vector2(54,99)
const GAP=28.0
const BUCKET_SIZE=56.0
const NAV_STEP=22.0
const LOOKAHEAD=100.0
const SEARCHES_PER_STEP=3
var low=Vector2(36,79)
var high=Vector2(1047,856)
var _buckets: Dictionary[Vector2i,Array] = {}
var _units: Array
var _grid: AStarGrid2D
var _blockers := PackedInt32Array()
var _grid_ready := false
var _routes: Dictionary = {}
var _searches := 0
var _time := 0.0

func configure(owner: int):
	if owner==0: low.x=ORIGIN.x+SPACING.x*0.55
	if owner==1: high.x=center(Vector2i(26,0)).x-SPACING.x*0.55

func prepare_grid() -> void:
	_grid=AStarGrid2D.new()
	_grid.region=Rect2i(Vector2i.ZERO,Vector2i(((high-low)/NAV_STEP).floor())+Vector2i.ONE)
	_grid.offset=low
	_grid.cell_size=Vector2.ONE*NAV_STEP
	_grid.diagonal_mode=AStarGrid2D.DIAGONAL_MODE_ONLY_IF_NO_OBSTACLES
	_grid.default_compute_heuristic=AStarGrid2D.HEURISTIC_OCTILE
	_grid.default_estimate_heuristic=AStarGrid2D.HEURISTIC_OCTILE
	_grid.update()
	_blockers.resize(_grid.region.get_area())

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

func begin_step(units: Array, dt: float) -> void:
	_time+=dt
	_searches=SEARCHES_PER_STEP
	_units=units
	_grid_ready=false
	_buckets.clear()
	for u in units:
		if u.hp>0: index_unit(u,bucket(u.location))

func forget(unit) -> void:
	_routes.erase(unit)

func bucket(point: Vector2) -> Vector2i:
	return Vector2i((point/BUCKET_SIZE).floor())

func index_unit(unit, key: Vector2i) -> void:
	if not _buckets.has(key): _buckets[key]=[]
	_buckets[key].append(unit)

func move_unit(unit, point: Vector2) -> void:
	var previous := bucket(unit.location)
	unit.location=point
	var current := bucket(point)
	if previous==current: return
	_buckets[previous].erase(unit)
	index_unit(unit,current)

# A varredura do segmento impede atravessar ou deslocar qualquer unidade.
func clear_segment(unit, from: Vector2, to: Vector2) -> bool:
	var first := bucket(from.min(to)-Vector2.ONE*GAP)
	var last := bucket(from.max(to)+Vector2.ONE*GAP)
	var direction := to-from
	var length_squared := direction.length_squared()
	var inverse := 1.0/maxf(length_squared,0.0001)
	for y in range(first.y,last.y+1):
		for x in range(first.x,last.x+1):
			var key := Vector2i(x,y)
			if not _buckets.has(key): continue
			for other in _buckets[key]:
				if other==unit or other.hp<=0: continue
				var offset: Vector2 = other.location-from
				var along := offset.dot(direction)
				# Unidades já encostadas podem se afastar.
				if length_squared>0.0 and along<=0.0: continue
				var closest := direction*clampf(along*inverse,0.0,1.0)
				if offset.distance_squared_to(closest)<GAP*GAP: return false
	return true

func route_cell(point: Vector2) -> Vector2i:
	return Vector2i(((point-low)/NAV_STEP).round())

func route_anchor(unit, point: Vector2, entry: bool) -> Vector2i:
	var center_cell := route_cell(point)
	var best := Vector2i(-1,-1)
	var distance := INF
	for y in range(center_cell.y-2,center_cell.y+3):
		for x in range(center_cell.x-2,center_cell.x+3):
			var cell := Vector2i(x,y)
			if not _grid.region.has_point(cell) or _grid.is_point_solid(cell): continue
			var candidate := _grid.get_point_position(cell)
			var score := point.distance_squared_to(candidate)
			if score>=distance or (entry and not clear_segment(unit,point,candidate)): continue
			distance=score
			best=cell
	return best

func mark_grid(point: Vector2, change: int) -> void:
	var cell := route_cell(point)
	var end := _grid.region.end
	for y in range(maxi(cell.y-1,0),mini(cell.y+2,end.y)):
		for x in range(maxi(cell.x-1,0),mini(cell.x+2,end.x)):
			var candidate := Vector2i(x,y)
			if _grid.get_point_position(candidate).distance_squared_to(point)>=GAP*GAP: continue
			var index := y*end.x+x
			_blockers[index]+=change
			if _blockers[index]==0 or (_blockers[index]==1 and change>0):
				_grid.set_point_solid(candidate,_blockers[index]>0)

func plan(unit, goal: Vector2) -> PackedVector2Array:
	# Compartilha a ocupação entre buscas do mesmo passo. A varredura usa o estado atual.
	if not _grid_ready:
		if not _grid: prepare_grid()
		_grid_ready=true
		_grid.fill_solid_region(_grid.region,false)
		_blockers.fill(0)
		for other in _units:
			if other.hp>0: mark_grid(other.location,1)
	mark_grid(unit.location,-1)
	var start := route_anchor(unit,unit.location,true)
	var end := route_anchor(unit,goal,false)
	var result := PackedVector2Array()
	if start.x>=0 and end.x>=0: result=_grid.get_point_path(start,end)
	mark_grid(unit.location,1)
	return result

func advance(unit, point: Vector2, dt: float, reach:=0.0) -> bool:
	var location: Vector2 = unit.location
	var budget: float = unit.movement_speed(SCALE)*dt
	var goal := point.move_toward(location,reach).clamp(low,high)
	var direct := location.move_toward(goal,budget)
	var direct_clear := clear_segment(unit,location,direct)
	var route: Dictionary = _routes.get(unit,{})
	if not route.is_empty() and route.goal.distance_squared_to(point)>GAP*GAP:
		forget(unit)
		route={}
	var near_goal := location.distance_squared_to(goal)<=LOOKAHEAD*LOOKAHEAD
	if direct_clear and (route.is_empty() or (near_goal and clear_segment(unit,location,goal))):
		move_unit(unit,direct)
		forget(unit)
		return direct.is_equal_approx(goal)
	if route.is_empty():
		route={goal=point,points=PackedVector2Array(),index=0,retry=0.0}
		_routes[unit]=route
	var planning: bool = route.index>=route.points.size() and _searches>0 and _time>=route.retry
	if planning:
		_searches-=1
		route.goal=point
		route.points=plan(unit,goal)
		route.index=0
		route.retry=_time+0.22+0.02*(unit.net_id%7)
	if route.index<route.points.size():
		var waypoint: Vector2 = route.points[route.index]
		var following: int = route.index+1
		if following<route.points.size() and clear_segment(unit,location,route.points[following]):
			route.index=following
			waypoint=route.points[following]
		var next := location.move_toward(waypoint,budget)
		if clear_segment(unit,location,next):
			move_unit(unit,next)
			if next.is_equal_approx(waypoint):
				route.index+=1
				# Um destino ocupado aceita a vaga livre vizinha mais próxima.
				if reach==0.0 and route.index==route.points.size() and not clear_segment(unit,point,point):
					forget(unit)
					return next.distance_squared_to(point)<=2.25*GAP*GAP
			return false
		route.points=PackedVector2Array()
		route.index=0
	if direct_clear:
		move_unit(unit,direct)
		return direct.is_equal_approx(goal)
	if not planning: return false
	# Mantém o fluxo quando outro soldado acabou de fechar uma rota.
	var step := location.direction_to(goal)*budget
	for angle in [PI/4.0,-PI/4.0,PI/2.0,-PI/2.0]:
		var next := (location+step.rotated(angle)).clamp(low,high)
		if not next.is_equal_approx(location) and clear_segment(unit,location,next):
			move_unit(unit,next)
			break
	return false

func interpolate(u,dt: float):
	var before: Vector2=u.pos
	var speed=u.movement_speed(SCALE)
	u.pos=before.move_toward(u.location,dt*maxf(speed,before.distance_to(u.location)*12))
	var delta: Vector2=u.pos-before
	u.marching=delta.length_squared()>0.000001
	if absf(delta.x)>0.001: u.facing_left=delta.x<0
	u.stride=fmod(u.stride+delta.length()*13.0/103.0,TAU)
