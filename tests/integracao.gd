extends SceneTree

const SessionGame = preload("../src/partida/partida.gd")
const Sala = preload("../src/sessao/sala.gd")

func _initialize():
	run.call_deferred()

func test_barracks():
	var battle = preload("../src/partida/combate.gd").new()
	var client = preload("../src/partida/combate.gd").new()
	var troops = battle.Game.T
	var counts = troops.empty_counts()
	for unit in troops.CATALOG.units:
		if unit.id == "worker": continue
		var k = battle.TROOPS[unit.id]
		assert(counts[k] == 0)
		assert(battle.Game.T.definition(k) == unit)
		battle.reinforce(0,unit.id,1)
		counts[k] = 1
	assert(battle.model.sides[0].stock == counts)
	assert(battle.execute(0,{op="form",counts=counts}))
	var first = battle.model.groups[0].units[0]
	var second = battle.model.groups[0].units[1]
	first.target = second
	var full = battle.snapshot(true)
	client.display(full)
	assert(client.model.groups[0].units[0].target == client.model.groups[0].units[1])
	first.target = null
	client.display(battle.snapshot(false))
	assert(client.model.groups[0].units[0].target == null)
	for soldier in client.model.groups[0].units:
		counts[soldier.kind] -= 1
	assert(counts == troops.empty_counts())
	battle.view.free()
	client.view.free()
	print("QUARTEL OK")

