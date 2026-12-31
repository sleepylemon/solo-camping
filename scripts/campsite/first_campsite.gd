extends Node2D
## Small, deterministic isometric playground. All procedural artwork is original.

const DragMove = preload("res://scripts/campsite/drag_move.gd")
var drag := DragMove.new()
const Responsive = preload("res://scripts/campsite/responsive_layout.gd")
const Art = preload("res://scripts/campsite/pixel_art.gd")
const CamperArt = preload("res://scripts/campsite/camper_art.gd")
const TerrainArt = preload("res://scripts/campsite/terrain_art.gd")
const WoodArt = preload("res://scripts/campsite/wood_art.gd")
const WoodSystem = preload("res://scripts/campsite/wood_system.gd")
const HUD = preload("res://scripts/campsite/campsite_hud.gd")
const GearSystem = preload("res://scripts/campsite/equipment_system.gd")
const CoffeeSystem = preload("res://scripts/campsite/coffee_system.gd")
const CoffeeView = preload("res://scripts/campsite/coffee_view.gd")
const CampfireAudio = preload("res://scripts/campsite/campfire_audio.gd")
var campfire_audio: Node
var coffee = CoffeeSystem.new()
var coffee_view: Control
var cup_held := false
var sip_time := 0.0
# Seat is visual occupancy; navigation cell stays at the free approach tile.
var seated := false
const GearArt = preload("res://scripts/campsite/equipment_art.gd")
const Layout = preload("res://scripts/campsite/pine_lake_layout.gd")
const CAR_FOOTPRINT := Layout.CAR_FOOTPRINT
const CAR_REAR := Layout.CAR_REAR
const CAR_CENTER := Layout.CAR_CENTER
const CAMPSITE := Layout.CAMPSITE
var gear = GearSystem.new()
var trunk_open := false
const CHOP_DURATION := 1.1
const FIREWOOD_SECONDS := 30.0
var wood = WoodSystem.new()
var selected := Vector2i(-1,-1)
var chopping := 0.0
var chop_target := Vector2i(-1,-1)
var fire_fuel := 0.0
var terrain_edges: Dictionary = {}
var hud: CanvasLayer
const SIZE := Layout.SIZE
const HALF_TILE := Vector2(16, 8)
const NONE := Vector2i(-1, -1)
const DIRECTIONS := [Vector2i(1, 0), Vector2i(0, 1), Vector2i(-1, 0), Vector2i(0, -1)]
const START := Layout.START
var trees: Dictionary = {}
var decorations: Dictionary = {}
var lake: Dictionary = {}
var tiles: Dictionary = {}
var navigation := AStarGrid2D.new()
var cell := START
var player_grid := Vector2(START)
var steps: Array[Vector2i] = []
var next_cell := START
var tent_cell: Vector2i:
	get: return gear.position_of("tent")
var fire_cell: Vector2i:
	get: return gear.position_of("fire")
var fire_lit := false
var placement := ""
var facing := 1
var camper_direction := CamperArt.DEFAULT_DIRECTION
var clock := 0.0
var night := false
var camera: Camera2D
var portrait_mode := false
var applied_view := Vector2.ZERO
var message := "Just arrived! Tap your SUV, walk to the trunk and unpack gear."

func _ready() -> void:
	_generate_map()
	campfire_audio = CampfireAudio.new()
	add_child(campfire_audio)
	camera = Camera2D.new()
	camera.position = iso(player_grid) + Vector2(0, -12)
	add_child(camera)
	camera.make_current()
	_build_hud()
	get_window().size_changed.connect(_queue_responsive_layout)
	get_window().focus_exited.connect(_cancel_drag)
	_apply_responsive_layout()

func _queue_responsive_layout() -> void:
	_apply_responsive_layout.call_deferred()

