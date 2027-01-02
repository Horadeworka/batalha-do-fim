extends SceneTree
const Game=preload("res://src/Combate/modelo/match.gd")
func _initialize():
	call_deferred("run")

func click(view,cell,mouse:=MOUSE_BUTTON_LEFT,ctrl:=false):
	var event=InputEventMouseButton.new()
	event.ctrl_pressed=ctrl
	event.pressed=true
	event.position=cell.get_center()
	event.button_index=mouse
	view._input(event)

func game_input_test(view):
	view.game.sides[0].receive([32,32,0,0,0,0,0,0,0,0])
	var grid=view.picker
	click(view,grid.reserve_cell(6))
	assert(grid.selected.is_empty())
	click(view,grid.reserve_cell(0))
	click(view,grid.reserve_cell(1))
	click(view,grid.reserve_cell(0))
	assert(grid.selected==[0,1,0])
	click(view,grid.member_cell(0))
	assert(grid.selected==[1,0])
	click(view,grid.reserve_cell(1),MOUSE_BUTTON_RIGHT)
	click(view,grid.reserve_cell(1),MOUSE_BUTTON_RIGHT)
	assert(grid.selected==[0] and view.draft[1]==0)
	for i in 29: click(view,grid.reserve_cell(0))
	for i in 8: click(view,grid.reserve_cell(1))
	assert(grid.selected.size()==32 and grid.member_cell(31).end.y<666)
	assert(view.draft[0]==30 and view.draft[1]==2)
	assert(not view.game.form(0,[33,0,0,0,0,0,0,0,0,0]))

func test_hold_to_add() -> void:
	var battle=preload("res://src/partida/combate.gd").new()
	var view=battle.view
	root.add_child(view)
	view.attach(battle.model,0,false)
	var spearman: int = battle.TROOPS.spearman
	var other: int = battle.TROOPS.fencer
	battle.reinforce(0,"spearman",15)
	battle.reinforce(0,"fencer",64)
	var cell: Rect2 = view.picker.reserve_cell(spearman)
	click(view,cell)
	view._process(0.31)
	assert(view.draft[spearman]==1)
	view._process(0.03)
	assert(view.draft[spearman]==2)
	view._process(0.30)
	var early: int = view.draft[spearman]
	view._process(0.30)
	var later: int = view.draft[spearman]
	assert(early>2 and later-early>early-2)
	var release := InputEventMouseButton.new()
	release.button_index=MOUSE_BUTTON_LEFT
	release.position=cell.get_center()
	view._input(release)
	view._process(1.0)
	assert(view.draft[spearman]==later)

	click(view,cell)
	view._process(2.0)
	assert(view.draft[spearman]==15 and battle.model.sides[0].stock[spearman]==15)
	click(view,view.picker.reserve_cell(other))
	view._process(2.0)
	assert(view.picker.selected.size()==Game.CAPACITY and view.draft[spearman]==15)

	view.clear_draft()
	click(view,cell)
	var motion := InputEventMouseMotion.new()
	motion.position=view.picker.reserve_cell(other).get_center()
	view._input(motion)
	view._process(1.0)
	assert(view.draft[spearman]==1 and view.draft[other]==0)
	click(view,cell)
	battle.present(true,false)
	battle.present(true,true)
	view._process(1.0)
	assert(view.draft[spearman]==2)
	click(view,cell,MOUSE_BUTTON_RIGHT)
	view._process(1.0)
	assert(view.draft[spearman]==1)
	view.free()
	print("ADIÇÃO CONTÍNUA OK")

func test_capture():
	var sim=Game.new()
	for side in 2:
		sim.sides[side].receive([1,0,0,0,0,0,0,0,0,0])
		var group=sim.form(side,[1,0,0,0,0,0,0,0,0,0])
		sim.send(group,7)
		group.pos=Game.POS[7]
	sim.tick(0.05)
	var site=sim.sites[7]
	assert(site.contested and site.locked==0)
	var attacker=sim.groups[1].units[0]
	var defender=sim.groups[0].units[0]
	site.arena.place(attacker,Vector2i(1,9))
	attacker.delay=0
	defender.hp=1
	sim.tick(0.05)
	assert(site.locked==30 and not site.contested and site.progress==0)
	assert(sim.sides[1].stock[6]==3 and sim.sides[0].stock[6]==0)
	sim.tick(0.05)
	assert(sim.sides[1].stock[6]==3)
	sim.send(sim.groups[0],3)
	sim.groups[0].pos=Game.POS[3]
	for i in 199: sim.tick(0.05)
	assert(sim.sites[3].locked==0)
	sim.tick(0.05)
	assert(sim.sites[3].locked==30)

