extends SceneTree
const Game=preload("match.gd")
func _initialize():
	call_deferred("run")

func click(view,cell,mouse:=MOUSE_BUTTON_LEFT):
	var event=InputEventMouseButton.new()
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

func test_capture():
	var sim=Game.new()
	for side in 2:
		sim.sides[side].receive([1,0,0,0,0,0,0,0,0,0])
		var group=sim.form(side,[1,0,0,0,0,0,0,0,0,0])
		sim.send(group,7)
		group.pos=Game.POS[7]
	sim.tick(0.05)
	var site=sim.sites[7]
	assert(site.contested and site.owner==-1)
	var attacker=sim.groups[1].units[0]
	var defender=sim.groups[0].units[0]
	site.arena.place(attacker,Vector2i(1,9))
	attacker.delay=0
	defender.hp=1
	sim.tick(0.05)
	assert(site.owner==1 and not site.contested and site.progress==0)
	assert(sim.sides[1].stock[6]==3 and sim.sides[0].stock[6]==0)
	sim.tick(0.05)
	assert(sim.sides[1].stock[6]==3)
	sim.send(sim.groups[0],3)
	sim.groups[0].pos=Game.POS[3]
	for i in 299: sim.tick(0.05)
	assert(sim.sites[3].owner==-1)
	sim.tick(0.05)
	assert(sim.sites[3].owner==1)

func run():
	test_capture()
	seed(111)
	var view=preload("res://main.tscn").instantiate()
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
		assert(view.draft==view.Formation.WEIGHTS[i] and view.picker.selected.size()==32)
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
	view.create_group()
	view.repeat_group()
	assert(view.draft==[5,3,2,2,2,2,0,0,0,0])
	view.close()
	view.visit(2)
	view.switch()
	assert(view.previous[1].is_empty())
	view.draft=[5,3,2,2,2,2,0,0,0,0]
	view.create_group()
	view.visit(2)
	for i in 140: game.tick(0.05)
	assert(game.sites[2].contested)
	view.watch(2)
	await process_frame
	await process_frame
	view.toggle(game.groups[1])
	var arena=game.sites[2].arena
	arena.order(view.selection,Vector2i(15,9))
	for i in 30: game.tick(0.05)
	arena.order(view.selection,game.groups[0].units[0].cell)
	await process_frame
	view.close()
	for i in 4000:
		game.tick(0.05)
		assert(arena.units.size()==arena.occupied.size())
	assert(game.groups.size()==1)
	assert(game.sides[game.groups[0].team].gold>400)
	await process_frame
	var sim=Game.new()
	sim.sides[0].receive([100,0,0,0,0,0,0,0,0,0])
	for i in 4:
		var g=sim.form(0,[10,0,0,0,0,0,0,0,0,0])
		sim.send(g,[4,2,3,6][i])
	assert(not sim.form(0,[1,0,0,0,0,0,0,0,0,0]))
	for i in 450: sim.tick(0.05)
	assert(sim.carts.size()==2 and sim.sides[0].gold<50)
	assert(sim.sides[0].quarry)
	assert(sim.form(0,[1,0,0,0,0,0,0,0,0,0]))
	sim.send(sim.groups[0],0)
	for i in 1800: sim.tick(0.05)
	assert(sim.groups.size()==4 and sim.sides[0].worker>0)
	sim.send(sim.groups[0],1)
	sim.send(sim.groups[1],1)
	sim.send(sim.groups[2],1)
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
		print(count," guerreiros, PV restantes do Nexus ",siege.health[0]," tempo ",siege.elapsed)
		if count==8: assert(siege.groups.is_empty())
		if count==32: assert(siege.winner==1)
	print("PASS")
	quit()
