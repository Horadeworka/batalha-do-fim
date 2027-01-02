extends Node

signal changed
signal opened
signal closed(reason: String)
signal problem(error_id: String, subject: String, reason: String, log_text: String)
const Sala = preload("sala.gd")
const MatchState = preload("../partida/partida.gd")
var port := 38427
const Catalog = preload("res://src/balanceamento/catalogo.tres")
# Inclui estoque e efeitos de pergaminhos nos quadros de combate.
const PROTOCOL_VERSION = "7"
var balance_version := PROTOCOL_VERSION + "/" + Catalog.signature()
var preferred_skills := {}
const SILENCE_MS = 3000
const TIMEOUT_MS = 10000
var lan := preload("lan.gd").new()
var room := Sala.new()
var peer: ENetMultiplayerPeer
var host := false
var searching := false
var joining := false
var active := false
var pending := false
var nick := ""
var host_nick := ""
var code := ""
var notice := ""
var me := 1
var deadline := 0
var next_ping := 0
var seen := {}
var countdown := 0
var game: MatchState
var ack_at := 0
var elapsed := 0
var lost := false
var leaving := false
var remote_ip := ""
var attempt_started := 0
var awaiting_reply := false

func _diagnostic(step: String, err := OK, discovery := false) -> String:
	var lines := PackedStringArray(["Etapa: "+step,"IP local: "+(lan.ip if lan.ip else "indisponível")])
	if discovery:
		lines.append("Descoberta LAN • UDP %d" % lan.port)
	else:
		lines.append("Servidor ENet: %s  •  UDP %d" % [remote_ip if remote_ip else lan.ip,port])
		if code!="": lines.append("ID da sala: "+code)
		if joining: lines.append("Tempo da tentativa: %d ms" % (Time.get_ticks_msec()-attempt_started))
	if err!=OK: lines.append("Godot: %s (%d)" % [error_string(err),err])
	return "\n".join(lines)

func _ready():
	multiplayer.connected_to_server.connect(_connected)
	multiplayer.connection_failed.connect(_failed)
	multiplayer.server_disconnected.connect(_lost.bind(true))
	multiplayer.peer_disconnected.connect(_disconnect)
	multiplayer.peer_connected.connect(_incoming)

func stop():
	lan.close()
	remote_ip=""
	code=""
	awaiting_reply=false
	searching = false
	joining = false
	active = false
	host = false
	pending = false
	lost = false
	_clear_match()
	ack_at = 0
	seen.clear()
	room = Sala.new()
	if peer:
		multiplayer.multiplayer_peer = OfflineMultiplayerPeer.new()
		peer.close()
		peer = null

func leave():
	if leaving:
		return
	if active and not lost:
		leaving = true
		lan.close()
		if host:
			_finish.rpc("O anfitrião fechou a sala.","SALA-201")
		else:
			_depart.rpc_id(1)
		peer.host.flush()
		# ENet descarta pacotes pendentes se o transporte for fechado no mesmo quadro.
		await get_tree().create_timer(0.25).timeout
		leaving = false
	stop()

func create(name_input: String):
	if peer or not Sala.valid(name_input):
		return
	nick = name_input
	peer = ENetMultiplayerPeer.new()
	var bound := lan.open(true)
	if lan.ip=="":
		lan.ip="127.0.0.1"
		bound=true
	if bound:
		peer.set_bind_ip(lan.ip)
	var err := peer.create_server(port,16) if bound else lan.last_error
	if err != OK:
		var log_text := _diagnostic("Abrir servidor" if bound else "Abrir descoberta",err,not bound)
		stop()
		report("Verifique a rede e as portas UDP. Tente criar novamente.")
		problem.emit("LAN-102" if bound else "LAN-101","Não foi possível criar a sala",notice,log_text)
		return
	host = true
	active = true
	me = 1
	host_nick = nick
	code = Crypto.new().generate_random_bytes(8).hex_encode()
	multiplayer.server_relay = false
	multiplayer.multiplayer_peer = peer
	room.join(1,nick,lan.ip,preferred_skills)
	notice = "Sem rede LAN. Sala local disponível para testes com bots." if lan.ip=="127.0.0.1" else ""
	opened.emit()

func search(name_input: String):
	if joining or active or not Sala.valid(name_input):
		return
	nick = name_input
	searching = lan.open(false)
	elapsed = Time.get_ticks_msec() + 2300
	report("Procurando salas…" if searching else "Rede indisponível. Verifique a conexão e atualize.")
	if not searching:
		problem.emit("LAN-103","Falha ao buscar salas",notice,_diagnostic("Abrir descoberta",lan.last_error,true))