func _apply_responsive_layout() -> void:
	var window := get_window()
	portrait_mode = Responsive.portrait(window.size)
	var base := Responsive.base_size(portrait_mode)
	if window.content_scale_size != base:
		window.content_scale_size = base
	var view := get_viewport().get_visible_rect().size
	# A tall display gets the approved close view. Both axes share one scale.
	camera.zoom = Vector2.ONE * (3.0 if portrait_mode else 1.0)
	if view != applied_view or hud.tall != portrait_mode:
		_cancel_drag()
		applied_view = view
		hud.apply_layout(view,portrait_mode)
		coffee_view.apply_layout(view,portrait_mode)
	_update_hud()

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
			var tile := Layout.at(p)
			tiles[p] = rng.randi_range(0, 3)
			if tile == "~":
				lake[p] = true
			elif tile in ["1", "2", "3"]:
				trees[p] = int(tile) - 1
			elif tile in ["r", "b"]:
				decorations[p] = tile
			navigation.set_point_solid(p, lake.has(p) or trees.has(p))
	for x in range(CAR_FOOTPRINT.position.x,CAR_FOOTPRINT.end.x):
		for y in range(CAR_FOOTPRINT.position.y,CAR_FOOTPRINT.end.y):
			var p := Vector2i(x,y)
			trees.erase(p)
			navigation.set_point_solid(p,true)
	for p: Vector2i in tiles:
		terrain_edges[p] = TerrainArt.edge_mask(p,lake,SIZE)

func _build_hud() -> void:
	hud = HUD.new()
	add_child(hud)
	hud.build({
		"tent": _toggle_tent, "fire": _toggle_fire, "light": _toggle_light,
		"interact": _interact, "split": _split_selected, "drop": _drop_wood,
		"take": _take_gear, "return_gear": _return_gear, "close_trunk": _close_trunk,
	})
	hud.drag_indicator.model = drag
	coffee_view = CoffeeView.new()
	hud.add_child(coffee_view)
	coffee_view.build(coffee,_close_coffee,_take_cup)
	_update_hud()

func _open_coffee() -> void:
	if gear.coffee_on_table and _in_reach(gear.position_of("table")) and _hands_free():
		steps.clear()
		coffee_view.open()

func _close_coffee() -> void:
	coffee_view.close()

func _take_cup() -> void:
	if not coffee.finished or not _hands_free():
		return
	cup_held = true
	_close_coffee()
	coffee = CoffeeSystem.new()
	coffee_view.model = coffee
	coffee_view.last_hint = ""
	selected = NONE
	message = "Your coffee is ready. Walk somewhere peaceful, then R to sip."

