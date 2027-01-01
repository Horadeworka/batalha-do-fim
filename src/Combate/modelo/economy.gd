extends RefCounted
static var Sim = preload("res://src/balanceamento/catalogo.tres").simulacao
static var Limits = preload("res://src/balanceamento/catalogo.tres").partida
static var Reward = preload("res://src/balanceamento/catalogo.tres").beneficios
const T = preload("res://src/Combate/modelo/troops.gd")
var stock = T.empty_counts()
var gold = 0.0
var stone = 0.0
var worker = 0
var extra = 0.0
var quarry = false
var quarry_time = 0.0
var countdown = 0.0
var simulated := true

func receive(batch):
	for i in batch.size(): stock[i]+=batch[i]

func tick(dt):
	if quarry_time>0:
		quarry_time=maxf(0,quarry_time-dt)
		quarry=quarry_time>0.00001
	extra=max(0,extra-dt)
	if not simulated: return
	gold+=dt*(Sim.BASE_RATE+worker*Sim.WORKER_RATE)
	stone+=dt*(Sim.BASE_RATE+worker*Sim.WORKER_RATE)*(Reward.QUARRY_FACTOR if quarry else 1.0)
	countdown-=dt
	if countdown<=0:
		countdown+=Sim.INTERVAL
		var batch = T.empty_counts()
		for i in T.COUNT:
			if i != T.GUARDIAN: batch[i]=randi_range(0,Sim.MAX_BATCH)
		receive(batch)

func limit():
	return Limits.EXTRA_GROUPS if extra>0 else Limits.NORMAL_GROUPS
