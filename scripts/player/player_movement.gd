extends RefCounted
const Wood = preload("res://scripts/wood/wood_system.gd")
const Navigation = preload("res://scripts/world/navigation.gd")
const NONE := Vector2i(-1, -1)

static func speed(holding_gear: bool, tier: int) -> float:
	if holding_gear:
		return 3.5
	match tier:
		Wood.Tier.LARGE: return 3.0
		Wood.Tier.MEDIUM: return 4.0
		_: return 5.0

## Prefer diagonals only when both adjacent cardinal cells are clear.
static func neighbor(cell: Vector2i, desired: Vector2i, grid: Navigation) -> Vector2i:
	var dx := Vector2i(signi(desired.x), 0)
	var dy := Vector2i(0, signi(desired.y))
	var diagonal := cell + dx + dy
	if desired.x and desired.y and grid.walkable(diagonal) and grid.walkable(cell + dx) and grid.walkable(cell + dy):
		return diagonal
	var best := NONE
	var score := -2.0
	for d: Vector2i in Navigation.DIRECTIONS:
		var target := cell + d
		if not grid.walkable(target):
			continue
		var dot := Vector2(d).normalized().dot(Vector2(desired).normalized())
		if dot > score and dot > 0.0:
			score = dot
			best = target
	return best