func connect_room(key: String):
	if joining or not searching:
		return
	if not lan.rooms.has(key):
		problem.emit("LAN-105","Não foi possível entrar na sala","O anúncio expirou. Atualize a busca e tente novamente.","ID da sala: "+key)
		return
	code = key
	remote_ip=lan.rooms[key].ip
	attempt_started=Time.get_ticks_msec()
	awaiting_reply=false
	joining = true
	deadline = attempt_started + 5000
	peer = ENetMultiplayerPeer.new()
	peer.set_bind_ip(lan.ip)
	var err := peer.create_client(remote_ip, port)
	if err != OK:
		_connection_error("LAN-201","O cliente de rede não pôde ser iniciado. Verifique a conexão local.","Criar cliente ENet",err)
		return
	multiplayer.multiplayer_peer = peer
	report("Conectando…")

func report(msg: String):
	notice = msg
	if game and room.phase in ["playing","paused"]:
		game.state(room.players,room.revision,lost or room.phase=="paused",msg)
	changed.emit()

func _failed():
	_connection_error("LAN-202","O ENet não conseguiu estabelecer a conexão com o anfitrião. Confira o endereço e atualize a busca.","Conectar ao servidor")

func _connection_error(error_id: String, reason: String, step: String, err := OK):
	if not joining: return
	var log_text := _diagnostic(step,err)
	stop()
	problem.emit(error_id,"Não foi possível entrar na sala",reason,log_text)
	search(nick)
	report(reason)

func _connected():
	if joining:
		me = multiplayer.get_unique_id()
		awaiting_reply=true
		var err := rpc_id(1,&"_join",code,nick,balance_version,preferred_skills)
		if err!=OK: _connection_error("LAN-203","Não foi possível enviar o pedido de entrada.","Enviar pedido",err)

func _incoming(id: int):
	if host:
		seen[id] = Time.get_ticks_msec()

func _lost(disconnected := false):
	if leaving:
		return
	if joining:
		_connection_error("LAN-204","A conexão foi encerrada antes de o anfitrião confirmar sua entrada.","Aguardar confirmação")
	elif active and not lost:
		lost = true
		report("Anfitrião sem resposta. Aguardando reconexão…")
		var step := "Desconexão ENet" if disconnected else "Aguardar resposta"
		var details := _diagnostic(step)+"\nFase: %s\nSem dados há %d ms" % [room.phase,Time.get_ticks_msec()-seen[1]]
		var reason := "O ENet encerrou a conexão com o anfitrião." if disconnected else "O anfitrião deixou de responder. O jogo tentará retomar a comunicação."
		problem.emit("LAN-305" if disconnected else "LAN-301","Conexão interrompida",reason,details)

func _disconnect(id: int):
	if host and not leaving and room.players.has(id):
		_mark(id,true)

@rpc("authority","reliable")
func _finish(reason: String, error_id := "SALA-200"):
	if joining:
		_connection_error(error_id,reason,"Entrada recusada pelo anfitrião")
		return
	var log_text := _diagnostic("Sessão encerrada")
	stop()
	closed.emit(reason)
	problem.emit(error_id,"Conexão com a sala encerrada",reason,log_text)

@rpc("any_peer","reliable")
func _join(key: String, name_input: String, version: String = "", preferred: Dictionary = {}):
	if not host or leaving:
		return
	var id := multiplayer.get_remote_sender_id()
	var error := {code="SALA-106",reason="A sala foi encerrada."}
	var old_ids := room.players.keys()
	if code == key and version!=balance_version:
		error={code="SALA-107",reason="Balanceamento incompatível. Atualize o jogo para a mesma versão do anfitrião e tente novamente."}
	elif code == key:
		error = room.admit(id,name_input,peer.get_peer(id).get_remote_address(),preferred)
	if not error.is_empty():
		_finish.rpc_id(id,error.reason,error.code)
	else:
		for old_id in old_ids:
			if not room.players.has(old_id) and multiplayer.get_peers().has(old_id):
				_finish.rpc_id(old_id,"Seu apelido reconectou em outra sessão.","SALA-202")
		seen[id] = Time.get_ticks_msec()
		_sync()

@rpc("any_peer","reliable")
func _depart():
	if host:
		var id := multiplayer.get_remote_sender_id()
		if room.players.has(id):
			_remove(id)

