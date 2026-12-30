extends RefCounted
## One owner/location per item. Scene owns navigation and reach checks.
const ITEMS := ["tent", "fire", "table", "chair"]
const NAMES := {"tent":"Tent", "fire":"Fire kit", "table":"Camp table", "chair":"Camp chair"}
const NONE := Vector2i(-1,-1)
var trunk: Array[String] = ["tent", "fire", "table", "chair"]
var held := ""
var placed: Dictionary = {} # equipment ID -> map cell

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

func place(item: String, at: Vector2i) -> bool:
	if held == "" or held != item or at == NONE or item_at(at) != "":
		return false
	placed[item] = at
	held = ""
	return true

func pack(item: String) -> bool:
	if held != "" or not placed.has(item):
		return false
	placed.erase(item)
	held = item
	return true

func item_at(at: Vector2i) -> String:
	for item: String in placed:
		if placed[item] == at:
			return item
	return ""

func position_of(item: String) -> Vector2i:
	return placed.get(item,NONE)

func held_description() -> String:
	return "Empty hands" if held == "" else NAMES[held]
