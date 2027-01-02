extends RefCounted

const Nickname = preload("../perfil/apelido.gd")
const Skills = preload("../balanceamento/habilidades.gd")
const ROLES = ["CombatPlayer", "MngPlayer"]
var players := {}
var phase := "lobby"
var revision := 0
var ready := {}
var round_id := 0
var reserved := {}
var next_bot := -1

func occupant(team: int, seat: int) -> int:
	for id in players:
		if players[id].team==team and players[id].seat==seat: return id
	return 0

func free_seat(team: int) -> int:
	var seat := 0
	while occupant(team,seat)!=0: seat+=1
	return seat

func edit_bot(actor: int, action: String, target: int, version: int, slot := -1) -> bool:
	if actor!=1 or not players.has(1) or phase!="lobby" or version!=revision:
		return false
	if action=="add":
		if players.size()>=4: return false
		if slot != -1 and (slot<0 or slot>=4 or occupant(slot%2,slot/2)!=0): return false
		var nick := "Bot%d" % -next_bot
		while players.values().any(func(p): return p.nick.nocasecmp_to(nick)==0):
			next_bot-=1
			nick="Bot%d" % -next_bot
		if join(next_bot,nick,"")!="": return false
		var bot=players[next_bot]
		bot.bot=true
		if slot>=0:
			bot.team=slot%2
			bot.seat=slot/2
			bot.role=ROLES[bot.seat]
			for id in players:
				var other=players[id]
				if id!=next_bot and other.team==bot.team:
					bot.role=ROLES[1-ROLES.find(other.role)]
					break
		next_bot-=1
		return true
	if not players.has(target) or not players[target].get("bot",false): return false
	if action in ["team","role"]: return act(target,action,version)
	if action!="remove": return false
	players.erase(target)
	revision+=1
	return true

func disconnected(id: int, remove: bool):
	if phase in ["playing","paused"]:
		phase="paused"
		players[id].offline=true
		if remove:
			reserved[players[id].nick.to_lower()]=players[id]
			players.erase(id)
		revision+=1
	else:
		if remove: players.erase(id)
		else: players[id].offline=true
		reset()

func recovered(id: int):
	players[id].offline=false
	revision+=1
	if phase=="paused" and complete(players): phase="playing"

static func valid(name: String) -> bool:
	return Nickname.valid(name)

func join(id: int, nick: String, ip: String, preferred: Dictionary = {}) -> String:
	return admit(id,nick,ip,preferred).get("reason","")

func admit(id: int, nick: String, ip: String, preferred: Dictionary = {}) -> Dictionary:
	if not valid(nick):
		return {code="SALA-101",reason="Use de 3 a 16 letras ou números."}
	if phase == "paused" and reserved.has(nick.to_lower()):
		players[id]=reserved[nick.to_lower()]
		reserved.erase(nick.to_lower())
		players[id].ip=ip
		recovered(id)
		return {}
	if phase not in ["lobby","paused"]:
		return {code="SALA-102",reason="A sala já iniciou a preparação."}
	if players.has(id):
		return {}
	for key in players.keys():
		var p = players[key]
		if p.nick.nocasecmp_to(nick) == 0:
			if not p.offline:
				return {code="SALA-103",reason="Apelido em uso. Escolha outro no menu."}
			players.erase(key)
			p.ip = ip
			p.offline = false
			players[id] = p
			recovered(id)
			return {}
	if phase=="paused":
		return {code="SALA-104",reason="Partida pausada. Use o apelido original para voltar."}
	if players.size() >= 4:
		return {code="SALA-105",reason="Sala cheia."}
	# Preenche a primeira combinação livre, inclusive após trocas ou remoções.
	var slot := 0
	for candidate in 4:
		if not players.values().any(func(p): return p.team==candidate%2 and p.role==ROLES[candidate/2]):
			slot=candidate
			break
	players[id] = {nick=nick, ip=ip, team=slot%2, seat=free_seat(slot%2), role=ROLES[slot/2], offline=false}
	var saved := Skills.profile_allocations(preferred)
	if not saved.is_empty(): players[id].skills=saved
	revision += 1
	return {}

static func has_required_roles(roster: Dictionary) -> bool:
	if roster.size()!=4: return false
	var slots := {}
	for p in roster.values():
		if p.team not in [0,1] or p.role not in ROLES:
			return false
		slots[[p.team,p.role]] = true
	return slots.size()==4

static func complete(roster: Dictionary) -> bool:
	if not has_required_roles(roster): return false
	for p in roster.values():
		if p.offline: return false
	return true

func act(id: int, action: String, version: int, payload: Dictionary = {}) -> bool:
	if not players.has(id) or players[id].offline:
		return false
	if action == "cancel" and phase == "countdown" and version == revision:
		reset()
		return true
	if phase != "lobby" or version != revision:
		return false
	var p = players[id]
	match action:
		"team":
			p.seat=free_seat(1-p.team)
			p.team=1-p.team
		"role": p.role = ROLES[1-ROLES.find(p.role)]
		"skills":
			if payload.get("role")!=p.role or not Skills.valid(p.role,payload.get("ranks")): return false
			if not p.has("skills"): p.skills={}
			p.skills[p.role]=payload.ranks.duplicate()
		"start":
			if id != 1 or not complete(players):
				return false
			phase = "countdown"
			round_id += 1
		_: return false
	revision += 1
	return true

func reset():
	phase = "lobby"
	ready.clear()
	revision += 1

func confirm(id: int, token: int) -> bool:
	if phase != "loading" or token != round_id or not players.has(id) or ready.has(id):
		return false
	ready[id] = true
	if ready.size() == 4 and complete(players):
		phase = "playing"
	return true
