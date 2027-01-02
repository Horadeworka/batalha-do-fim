extends Control

signal rank_requested(id: String, delta: int)

const Skills = preload("../balanceamento/habilidades.gd")
const Style = preload("estilo.gd")
const Hud = Style.Hud
const RUNGS = [0.20,0.38,0.55,0.72,0.89]
const LANES = [0.20,0.50,0.80]
const PALETTES = {
	"CombatPlayer":[Color("e6b66f"),Color("f09a86"),Color("e7cc88")],
	"MngPlayer":[Color("82c7a7"),Color("74c6d0"),Color("aab7e8")]
}
const GOLD = Color("e5ca8d")
const LINE_EMPTY = Color("515866")
const BRIDGE_EMPTY = Color("8b734e")

class Dot extends Button:
	signal refund_requested
	var tint := Color.WHITE
	var rank := 0
	var available := true
	var final_node := false
	var junction := false

	func _ready() -> void:
		var empty := StyleBoxEmpty.new()
		for state in ["normal","hover","pressed","focus","disabled"]:
			add_theme_stylebox_override(state,empty)
		gui_input.connect(refund_input)
		mouse_entered.connect(queue_redraw)
		mouse_exited.connect(queue_redraw)
		focus_entered.connect(queue_redraw)
		focus_exited.connect(queue_redraw)

	func refund_input(event: InputEvent) -> void:
		if event is InputEventMouseButton and event.pressed and event.button_index==MOUSE_BUTTON_RIGHT:
			refund_requested.emit()
			accept_event()
		elif event is InputEventKey and event.pressed and not event.echo and event.keycode==KEY_BACKSPACE:
			refund_requested.emit()
			accept_event()

	func _draw() -> void:
		var p := size*0.5
		var radius := 18.0 if junction else (15.0 if final_node else 12.0)
		var highlighted := is_hovered() or has_focus()
		var ring := tint if available or rank>0 or highlighted else tint.darkened(0.45)
		if highlighted or rank>0:
			draw_circle(p,radius+5.0,Color(tint,0.18 if highlighted else 0.10),true,-1,true)
		draw_circle(p,radius,Color("0d1520"),true,-1,true)
		draw_arc(p,radius-1.0,0,TAU,36,ring,2.0 if rank>0 or highlighted else 1.5,true)
		if junction or final_node:
			var r := 8.0 if junction else 6.0
			draw_colored_polygon(PackedVector2Array([p+Vector2.UP*r,p+Vector2.RIGHT*r,p+Vector2.DOWN*r,p+Vector2.LEFT*r]),ring)
		if rank>0:
			if final_node: draw_circle(p,8,Color("192534"),true,-1,true)
			draw_string(Hud.FONT,p+Vector2(-12,5),str(rank),HORIZONTAL_ALIGNMENT_CENTER,24,13,ring)
		elif not junction and not final_node:
			draw_circle(p,2.5,ring,true,-1,true)

	func _make_custom_tooltip(value: String) -> Object:
		var panel := PanelContainer.new()
		panel.add_theme_stylebox_override("panel",Style.box("101c29",tint.darkened(0.25).to_html(false),12))
		var text := Label.new()
		text.text=value
		text.add_theme_font_override("font",Hud.FONT)
		text.add_theme_font_size_override("font_size",17)
		text.add_theme_color_override("font_color",Hud.TEXT)
		panel.add_child(text)
		return panel

var role := ""
var ranks := {}
var nodes := {}
var origin: Dot

static func position_at(area: Rect2, branch: int, tier: int) -> Vector2:
	return area.position+area.size*Vector2(RUNGS[tier],LANES[branch])

static func root_at(area: Rect2) -> Vector2:
	return area.position+area.size*Vector2(0.067,0.5)

