extends RefCounted

const NAMES = ["Equilíbrio", "Ataque", "Defesa"]
# Pesos relativos das classes comuns. Guardiões são escolhidos à mão.
const WEIGHTS = [
	[3, 6, 6, 2, 4, 4, 0, 3, 2, 2],
	[2, 7, 3, 4, 6, 2, 0, 1, 2, 5],
	[2, 5, 9, 1, 3, 4, 0, 5, 2, 1]
]

static func fill(profile, minimum, stock, capacity):
	var counts = minimum.duplicate()
	var weights = WEIGHTS[profile]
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
