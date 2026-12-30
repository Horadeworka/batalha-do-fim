extends RefCounted
const T = preload("troops.gd")
var stock = T.empty_counts()
var gold = 0.0
var stone = 0.0
var worker = 0
var extra = 0.0
var quarry = false
var countdown = 0.0
var simulated := true

func receive(batch):
	for i in batch.size(): stock[i]+=batch[i]

func tick(dt):
	extra=max(0,extra-dt)
	if not simulated: return
	gold+=dt*(2+worker*3)
	stone+=dt*(2+worker*3)*(1.1 if quarry else 1.0)
	countdown-=dt
	if countdown<=0:
		countdown+=4
		var batch = T.empty_counts()
		for i in T.COUNT:
			if i != T.GUARDIAN: batch[i]=randi_range(0,6)
		receive(batch)

func limit():
	return 5 if extra>0 else 4
