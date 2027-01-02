extends Node

# Porta de transporte. A sessão fornece a identidade do remetente.
signal submit(token: String, epoch: int, action: Dictionary)
signal deliver(id: int, token: String, packet: Dictionary)
signal exit_requested
const Battle = preload("combate.gd")
const Estate = preload("feudo.gd")
const Bots = preload("bots.gd")
const Skills = preload("../balanceamento/habilidades.gd")
var bots: Bots
const Overlay = preload("../ui/partida.gd")
var token: String
var roster: Dictionary
var me: int
var team: int
var manager: bool
var epoch := 0
var running := false
var started := false
var at_home := false
var battle := Battle.new()
var estate: Estate
var overlay := Overlay.new()
var stage := CanvasLayer.new()
var saves := [{},{}]
var summaries := ["Aguardando o feudo…","Aguardando o feudo…"]
var send_time := 0.0
var save_time := 0.0
var restored := false
var full_needed := true

func _init(room: String, generation: int, players: Dictionary, local_id: int):
	token="%s/%d" % [room,generation]
	roster=players.duplicate(true)
	me=local_id
	team=roster[me].team
	manager=roster[me].role=="MngPlayer"
	at_home=manager
	for player in roster.values():
		if player.role=="CombatPlayer":
			battle.model.setup_skills(player.team,Skills.effects(player))

func _ready():
	stage.layer=3
	add_child(stage)
	battle.mount(stage,team,manager,_submit)
	if me==1:
		bots=Bots.new(stage,roster)
	if manager:
		estate=Estate.new()
		estate.mount(stage,false,Skills.effects(roster[me]))
	add_child(overlay)
	overlay.toggle_requested.connect(_toggle)
	overlay.exit_requested.connect(exit_requested.emit)
	_present()

func _toggle():
	if not running or not manager: return
	at_home=not at_home
	_present()

func _present():
	overlay.visible=started
	stage.visible=started
	battle.present(started and not at_home,running)
	if estate: estate.present(started and at_home,running)
	overlay.layout(team,manager,at_home,me==1)

func state(players: Dictionary, revision: int, paused: bool, reason: String):
	roster=players.duplicate(true)
	if epoch != revision:
		battle.cancel_pending_formation()
		battle.finish_split(false)
		battle.finish_scroll(true)
	epoch=revision
	started=true
	running=not paused and battle.winner<0
	full_needed=true
	if battle.winner<0:
		overlay.show_status(("Partida pausada\n"+reason) if paused else "")
	_present()
	if me==1 and running: broadcast()

func accepts(source: int, role: String, match_token: String) -> bool:
	return running and token==match_token and roster.has(source) and not roster[source].offline and roster[source].role==role

func _submit(action: Dictionary):
	if not running: return
	if me==1: receive(me,token,epoch,action)
	else: submit.emit(token,epoch,action)

func receive(source: int, key: String, version: int, action: Dictionary) -> bool:
	if me!=1 or version!=epoch: return false
	if action.get("op")=="estate":
		if not accepts(source,"MngPlayer",key): return false
		var side=roster[source].team
		var data=action.get("data")
		if not Estate.valid(data): return false
		var previous: Dictionary=saves[side].get("sent",{})
		for kind in previous:
			if not data.sent.has(kind): return false
		for kind in data.sent:
			var n=data.sent[kind]
			if not Battle.TROOPS.has(kind) or not n is int or n<previous.get(kind,0) or n-previous.get(kind,0)>data.get("next",0): return false
		for kind in data.sent:
			battle.reinforce(side,kind,data.sent[kind]-previous.get(kind,0))
		saves[side]=data
		summaries[side]=data.summary
		return true
	if not accepts(source,"CombatPlayer",key): return false
	if not battle.execute(roster[source].team,action):
		var reason := "Confira o pergaminho, a área da batalha e a renovação do campo." if action.get("op")=="scroll" else Battle.REJECTED
		_send(source,{error=reason,error_id=Battle.error_id(action)})
		return false
	if not roster[source].get("bot",false):
		if action.op=="form":
			_send(source,{frame=battle.snapshot(false),formed=battle.last_group,counts=action.counts})
		elif action.op=="split_order":
			_send(source,{frame=battle.snapshot(false),split_applied=true})
		elif action.op=="scroll":
			_send(source,{frame=battle.snapshot(false),scroll_cast=true})
	return true

func _send(id: int, packet: Dictionary):
	if roster[id].get("bot",false): return
	if id==me: consume(packet)
	else: deliver.emit(id,token,packet)

func broadcast():
	var frame=battle.snapshot(full_needed)
	for id in roster:
		if roster[id].offline or roster[id].get("bot",false): continue
		var side=roster[id].team
		var packet={frame=frame,summary=summaries[side],resources=Estate.totals(saves[side])}
		if full_needed and roster[id].role=="MngPlayer":
			packet.restore=saves[side]
		_send(id,packet)
	full_needed=false

func consume(packet: Dictionary):
	if packet.has("error"):
		if packet.get("error_id") == Battle.ORDER_ERRORS.form: battle.cancel_pending_formation()
		if packet.get("error_id") == Battle.ORDER_ERRORS.split_order: battle.finish_split(false)
		if packet.get("error_id") == Battle.ORDER_ERRORS.scroll: battle.finish_scroll(false)
		overlay.warn(packet.get("error_id","COMB-100"),packet.error)
		return
	if me!=1: battle.display(packet.frame)
	if packet.has("formed"): battle.formed(packet.formed,packet.counts)
	if packet.get("split_applied",false): battle.finish_split(true)
	if packet.get("scroll_cast",false): battle.finish_scroll(true)
	if packet.has("summary") and packet.has("resources"):
		battle.show_estate(packet.summary,packet.resources)
	if estate:
		if packet.has("restore") and not restored:
			estate.restore(packet.restore)
			restored=true
		estate.rewards(battle.benefits(team))
		estate.sync_day_time(battle.model.elapsed)
	if battle.winner>=0:
		running=false
		overlay.show_status("Vitória do Time %s\nO portão inimigo caiu." % ["Azul","Vermelho"][battle.winner])
		_present()

func _process(delta):
	if not running: return
	if estate:
		save_time-=delta
		if save_time<=0:
			save_time=0.35
			_submit({op="estate",data=estate.save()})
	if me==1:
		bots.advance(delta,battle,_bot_action)
		battle.advance(delta)
		send_time-=delta
		if send_time<=0 or battle.winner>=0:
			send_time=0.1
			broadcast()

func _bot_action(id: int, action: Dictionary) -> bool:
	return bots.controls(id) and receive(id,token,epoch,action)