func _remove(id: int):
	var name_left = room.players[id].nick
	var loading := room.phase=="loading"
	seen.erase(id)
	room.disconnected(id,true)
	_sync(name_left + " saiu da sala.")
	if loading: _notify_room("SALA-301",name_left+" saiu durante o carregamento. O início foi cancelado.","Carregamento")

func _mark(id: int, offline: bool):
	if room.players[id].offline == offline:
		return
	if offline: room.disconnected(id,false)
	else: room.recovered(id)
	_sync(room.players[id].nick + (" sem resposta." if offline else " reconectou."))
	if offline: _notify_room("LAN-302",notice,"Conexão com participante")

func _notify_room(error_id: String, reason: String, step: String):
	_room_error(reason,step,error_id)
	for id in multiplayer.get_peers():
		if room.players.has(id) and not room.players[id].offline:
			_room_error.rpc_id(id,reason,step,error_id)

func edit_bot(action: String, target: int, version: int, slot := -1):
	if host and active and not leaving:
		if room.edit_bot(me,action,target,version,slot): _sync()
		else: problem.emit("SALA-401","Falha ao alterar bot","Confira as vagas e a composição atual da sala.",_diagnostic("Editar bot: "+action))

func act(action: String, payload: Dictionary = {}):
	if not active or pending or lost:
		return
	if host:
		_apply(1,action,room.revision,payload)
	else:
		pending = true
		var error := rpc_id(1,&"_request",action,room.revision,payload)
		if error!=OK:
			pending=false
			problem.emit("SALA-403","Pedido não enviado","Confira a conexão com a sala e tente novamente.",_diagnostic("Alterar sala: "+action,error))
		changed.emit()

@rpc("any_peer","reliable")
func _request(action: String, version: int, payload: Dictionary):
	if host:
		_apply(multiplayer.get_remote_sender_id(),action,version,payload)

func _apply(id: int, action: String, version: int, payload: Dictionary):
	if not room.players.has(id) or room.phase in ["playing","paused"]:
		return
	var ok := room.act(id,action,version,payload)
	if ok and action == "start":
		deadline = Time.get_ticks_msec()+5000
		countdown = 5
	var msg := "Início cancelado." if ok and action == "cancel" else ""
	if not ok:
		msg = "A sala mudou. Confira e tente novamente."
		var error_id := "SALA-402" if version!=room.revision else "SALA-403"
		if id==1: problem.emit(error_id,"Pedido recusado",msg,_diagnostic("Alterar sala: "+action))
		elif multiplayer.get_peers().has(id): _room_error.rpc_id(id,msg,"Alterar sala: "+action,error_id)
	_sync(msg,id)

@rpc("authority","reliable")
func _room_error(reason: String, step: String, error_id := "SALA-400"):
	if active and not leaving: problem.emit(error_id,"Falha na sala",reason,_diagnostic(step))

func _sync(msg := "", response := 0):
	for id in multiplayer.get_peers():
		if room.players.has(id):
			_snapshot.rpc_id(id,code,host_nick,room.players,room.phase,room.revision,room.round_id,room.ready,countdown,msg,response)
	_update(msg)

@rpc("authority","reliable")
func _snapshot(key: String, creator: String, players: Dictionary, phase: String, revision: int, token: int, ready: Dictionary, seconds: int, msg: String, response: int):
	if leaving or key != code or not players.has(me) or revision < room.revision:
		return
	seen[1] = Time.get_ticks_msec()
	lost = false
	host_nick = creator
	room.players = players
	room.phase = phase
	room.revision = revision
	room.round_id = token
	room.ready = ready
	countdown = seconds
	if response == me or phase != "lobby":
		pending = false
	if joining:
		joining = false
		searching = false
		lan.close()
		active = true
		opened.emit()
	_update(msg)

func _clear_match():
	if game:
		remove_child(game)
		game.queue_free()
		game=null

func _update(msg: String):
	if room.phase in ["loading","playing","paused"] and not game:
		game=MatchState.new(code,room.round_id,room.players,me)
		game.submit.connect(_send_action)
		game.deliver.connect(_deliver)
		game.exit_requested.connect(func(): _exit_game.call_deferred())
		add_child(game)
	if room.phase == "loading":
		if game.is_node_ready() and not room.ready.has(me) and ack_at == 0:
			ack_at = Time.get_ticks_msec()+100
	else:
		ack_at = 0
		if room.phase=="lobby": _clear_match()
	report(msg)

