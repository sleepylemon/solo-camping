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

static func draw_tile(canvas: Node2D, p: Vector2, variant: int, water: bool, night: bool, dirt: bool, mask: int) -> void:
	var row := 4 + variant if water else (8 if dirt else variant)
	var column := variant if dirt and not water else mask
	var source := Rect2(Vector2(column,row) * TILE,TILE)
	canvas.draw_texture_rect_region(NIGHT if night else DAY,Rect2(p-TILE/2,TILE),source)
