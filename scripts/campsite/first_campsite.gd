extends Node2D
## Small, deterministic isometric playground. All procedural artwork is original.

const Art = preload("res://scripts/campsite/pixel_art.gd")
const CamperArt = preload("res://scripts/campsite/camper_art.gd")
const TerrainArt = preload("res://scripts/campsite/terrain_art.gd")
const WoodArt = preload("res://scripts/campsite/wood_art.gd")
const WoodSystem = preload("res://scripts/campsite/wood_system.gd")
const HUD = preload("res://scripts/campsite/campsite_hud.gd")
const CHOP_DURATION := 1.1
const FIREWOOD_SECONDS := 30.0
var wood = WoodSystem.new()
var selected := Vector2i(-1,-1)
var chopping := 0.0
var chop_target := Vector2i(-1,-1)
var fire_fuel := 0.0
var terrain_edges: Dictionary = {}
var hud: CanvasLayer
const SIZE := 20
const HALF_TILE := Vector2(16, 8)
const NONE := Vector2i(-1, -1)
const DIRECTIONS := [Vector2i(1, 0), Vector2i(0, 1), Vector2i(-1, 0), Vector2i(0, -1)]
const START := Vector2i(10, 12)
var trees: Dictionary = {}
var lake: Dictionary = {}
var tiles: Dictionary = {}
var navigation := AStarGrid2D.new()
var cell := START
var player_grid := Vector2(START)
var steps: Array[Vector2i] = []
var next_cell := START
var tent_cell := NONE
var fire_cell := NONE
var fire_lit := false
var placement := ""
var facing := 1
var camper_direction := CamperArt.DEFAULT_DIRECTION
var clock := 0.0
var night := true
var camera: Camera2D
var message := "Tap a pine tree to gather wood, or find a quiet campsite."

func _ready() -> void:
	_generate_map()
	camera = Camera2D.new()
	camera.position = iso(player_grid) + Vector2(0, -12)
	add_child(camera)
	camera.make_current()
	_build_hud()

func iso(p: Vector2) -> Vector2:
	return Vector2((p.x - p.y) * HALF_TILE.x, (p.x + p.y) * HALF_TILE.y)

func unproject(p: Vector2) -> Vector2i:
	return Vector2i(roundi((p.x / HALF_TILE.x + p.y / HALF_TILE.y) * 0.5), roundi((p.y / HALF_TILE.y - p.x / HALF_TILE.x) * 0.5))

func in_bounds(p: Vector2i) -> bool:
	return p.x >= 0 and p.y >= 0 and p.x < SIZE and p.y < SIZE

func _generate_map() -> void:
	var rng := RandomNumberGenerator.new()
	rng.seed = 216
	navigation.region = Rect2i(0, 0, SIZE, SIZE)
	navigation.diagonal_mode = AStarGrid2D.DIAGONAL_MODE_NEVER
	navigation.update()
	for y in SIZE:
		for x in SIZE:
			var p := Vector2i(x, y)
			var shore := Vector2((x - 3.0) / 4.5, (y - 10.0) / 6.5).length()
			var is_lake := shore < 1.0
			var clearing := Vector2(x - 10.0, y - 11.0).length() < 4.6
			tiles[p] = rng.randi_range(0, 3)
			if is_lake:
				lake[p] = true
			elif not clearing and rng.randf() < 0.25 and x > 0 and y > 0:
				trees[p] = rng.randi_range(0, 2)
			navigation.set_point_solid(p, is_lake or trees.has(p))
	for p: Vector2i in tiles:
		terrain_edges[p] = TerrainArt.edge_mask(p,lake,SIZE)

func _build_hud() -> void:
	hud = HUD.new()
	add_child(hud)
	hud.build({
		"tent": _toggle_tent, "fire": _toggle_fire, "light": _toggle_light,
		"interact": _interact, "split": _split_selected, "drop": _drop_wood,
	})
	_update_hud()