func test_orders():
	var battle=preload("res://src/partida/combate.gd").new()
	var client=preload("res://src/partida/combate.gd").new()
	var view=battle.view
	root.add_child(view)
	view.attach(battle.model,0,false)
	view.intent.connect(func(cmd): assert(battle.execute(0,cmd)))
	var game=battle.model
	battle.reinforce(0,"spearman",6)
	var counts=Game.T.empty_counts()
	counts[2]=2
	for i in 3: assert(battle.execute(0,{op="form",counts=counts}))
	assert(game.groups.size()==1 and game.groups[0].units.size()==6)
	for i in 2:
		var ids=game.groups[0].units.slice(0,2).map(func(u): return u.net_id)
		assert(battle.execute(0,{op="split",group=game.groups[0].id,site=0,ids=ids}))
	await process_frame
	await process_frame
	key(view,KEY_1)
	assert(view.chosen==game.groups[0])
	await process_frame
	key(view,KEY_2)
	assert(view.chosen==game.groups[1] and game.groups.size()==3)
	await process_frame
	click(view,Rect2(Game.POS[0]+Vector2(-105,-9),Vector2.ONE),MOUSE_BUTTON_RIGHT)
	assert(game.groups.size()==2 and game.groups[0].units.size()==4)
	for group in game.groups: game.send(group,2)
	for i in 150: game.tick(0.05)
	assert(game.groups.size()==1 and game.groups[0].units.size()==6)
	view.watch(2)
	var u=game.groups[0].units[0]
	view.selection=[u]
	await process_frame
	await process_frame
	click(view,Rect2(1116,837,296,42))
	assert(view.origin==2)
	await process_frame
	click(view,Rect2(Game.POS[3],Vector2.ONE),MOUSE_BUTTON_RIGHT)
	assert(game.groups.size()==2 and game.groups[1].units==[u])
	assert(game.sites[2].arena.occupied.size()==5 and u.cell==null)
	assert(not game.dispatch(1,2,4,[u.net_id]))
	assert(not game.dispatch(0,2,4,[u.net_id]))
	var site=game.sites[2]
	while site.locked==0: game.tick(0.05)
	assert(site.locked==30 and site.claim==-1 and game.send(game.groups[1],2))
	for i in 599: game.tick(0.05)
	assert(site.locked>0 and site.kind==2)
	game.tick(0.05)
	assert(site.locked==0 and site.kind!=2 and site.spawned==game.elapsed)
	client.display(battle.snapshot(true))
	assert(client.model.sites[2].kind==site.kind and client.model.sites[2].spawned==site.spawned)
	assert(client.model.groups.size()==1 and client.model.groups[0].units.any(func(unit): return unit.net_id==u.net_id))
	view.queue_free()
	client.view.free()
	print("BATALHÕES E CAMPOS OK")

func key(view,code,ctrl=false,pressed=true):
	var event=InputEventKey.new()
	event.keycode=code
	event.pressed=pressed
	event.ctrl_pressed=ctrl
	view._input(event)

