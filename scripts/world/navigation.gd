extends AStarGrid2D
## Pine Lake occupancy and routes. The scene updates solids as objects change.
const Layout = preload("res://scripts/world/pine_lake_layout.gd")
const SIZE := Layout.SIZE
const CAR_FOOTPRINT := Layout.CAR_FOOTPRINT
const DIRECTIONS := [Vector2i(1, 0), Vector2i(0, 1), Vector2i(-1, 0), Vector2i(0, -1)]
var trees: Dictionary = {}
var decorations: Dictionary = {}
var lake: Dictionary = {}
var tiles: Dictionary = {}

func _init() -> void:
	var rng := RandomNumberGenerator.new()
	rng.seed = 216
	region = Rect2i(0, 0, SIZE, SIZE)
	diagonal_mode = AStarGrid2D.DIAGONAL_MODE_NEVER
	update()
	for y in SIZE:
		for x in SIZE:
			var p := Vector2i(x, y)
			var tile := Layout.at(p)
			tiles[p] = rng.randi_range(0, 3)
			if tile == "~":
				lake[p] = true
			elif tile in ["1", "2", "3"]:
				trees[p] = int(tile) - 1
			elif tile in ["r", "b"]:
				decorations[p] = tile
			set_point_solid(p, lake.has(p) or trees.has(p))
	for x in range(CAR_FOOTPRINT.position.x,CAR_FOOTPRINT.end.x):
		for y in range(CAR_FOOTPRINT.position.y,CAR_FOOTPRINT.end.y):
			var p := Vector2i(x,y)
			trees.erase(p)
			set_point_solid(p,true)

func walkable(p: Vector2i) -> bool:
	return is_in_boundsv(p) and not is_point_solid(p)

func approach(start: Vector2i, targets: Array[Vector2i]) -> Array[Vector2i]:
	var best: Array[Vector2i] = []
	for occupied: Vector2i in targets:
		for d: Vector2i in DIRECTIONS:
			var at := occupied + d
			if not walkable(at):
				continue
			var path := get_id_path(start,at)
			if not path.is_empty() and (best.is_empty() or path.size()<best.size()):
				best.assign(path)
	return best
