extends RefCounted
## Texture atlas contract: 32x16 cells; edge bits E/W/S/N in columns.
const DAY = preload("res://assets/tiles/terrain_day.png")
const NIGHT = preload("res://assets/tiles/terrain_night.png")
const TILE := Vector2(32, 16)
const NEIGHBORS := [Vector2i(1,0), Vector2i(-1,0), Vector2i(0,1), Vector2i(0,-1)]

static func edge_mask(cell: Vector2i, lake: Dictionary, size: int) -> int:
	var result := 0
	for i in NEIGHBORS.size():
		var other: Vector2i = cell + NEIGHBORS[i]
		if Rect2i(0,0,size,size).has_point(other) and lake.has(cell) != lake.has(other):
			result |= 1 << i
	return result

static func draw_tile(canvas: Node2D, p: Vector2, variant: int, water: bool, night: bool, dirt: bool, mask: int, road_lane: int = -1) -> void:
	var row := 4 + variant if water else (8 if dirt else variant)
	var column := variant if dirt and not water else mask
	if road_lane >= 0 and not water:
		row = 9 + road_lane
		column = variant
	var source := Rect2(Vector2(column,row) * TILE,TILE)
	canvas.draw_texture_rect_region(NIGHT if night else DAY,Rect2(p-TILE/2,TILE),source)


## Ground-only original pixel props. They never become navigation obstacles.
static func draw_decoration(canvas: Node2D, p: Vector2, kind: String, night: bool) -> void:
	var shadow := Color("#344a43" if night else "#586e61")
	var rock := Color("#687367" if night else "#9a9d87")
	var bush := Color("#304a3c" if night else "#486747")
	var leaves := Color("#58705b" if night else "#92a573")
	if kind == "r":
		canvas.draw_colored_polygon(PackedVector2Array([p+Vector2(-5,0),p+Vector2(-3,-4),p+Vector2(2,-5),p+Vector2(5,-1),p+Vector2(1,2)]),shadow)
		canvas.draw_colored_polygon(PackedVector2Array([p+Vector2(-4,-1),p+Vector2(-2,-4),p+Vector2(2,-4),p+Vector2(3,-1),p]),rock)
	else:
		canvas.draw_colored_polygon(PackedVector2Array([p+Vector2(-7,0),p+Vector2(-6,-4),p+Vector2(-2,-6),p+Vector2(2,-5),p+Vector2(6,-3),p+Vector2(7,0),p+Vector2(1,2)]),bush)
		canvas.draw_rect(Rect2(p+Vector2(-4,-4),Vector2(3,2)),leaves)
		canvas.draw_rect(Rect2(p+Vector2(3,-3),Vector2.ONE),leaves)