func _update_hud() -> void:
	if trunk_open and not _in_reach(CAR_REAR):
		trunk_open = false
	hud.status.text = message
	var carried: String = "Coffee cup" if cup_held else (gear.held_description() if gear.held != "" else wood.carry_description())
	hud.inventory.text = "PINE LAKE\n%s • %s • Fire %ds" % ["Night" if night else "Morning",carried,ceili(fire_fuel)] if portrait_mode else "PINE LAKE   |   %s   |   Fire: %ds" % [carried,ceili(fire_fuel)]
	hud.tent_button.text = hud.touch_label("Pack tent [E]" if tent_cell != NONE else "Tent [E]")
	hud.fire_button.text = hud.touch_label("Douse [F]" if fire_lit else ("Light [F]" if fire_cell != NONE else "Fire [F]"))
	hud.light_button.text = hud.touch_label("Morning [T]" if night else "Night [T]")
	var near := _in_reach(selected) and chopping <= 0.0 and not seated
	var action := "Action [R]"
	var enabled := false
	if seated:
		action = "Sip [R]" if cup_held else "Stand [R]"
		enabled = true
	elif gear.item_at(selected) == "chair":
		action = "Sit [R]"
		enabled = near and gear.held == "" and wood.carried_count == 0
	elif selected == CAR_REAR:
		action = "Trunk [R]"
		enabled = near
	elif trees.has(selected):
		action = "Chop [R]"
		enabled = near
	elif wood.has_wood(selected):
		action = "Pick up [R]"
		enabled = near
	elif selected != NONE and selected == fire_cell:
		action = "Feed [R]"
		enabled = near
	elif gear.item_at(selected) != "":
		if gear.item_at(selected) == "table" and gear.held == "coffee":
			action = "Set coffee [R]"
		elif gear.item_at(selected) == "table" and gear.coffee_on_table:
			action = "Brew [R]"
		else:
			action = "Pack [R]"
		enabled = near
	elif cup_held:
		action = "Sip [R]"
		enabled = _settled()
	elif gear.held != "":
		action = "Select table" if gear.held == "coffee" else ("Cancel [R]" if placement != "" else "Place [R]")
		enabled = _settled() and chopping <= 0.0 and gear.held != "coffee"
	hud.action_button.text = hud.touch_label(action)
	hud.action_button.disabled = not enabled
	var can_pack_fire := near and selected == fire_cell and fire_cell != NONE and not fire_lit
	var can_pack_coffee: bool = near and gear.coffee_on_table and gear.item_at(selected) == "table" and _hands_free()
	var can_pack_chair: bool = near and gear.item_at(selected) == "chair" and _hands_free()
	hud.split_button.text = hud.touch_label("Pack [Q]" if can_pack_fire or can_pack_coffee or gear.item_at(selected) == "chair" else "Split [Q]")
	hud.drop_button.text = hud.touch_label("Drop [G]")
	hud.split_button.disabled = not can_pack_fire and not can_pack_coffee and not can_pack_chair and (not near or wood.largest_at(selected) <= WoodSystem.Tier.SMALL or wood.carried_count != 0 or gear.held != "")
	hud.drop_button.disabled = seated or wood.carried_count == 0 or chopping > 0.0 or not _settled()
	hud.update_trunk(trunk_open,gear.trunk,gear.held,GearSystem.NAMES,_hands_free())

func _hands_free() -> bool:
	return wood.carried_count == 0 and gear.held == "" and not cup_held

func _close_trunk() -> void:
	trunk_open = false
	message = "Trunk closed."

func _take_gear(item: String) -> void:
	if not trunk_open or not _in_reach(CAR_REAR) or not _hands_free():
		message = "Stand at the trunk with empty hands."
		return
	if gear.take(item):
		trunk_open = false
		selected = NONE
		placement = ""
		message = "Carrying %s. Walk to a spot, then R to place." % GearSystem.NAMES[item]

func _return_gear() -> void:
	if trunk_open and _in_reach(CAR_REAR) and gear.return_held():
		placement = ""
		message = "Equipment returned to the SUV."

func _process(delta: float) -> void:
	clock += delta
	sip_time = maxf(0.0,sip_time-delta)
	coffee.tick(delta)
	var fire_distance := player_grid.distance_to(Vector2(fire_cell))
	if seated:
		fire_distance = Vector2(gear.position_of("chair")).distance_to(Vector2(fire_cell))
	campfire_audio.update_fire(fire_lit and fire_cell != NONE, fire_distance, delta)
	if (is_instance_valid(coffee_view) and coffee_view.visible) or trunk_open:
		_cancel_drag()
		_update_hud()
		queue_redraw()
		return
	if fire_lit:
		fire_fuel = maxf(0.0,fire_fuel-delta)
		if fire_fuel <= 0.0:
			fire_lit = false
			message = "The fire has gone out. Bring some small firewood."
	if chopping > 0.0:
		_cancel_drag()
		chopping = maxf(0.0,chopping-delta)
		if chopping <= 0.0:
			_finish_chop()
		_update_hud()
		queue_redraw()
		return
	if seated:
		if _movement_direction() != Vector2.ZERO:
			_stand()
		else:
			camera.position = (iso(Vector2(gear.position_of("chair"))) + Vector2(0,-12)).round()
			_update_hud()
			queue_redraw()
			return
	if player_grid.distance_to(Vector2(next_cell)) > 0.001:
		player_grid = player_grid.move_toward(Vector2(next_cell), delta * (3.5 if gear.held != "" else (3.0 if wood.carried_tier == WoodSystem.Tier.LARGE else (4.0 if wood.carried_tier == WoodSystem.Tier.MEDIUM else 5.0))))
	else:
		cell = next_cell
		player_grid = Vector2(cell)
		var direction := _movement_direction()
		if direction != Vector2.ZERO:
			steps.clear()
			selected = NONE
			trunk_open = false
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

