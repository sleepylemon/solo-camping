extends RefCounted
## One owner/location per item. Scene owns navigation and reach checks.
const ITEMS := ["tent", "fire", "table", "chair", "coffee"]
const NAMES := {"tent":"Tent", "fire":"Fire kit", "table":"Camp table", "chair":"Camp chair", "coffee":"Coffee box"}
const NONE := Vector2i(-1,-1)
var trunk: Array[String] = ["tent", "fire", "table", "chair", "coffee"]
var held := ""
var coffee_on_table := false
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
	if held == "" or held != item or item == "coffee" or at == NONE or item_at(at) != "":
		return false
	placed[item] = at
	held = ""
	return true

func pack(item: String) -> bool:
	if held != "" or not placed.has(item) or (item == "table" and coffee_on_table):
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