func test_shortcuts():
	var battle=preload("res://src/partida/combate.gd").new()
	var client=preload("res://src/partida/combate.gd").new()
	var v=battle.view
	root.add_child(v)
	var game=battle.model
	v.attach(game,1,false)
	v.intent.connect(func(cmd): assert(battle.execute(1,cmd)))
	battle.reinforce(1,"spearman",5)
	game.sides[1].extra=60
	var counts=Game.T.empty_counts()
	counts[2]=1
	for i in 5: assert(battle.execute(1,{op="form",counts=counts}))
	assert(game.groups.size()==1)
	for i in 4:
		assert(game.split(1,game.groups[0].id,1,[game.groups[0].units.front().net_id]))
	key(v,KEY_1)
	for code in [KEY_2,KEY_3,KEY_4]: key(v,code,true)
	assert(game.groups.size()==2 and v.chosen.slot==1 and v.chosen.units.size()==4)
	client.display(battle.snapshot(true))
	assert(client.model.groups[1].slot==5)
	key(v,KEY_5)
	key(v,KEY_TAB)
	await process_frame
	await process_frame
	assert(v.show_fields and v.team==1 and v.chosen.slot==5)
	game.sites[2].locked=5
	click(v,v.Fields.gate(0),MOUSE_BUTTON_RIGHT)
	assert(not v.chosen and game.groups[1].dest==2)
	key(v,KEY_5)
	click(v,v.Fields.gate(1))
	assert(v.chosen and v.chosen.dest==2)
	click(v,v.Fields.gate(1),MOUSE_BUTTON_RIGHT)
	assert(not v.chosen and game.groups[1].dest==3)
	key(v,KEY_TAB,false,false)
	assert(not v.show_fields)
	for i in 7:
		key(v,[KEY_Q,KEY_W,KEY_E,KEY_R,KEY_A,KEY_S,KEY_D][i])
		assert(v.field==(i+2 if i<6 else 0))
	key(v,KEY_ESCAPE)
	assert(v.field==0)
	key(v,KEY_SPACE)
	assert(v.field==-1)
	key(v,KEY_1)
	key(v,KEY_A)
	assert(game.groups[0].dest==1 and v.field==6)
	key(v,KEY_1)
	await process_frame
	await process_frame
	click(v,Rect2(1116,69,296,15))
	assert(v.chosen and v.chosen.dest==1)
	click(v,Rect2(Game.POS[6],Vector2.ONE))
	assert(v.field==6 and game.groups[0].dest==1 and not v.chosen)
	key(v,KEY_1)
	await process_frame
	await process_frame
	click(v,Rect2(Game.POS[6],Vector2.ONE),MOUSE_BUTTON_RIGHT)
	assert(game.groups[0].dest==6)
	key(v,KEY_5)
	await process_frame
	await process_frame
	v.rally(game.groups[0])
	for i in 200: game.tick(0.05)
	assert(game.groups.size()==1 and game.groups[0].slot==1 and game.groups[0].units.size()==5)
	v.queue_free()
	client.view.free()
	print("ATALHOS OK")

func test_badges():
	var badges=preload("res://src/Combate/interface/marcadores.gd").new()
	var group={id=12,units=[]}
	for k in [2,4,4,2,2,7]:
		group.units.append(Game.T.create(k,0))
	var summary=badges.composition(group)
	assert(summary.total==6 and summary.kinds==[2,4,7])
	assert(summary.counts[2]==3 and summary.counts[4]==2)
	group.units[0].hp=0
	badges.begin()
	assert(badges.composition(group).kinds==[2,4,7])
	group.units[3].hp=0
	badges.begin()
	summary=badges.composition(group)
	assert(summary.total==4 and summary.kinds==[4,2,7])
	print("MARCADORES OK")

func test_partial_dispatch():
	var game=Game.new(true)
	var counts=Game.T.empty_counts()
	counts[Game.T.TROOPS.spearman]=2
	game.sides[0].receive(counts)
	var original=game.form(0,counts)
	var unit=original.units.front()
	var site=game.sites[3]
	site.locked=Game.RESET_SECONDS
	assert(game.dispatch(0,0,3,[unit.net_id]))
	assert(original.units.size()==1)
	var moving=game.groups.back()
	moving.pos=Game.POS[3]
	game.tick(0.05)
	assert(moving.at==3 and site.progress==0)
	site.locked=0.05
	game.tick(0.05)
	game.tick(0.05)
	assert(site.claim==0 and site.progress>0)
	print("ENVIO PARCIAL OK")

