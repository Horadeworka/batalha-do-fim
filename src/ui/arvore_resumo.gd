extends Button

const Skills = preload("../balanceamento/habilidades.gd")
const Style = preload("estilo.gd")
const Hud = Style.Hud
const Map = preload("arvore_mapa.gd")

var role := ""
var ranks := {}

func setup(current_role: String, current_ranks: Dictionary, locked: bool) -> void:
	role=current_role
	ranks=current_ranks
	disabled=locked
	tooltip_text="Editar árvore de habilidades • "+Skills.LABELS[role]
	custom_minimum_size=Vector2(242,260)
	size_flags_vertical=SIZE_SHRINK_CENTER
	theme=Style.theme()
	add_theme_stylebox_override("normal",Style.box("132533","9b7c50",0))
	add_theme_stylebox_override("hover",Style.box("1b3547","edca84",0))

func caption(value: String, y: float, font_size: int, color: Color) -> void:
	draw_string(Hud.FONT,Vector2(0,y),value,HORIZONTAL_ALIGNMENT_CENTER,size.x,font_size,color)

func _draw() -> void:
	if role.is_empty(): return
	caption("Árvore de habilidades",29,20,Hud.GOLD)
	caption(Skills.LABELS[role],52,16,Hud.DIM)
	var area := Rect2(14,62,size.x-28,115)
	Map.draw_paths(self,area,role,ranks,true)
	var origin := Map.root_at(area)
	draw_arc(origin,6,0.0,TAU,24,Map.GOLD,1.5,true)
	draw_circle(origin,2.5,Map.GOLD,true,-1,true)
	draw_line(Vector2(20,188),Vector2(size.x-20,188),Color("45586a"))
	caption("%d / %d pontos usados" % [Skills.spent(ranks),Skills.POINTS],212,16,Hud.TEXT)
	caption("Editar árvore  ›",239,16,Hud.GOLD if not disabled else Hud.DIM)
