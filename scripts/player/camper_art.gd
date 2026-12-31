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


## Fixed southeast pose matches the original folding chair's orientation.
## Reuse the original coat/head pixels and draw bent legs at the chair seat.
static func draw_seated(canvas: Node2D, p: Vector2, night: bool, cup: bool, sipping: bool) -> void:
	var pants := Color("#47565a" if not night else "#3a4b53")
	var boot := Color("#4c3d34" if not night else "#3e3639")
	var outline := Color("#302e2b")
	for shift in [Vector2(-3,1), Vector2(3,4)]:
		var knee: Vector2 = p + shift
		canvas.draw_rect(Rect2(knee-Vector2(3,7),Vector2(10,5)),outline)
		canvas.draw_rect(Rect2(knee-Vector2(2,6),Vector2(8,4)),pants)
		canvas.draw_rect(Rect2(knee+Vector2(3,-3),Vector2(4,6)),pants)
		canvas.draw_rect(Rect2(knee+Vector2(3,1),Vector2(7,3)),boot)
	var seated_frame := Vector2(32,27)
	canvas.draw_texture_rect_region(NIGHT if night else DAY,Rect2(p-Vector2(16,31),seated_frame),Rect2(Vector2(0,40),seated_frame))
	if cup or sipping:
		var at := p + Vector2(7,-17 if sipping else -9)
		canvas.draw_rect(Rect2(at,Vector2(5,5)),Color("#e8dbbd" if not night else "#b7b4a2"))
		canvas.draw_rect(Rect2(at+Vector2(5,1),Vector2(2,3)),Color("#b7a88b"),false,1)