func test_renewal():
	var game=Game.new(true)
	var counts=Game.T.empty_counts()
	counts[Game.T.TROOPS.spearman]=1
	for side in game.sides: side.receive(counts)
	var site=game.sites[2]
	var defenders=game.form(0,counts,2)
	defenders.pos=Game.POS[2]
	var attackers=game.form(1,counts,2)
	site.progress=Game.CAPTURE_SECONDS
	site.claim=0
	game.tick(0.05)
	assert(site.locked>0 and attackers.dest==2 and attackers.at<0)
	attackers.pos=Game.POS[2]
	game.tick(0.05)
	assert(attackers.at==2 and not site.contested and site.progress==0)
	var a=attackers.units[0]
	var b=defenders.units[0]
	site.arena.place(a,Vector2i(1,9))
	a.delay=0
	b.delay=0
	var hp=a.hp
	b.hp-=1
	var other_hp=b.hp
	var forecast: PackedByteArray = site.forecast.duplicate()
	var before: Vector2 = b.location
	var destination := before+Vector2(0,90)
	assert(not game.order(0,2,[b.net_id],a.location,a.net_id))
	assert(game.order(0,2,[b.net_id],destination,0))
	for i in 100:
		game.tick(0.05)
		assert(a.hp==hp and b.hp==other_hp and site.progress==0)
		if b.goal==null: break
	assert(b.location.is_equal_approx(destination) and site.locked>0)
	assert(game.order(0,2,[b.net_id],before,0))
	while site.locked>0:
		game.tick(0.05)
		assert(a.hp==hp and b.hp==other_hp and site.progress==0)
	assert(site.kind==forecast[0] and site.forecast.slice(0,2)==forecast.slice(1))
	assert(site.forecast[-1]!=forecast[-1])
	game.tick(0.05)
	assert(site.contested and a.hp<hp and b.hp<other_hp)
	for kind in forecast.slice(1):
		site.locked=0.05
		game.resolve(2,0.05)
		assert(site.kind==kind and site.forecast.size()==Game.FORECAST_COUNT)
	print("RENOVAÇÃO OK")

func test_map_input():
	var battle=preload("res://src/partida/combate.gd").new()
	var v=battle.view
	var game=battle.model
	root.add_child(v)
	v.attach(game,0,false)
	var actions=[]
	v.intent.connect(func(cmd): actions.append(cmd))
	battle.reinforce(0,"spearman",3)
	var k=Game.T.TROOPS.spearman
	v.clear_draft()
	v.change(k,1)
	assert(not battle.execute(0,{op="form",counts=v.draft,site=-1}))
	assert(game.groups.is_empty() and game.sides[0].stock[k]==3)
	v.send_to(0)
	v.send_to(0)
	assert(actions.size()==1 and battle.execute(0,actions[0]))
	battle.formed(battle.last_group,actions[0].counts)
	assert(v.draft.is_empty() and game.groups[0].at==0)
	v.watch(0)
	v.selection=game.groups[0].units.duplicate()
	await process_frame
	await process_frame
	actions.clear()
	var arena=game.sites[0].arena
	var wall=arena.motion.center(arena.towers[0].cell)
	click(v,Rect2(wall,Vector2.ONE),MOUSE_BUTTON_RIGHT)
	assert(actions.is_empty() and v.visuals.order==null)
	click(v,Rect2(arena.motion.center(Vector2i(4,6)),Vector2.ONE),MOUSE_BUTTON_RIGHT)
	assert(actions.size()==1 and actions[0].point==arena.motion.center(Vector2i(4,6))+Vector2(0.5,0.5))
	v.selection=[]
	await process_frame
	await process_frame
	click(v,v.picker.reserve_cell(k))
	assert(v.field==0 and v.draft[k]==1)
	game.sites[2].locked=10
	key(v,KEY_TAB)
	click(v,v.Fields.gate(0),MOUSE_BUTTON_RIGHT)
	assert(actions.size()==2 and actions[1].op=="form" and actions[1].site==2)
	assert(battle.execute(0,actions[1]))
	battle.formed(battle.last_group,actions[1].counts)
	assert(v.field==0 and game.groups[1].dest==2 and game.sides[0].stock[k]==1)
	key(v,KEY_TAB,false,false)
	click(v,Rect2(v.mini_map.point(Game.POS[3]),Vector2.ONE))
	assert(v.field==3 and actions.size()==2)
	v.repeat_group()
	assert(v.field==3 and v.draft[k]==1)
	v.clear_draft()
	assert(v.field==3 and not v.draft)
	click(v,v.picker.reserve_cell(k))
	assert(v.field==3 and v.draft[k]==1)
	click(v,Rect2(v.Hud.X+19+2*v.TAB_STEP,v.TAB_TOP,v.TAB_WIDTH,38))
	assert(v.allied_report.is_visible_in_tree() and v.field==3 and v.draft[k]==1 and not v.recruiting())
	await process_frame
	await process_frame
	click(v,Rect2(v.Hud.X+19,v.TAB_TOP,v.TAB_WIDTH,38))
	assert(not v.allied_report.is_visible_in_tree() and v.recruiting() and v.draft[k]==1)
	var destination=Rect2(v.mini_map.point(Game.POS[2]),Vector2.ONE)
	click(v,destination)
	assert(v.field==3 and actions.size()==2 and v.draft[k]==1 and not v.forming)
	click(v,destination,MOUSE_BUTTON_RIGHT)
	assert(v.field==3 and actions.size()==3 and actions.back().op=="form" and actions.back().site==2)
	game.sides[0].stock[k]=0
	assert(not battle.execute(0,actions.back()))
	battle.cancel_pending_formation()
	assert(v.field==3 and v.draft[k]==1 and not v.forming and game.groups.size()==2)
	v.close()
	assert(v.draft.is_empty())
	v.queue_free()
	print("DESTINO E MURALHA OK")