func _movement_direction() -> Vector2:
	if drag.active and drag.dragging:
		return drag.direction()
	return Vector2(
		float(Input.is_action_pressed("move_right") or Input.is_action_pressed("ui_right")) - float(Input.is_action_pressed("move_left") or Input.is_action_pressed("ui_left")),
		float(Input.is_action_pressed("move_down") or Input.is_action_pressed("ui_down")) - float(Input.is_action_pressed("move_up") or Input.is_action_pressed("ui_up"))
	)

func _cancel_drag() -> void:
	if drag.active:
		drag.cancel()
		if is_instance_valid(hud):
			hud.drag_indicator.queue_redraw()

func _move_drag(screen: Vector2) -> void:
	var was_dragging := drag.dragging
	drag.move(screen)
	if drag.dragging and not was_dragging:
		steps.clear()
		selected = NONE
	hud.drag_indicator.queue_redraw()

func _input(event: InputEvent) -> void:
	# One pointer stream: Godot emulates mouse events for touch. Once the
	# world owns a press, consume motion/release even over a HUD button.
	if not drag.active:
		return
	if event is InputEventScreenTouch and event.canceled:
		_cancel_drag()
		return
	if event is InputEventMouseMotion:
		_move_drag(event.position)
		get_viewport().set_input_as_handled()
	elif event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_LEFT and not event.pressed:
		_move_drag(event.position)
		var tap := not drag.dragging
		var point := drag.world_origin
		_cancel_drag()
		if tap and not trunk_open and not coffee_view.visible:
			_select_world(point)
		get_viewport().set_input_as_handled()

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
	return in_bounds(p) and not navigation.is_point_solid(p)

func _unhandled_input(event: InputEvent) -> void:
	if is_instance_valid(coffee_view) and coffee_view.visible:
		if event is InputEventKey and event.pressed and event.physical_keycode == KEY_ESCAPE:
			if coffee_view.grinder_view.visible:
				coffee_view.close_grinder()
			elif coffee_view.pour_view.visible:
				coffee_view.close_pour()
			else:
				_close_coffee()
		return
	if trunk_open:
		if event is InputEventKey and event.pressed and event.physical_keycode == KEY_ESCAPE:
			_close_trunk()
		return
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
				_cancel_drag()
				if seated:
					_stand()
				trunk_open = false
				placement = ""
				selected = NONE
				steps.clear()
				message = "Take your time."
	elif event is InputEventMouseButton and event.pressed and event.button_index == MOUSE_BUTTON_LEFT and chopping <= 0.0:
		drag.begin(event.position,get_global_transform_with_canvas().affine_inverse()*event.position)
		get_viewport().set_input_as_handled()

func _select_world(world_point: Vector2) -> void:
	var target := unproject(world_point)
	if placement == "":
		# Furniture and tent can be selected by their visible sprite, not just their base.
		if not wood.has_wood(target) and gear.item_at(target) == "":
			var closest_depth := -INF
			for item: String in gear.placed:
				var base := iso(Vector2(gear.placed[item]))
				if Rect2(base-Vector2(16,28),Vector2(32,34)).has_point(world_point) and base.y > closest_depth:
					target = gear.placed[item]
					closest_depth = base.y
		if gear.item_at(target) != "":
			_select(target)
			return
		var car_hit := Rect2(iso(CAR_CENTER)-Vector2(43,43),Vector2(86,62))
		if CAR_FOOTPRINT.has_point(target) or (car_hit.has_point(world_point) and gear.item_at(target) == "" and not wood.has_wood(target)):
			_select(CAR_REAR)
			return
		if not wood.has_wood(target) and not trees.has(target) and gear.item_at(target) == "":
			# Select the frontmost visible tree canopy.
			var depth := -INF
			for p: Vector2i in trees:
				var base := iso(Vector2(p))
				var hit := Rect2(base-Vector2(14,55),Vector2(28,58))
				if hit.has_point(world_point) and base.y > depth:
					target = p
					depth = base.y
	_select(target)

