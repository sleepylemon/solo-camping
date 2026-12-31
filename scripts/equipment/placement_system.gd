extends RefCounted
const Equipment = preload("res://scripts/equipment/equipment_system.gd")
const Wood = preload("res://scripts/wood/wood_system.gd")
const Navigation = preload("res://scripts/world/navigation.gd")
const RANGE := 3

var grid: Navigation
var gear: Equipment
var wood: Wood

func _init(map: Navigation, equipment: Equipment, timber: Wood) -> void:
	grid = map
	gear = equipment
	wood = timber

func valid(item: String, target: Vector2i, rotated: bool, cell: Vector2i, next_cell: Vector2i) -> bool:
	var cells := Equipment.footprint(item, target, rotated)
	for p: Vector2i in cells:
		if p == cell or p == next_cell or p.distance_to(cell) > RANGE:
			return false
		if not grid.walkable(p) or gear.item_at(p) != "":
			return false
		if wood.has_wood(p) or wood.stumps.has(p):
			return false
	return not cells.is_empty()

func preview(item: String, rotated: bool, cell: Vector2i, next_cell: Vector2i) -> Vector2i:
	if item == "":
		return Equipment.NONE
	for d: Vector2i in Navigation.DIRECTIONS:
		if valid(item, cell + d, rotated, cell, next_cell):
			return cell + d
	for y in range(cell.y - RANGE, cell.y + RANGE + 1):
		for x in range(cell.x - RANGE, cell.x + RANGE + 1):
			var candidate := Vector2i(x, y)
			if valid(item, candidate, rotated, cell, next_cell):
				return candidate
	return Equipment.NONE
