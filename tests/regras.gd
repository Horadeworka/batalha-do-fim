extends SceneTree

const Sala = preload("../src/sessao/sala.gd")
const Catalog = preload("../src/balanceamento/catalogo.gd")

func _initialize():
	for invalid in ["", "   ", "A1","abc def","a-b","01234567890123456"]:
		assert(not Sala.valid(invalid))
	assert(Sala.valid("João3"))
	assert(Catalog.entries(null).is_empty())
	assert(not Catalog.read_catalog().is_empty())
	assert(Catalog.entries({}).is_empty())
	assert(Catalog.entries({"ok":["A","B"],"erro":["X"]}).size()==1)
	var r := Sala.new()
	for i in range(1,5):
		assert(not r.act(1,"start",r.revision))
		assert(r.join(i,"Nick%d"%i,"ip")=="")
		assert(r.players[i].team == (i-1)%2)
		assert(r.players[i].role == Sala.ROLES[(i-1)/2])
	assert(r.join(5,"nick1","ip").contains("uso"))
	assert(r.join(5,"Nick5","ip").contains("cheia"))
	assert(not r.act(2,"start",r.revision))
	var simultaneous := r.revision
	assert(r.act(1,"start",simultaneous))
	assert(not r.act(1,"start",simultaneous))
	assert(not r.act(3,"role",simultaneous))
	assert(r.act(4,"cancel",r.revision))
	for action in ["team","role"]:
		var old := r.revision
		assert(r.act(2,action,old))
		assert(not r.act(3,action,old))
		assert(not r.act(1,"start",r.revision))
		assert(r.act(2,action,r.revision))
	r.players[2].offline = true
	assert(not r.act(1,"start",r.revision))
	assert(r.join(6,"Nick2","novo") == "")
	assert(r.players[6].ip == "novo" and not r.players.has(2))
	assert(r.act(1,"start",r.revision))
	assert(not r.act(6,"team",r.revision))
	assert(r.act(6,"cancel",r.revision))
	assert(r.act(1,"start",r.revision))
	r.phase = "loading"
	assert(not r.confirm(6,r.round_id-1))
	for id in r.players:
		assert(r.phase == "loading")
		assert(r.confirm(id,r.round_id))
		assert(not r.confirm(id,r.round_id))
	assert(r.phase=="playing")
	r.disconnected(6,true)
	assert(r.phase=="paused" and r.join(7,"Outro","ip")!="")
	assert(r.join(7,"Nick2","novo")=="" and r.phase=="playing")
	var bots=Sala.new()
	bots.join(1,"Bot1","local")
	bots.join(2,"Ana","local")
	assert(not bots.edit_bot(2,"add",0,bots.revision))
	assert(not bots.edit_bot(1,"remove",2,bots.revision))
	var version=bots.revision
	assert(not bots.edit_bot(1,"add",0,version,0))
	assert(not bots.edit_bot(1,"add",0,version,4))
	assert(bots.revision==version and bots.players.size()==2)
	assert(bots.edit_bot(1,"add",0,version))
	assert(not bots.edit_bot(1,"add",0,version))
	assert(bots.players[-2].nick=="Bot2")
	assert(bots.edit_bot(1,"add",0,bots.revision))
	assert(not bots.edit_bot(1,"add",0,bots.revision))
	assert(bots.act(1,"start",bots.revision))
	assert(not bots.edit_bot(1,"role",-2,bots.revision))
	print("REGRAS OK")
	quit()
