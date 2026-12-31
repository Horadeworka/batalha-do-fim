extends RefCounted

# O desenho usa a pose interpolada, sem alterar o destino ou a simulação.
static func draw_sprite(canvas: CanvasItem, unit, sprite: Texture2D, rect: Rect2, tint:=Color.WHITE):
	var phase := sin(unit.stride) if unit.marching else 0.0
	var facing := -1.0 if unit.facing_left else 1.0
	var lift := absf(phase)*3.0*rect.size.y/72.0
	canvas.draw_set_transform(unit.pos-Vector2(0,lift),phase*0.05,Vector2(facing,1))
	canvas.draw_texture_rect(sprite,rect,false,tint)
	canvas.draw_set_transform(Vector2.ZERO)