func run():
	# O teste de áudio cobre a reprodução. Aqui os cliques validam apenas a integração.
	var audio = root.get_node("AudioUI")
	audio.preferences.set_value(audio.MASTER, "muted", true)
	test_barracks()
	var room=Sala.new()
	for i in range(1,5): room.join(i,"Jogador%d"%i,"local")
	room.act(1,"role",room.revision)
	room.act(3,"role",room.revision)
	var game=SessionGame.new("local",1,room.players,1)
	root.add_child(game)
	game.state(room.players,room.revision,false,"")
	assert(game.manager and game.at_home and game.estate.view.hud.visible)
	var f=game.estate.view
	var battle=game.battle.model
	var formation={op="form",counts=[0,0,1,0,0,0,0,0,0,0]}
	assert(not game.receive(1,game.token,game.epoch,formation))
	assert(not game.receive(3,game.token,game.epoch,{op="estate",data=game.estate.save()}))
	assert(not game.receive(1,game.token,game.epoch,{op="estate",data={}}))
	assert(not game.receive(4,game.token,game.epoch,formation))
	assert(f.barracks_queue.enqueue("spearman")=="")
	f.barracks_queue.advance(1.0)
	assert(f.wood.set_manual(f.worksites,Vector2i(2,2)))
	assert(f.wood.set_manual(f.worksites,Vector2i(6,3)))
	f.assign_idle(0,3)
	f.dispatch()
	for i in 180: f._process(0.1)
	assert(f.dispatched==1 and f.stock[1]>75)
	assert(f.worker_queue.enqueue("worker")=="")
	var saved=bytes_to_var(var_to_bytes(game.estate.save()))
	var action={op="estate",data=saved}
	assert(game.receive(1,game.token,game.epoch,action))
	assert(game.receive(1,game.token,game.epoch,action))
	assert(battle.sides[0].stock[2]==1 and battle.sides[1].stock[2]==0)
	f._process(5)
	game.estate.restore(saved)
	assert(f.worker_queue.reserved==1 and f.worker_queue.orders.size()==1 and f.dispatched==1)
	assert(not game.receive(3,"local/0",game.epoch,formation))
	assert(not game.receive(3,game.token,game.epoch-1,formation))
	assert(game.receive(3,game.token,game.epoch,formation))
	var g=battle.groups[0]
	var move={op="order",site=0,ids=[g.units[0].net_id],point=Vector2(168.5,274.25)}
	assert(not game.receive(2,game.token,game.epoch,move))
	assert(game.receive(3,game.token,game.epoch,move))
	assert(g.units[0].goal==move.point)
	for invalid in [Vector2(-1,0),Vector2(NAN,10),Vector2(INF,0)]:
		var rejected=move.duplicate()
		rejected.point=invalid
		assert(not game.receive(3,game.token,game.epoch,rejected))
		assert(g.units[0].goal==move.point)
	game.battle.reinforce(0,"spearman",1)
	assert(game.receive(3,game.token,game.epoch,formation))
	var detachment_unit=g.units[1]
	var split_order={op="split_order",site=0,group=g.id,ids=[detachment_unit.net_id],point=move.point}
	var confirmations=[]
	game.deliver.connect(func(id,_token,packet):
		if packet.get("split_applied",false): confirmations.append(id))
	assert(not game.receive(2,game.token,game.epoch,split_order))
	assert(game.receive(3,game.token,game.epoch,split_order))
	assert(confirmations==[3] and battle.groups.size()==2 and g.units.size()==1)
	assert(battle.groups.back().units==[detachment_unit] and detachment_unit.goal==move.point)
	assert(not game.receive(3,game.token,game.epoch,split_order) and battle.groups.size()==2)
	var send={op="send",site=2,group=g.id}
	assert(not game.receive(2,game.token,game.epoch,send))
	assert(game.receive(3,game.token,game.epoch,send))
	var scroll := {op="scroll",site=0,kind=battle.Scrolls.Kind.BURN,point=Vector2(530,430)}
	assert(not game.receive(1,game.token,game.epoch,scroll))
	assert(game.receive(3,game.token,game.epoch,scroll))
	assert(not game.receive(3,game.token,game.epoch,scroll))
	assert(battle.scroll_stock[0][battle.Scrolls.Kind.BURN]==0 and battle.sites[0].arena.scrolls.active.size()==1)
	battle.elapsed=240.0
	game.broadcast()
	assert(f.match_day_time==240.0 and f.hud.day_clock.elapsed==240.0)
	game.state(room.players,room.revision+1,true,"queda")
	assert(not game.receive(3,game.token,game.epoch,formation))
	assert(not game.running and not f.can_process())
	game._process(5.0)
	assert(battle.elapsed==240.0 and f.hud.day_clock.elapsed==240.0)
	game.state(room.players,room.revision+2,false,"")
	battle.sides[0].gold=200
	battle.sides[0].worker=1
	battle.sides[0].quarry=true
	var before=f.units.size()
	game.broadcast()
	game.broadcast()
	assert(f.economy.gold==200 and f.units.size()==before+1 and f.quarry_bonus)
	battle.winner=0
	game.broadcast()
	assert(not game.running and "Azul" in game.overlay.result.text)
	game.free()
	var client=SessionGame.new("local",1,room.players,3)
	root.add_child(client)
	client.state(room.players,room.revision,false,"")
	var report=client.overlay
	var view=client.battle.view
	client.consume({frame=client.battle.snapshot(true),summary=saved.summary,resources=client.Estate.totals(saved)})
	assert(not report.toggle.visible and not view.allied_report.is_visible_in_tree())
	view.set_sidebar_tab(view.SidebarTab.ESTATE)
	assert(view.allied_report.is_visible_in_tree() and view.can_process())
	assert(view.allied_report.inventory.amounts()[0]==saved.stock[0])
	assert(view.allied_report.summary.text==saved.summary)
	client.state(room.players,room.revision+1,true,"queda")
	assert(not view.can_process())
	client.state(room.players,room.revision+2,false,"")
	view.set_sidebar_tab(view.SidebarTab.RECRUIT)
	assert(not view.allied_report.is_visible_in_tree() and view.can_process())
	client.free()
	var remote_manager=SessionGame.new("local",1,room.players,4)
	# O cliente usa o relógio projetado, independentemente do relógio das filas locais.
	root.add_child(remote_manager)
	remote_manager.state(room.players,room.revision,false,"")
	var remote_frame=remote_manager.battle.snapshot(true)
	remote_frame.elapsed=180.0
	remote_manager.consume({frame=remote_frame})
	assert(remote_manager.estate.view.match_day_time==180.0)
	assert(remote_manager.estate.view.hud.day_clock.elapsed==180.0)
	remote_manager.free()
	var next=SessionGame.new("local",2,room.players,1)
	root.add_child(next)
	assert(next.battle.model.groups.is_empty() and next.estate.view.dispatched==0)
	next.free()
	print("INTEGRAÇÃO OK")
	quit()
