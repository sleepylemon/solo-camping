extends Node2D
## Small, deterministic isometric playground. All procedural artwork is original.

const Art = preload("res://scripts/campsite/pixel_art.gd")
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
var clock := 0.0
var night := true
var camera: Camera2D
var status: Label
var tent_button: Button
var fire_button: Button
var light_button: Button
var message := "Find a quiet spot by the lake."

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

func _build_hud() -> void:
	var hud := CanvasLayer.new()
	add_child(hud)
	var panel := PanelContainer.new()
	panel.position = Vector2(12, 10)
	var style := StyleBoxFlat.new()
	style.bg_color = Color("#192928e8")
	style.border_color = Color("#63776a")
	style.set_border_width_all(1)
	style.content_margin_left = 10
	style.content_margin_right = 10
	style.content_margin_top = 5
	style.content_margin_bottom = 5
	panel.add_theme_stylebox_override("panel", style)
	hud.add_child(panel)
	var title := Label.new()
	title.text = "SOLO CAMPING  /  Pine Lake"
	title.add_theme_font_size_override("font_size", 12)
	title.modulate = Color("#e8dbc0")
	panel.add_child(title)
	var bottom := PanelContainer.new()
	bottom.position = Vector2(12, 283)
	bottom.size = Vector2(616, 66)
	bottom.add_theme_stylebox_override("panel", style.duplicate())
	hud.add_child(bottom)
	var col := VBoxContainer.new()
	col.add_theme_constant_override("separation", 3)
	bottom.add_child(col)
	status = Label.new()
	status.add_theme_font_size_override("font_size", 11)
	status.text = message
	col.add_child(status)
	var row := HBoxContainer.new()
	row.add_theme_constant_override("separation", 6)
	col.add_child(row)
	tent_button = _button("Tent [E]", row, _toggle_tent)
	fire_button = _button("Fire [F]", row, _toggle_fire)
	light_button = _button("Morning [T]", row, _toggle_light)
	var hint := Label.new()
	hint.text = "WASD / arrows or tap to walk"
	hint.add_theme_font_size_override("font_size", 11)
	hint.modulate = Color("#b6c5b3")
	row.add_child(hint)

func _button(title: String, row: HBoxContainer, action: Callable) -> Button:
	var button := Button.new()
	button.text = title
	button.focus_mode = Control.FOCUS_NONE
	button.custom_minimum_size = Vector2(86, 26)
	button.add_theme_font_size_override("font_size", 11)
	row.add_child(button)
	button.pressed.connect(action)
	return button

func _process(delta: float) -> void:
	clock += delta
	if player_grid.distance_to(Vector2(next_cell)) > 0.001:
		player_grid = player_grid.move_toward(Vector2(next_cell), delta * 5.0)
	else:
		cell = next_cell
		player_grid = Vector2(cell)
		var direction := Vector2.ZERO
		direction.x = float(Input.is_action_pressed("move_right") or Input.is_action_pressed("ui_right")) - float(Input.is_action_pressed("move_left") or Input.is_action_pressed("ui_left"))
		direction.y = float(Input.is_action_pressed("move_down") or Input.is_action_pressed("ui_down")) - float(Input.is_action_pressed("move_up") or Input.is_action_pressed("ui_up"))
		if direction != Vector2.ZERO:
			steps.clear()
			# Screen-relative horizontal/vertical moves choose the closest available grid neighbor.
			var desired := unproject(direction * Vector2(32.0, 16.0))
			var diagonal := cell + Vector2i(signi(desired.x), signi(desired.y))
			if desired.x != 0 and desired.y != 0 and _walkable(diagonal) and _walkable(cell + Vector2i(signi(desired.x), 0)) and _walkable(cell + Vector2i(0, signi(desired.y))):
				_take_step(diagonal)
				camera.position = (iso(player_grid) + Vector2(0, -12)).round()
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
	status.text = message
	queue_redraw()

func _take_step(target: Vector2i) -> void:
	facing = 1 if iso(Vector2(target - cell)).x >= 0 else -1
	next_cell = target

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
			KEY_ESCAPE:
				placement = ""
				message = "Take your time."
	elif event is InputEventMouseButton and event.pressed and event.button_index == MOUSE_BUTTON_LEFT:
		_select(unproject(get_global_mouse_position()))
	elif event is InputEventScreenTouch and event.pressed:
		var world_point: Vector2 = get_canvas_transform().affine_inverse() * event.position
		_select(unproject(world_point))

func _select(target: Vector2i) -> void:
	if placement != "":
		_place(target)
	elif _walkable(target):
		if not in_bounds(next_cell):
			return
		var path := navigation.get_id_path(next_cell, target)
		steps.clear()
		for i in range(1, path.size()):
			steps.append(path[i])

func _toggle_tent() -> void:
	if tent_cell != NONE:
		navigation.set_point_solid(tent_cell, false)
		tent_cell = NONE
		tent_button.text = "Tent [E]"
		placement = ""
		message = "Tent packed away."
	else:
		placement = "" if placement == "tent" else "tent"
		message = "Tap a nearby grass or dirt tile to pitch your tent." if placement == "tent" else "Take your time."

func _toggle_fire() -> void:
	if fire_cell != NONE:
		fire_lit = not fire_lit
		fire_button.text = "Douse [F]" if fire_lit else "Light [F]"
		message = "A little warmth in the forest." if fire_lit else "The fire is out."
	else:
		placement = "" if placement == "fire" else "fire"
		message = "Tap a nearby clear tile to make a campfire." if placement == "fire" else "Take your time."

func _toggle_light() -> void:
	night = not night
	light_button.text = "Morning [T]" if night else "Night [T]"
	message = "The forest settles into twilight." if night else "A fresh morning by the lake."

func _place(target: Vector2i) -> void:
	if not _walkable(target) or target == cell or target == next_cell or target.distance_to(cell) > 3.0:
		message = "Choose an empty tile within 3 tiles of the camper."
		return
	steps.clear()
	navigation.set_point_solid(target, true)
	if placement == "tent":
		tent_cell = target
		tent_button.text = "Pack [E]"
		message = "Home for tonight."
	elif placement == "fire":
		fire_cell = target
		fire_lit = true
		fire_button.text = "Douse [F]"
		message = "A little warmth in the forest."
	placement = ""

func _draw() -> void:
	for y in SIZE:
		for x in SIZE:
			var p := Vector2i(x, y)
			var pos := iso(Vector2(p))
			Art.ground(self, pos, int(tiles.get(p, 0)), lake.has(p), night, Vector2(x - 10.0, y - 11.0).length() < 3.4)
			if placement != "" and _walkable(p) and p != cell and p != next_cell and p.distance_to(cell) <= 3.0:
				Art.outline_tile(self, pos)
			if lake.has(p) and (x + y) % 3 == 0:
				Art.ripple(self, pos, clock, x + y)
	# Painter's algorithm: feet / base position sorted by isometric depth.
	var objects: Array[Dictionary] = []
	for p: Vector2i in trees:
		objects.append({"kind": "tree", "p": Vector2(p), "variant": trees[p]})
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
			"tree": Art.tree(self, pos, object.variant, night)
			"tent": Art.tent(self, pos, night)
			"fire": Art.fire(self, pos, fire_lit, clock)
			"camper": Art.camper(self, pos, facing, player_grid.distance_to(Vector2(next_cell)) > 0.01, clock)