func test_division():
	var battle=preload("res://src/partida/combate.gd").new()
	var client=preload("res://src/partida/combate.gd").new()
	var game=battle.model
	var v=battle.view
	root.add_child(v)
	v.attach(game,0,false)
	var actions=[]
	v.intent.connect(func(cmd):
		actions.append(cmd)
		assert(battle.execute(0,cmd))
		if cmd.op=="split_order": battle.finish_split(true))
	var counts=[4,2,2,2,2,2,2,2,2,2]
	game.sides[0].receive(counts)
	var g=game.form(0,counts,2)
	g.pos=Game.POS[2]
	game.tick(0.05)
	v.watch(2)
	v.set_sidebar_tab(v.SidebarTab.BATTALIONS)
	await process_frame
	await process_frame
	var panel=v.division
	click(v,Rect2(panel.PANEL_X,panel.LIST_TOP,318,54))
	assert(v.chosen==g and v.field==2)
	await process_frame
	await process_frame
	var u=g.units[0]
	var cell=u.cell
	var hp=u.hp
	var arena=game.sites[2].arena
	var first_point=arena.motion.center(Vector2i(15,8))
	assert(panel.amounts==counts and v.selection.size()==22)
	client.display(battle.snapshot(true))
	var remote_view=client.view
	remote_view.chosen=client.model.groups[0]
	remote_view.division.sync(remote_view.chosen)
	remote_view.division.held=0
	remote_view.division.adjust(Vector2(panel.LEFT+56,panel.Y+40))
	client.display(battle.snapshot(false))
	assert(remote_view.chosen==client.model.groups[0] and remote_view.division.has_subset(remote_view.chosen))
	assert(remote_view.division.amounts[0]==1)
	click(v,Rect2(first_point,Vector2.ONE),MOUSE_BUTTON_RIGHT)
	assert(actions.back().op=="order" and game.groups.size()==1)
	var stayed=g.units[1]
	var previous_goal=stayed.goal
	click(v,Rect2(panel.LEFT+40,panel.Y+30,1,1),MOUSE_BUTTON_WHEEL_DOWN)
	assert(panel.scroll==1)
	click(v,Rect2(panel.LEFT+40,panel.Y+30,1,1),MOUSE_BUTTON_WHEEL_UP)
	click(v,Rect2(panel.LEFT+56,panel.Y+40,1,1))
	assert(panel.amounts[0]==1)
	var release=InputEventMouseButton.new()
	release.button_index=MOUSE_BUTTON_LEFT
	v._input(release)
	var ids=panel.selected_units(g).map(func(unit): return unit.net_id)
	assert(ids.size()==19 and v.selection.size()==19)
	assert(not game.split(0,g.id,2,[u.net_id,u.net_id]))
	assert(not game.split(1,g.id,2,ids))
	assert(not game.split(0,g.id,3,ids))
	var order={op="split_order",site=2,group=g.id,ids=ids,point=Vector2(-100,-100)}
	assert(not battle.execute(0,order) and game.groups.size()==1 and stayed.goal==previous_goal)
	order.point=first_point
	order.target=stayed.net_id
	assert(not battle.execute(0,order) and game.groups.size()==1)
	order.target=0
	game.sites[2].locked=1.0
	await process_frame
	await process_frame
	var second_point=arena.motion.center(Vector2i(17,12))
	click(v,Rect2(second_point,Vector2.ONE),MOUSE_BUTTON_RIGHT)
	assert(actions.back().op=="split_order" and actions.back().ids==ids)
	assert(game.groups.size()==2 and game.groups[1].units.size()==19 and g.units.size()==3)
	assert(stayed.goal==previous_goal and u.goal.distance_to(second_point)<u.goal.distance_to(first_point))
	game.sites[2].locked=0.0
	assert(u.hp==hp and u.cell==cell and game.sites[2].arena.occupied[cell]==u)
	assert(not battle.execute(0,actions.back()))
	game.tick(0.05)
	assert(game.groups.size()==2)
	client.display(battle.snapshot(true))
	assert(client.model.groups[1].units.size()==19)
	var other=game.groups[1]
	var field_three=Rect2(v.mini_map.point(Game.POS[3]),Vector2.ONE)
	var field_two=Rect2(v.mini_map.point(Game.POS[2]),Vector2.ONE)
	v.toggle(other)
	click(v,field_three)
	assert(other.at==2 and v.chosen==other and v.field==2)
	click(v,field_three,MOUSE_BUTTON_RIGHT)
	assert(other.at==-1 and other.dest==3 and v.field==2)
	v.toggle(other)
	assert(v.field==2 and v.chosen==other and v.selection.is_empty())
	click(v,field_two)
	assert(other.dest==3 and v.chosen==other)
	click(v,field_two,MOUSE_BUTTON_RIGHT)
	assert(other.dest==2)
	assert(game.split(0,g.id,2,[g.units[0].net_id]))
	game.tick(0.05)
	assert(game.groups.size()==1 and g.units.size()==22 and game.sites[2].arena.units.size()==22)
	v.toggle(g)
	click(v,Rect2(panel.LEFT+56,panel.Y+40,1,1))
	v._input(release)
	click(v,field_three)
	assert(g.units.size()==22 and v.selection.size()==19)
	click(v,field_three,MOUSE_BUTTON_RIGHT)
	assert(actions.back().op=="dispatch" and actions.back().ids.size()==19)
	assert(g.units.size()==3 and game.groups.back().dest==3)
	v.toggle(g)
	click(v,Rect2(panel.LEFT,panel.Y+40,1,1))
	v._input(release)
	var action_count=actions.size()
	click(v,Rect2(first_point,Vector2.ONE),MOUSE_BUTTON_RIGHT)
	click(v,Rect2(v.mini_map.point(Game.POS[4]),Vector2.ONE),MOUSE_BUTTON_RIGHT)
	assert(actions.size()==action_count and g.units.size()==3)
	click(v,Rect2(panel.LEFT+panel.WIDTH,panel.Y+40,1,1))
	assert(panel.amounts[0]==3 and v.selection.size()==3)
	v._input(release)
	click(v,Rect2(panel.LEFT+76,panel.Y+40,1,1))
	v._input(release)
	key(v,KEY_TAB)
	click(v,v.Fields.gate(2),MOUSE_BUTTON_RIGHT)
	assert(actions.back().op=="dispatch" and actions.back().ids.size()==1 and game.groups.back().dest==4)
	assert(g.units.size()==2)
	v.queue_free()
	client.view.free()
	print("DIVISÃO E MINIMAPA OK")