func _select(target: Vector2i) -> void:
	if seated:
		if target == gear.position_of("chair"):
			return
		_stand()
	if chopping > 0.0:
		return
	if placement != "":
		_place(target)
		return
	if CAR_FOOTPRINT.has_point(target):
		target = CAR_REAR
	if target != CAR_REAR:
		trunk_open = false
	if target == CAR_REAR or trees.has(target) or wood.has_wood(target) or gear.item_at(target) != "":
		selected = target
		if not _in_reach(target):
			_walk_to_neighbor(target)
		else:
			steps.clear()
		if target == CAR_REAR:
			message = "Walk to the SUV's rear, then R to open the trunk."
		elif trees.has(target):
			message = "Selected pine: Chop [R]."
		elif wood.has_wood(target):
			message = "Selected wood: Pick up [R] or Split [Q]."
		elif gear.item_at(target) == "chair":
			message = "Camp chair: R to sit, Q to pack."
		elif target == fire_cell:
			message = "Fire: F to light/douse, R to feed, Q to pack (unlit)."
		else:
			if gear.item_at(target) == "table" and gear.coffee_on_table:
				message = "Coffee table: R to brew, Q to pack coffee."
				if _in_reach(target) and _hands_free():
					_open_coffee()
			elif gear.item_at(target) == "table" and gear.held == "coffee":
				message = "R to set the coffee box on the table."
			else:
				message = "Selected %s: R to pack." % GearSystem.NAMES[gear.item_at(target)]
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
	if seated:
		if cup_held:
			_sip()
		else:
			_stand()
		return
	if cup_held and selected == NONE and _settled():
		_sip()
		return
	if gear.held == "coffee" and selected == NONE:
		message = "Select a placed camp table to set down the coffee box."
		return
	if chopping <= 0.0 and selected == NONE and gear.held != "" and _settled():
		_begin_placement(gear.held)
		return
	if chopping > 0.0 or not _in_reach(selected):
		message = "Walk next to the selected object first."
		return
	steps.clear()
	_face_toward(selected)
	if selected == CAR_REAR:
		trunk_open = not trunk_open
		message = "Choose gear to unpack from the SUV." if trunk_open else "Trunk closed."
	elif trees.has(selected):
		if not _hands_free():
			message = "Empty your hands before chopping."
			return
		chop_target = selected
		chopping = CHOP_DURATION
		message = "Chopping pine..."
	elif wood.has_wood(selected):
		if gear.held != "" or cup_held:
			message = "Place or return your equipment first."
			return
		var amount: int = wood.pick_up(selected)
		message = "Carrying %s." % wood.carry_description() if amount > 0 else "Hands full. Drop your current wood first."
	elif selected == fire_cell:
		if wood.consume_firewood():
			fire_fuel += FIREWOOD_SECONDS
			fire_lit = true
			message = "Added firewood. Stay warm."
		else:
			message = "Carry small firewood to fuel the campfire."
	elif gear.item_at(selected) == "chair":
		_sit()
	elif gear.item_at(selected) == "table" and gear.held == "coffee":
		if gear.mount_coffee():
			message = "Coffee box on the table. Tap the table to brew."
	elif gear.item_at(selected) == "table" and gear.coffee_on_table:
		_open_coffee()
	elif gear.item_at(selected) != "":
		_pack_gear(gear.item_at(selected))