func _update_hud() -> void:
	hud.status.text = message
	hud.inventory.text = "PINE LAKE   |   %s   |   Fire: %ds" % [wood.carry_description(),ceili(fire_fuel)]
	hud.tent_button.text = "Pack [E]" if tent_cell != NONE else "Tent [E]"
	hud.fire_button.text = "Douse [F]" if fire_lit else ("Light [F]" if fire_cell != NONE else "Fire [F]")
	hud.light_button.text = "Morning [T]" if night else "Night [T]"
	var near := _in_reach(selected) and chopping <= 0.0
	var action := "Action [R]"
	if trees.has(selected):
		action = "Chop [R]"
	elif wood.has_wood(selected):
		action = "Pick up [R]"
	elif selected != NONE and selected == fire_cell:
		action = "Feed [R]"
	hud.action_button.text = action
	hud.action_button.disabled = not near or action == "Action [R]"
	hud.split_button.disabled = not near or wood.largest_at(selected) <= WoodSystem.Tier.SMALL or wood.carried_count != 0
	hud.drop_button.disabled = wood.carried_count == 0 or chopping > 0.0 or not _settled()

func _process(delta: float) -> void:
	clock += delta
	if fire_lit:
		fire_fuel = maxf(0.0,fire_fuel-delta)
		if fire_fuel <= 0.0:
			fire_lit = false
			message = "The fire has gone out. Bring some small firewood."
	if chopping > 0.0:
		chopping = maxf(0.0,chopping-delta)
		if chopping <= 0.0:
			_finish_chop()
		_update_hud()
		queue_redraw()
		return
	if player_grid.distance_to(Vector2(next_cell)) > 0.001:
		player_grid = player_grid.move_toward(Vector2(next_cell), delta * (3.0 if wood.carried_tier == WoodSystem.Tier.LARGE else (4.0 if wood.carried_tier == WoodSystem.Tier.MEDIUM else 5.0)))
	else:
		cell = next_cell
		player_grid = Vector2(cell)
		var direction := Vector2.ZERO
		direction.x = float(Input.is_action_pressed("move_right") or Input.is_action_pressed("ui_right")) - float(Input.is_action_pressed("move_left") or Input.is_action_pressed("ui_left"))
		direction.y = float(Input.is_action_pressed("move_down") or Input.is_action_pressed("ui_down")) - float(Input.is_action_pressed("move_up") or Input.is_action_pressed("ui_up"))
		if direction != Vector2.ZERO:
			steps.clear()
			selected = NONE
			# Screen-relative horizontal/vertical moves choose the closest available grid neighbor.
			var desired := unproject(direction * Vector2(32.0, 16.0))
			var diagonal := cell + Vector2i(signi(desired.x), signi(desired.y))
			if desired.x != 0 and desired.y != 0 and _walkable(diagonal) and _walkable(cell + Vector2i(signi(desired.x), 0)) and _walkable(cell + Vector2i(0, signi(desired.y))):
				_take_step(diagonal)
				camera.position = (iso(player_grid) + Vector2(0, -12)).round()
				_update_hud()
				queue_redraw()
				return
			var best := NONE
			var score := -2.0
			for d: Vector2i in DIRECTIONS:
				var target := cell + d
				if not _walkable(target):
					continue
				var dot := Vector2(d).normalized().dot(Vector2(desired).normalized())
				if dot > score and dot > 0.0:
					score = dot
					best = target
			if best != NONE:
				_take_step(best)
		elif not steps.is_empty():
			var target: Vector2i = steps.pop_front()
			if _walkable(target):
				_take_step(target)
			else:
				steps.clear()
	camera.position = (iso(player_grid) + Vector2(0, -12)).round()
	_update_hud()
	queue_redraw()

func _take_step(target: Vector2i) -> void:
	_face_toward(target)
	next_cell = target

func _face_toward(target: Vector2i) -> void:
	var delta := iso(Vector2(target - cell))
	if delta.length_squared() < 0.001:
		return
	camper_direction = CamperArt.direction_index(delta)
	if absf(delta.x) > 0.01:
		facing = 1 if delta.x > 0.0 else -1

func _walkable(p: Vector2i) -> bool:
	return in_bounds(p) and not navigation.is_point_solid(p) and p != tent_cell and p != fire_cell

func _unhandled_input(event: InputEvent) -> void:
	if event is InputEventKey and event.pressed and not event.echo:
		match event.physical_keycode:
			KEY_E:
				_toggle_tent()
			KEY_F:
				_toggle_fire()
			KEY_T:
				_toggle_light()
			KEY_R:
				_interact()
			KEY_Q:
				_split_selected()
			KEY_G:
				_drop_wood()
			KEY_ESCAPE:
				placement = ""
				selected = NONE
				steps.clear()
				message = "Take your time."
	elif event is InputEventMouseButton and event.pressed and event.button_index == MOUSE_BUTTON_LEFT:
		_select_world(get_global_mouse_position())

