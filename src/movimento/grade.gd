extends RefCounted

# Hexágonos de topo plano, com as colunas ímpares deslocadas para baixo.
# cell reserva o próximo centro. pos percorre o trecho sem mudar a ocupação.
var origin: Vector2
var radius: float
var height: float
var cells := {}
var occupied := {}
var polygon := PackedVector2Array()
var outline := PackedVector2Array()

func _init(offset: Vector2, size: float):
	origin=offset
	radius=size
	height=sqrt(3.0)*size
	for i in 6:
		polygon.append(Vector2.from_angle(i*PI/3.0)*radius)
	outline=polygon.duplicate()
	outline.append(polygon[0])

func center(cell: Vector2i) -> Vector2:
	return origin+Vector2(cell.x*1.5*radius,(cell.y+0.5*(cell.x&1))*height)

func nearest(pos: Vector2) -> Vector2i:
	var local := pos-origin
	var col := roundi(local.x/(1.5*radius))
	var best := Vector2i.ZERO
	var score := INF
	for x in range(col-1,col+2):
		var p := Vector2i(x,roundi(local.y/height-0.5*(x&1)))
		var d := pos.distance_squared_to(center(p))
		if d<score:
			best=p
			score=d
	return best

func cell_at(pos: Vector2):
	var p := nearest(pos)
	return p if cells.has(p) else null

static func cube(p: Vector2i) -> Vector3i:
	var z := p.y-floori(p.x*0.5)
	return Vector3i(p.x,-p.x-z,z)

static func distance(a: Vector2i,b: Vector2i) -> int:
	var d := (cube(a)-cube(b)).abs()
	return maxi(d.x,maxi(d.y,d.z))

static func neighbors(p: Vector2i) -> Array[Vector2i]:
	var dy := 1 if p.x&1 else -1
	return [p+Vector2i.UP,p+Vector2i.DOWN,p+Vector2i.LEFT,p+Vector2i.RIGHT,
		p+Vector2i(-1,dy),p+Vector2i(1,dy)]

func is_free(p: Vector2i) -> bool:
	return cells.has(p) and not occupied.has(p)

func closest_free(pos: Vector2):
	var p := nearest(pos)
	if is_free(p): return p
	var best=null
	var score := INF
	for cell in cells:
		if occupied.has(cell): continue
		var d := pos.distance_squared_to(center(cell))
		if d<score:
			best=cell
			score=d
	return best

# Cada integrante do grupo recebe um destino distinto.
func destinations(p: Vector2i, group: Array) -> Array:
	var available := cells.keys().filter(func(q): return is_free(q) or occupied[q] in group)
	available.sort_custom(func(a,b): return distance(a,p)<distance(b,p))
	var targets := available.slice(0,group.size())
	# Não mande duas unidades trocarem de lugar se já estão na formação.
	for i in targets.size():
		var index := targets.find(group[i].cell)
		if index>=0:
			targets[index]=targets[i]
			targets[i]=group[i].cell
	return targets

func place(unit, p: Vector2i):
	if unit.cell!=null:
		occupied.erase(unit.cell)
	else:
		unit.pos=center(p)
	unit.cell=p
	occupied[p]=unit

func release(unit):
	if unit.cell!=null: occupied.erase(unit.cell)
	unit.cell=null
	unit.marching=false

# Busca em largura. Só reservamos um passo porque outros agentes também se movem.
func step(unit, dest: Vector2i, reach := 0) -> bool:
	if distance(unit.cell,dest)<=reach: return false
	if reach==0 and not is_free(dest): return false
	var queue := [unit.cell]
	var first := {unit.cell:null}
	var index := 0
	while index<queue.size():
		var p: Vector2i=queue[index]
		index+=1
		for q in neighbors(p):
			if first.has(q) or not is_free(q): continue
			first[q]=q if p==unit.cell else first[p]
			if distance(q,dest)<=reach:
				place(unit,first[q])
				return true
			queue.append(q)
	return false

# A fase depende da distância percorrida, inclusive quando a velocidade muda.
func glide(unit, pixels: float) -> float:
	var previous: Vector2=unit.pos
	unit.pos=previous.move_toward(center(unit.cell),pixels)
	var movement: Vector2=unit.pos-previous
	var traveled := movement.length()
	update_stride(unit, movement)
	return maxf(0.0,pixels-traveled) if unit.pos==center(unit.cell) else 0.0

static func update_stride(unit, movement: Vector2) -> void:
	var traveled := movement.length()
	unit.marching=traveled>0.0001
	if absf(movement.x)>0.001: unit.facing_left=movement.x<0
	unit.stride=fmod(unit.stride+traveled*13.0/103.0,TAU)