func test_immediate():
	var a=Game.Arena.new()
	var u=Game.T.create(0,0)
	var enemy=Game.T.create(0,1)
	a.enter([u,enemy])
	var start=u.location
	u.delay=1
	a.order([u],Vector2(515.375,start.y))
	a.tick(0.025)
	assert(u.location!=start and u.location.y==start.y)
	a.place(enemy,u.cell+Vector2i.RIGHT)
	a.order([u],enemy.location,enemy)
	a.tick(0.025)
	assert(enemy.hp<enemy.definition.health)
	var hp=enemy.hp
	a.order([u],enemy.location,enemy)
	a.tick(0.025)
	assert(enemy.hp==hp)
	a.leave([u,enemy])
	print("ORDENS IMEDIATAS OK")

func test_march_speed() -> void:
	var game := Game.new(true)
	var infantry: int = Game.T.TROOPS.spearman
	var cavalry: int = Game.T.TROOPS.cavalryman
	var destination := 2
	var groups := []
	for mounted in [0,1,4]:
		var counts: Array = Game.T.empty_counts()
		counts[infantry]=4-mounted
		counts[cavalry]=mounted
		game.sides[0].receive(counts)
		groups.append(game.form(0,counts,destination))

	const STEP := 0.05
	game.tick(STEP)
	var walked := []
	for group in groups: walked.append(Game.POS[0].distance_to(group.pos))
	assert(absf(walked[1]-(3.0*walked[0]+walked[2])/4.0)<0.001)
	assert(walked[2]>walked[0]*1.5)

	var distance: float = Game.POS[0].distance_to(Game.POS[destination])
	var elapsed := STEP
	var arrivals := [0.0,0.0,0.0]
	for i in 200:
		game.tick(STEP)
		elapsed+=STEP
		for j in groups.size():
			if arrivals[j]==0.0 and groups[j].at==destination: arrivals[j]=elapsed
	for j in groups.size():
		assert(arrivals[j]>0.0)
		assert(absf(arrivals[j]-distance*STEP/walked[j])<=STEP+0.001)
	assert(arrivals[2]<arrivals[1] and arrivals[1]<arrivals[0])
	print("MARCHA: infantaria %.2f s, misto %.2f s, cavalaria %.2f s" % arrivals)

