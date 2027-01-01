extends RefCounted
static var Rules = preload("res://src/balanceamento/catalogo.tres").bots
const Game = preload("modelo/match.gd")

static func orders(model,team: int) -> Array:
	var commands := []
	var side=model.sides[team]
	var groups=model.mine(team)
	var barracks := -1
	for i in range(2,model.sites.size()):
		if model.sites[i].kind==Game.Place.BARRACKS and model.sites[i].locked==0: barracks=i
	var captured = barracks<0
	for g in groups:
		if g.at>=2 and model.sites[g.at].locked>0:
			commands.append({op="send",group=g.id,site=1-team})
		# O primeiro batalhão disputa o quartel para receber guardiões.
		elif g.at==team and g.dest==team:
			commands.append({op="send",group=g.id,site=(1-team if captured or groups.size()>1 else barracks)})
	if groups.size()>=side.limit(): return commands
	var counts=side.stock.duplicate()
	var capacity := mini(Game.CAPACITY,Game.MAX_UNITS-model.strength(team))
	var remaining := capacity
	for i in counts.size():
		counts[i]=mini(counts[i],remaining)
		remaining-=counts[i]
	var total := capacity-remaining
	if total>=Rules.MINIMUM_GROUP or (not captured and groups.is_empty() and total>0):
		commands.append({op="form",counts=counts})
	return commands