func _exit_game():
	if leaving: return
	await leave()
	closed.emit("")

func _send_action(key: String, epoch: int, action: Dictionary):
	if not lost and not leaving: _action.rpc_id(1,key,epoch,action)

func _deliver(id: int, key: String, packet: Dictionary):
	if not leaving and multiplayer.get_peers().has(id):
		_frame.rpc_id(id,key,packet)

@rpc("any_peer","reliable")
func _action(key: String, epoch: int, action: Dictionary):
	if host and game and not leaving:
		var id := multiplayer.get_remote_sender_id()
		if game.receive(id,key,epoch,action):
			seen[id] = Time.get_ticks_msec()

@rpc("authority","reliable")
func _frame(key: String, packet: Dictionary):
	if game and key==game.token and not leaving:
		_host_activity()
		game.consume(packet)

@rpc("any_peer","reliable")
func _confirm(token: int):
	if host and room.confirm(multiplayer.get_remote_sender_id(),token):
		seen[multiplayer.get_remote_sender_id()] = Time.get_ticks_msec()
		_sync()

@rpc("any_peer","unreliable")
func _pulse():
	var id := multiplayer.get_remote_sender_id()
	if host and room.players.has(id):
		seen[id] = Time.get_ticks_msec()
		_mark(id,false)
	elif not host and id == 1 and active:
		_host_activity()

func _host_activity():
	seen[1] = Time.get_ticks_msec()
	if lost:
		lost = false
		report("")

func _process(_delta):
	if leaving:
		return
	var now := Time.get_ticks_msec()
	if host or (searching and not joining):
		var offer := {}
		if host and room.phase in ["lobby","paused"] and (room.players.size()<4 or room.players.values().any(func(p): return p.offline)):
			offer = {id=code,nick=host_nick}
		var result := lan.poll(now,host,offer)
		if searching:
			if result < 0:
				searching = false
				report("Falha de rede. Atualize a busca.")
				problem.emit("LAN-104","Falha ao buscar salas",notice,_diagnostic("Enviar consulta LAN",lan.last_error,true))
			elif result or (elapsed and now >= elapsed):
				elapsed = 0
				report("Nenhuma sala encontrada." if lan.rooms.is_empty() else "")
	if joining and now >= deadline:
		var step := "Aguardar confirmação" if awaiting_reply else "Conectar ao servidor"
		var reason := "O anfitrião não confirmou sua entrada em 5 segundos." if awaiting_reply else "O servidor não respondeu em 5 segundos."
		_connection_error("LAN-206" if awaiting_reply else "LAN-205",reason+" Atualize a busca e tente novamente.",step,ERR_TIMEOUT)
	if not active:
		return
	if now >= next_ping:
		next_ping = now + 300
		if host:
			_pulse.rpc()
		elif peer.get_connection_status() == MultiplayerPeer.CONNECTION_CONNECTED:
			_pulse.rpc_id(1)
	if host:
		for id in seen.keys():
			var age = now - seen[id]
			if age >= TIMEOUT_MS:
				if room.players.has(id):
					if multiplayer.get_peers().has(id):
						_finish.rpc_id(id,"Você foi removido por falta de resposta.","LAN-303")
					_remove(id)
					continue
				else:
					seen.erase(id)
				if multiplayer.get_peers().has(id):
					peer.disconnect_peer(id)
			elif age >= SILENCE_MS and room.phase != "loading" and room.players.has(id):
				_mark(id,true)
		if room.phase == "countdown":
			var seconds := ceili((deadline-now)/1000.0)
			if seconds <= 0:
				room.phase = "loading"
				deadline = now+10000
				_sync()
			elif seconds != countdown:
				countdown = seconds
				_sync()
		elif room.phase == "loading" and now >= deadline:
			room.reset()
			_sync("Tempo de carregamento esgotado. Tente novamente.")
			_notify_room("SALA-302",notice,"Carregamento")
	else:
		var silence = now - seen[1]
		if silence >= TIMEOUT_MS:
			_finish("Conexão com o anfitrião perdida.","LAN-304")
			return
		if silence >= SILENCE_MS and room.phase != "loading" and not lost:
			_lost()
	if ack_at and now >= ack_at:
		ack_at = 0
		if host:
			for id in room.players:
				if room.players[id].get("bot",false):
					room.confirm(id,room.round_id)
			if room.confirm(1,room.round_id):
				_sync()
		elif not lost:
			_confirm.rpc_id(1,room.round_id)