func test_day_cycle() -> void:
	var day = Game.Day
	assert(day.phase(59.99)==day.Period.DAWN and day.phase(60.0)==day.Period.DAY)
	assert(day.phase(179.99)==day.Period.DAY and day.phase(180.0)==day.Period.DUSK)
	assert(day.phase(239.99)==day.Period.DUSK and day.phase(240.0)==day.Period.NIGHT)
	assert(day.phase(359.99)==day.Period.NIGHT and day.phase(360.0)==day.Period.DAWN)
	assert(day.damage_multiplier(day.Alignment.CHAOTIC,day.damage_bonus(90.0))==0.75)
	assert(day.damage_multiplier(day.Alignment.CHAOTIC,day.damage_bonus(270.0))==1.25)
	assert(day.damage_multiplier(day.Alignment.NEUTRAL,day.damage_bonus(270.0))==1.0)
	for kind in Game.T.COUNT:
		assert(Game.T.definition(kind).combat.alignment==day.Alignment.LAWFUL)

	var game := Game.new(true)
	var arena = game.sites[2].arena
	var counts: Array = Game.T.empty_counts()
	counts[Game.T.TROOPS.spearman]=1
	for side in 2:
		game.sides[side].receive(counts)
		var group = game.form(side,counts,2)
		group.pos=Game.POS[2]
		game.arrive(group)
		arena.place(group.units[0],Vector2i(11+side,9))
	var attacker = arena.units[0]
	var target = arena.units[1]
	target.delay=10.0
	var damage := []
	for time in [5.0,90.0,195.0,270.0,365.0]:
		game.elapsed=time
		target.hp=target.definition.health
		attacker.delay=0.0
		attacker.reload_left=0.0
		game.resolve(2,0.05)
		damage.append(target.definition.health-target.hp)
	assert(damage[0]>0.0 and damage[0]==damage[2] and damage[0]==damage[4])
	assert(is_equal_approx(damage[1],damage[0]*1.25) and is_equal_approx(damage[3],damage[0]*0.75))
	print("CICLO DO DIA OK")

