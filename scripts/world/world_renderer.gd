extends RefCounted
## Draw onto the campsite canvas during its _draw callback.
const Layout = preload("res://scripts/world/pine_lake_layout.gd")
const Art = preload("res://scripts/world/pixel_art.gd")
const CamperArt = preload("res://scripts/player/camper_art.gd")
const GearArt = preload("res://scripts/equipment/equipment_art.gd")
const WoodArt = preload("res://scripts/wood/wood_art.gd")
const TerrainArt = preload("res://scripts/world/terrain_art.gd")
const GearSystem = preload("res://scripts/equipment/equipment_system.gd")
const Placement = preload("res://scripts/equipment/placement_system.gd")
const SIZE := Layout.SIZE
const CAR_REAR := Layout.CAR_REAR
const CAR_CENTER := Layout.CAR_CENTER
const NONE := GearSystem.NONE

static func _draw_placement_preview(scene: Node2D) -> void:
	if scene.placement == "" or scene.placement_preview == NONE:
		return
	var valid: bool = scene._placement_valid(scene.placement,scene.placement_preview,scene.placement_rotated)
	var fill := Color("#88c5a566") if valid else Color("#e19a9666")
	var edge := Color("#bde3ba") if valid else Color("#ffb6a9")
	for occupied: Vector2i in GearSystem.footprint(scene.placement,scene.placement_preview,scene.placement_rotated):
		if not scene.in_bounds(occupied):
			continue
		var pos: Vector2 = scene.iso(Vector2(occupied))
		var diamond := PackedVector2Array([pos+Vector2(-15,0),pos+Vector2(0,-7),pos+Vector2(15,0),pos+Vector2(0,7)])
		scene.draw_colored_polygon(diamond,fill)
		diamond.append(diamond[0])
		scene.draw_polyline(diamond,edge,2.0)

static func draw(scene: Node2D) -> void:
	for y in SIZE:
		for x in SIZE:
			var p := Vector2i(x, y)
			var pos: Vector2 = scene.iso(Vector2(p))
			TerrainArt.draw_tile(scene,pos,int(scene.tiles.get(p,0)),scene.lake.has(p),scene.night,Layout.is_dirt(p),int(scene.terrain_edges.get(p,0)),p.y - Layout.ROAD.position.y if Layout.is_road(p) else -1)
			if scene.decorations.has(p) and scene.gear.item_at(p) == "" and not scene.wood.has_wood(p):
				TerrainArt.draw_decoration(scene,pos,scene.decorations[p],scene.night)
			if scene.placement != "" and p.distance_to(scene.cell) <= Placement.RANGE and scene._placement_valid(scene.placement,p,scene.placement_rotated):
				Art.outline_tile(scene,pos)
			if scene.lake.has(p) and (x + y) % 3 == 0:
				Art.ripple(scene, pos, scene.clock, x + y)
	_draw_placement_preview(scene)
	if scene.selected != NONE:
		for occupied: Vector2i in scene._target_cells(scene.selected):
			Art.outline_tile(scene,scene.iso(Vector2(occupied)))
	# Painter's algorithm: feet / base position sorted by isometric depth.
	var objects: Array[Dictionary] = [{"kind":"suv","p":Vector2(CAR_REAR)}]
	for p: Vector2i in scene.trees:
		objects.append({"kind": "tree", "p": Vector2(p), "variant": scene.trees[p]})
	for p: Vector2i in scene.wood.stumps:
		objects.append({"kind":"stump","p":Vector2(p)})
	for p: Vector2i in scene.wood.piles:
		objects.append({"kind":"wood","p":Vector2(p),"items":scene.wood.piles[p]})
	for item: String in ["table","chair"]:
		if scene.gear.placed.has(item):
			var anchor: Vector2i = scene.gear.position_of(item)
			var occupied: Array[Vector2i] = scene.gear.occupied_cells(item)
			# The front footprint tile controls sorting; art remains anchor-relative.
			objects.append({"kind":"equipment","p":Vector2(occupied.back()),"anchor":anchor,"item":item})
	if scene.tent_cell != NONE:
		objects.append({"kind": "tent", "p": Vector2(scene.tent_cell)})
	if scene.fire_cell != NONE:
		if scene.fire_lit:
			Art.glow(scene, scene.iso(Vector2(scene.fire_cell)), scene.night)
		objects.append({"kind": "fire", "p": Vector2(scene.fire_cell)})
	if not scene.seated:
		objects.append({"kind": "camper", "p": scene.player_grid})
	objects.sort_custom(func(a: Dictionary, b: Dictionary) -> bool:
		return a.p.x + a.p.y < b.p.x + b.p.y)
	for object in objects:
		var pos: Vector2 = scene.iso(object.p).round()
		match object.kind:
			"tree":
				if Vector2i(object.p) == scene.chop_target and scene.chopping > 0.0 and scene.chopping < 0.45:
					scene.draw_set_transform(pos,(1.0-scene.chopping/0.45)*1.25,Vector2.ONE)
					Art.tree(scene,Vector2.ZERO,object.variant,scene.night)
					scene.draw_set_transform(Vector2.ZERO)
				else:
					Art.tree(scene,pos,object.variant,scene.night)
			"suv": GearArt.draw_suv(scene,scene.iso(CAR_CENTER),scene.night,scene.trunk_open)
			"equipment":
				if object.item == "table":
					GearArt.draw_table(scene,scene.iso(Vector2(object.anchor)),scene.gear.is_rotated("table"),scene.night,scene.gear.coffee_on_table,scene.coffee.heating)
				else:
					GearArt.draw_gear(scene,pos,object.item,scene.night,false)
					if object.item == "chair" and scene.seated:
						CamperArt.draw_seated(scene,pos,scene.night,scene.cup_held,scene.sip_time > 0.0)
			"stump": WoodArt.sprite(scene,pos,0,scene.night)
			"wood": WoodArt.pile(scene,pos,object.items,scene.night)
			"tent": Art.tent(scene, pos, scene.night)
			"fire": Art.fire(scene, pos, scene.fire_lit, scene.clock)
			"camper":
				var moving: bool = scene.player_grid.distance_to(Vector2(scene.next_cell))>0.01
				if scene.gear.held == "coffee":
					GearArt.draw_coffee_carry(scene,pos,scene.camper_direction,moving,scene.clock,scene.night,true)
				CamperArt.draw_camper(scene,pos,scene.camper_direction,moving,scene.clock,scene.night)
				WoodArt.carry(scene,pos,scene.wood.carried_tier,scene.wood.carried_count,scene.night,scene.facing)
				if scene.gear.held == "coffee":
					GearArt.draw_coffee_carry(scene,pos,scene.camper_direction,moving,scene.clock,scene.night,false)
				elif scene.gear.held != "":
					GearArt.draw_gear(scene,pos+Vector2(scene.facing*3,-12),scene.gear.held,scene.night,true)
				if scene.cup_held or scene.sip_time > 0.0:
					var at: Vector2 = pos+Vector2(scene.facing*7,-21 if scene.sip_time > 0.0 else -14)
					scene.draw_rect(Rect2(at,Vector2(5,5)),Color("#e8dbbd"))
					scene.draw_rect(Rect2(at+Vector2(5,1),Vector2(2,3)),Color("#b7a88b"),false,1)
				if scene.chopping > 0.0:
					WoodArt.sprite(scene,pos+Vector2(scene.facing*9,-12-int(sin(scene.clock*16)*6)),4,scene.night)
