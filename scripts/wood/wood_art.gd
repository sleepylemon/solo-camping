extends RefCounted
## Atlas frames: stump, large, medium, small, axe; foot anchor (20, 23).
const DAY = preload("res://assets/sprites/wood/wood_day.png")
const NIGHT = preload("res://assets/sprites/wood/wood_night.png")
const FRAME := Vector2(40,32)

static func sprite(c: Node2D, pos: Vector2, frame: int, night: bool) -> void:
	c.draw_texture_rect_region(NIGHT if night else DAY, Rect2(pos-Vector2(20,23),FRAME), Rect2(Vector2(frame*40,0),FRAME))

static func pile(c: Node2D,p: Vector2, items: Array, night: bool) -> void:
	for i in mini(items.size(),5):
		sprite(c,p+Vector2((i%3-1)*5,-int(i/3)*4),4-int(items[i]),night)

static func carry(c: Node2D,p: Vector2,tier: int,amount: int,night: bool,facing: int) -> void:
	if amount <= 0:
		return
	var offset := Vector2(facing*4,-21 if tier == 3 else (-12 if tier == 2 else -8))
	for i in mini(amount,3):
		sprite(c,p+offset+Vector2(0,-i*3),4-tier,night)
