extends Control

const Cycle = preload("../tempo/ciclo_dia.gd")
const Hud = preload("hud.gd")
const INK = Color("28394a")
const PHASE_COLORS = [Color("f3b486"),Color("f6d573"),Color("e9a391"),Color("aebeff")]
const TERRAIN_TINTS = [Color("ffdfc2"),Color.WHITE,Color("eabdc1"),Color("a9b7dd")]
const SKY_LIGHT = [Color("ffd09a29"),Color("fff4c90b"),Color("dc85632e"),Color("24376846")]
var elapsed := -1.0
var combat_rules := false

func _ready() -> void:
	position=Vector2(Hud.X+19,882)
	size=Vector2(312,18)
	mouse_filter=MOUSE_FILTER_PASS

func update_time(value: float) -> void:
	if value==elapsed: return
	var period := Cycle.phase(value)
	if elapsed<0.0 or period!=Cycle.phase(elapsed):
		tooltip_text="Amanhecer (1 min) → Dia (2 min) → Anoitecer (1 min) → Noite (2 min)"
		if combat_rules:
			tooltip_text+="\nDano das tropas diurnas: +25% de dia, −25% à noite.\nAmanhecer e Anoitecer: dano normal."
	elapsed=value
	queue_redraw()

func _draw() -> void:
	if elapsed<0.0: return
	var period := Cycle.phase(elapsed)
	var time := Cycle.seconds(elapsed)
	draw_string(Hud.FONT,Vector2(0,14),Cycle.NAMES[period],HORIZONTAL_ALIGNMENT_LEFT,92,15,PHASE_COLORS[period])
	const TRACK_X := 97.0
	const TRACK_WIDTH := 212.0
	var previous := 0.0
	for i in Cycle.ENDS.size():
		var end: float = Cycle.ENDS[i]
		var x := TRACK_X+TRACK_WIDTH*previous/Cycle.LENGTH
		var width := TRACK_WIDTH*(end-previous)/Cycle.LENGTH-2.0
		draw_rect(Rect2(x,7,width,5),INK)
		var fill := clampf((time-previous)/(end-previous),0.0,1.0)
		draw_rect(Rect2(x,7,width*fill,5),PHASE_COLORS[i] if i==period else PHASE_COLORS[i].darkened(0.35))
		previous=end
	var progress := TRACK_X+TRACK_WIDTH*time/Cycle.LENGTH
	draw_line(Vector2(progress,4),Vector2(progress,15),Hud.TEXT,2)

static func blend(palette: Array, value: float) -> Color:
	var period := Cycle.phase(value)
	var remaining: float = Cycle.ENDS[period]-Cycle.seconds(value)
	var color: Color = palette[period]
	return color.lerp(palette[(period+1)%palette.size()],1.0-smoothstep(0.0,5.0,remaining))

static func terrain_tint(value: float) -> Color:
	return blend(TERRAIN_TINTS,value)

static func sky_wash(canvas: CanvasItem, bounds: Rect2, value: float) -> void:
	var tint := blend(SKY_LIGHT,value)
	canvas.draw_polygon(PackedVector2Array([
		bounds.position,Vector2(bounds.end.x,bounds.position.y),bounds.end,
		Vector2(bounds.position.x,bounds.end.y)
	]),PackedColorArray([tint,tint,Color(tint,0.0),Color(tint,0.0)]))
