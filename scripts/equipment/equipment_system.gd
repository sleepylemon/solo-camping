extends RefCounted
## One owner/location per item. Scene owns navigation and reach checks.
const CATALOG := {
	"tent": preload("res://data/equipment/tent.tres"),
	"fire": preload("res://data/equipment/fire.tres"),
	"table": preload("res://data/equipment/table.tres"),
	"chair": preload("res://data/equipment/chair.tres"),
	"coffee": preload("res://data/equipment/coffee.tres"),
}
const NONE := Vector2i(-1, -1)
var trunk: Array[String] = []
var names: Dictionary = {}
var held := ""
var coffee_on_table := false
var placed: Dictionary = {} # equipment ID -> anchor map cell
var _rotated: Dictionary = {}

func _init() -> void:
	for item: String in CATALOG:
		trunk.append(item)
		names[item] = CATALOG[item].display_name

static func can_place(item: String) -> bool:
	return CATALOG.has(item) and CATALOG[item].ground_cells > 0

static func can_rotate(item: String) -> bool:
	return CATALOG.has(item) and CATALOG[item].ground_cells == 2

func take(item: String) -> bool:
	if held != "" or not trunk.has(item):
		return false
	trunk.erase(item)
	held = item
	return true

func return_held() -> bool:
	if held == "":
		return false
	trunk.append(held)
	held = ""
	return true

static func footprint(item: String, at: Vector2i, rotated: bool = false) -> Array[Vector2i]:
	var cells: Array[Vector2i] = []
	if at == NONE or not can_place(item):
		return cells
	cells.append(at)
	if can_rotate(item):
		cells.append(at + (Vector2i(0,1) if rotated else Vector2i(1,0)))
	return cells

func occupied_cells(item: String) -> Array[Vector2i]:
	return footprint(item,position_of(item),is_rotated(item))

func is_rotated(item: String) -> bool:
	return _rotated.has(item)

func place(item: String, at: Vector2i, rotated: bool = false) -> bool:
	if held == "" or held != item:
		return false
	var cells := footprint(item,at,rotated)
	if cells.is_empty():
		return false
	for p in cells:
		if item_at(p) != "":
			return false
	placed[item] = at
	if rotated and can_rotate(item):
		_rotated[item] = true
	held = ""
	return true

func pack(item: String) -> bool:
	if held != "" or not placed.has(item) or (item == "table" and coffee_on_table):
		return false
	placed.erase(item)
	_rotated.erase(item)
	held = item
	return true

func item_at(at: Vector2i) -> String:
	for item: String in placed:
		if occupied_cells(item).has(at):
			return item
	return ""

func position_of(item: String) -> Vector2i:
	return placed.get(item,NONE)

func held_description() -> String:
	return "Empty hands" if held == "" else names[held]

func mount_coffee() -> bool:
	if held != "coffee" or not placed.has("table") or coffee_on_table:
		return false
	held = ""
	coffee_on_table = true
	return true

func pack_coffee() -> bool:
	if held != "" or not coffee_on_table:
		return false
	coffee_on_table = false
	held = "coffee"
	return true
