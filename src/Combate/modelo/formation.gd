extends RefCounted
const Catalog = preload("res://src/balanceamento/catalogo.tres")
static func weights_for(profile: int) -> Array[int]:
	var weights: Array[int] = []
	var formation = Catalog.formations[profile]
	for id in Catalog.CLASSES:
		weights.append(formation.weights[id])
	return weights

static func fill(profile, minimum, stock, capacity):
	var counts = minimum.duplicate()
	var weights = weights_for(profile)
	var remaining = capacity
	for n in counts: remaining -= n
	# Prioriza a classe menos representada em relação ao peso desejado.
	for slot in remaining:
		var best = -1
		for k in weights.size():
			if not weights[k] or counts[k] >= stock[k]: continue
			if best < 0 or (counts[k]+1)*weights[best] < (counts[best]+1)*weights[k]:
				best = k
		if best < 0: break
		counts[best] += 1
	return counts

static func repeat_last(previous, stock):
	var counts = previous.duplicate()
	for k in counts.size():
		counts[k] = mini(counts[k], stock[k])
	return counts