func _select_world(world_point: Vector2) -> void:
	var target := unproject(world_point)
	if placement == "" and not wood.has_wood(target) and not trees.has(target) and target != fire_cell:
		# Select the frontmost visible tree canopy, not just the tiny ground cell.
		var depth := -INF
		for p: Vector2i in trees:
			var base := iso(Vector2(p))
			var hit := Rect2(base-Vector2(14,55),Vector2(28,58))
			if hit.has_point(world_point) and base.y > depth:
				target = p
				depth = base.y
	_select(target)

func _select(target: Vector2i) -> void:
	if chopping > 0.0:
		return
	if placement != "":
		_place(target)
		return
	if trees.has(target) or wood.has_wood(target) or (fire_cell != NONE and target == fire_cell):
		selected = target
		if not _in_reach(target):
			_walk_to_neighbor(target)
		else:
			steps.clear()
		message = "Selected pine: Chop [R]." if trees.has(target) else ("Selected wood: Pick up [R] or Split [Q]." if wood.has_wood(target) else "Selected campfire: Feed [R] with small firewood.")
	elif _walkable(target):
		selected = NONE
		_set_path(target)

func _set_path(target: Vector2i) -> void:
	var path := navigation.get_id_path(next_cell,target)
	steps.clear()
	for i in range(1,path.size()):
		steps.append(path[i])

func _walk_to_neighbor(target: Vector2i) -> void:
	var best: Array[Vector2i] = []
	for d: Vector2i in DIRECTIONS:
		var at := target + d
		if not _walkable(at):
			continue
		var path := navigation.get_id_path(next_cell,at)
		if not path.is_empty() and (best.is_empty() or path.size()<best.size()):
			best.assign(path)
	steps.clear()
	for i in range(1,best.size()):
		steps.append(best[i])

func _settled() -> bool:
	return player_grid.distance_to(Vector2(next_cell)) < 0.01 and cell == next_cell

func _in_reach(target: Vector2i) -> bool:
	return target != NONE and _settled() and absi(target.x-cell.x)+absi(target.y-cell.y)<=1

func _interact() -> void:
	if chopping > 0.0 or not _in_reach(selected):
		message = "Walk next to the selected object first."
		return
	steps.clear()
	_face_toward(selected)
	if trees.has(selected):
		if wood.carried_count > 0:
			message = "Put down your wood before chopping."
			return
		chop_target = selected
		chopping = CHOP_DURATION
		message = "Chopping pine..."
	elif wood.has_wood(selected):
		var amount: int = wood.pick_up(selected)
		message = "Carrying %s." % wood.carry_description() if amount > 0 else "Hands full. Drop your current wood first."
	elif selected == fire_cell:
		if wood.consume_firewood():
			fire_fuel += FIREWOOD_SECONDS
			fire_lit = true
			message = "Added firewood. Stay warm."
		else:
			message = "Carry small firewood to fuel the campfire."

func _finish_chop() -> void:
	if trees.has(chop_target) and wood.fell_tree(chop_target):
		trees.erase(chop_target)
		navigation.set_point_solid(chop_target,false)
		message = "Pine felled. Pick up the large log."
		chop_target = NONE

func _split_selected() -> void:
	if chopping > 0.0 or not _in_reach(selected) or wood.carried_count > 0:
		message = "Put wood down and stand next to the pile to split."
		return
	steps.clear()
	var tier: int = wood.split(selected)
	message = "Split into two %s pieces." % WoodSystem.LABEL[tier] if tier > 0 else "This wood is already small enough."

func _drop_wood() -> void:
	if chopping > 0.0 or not _settled():
		return
	if wood.drop(cell) > 0:
		selected = cell
		steps.clear()
		message = "Wood placed on the ground. Select it to split or pick up."

func _toggle_tent() -> void:
	if chopping > 0.0:
		return
	selected = NONE
	if tent_cell != NONE:
		navigation.set_point_solid(tent_cell, false)
		tent_cell = NONE
		placement = ""
		message = "Tent packed away."
	else:
		placement = "" if placement == "tent" else "tent"
		message = "Tap a nearby grass or dirt tile to pitch your tent." if placement == "tent" else "Take your time."