func _sit() -> void:
	if seated or chopping > 0.0 or gear.held != "" or wood.carried_count > 0 or not _in_reach(gear.position_of("chair")):
		message = "Stand next to the chair with empty hands or a cup."
		return
	seated = true
	selected = gear.position_of("chair")
	steps.clear()
	placement = ""
	trunk_open = false
	message = "A quiet moment. R to sip." if cup_held else "Take a moment to rest. R to stand."

func _stand() -> void:
	if not seated:
		return
	seated = false
	selected = NONE
	steps.clear()
	message = "Ready to wander again."

func _sip() -> void:
	if not cup_held:
		return
	cup_held = false
	sip_time = 1.8
	message = "A quiet sip by the lake."

func _finish_chop() -> void:
	if trees.has(chop_target) and wood.fell_tree(chop_target):
		trees.erase(chop_target)
		navigation.set_point_solid(chop_target,false)
		message = "Pine felled. Pick up the large log."
		chop_target = NONE

func _split_selected() -> void:
	if seated:
		message = "Stand before packing the chair."
		return
	if gear.item_at(selected) == "chair":
		_pack_gear("chair")
		return
	if gear.coffee_on_table and gear.item_at(selected) == "table" and _in_reach(selected) and _hands_free():
		if gear.pack_coffee():
			coffee = CoffeeSystem.new()
			coffee_view.model = coffee
			selected = NONE
			message = "Coffee box packed. Return it to the SUV."
		return
	if selected == fire_cell and fire_cell != NONE:
		_pack_gear("fire")
		return
	if gear.held != "" or cup_held:
		message = "Put your equipment down first."
		return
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

func _begin_placement(item: String) -> void:
	if chopping > 0.0 or gear.held != item or not _settled() or wood.carried_count > 0:
		message = "Collect this equipment from the SUV first."
		return
	selected = NONE
	trunk_open = false
	steps.clear()
	placement = "" if placement == item else item
	message = "Tap a nearby clear tile to place %s." % GearSystem.NAMES[item] if placement != "" else "Carrying %s." % GearSystem.NAMES[item]

func _pack_gear(item: String) -> void:
	var at: Vector2i = gear.position_of(item)
	if seated or chopping > 0.0 or not _in_reach(at) or not _hands_free():
		message = "Stand next to the equipment with empty hands to pack."
		return
	if item == "fire" and fire_lit:
		message = "Douse the fire before packing it."
		return
	if gear.pack(item):
		navigation.set_point_solid(at,false)
		if item == "fire":
			fire_fuel = 0.0
		selected = NONE
		steps.clear()
		message = "Packed %s. Return it to the SUV or place again." % GearSystem.NAMES[item]

func _toggle_tent() -> void:
	if seated:
		_stand()
	if tent_cell != NONE:
		if _in_reach(tent_cell):
			_pack_gear("tent")
		else:
			_select(tent_cell)
	else:
		_begin_placement("tent")

func _toggle_fire() -> void:
	if seated:
		_stand()
	if fire_cell == NONE:
		_begin_placement("fire")
		return
	if not _in_reach(fire_cell):
		_select(fire_cell)
		return
	if not fire_lit and fire_fuel <= 0.0:
		message = "Bring small firewood and select the fire to feed it."
		return
	fire_lit = not fire_lit
	message = "A little warmth in the forest." if fire_lit else "The fire is out."

func _toggle_light() -> void:
	night = not night
	message = "The forest settles into twilight." if night else "A fresh morning by the lake."

func _place(target: Vector2i) -> void:
	if not _walkable(target) or wood.has_wood(target) or wood.stumps.has(target) or target == cell or target == next_cell or target.distance_to(cell) > 3.0:
		message = "Choose an empty tile within 3 tiles of the camper."
		return
	if placement == "" or not gear.place(placement,target):
		message = "Take equipment from the trunk first."
		return
	steps.clear()
	navigation.set_point_solid(target,true)
	if placement == "fire":
		fire_lit = true
		fire_fuel = FIREWOOD_SECONDS
	message = "%s is ready." % GearSystem.NAMES[placement]
	placement = ""
	selected = NONE