static func draw_paths(canvas: CanvasItem, area: Rect2, current_role: String, allocation: Dictionary, compact := false) -> void:
	var tree: Array = Skills.TREES[current_role]
	var entries := {}
	for branch in tree.size():
		for tier in tree[branch].nodes.size():
			entries[tree[branch].nodes[tier].id]=position_at(area,branch,tier)
	for branch in tree.size():
		for tier in tree[branch].nodes.size():
			var data: Dictionary = tree[branch].nodes[tier]
			var p: Vector2 = entries[data.id]
			var tint: Color = PALETTES[current_role][branch]
			var invested: bool = allocation.get(data.id,0)>0
			var required := Skills.parents(current_role,branch,tier)
			if required.is_empty():
				canvas.draw_line(root_at(area),p,tint if invested else LINE_EMPTY,1.1 if compact else 1.8,true)
			for i in required.size():
				var parent: Dictionary = required[i]
				var lit: bool = allocation.get(parent.id,0)>=Skills.REQUIRED_RANK
				var start: Vector2 = entries[parent.id]
				if i==0:
					canvas.draw_line(start,p,tint if lit else LINE_EMPTY,1.1 if compact else 1.8,true)
				else:
					canvas.draw_dashed_line(start,p,GOLD if lit else BRIDGE_EMPTY,1.1 if compact else 2.0,3.0 if compact else 7.0)
	if compact:
		for id in entries:
			var invested: bool = allocation.get(id,0)>0
			canvas.draw_circle(entries[id],3.6 if invested else 2.8,GOLD if invested else LINE_EMPTY,true,-1,true)

func _ready() -> void:
	origin=Dot.new()
	origin.tint=GOLD
	origin.junction=true
	origin.focus_mode=Control.FOCUS_NONE
	origin.tooltip_text="Início da árvore\nVocê pode começar por qualquer um dos três ramos."
	add_child(origin)
	resized.connect(place_nodes)

func build(current_role: String) -> void:
	for item in nodes.values():
		remove_child(item.dot)
		item.dot.queue_free()
	nodes.clear()
	role=current_role
	var tree: Array = Skills.TREES[role]
	for branch in tree.size():
		for tier in tree[branch].nodes.size():
			var data: Dictionary = tree[branch].nodes[tier]
			var dot := Dot.new()
			dot.name=data.id
			dot.tint=PALETTES[role][branch]
			dot.final_node=tier==tree[branch].nodes.size()-1
			dot.pressed.connect(func(): rank_requested.emit(data.id,1))
			dot.refund_requested.connect(func(): rank_requested.emit(data.id,-1))
			add_child(dot)
			nodes[data.id]={branch=branch,tier=tier,parents=Skills.parents(role,branch,tier),data=data,dot=dot}
	place_nodes()

func graph_area() -> Rect2:
	return Rect2(Vector2(18,32),size-Vector2(36,62))

func place_nodes() -> void:
	var area := graph_area()
	origin.size=Vector2(46,46)
	origin.position=root_at(area)-origin.size*0.5
	for item in nodes.values():
		var dot: Dot = item.dot
		dot.size=Vector2(37,37)
		dot.position=position_at(area,item.branch,item.tier)-dot.size*0.5
	queue_redraw()

func set_allocation(current_role: String, allocation: Dictionary) -> void:
	ranks=allocation
	if current_role!=role: build(current_role)
	for item in nodes.values():
		var dot: Dot = item.dot
		var data: Dictionary = item.data
		dot.rank=ranks.get(data.id,0)
		dot.available=Skills.unlocked(item.parents,ranks)
		var path: String = Skills.TREES[role][item.branch].title
		var details := ["%s  ·  %s" % [data.title,path],
			"Profundidade %d  ·  Nível %d/%d" % [item.tier+1,dot.rank,data.max_rank],
			"Por ponto: "+data.effect % data.amount]
		if dot.rank>0: details.append("Atual: "+data.effect % (dot.rank*data.amount))
		if not item.parents.is_empty():
			var choices := PackedStringArray()
			for parent in item.parents: choices.append(parent.title)
			details.append("Requer nível %d em %s" % [Skills.REQUIRED_RANK," ou ".join(choices)])
		dot.tooltip_text="\n".join(details)
		dot.queue_redraw()
	queue_redraw()

func _draw() -> void:
	if role.is_empty(): return
	var area := graph_area()
	draw_rect(Rect2(Vector2.ZERO,size),Color("0b131e"))
	draw_rect(Rect2(Vector2(1,1),size-Vector2(2,2)),Color("4a4234"),false,1)
	for radius in [27.0,35.0]:
		draw_arc(root_at(area),radius,0.0,TAU,60,Color("494132"),1.0,true)
	draw_paths(self,area,role,ranks)
	var tree: Array = Skills.TREES[role]
	for branch in tree.size():
		var start := position_at(area,branch,0)
		draw_string(Hud.FONT,start+Vector2(-54,-30),tree[branch].title,HORIZONTAL_ALIGNMENT_CENTER,108,17,PALETTES[role][branch])
