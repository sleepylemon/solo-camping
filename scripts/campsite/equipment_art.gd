extends RefCounted
const SUV_DAY = preload("res://assets/sprites/equipment/suv_day.png")
const SUV_NIGHT = preload("res://assets/sprites/equipment/suv_night.png")
const GEAR_DAY = preload("res://assets/sprites/equipment/gear_day.png")
const GEAR_NIGHT = preload("res://assets/sprites/equipment/gear_night.png")
const ITEMS := ["tent","fire","table","chair"]

static func draw_suv(c: Node2D,p: Vector2,night: bool,opened: bool) -> void:
	c.draw_texture_rect_region(SUV_NIGHT if night else SUV_DAY,Rect2(p-Vector2(48,45),Vector2(96,64)),Rect2(Vector2(96 if opened else 0,0),Vector2(96,64)))

static func draw_gear(c: Node2D,p: Vector2,item: String,night: bool,packed: bool) -> void:
	if item == "coffee":
		var at := p-Vector2(7,13)
		var tint := Color("#c6b48c") if not night else Color("#827f7d")
		c.draw_rect(Rect2(at-Vector2(-3,3),Vector2(7,4)),Color("#554b42"),false,1)
		c.draw_rect(Rect2(at,Vector2(14,11)),tint)
		c.draw_rect(Rect2(at,Vector2(14,11)),Color("#62584c"),false,1)
		c.draw_rect(Rect2(at+Vector2(5,4),Vector2(4,4)),Color("#62584c"))
		return
	var index := ITEMS.find(item)
	if index == -1:
		return
	if not packed and index >= 2:
		index += 2
	c.draw_texture_rect_region(GEAR_NIGHT if night else GEAR_DAY,Rect2(p-Vector2(20,31),Vector2(40,40)),Rect2(Vector2(index*40,0),Vector2(40,40)))