func _draw() -> void:
	for y in SIZE:
		for x in SIZE:
			var p := Vector2i(x, y)
			var pos := iso(Vector2(p))
			TerrainArt.draw_tile(self,pos,int(tiles.get(p,0)),lake.has(p),night,_is_dirt(p),int(terrain_edges.get(p,0)),p.y - Layout.ROAD.position.y if Layout.is_road(p) else -1)
			if decorations.has(p) and gear.item_at(p) == "" and not wood.has_wood(p):
				TerrainArt.draw_decoration(self,pos,decorations[p],night)
			if placement != "" and _walkable(p) and not wood.has_wood(p) and not wood.stumps.has(p) and p != cell and p != next_cell and p.distance_to(cell) <= 3.0:
				Art.outline_tile(self, pos)
			if lake.has(p) and (x + y) % 3 == 0:
				Art.ripple(self, pos, clock, x + y)
	if selected != NONE:
		Art.outline_tile(self,iso(Vector2(selected)))
	# Painter's algorithm: feet / base position sorted by isometric depth.
	var objects: Array[Dictionary] = [{"kind":"suv","p":Vector2(CAR_REAR)}]
	for p: Vector2i in trees:
		objects.append({"kind": "tree", "p": Vector2(p), "variant": trees[p]})
	for p: Vector2i in wood.stumps:
		objects.append({"kind":"stump","p":Vector2(p)})
	for p: Vector2i in wood.piles:
		objects.append({"kind":"wood","p":Vector2(p),"items":wood.piles[p]})
	for item: String in ["table","chair"]:
		if gear.placed.has(item):
			objects.append({"kind":"equipment","p":Vector2(gear.placed[item]),"item":item})
	if tent_cell != NONE:
		objects.append({"kind": "tent", "p": Vector2(tent_cell)})
	if fire_cell != NONE:
		if fire_lit:
			Art.glow(self, iso(Vector2(fire_cell)), night)
		objects.append({"kind": "fire", "p": Vector2(fire_cell)})
	if not seated:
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
			"suv": GearArt.draw_suv(self,iso(CAR_CENTER),night,trunk_open)
			"equipment":
				GearArt.draw_gear(self,pos,object.item,night,false)
				if object.item == "table" and gear.coffee_on_table:
					GearArt.draw_gear(self,pos+Vector2(0,-12),"coffee",night,true)
				elif object.item == "chair" and seated:
					CamperArt.draw_seated(self,pos,night,cup_held,sip_time > 0.0)
			"stump": WoodArt.sprite(self,pos,0,night)
			"wood": WoodArt.pile(self,pos,object.items,night)
			"tent": Art.tent(self, pos, night)
			"fire": Art.fire(self, pos, fire_lit, clock)
			"camper":
				CamperArt.draw_camper(self,pos,camper_direction,player_grid.distance_to(Vector2(next_cell))>0.01,clock,night)
				WoodArt.carry(self,pos,wood.carried_tier,wood.carried_count,night,facing)
				if gear.held != "":
					GearArt.draw_gear(self,pos+Vector2(facing*3,-12),gear.held,night,true)
				if cup_held or sip_time > 0.0:
					var at := pos+Vector2(facing*7,-21 if sip_time > 0.0 else -14)
					draw_rect(Rect2(at,Vector2(5,5)),Color("#e8dbbd"))
					draw_rect(Rect2(at+Vector2(5,1),Vector2(2,3)),Color("#b7a88b"),false,1)
				if chopping > 0.0:
					WoodArt.sprite(self,pos+Vector2(facing*9,-12-int(sin(clock*16)*6)),4,night)

func _is_dirt(p: Vector2i) -> bool:
	return Layout.is_dirt(p)
