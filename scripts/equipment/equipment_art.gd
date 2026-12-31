extends RefCounted
const SUV_DAY = preload("res://assets/sprites/equipment/suv_day.png")
const SUV_NIGHT = preload("res://assets/sprites/equipment/suv_night.png")
const GEAR_DAY = preload("res://assets/sprites/equipment/gear_day.png")
const GEAR_NIGHT = preload("res://assets/sprites/equipment/gear_night.png")
const TABLE_DAY = preload("res://assets/sprites/equipment/coffee_table_day.png")
const TABLE_NIGHT = preload("res://assets/sprites/equipment/coffee_table_night.png")
const COFFEE_BAG_DAY = preload("res://assets/sprites/equipment/coffee_bag_day.png")
const COFFEE_BAG_NIGHT = preload("res://assets/sprites/equipment/coffee_bag_night.png")
const CamperArt = preload("res://scripts/player/camper_art.gd")
const TABLE_FRAME := Vector2(64,56)
const TABLE_ANCHOR := Vector2(32,40)
const BAG_FRAME := Vector2(14,14)
const Equipment = preload("res://scripts/equipment/equipment_system.gd")

static func draw_suv(c: Node2D,p: Vector2,night: bool,opened: bool) -> void:
	c.draw_texture_rect_region(SUV_NIGHT if night else SUV_DAY,Rect2(p-Vector2(48,45),Vector2(96,64)),Rect2(Vector2(96 if opened else 0,0),Vector2(96,64)))

static func draw_gear(c: Node2D,p: Vector2,item: String,night: bool,packed: bool) -> void:
	if item == "coffee":
		c.draw_texture_rect(COFFEE_BAG_NIGHT if night else COFFEE_BAG_DAY,Rect2(p-Vector2(7,12),BAG_FRAME),false)
		return
	if item == "table" and not packed:
		draw_table(c,p,false,night,false)
		return
	if not Equipment.CATALOG.has(item):
		return
	var index: int = Equipment.CATALOG[item].atlas_index
	if index == -1:
		return
	if not packed and index >= 2:
		index += 2
	c.draw_texture_rect_region(GEAR_NIGHT if night else GEAR_DAY,Rect2(p-Vector2(20,31),Vector2(40,40)),Rect2(Vector2(index*40,0),Vector2(40,40)))


## Two-tile table. The first occupied cell is the anchor; the second is
## screen (+16,+8) or (-16,+8). The table and its coffee equipment are
## independently layered so an empty table and kitchen setup share geometry.
static func draw_table(c: Node2D,anchor_pos: Vector2,rotated: bool,night: bool,coffee_on: bool,heating: bool=false) -> void:
	var texture: Texture2D = TABLE_NIGHT if night else TABLE_DAY
	var frame := 2 if rotated else 0
	var destination := Rect2(anchor_pos-TABLE_ANCHOR,TABLE_FRAME)
	c.draw_texture_rect_region(texture,destination,Rect2(Vector2(frame*64,0),TABLE_FRAME))
	if coffee_on:
		c.draw_texture_rect_region(texture,destination,Rect2(Vector2((frame+1)*64,0),TABLE_FRAME))
		if heating:
			# Warm 2px burner glow, bounded to the represented stove.
			var at := anchor_pos+Vector2(-19 if rotated else 19,-8)
			c.draw_rect(Rect2(at,Vector2(2,1)),Color("#e5ad64" if not night else "#e0a469"))

## Reconstruct the actual sprite hand position from its 5-frame walk cycle.
## This follows the exact frame/stride and bob used by generate_camper.py.
static func coffee_carry_hand(direction: int,moving: bool,clock: float) -> Vector2:
	var frame := CamperArt.animation_frame(moving,clock)
	var stride: int = [0,-2,0,2,0][frame]
	var bob := 1 if frame==2 or frame==4 else 0
	var dir := posmod(direction,8)
	var flipped := dir==3 or dir==4 or dir==5
	var side := dir!=2 and dir!=6
	var x: int
	var y: int
	if side:
		x = 23+int(stride/2.0)
		y = 28-bob-int(abs(stride)/2.0)
		if flipped:
			x = 31-x
	elif dir==2:
		x = 23
		y = 29-bob-int(stride/2.0)
	else:
		x = 8
		y = 29-bob+int(stride/2.0)
	return Vector2(x,y)-CamperArt.ANCHOR

## Draw behind before the camper and the satchel face in front afterward.
## In near-facing poses, the body overlaps the leg but grip remains behind
## actual skin pixels rather than looking pasted on top of the hand.
static func draw_coffee_carry(c: Node2D,pos: Vector2,direction: int,moving: bool,clock: float,night: bool,behind: bool) -> void:
	var texture: Texture2D = COFFEE_BAG_NIGHT if night else COFFEE_BAG_DAY
	var hand := pos+coffee_carry_hand(direction,moving,clock)
	# The 10x10 carried variant is smaller than packed gear on the ground.
	# Handle's upper pixels sit under the lowered hand; bottom near the boot.
	var top_left := (hand-Vector2(5,1)).round()
	if behind:
		c.draw_texture_rect(texture,Rect2(top_left,Vector2(10,10)),false)
	elif posmod(direction,8)<=4:
		# Only redraw the body (not handle) for the five camera-facing poses.
		c.draw_texture_rect_region(texture,Rect2(top_left+Vector2(0,3),Vector2(10,7)),Rect2(0,4,14,10))