func run():
	test_day_cycle()
	test_march_speed()
	test_immediate()
	test_hold_to_add()
	await test_division()
	test_partial_dispatch()
	test_renewal()
	await test_map_input()
	test_badges()
	await test_shortcuts()
	await test_orders()
	test_capture()
	seed(111)
	var view=preload("res://src/Combate/combate.tscn").instantiate()
	root.add_child(view)
	await process_frame
	view.start()
	view.draft=[0,0,0,0,0,0,0,0,0,0]
	await process_frame
	game_input_test(view)
	var game=view.game
	for s in game.sides: s.receive([100,100,100,100,100,100,100,100,100,100])
	view.clear_draft()
	var saved=game.sides[0].stock.duplicate()
	for i in 3:
		view.compose(i)
		assert(view.draft==view.Formation.weights_for(i) and view.picker.selected.size()==32)
	view.clear_draft()
	for i in 15: view.change(1,1)
	view.change(6,1)
	view.compose(1)
	view.compose(2)
	assert(view.draft[1]==15 and view.draft[6]==1)
	assert(game.sides[0].stock==saved)
	var scarce=[0,2,0,0,0,0,4,0,0,0]
	assert(view.Formation.fill(0,[0,0,0,0,0,0,0,0,0,0],scarce,32)==[0,2,0,0,0,0,0,0,0,0])
	assert(view.Formation.repeat_last(view.draft,scarce)==[0,2,0,0,0,0,1,0,0,0])
	view.draft=[5,3,2,2,2,2,0,0,0,0]
	view.send_to(2)
	view.repeat_group()
	assert(view.draft==[5,3,2,2,2,2,0,0,0,0])
	view.close()
	view.switch()
	assert(view.previous[1].is_empty())
	view.draft=[5,3,2,2,2,2,0,0,0,0]
	view.send_to(2)
	for i in 140: game.tick(0.05)
	assert(game.sites[2].contested)
	view.watch(2)
	await process_frame
	await process_frame
	view.toggle(game.groups[1])
	var arena=game.sites[2].arena
	arena.order(view.selection,Vector2(625,485))
	for i in 30: game.tick(0.05)
	arena.order(view.selection,game.groups[0].units[0].location,game.groups[0].units[0])
	await process_frame
	view.close()
	for i in 4000:
		game.tick(0.05)
		assert(arena.units.all(func(u): return arena.motion.valid(u.location)))
	assert(game.groups.size()==1)
	assert(game.sides[game.groups[0].team].gold>400)
	await process_frame
	var sim=Game.new()
	sim.sides[0].receive([100,0,0,0,0,0,0,0,0,0])
	for i in 4:
		var g=sim.form(0,[10,0,0,0,0,0,0,0,0,0])
		sim.send(g,[4,2,3,6][i])
	assert(not sim.form(0,[1,0,0,0,0,0,0,0,0,0]))
	for i in 350: sim.tick(0.05)
	assert(sim.carts.size()==2 and sim.sides[0].gold<50)
	assert(sim.sides[0].quarry)
	assert(sim.form(0,[1,0,0,0,0,0,0,0,0,0]))
	# Evita que uma nova fortaleza aleatória renove a quinta vaga.
	for i in 4: sim.send(sim.groups[i],0)
	for i in 1800: sim.tick(0.05)
	assert(sim.groups.size()==1 and sim.sides[0].worker>0 and sim.groups[0].units.size()==41)
	sim.send(sim.groups[0],1)
	for i in 1800: sim.tick(0.05)
	assert(sim.winner==0)
	view.watch(0)
	await process_frame
	await process_frame
	for count in [8,16,32]:
		var siege=Game.new()
		siege.sides[1].receive([32,0,0,0,0,0,0,0,0,0])
		var attackers=siege.form(1,[count,0,0,0,0,0,0,0,0,0])
		siege.send(attackers,0)
		for i in 6000:
			siege.tick(0.05)
			if siege.winner>=0 or siege.groups.is_empty(): break
		print(count," guerreiros, PV restantes do Castelo ",siege.health[0]," tempo ",siege.elapsed)
		if count==8: assert(siege.groups.is_empty())
		if count==32: assert(siege.winner==1)
	print("PASS")
	quit()
