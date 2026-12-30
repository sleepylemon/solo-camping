extends RefCounted
## Original Uncle Camper atlas. Each row is a direction; columns are idle + 4 walk frames.
## Direction order is screen-space clockwise: E, SE, S, SW, W, NW, N, NE.
const DAY = preload("res://assets/sprites/camper/uncle_day.png")
const NIGHT = preload("res://assets/sprites/camper/uncle_night.png")
const FRAME := Vector2(32, 40)
const ANCHOR := Vector2(16, 35)
const DEFAULT_DIRECTION := 2

static func direction_index(screen_delta: Vector2) -> int:
	if screen_delta.length_squared() < 0.001:
		return DEFAULT_DIRECTION
	return posmod(roundi(screen_delta.angle() / (PI / 4.0)), 8)

static func animation_frame(moving: bool, time: float) -> int:
	return 1 + posmod(int(time * 9.0), 4) if moving else 0

static func draw_camper(canvas: Node2D, p: Vector2, direction: int, moving: bool, time: float, night: bool) -> void:
	var shadow := PackedVector2Array([p+Vector2(-7,1),p+Vector2(0,-3),p+Vector2(7,1),p+Vector2(0,4)])
	canvas.draw_colored_polygon(shadow,Color("#19292780"))
	var source := Rect2(Vector2(animation_frame(moving,time),clampi(direction,0,7))*FRAME,FRAME)
	canvas.draw_texture_rect_region(NIGHT if night else DAY,Rect2(p-ANCHOR,FRAME),source)