func _toggle_fire() -> void:
	if chopping > 0.0:
		return
	selected = NONE
	if fire_cell != NONE:
		if not fire_lit and fire_fuel <= 0.0:
			message = "Bring small firewood and select the fire to feed it."
			return
		fire_lit = not fire_lit
		message = "A little warmth in the forest." if fire_lit else "The fire is out."
	else:
		placement = "" if placement == "fire" else "fire"
		message = "Tap a nearby clear tile to make a campfire." if placement == "fire" else "Take your time."

func _toggle_light() -> void:
	night = not night
	message = "The forest settles into twilight." if night else "A fresh morning by the lake."

func _place(target: Vector2i) -> void:
	if not _walkable(target) or wood.has_wood(target) or wood.stumps.has(target) or target == cell or target == next_cell or target.distance_to(cell) > 3.0:
		message = "Choose an empty tile within 3 tiles of the camper."
		return
	steps.clear()
	navigation.set_point_solid(target, true)
	if placement == "tent":
		tent_cell = target
		message = "Home for tonight."
	elif placement == "fire":
		fire_cell = target
		fire_lit = true
		fire_fuel = FIREWOOD_SECONDS
		message = "A little warmth in the forest."
	placement = ""

func _draw() -> void:
	for y in SIZE:
		for x in SIZE:
			var p := Vector2i(x, y)
			var pos := iso(Vector2(p))
			TerrainArt.draw_tile(self,pos,int(tiles.get(p,0)),lake.has(p),night,_is_dirt(p),int(terrain_edges.get(p,0)))
			if placement != "" and _walkable(p) and not wood.has_wood(p) and not wood.stumps.has(p) and p != cell and p != next_cell and p.distance_to(cell) <= 3.0:
				Art.outline_tile(self, pos)
			if lake.has(p) and (x + y) % 3 == 0:
				Art.ripple(self, pos, clock, x + y)
	if selected != NONE:
		Art.outline_tile(self,iso(Vector2(selected)))
	# Painter's algorithm: feet / base position sorted by isometric depth.
	var objects: Array[Dictionary] = []
	for p: Vector2i in trees:
		objects.append({"kind": "tree", "p": Vector2(p), "variant": trees[p]})
	for p: Vector2i in wood.stumps:
		objects.append({"kind":"stump","p":Vector2(p)})
	for p: Vector2i in wood.piles:
		objects.append({"kind":"wood","p":Vector2(p),"items":wood.piles[p]})
	if tent_cell != NONE:
		objects.append({"kind": "tent", "p": Vector2(tent_cell)})
	if fire_cell != NONE:
		if fire_lit:
			Art.glow(self, iso(Vector2(fire_cell)), night)
		objects.append({"kind": "fire", "p": Vector2(fire_cell)})
	objects.append({"kind": "camper", "p": player_grid})
	objects.sort_custom(func(a: Dictionary, b: Dictionary) -> bool:
		return a.p.x + a.p.y < b.p.x + b.p.y)
	for object in objects:
		var pos := iso(object.p).round()
		match object.kind:
			"tree":
				if Vector2i(object.p) == chop_target and chopping > 0.0 and chopping < 0.45:
					draw_set_transform(pos,(1.0-chopping/0.45)*1.25,Vector2.ONE)
					Art.tree(self,Vector2.ZERO,object.variant,night)
					draw_set_transform(Vector2.ZERO)
				else:
					Art.tree(self,pos,object.variant,night)
			"stump": WoodArt.sprite(self,pos,0,night)
			"wood": WoodArt.pile(self,pos,object.items,night)
			"tent": Art.tent(self, pos, night)
			"fire": Art.fire(self, pos, fire_lit, clock)
			"camper":
				CamperArt.draw_camper(self,pos,camper_direction,player_grid.distance_to(Vector2(next_cell))>0.01,clock,night)
				WoodArt.carry(self,pos,wood.carried_tier,wood.carried_count,night,facing)
				if chopping > 0.0:
					WoodArt.sprite(self,pos+Vector2(facing*9,-12-int(sin(clock*16)*6)),4,night)

func _is_dirt(p: Vector2i) -> bool:
	return Vector2(p-Vector2i(10,11)).length()<3.4 or (p.x>=10 and absi(p.y-p.x-1)<2)
