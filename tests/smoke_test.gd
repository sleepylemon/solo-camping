extends SceneTree
const CamperArt = preload("res://scripts/player/camper_art.gd")

func _initialize() -> void:
	call_deferred("_run")

func _walk(scene, at: Vector2i) -> void:
	scene._select(at)
	for i in 120:
		scene._process(0.2)

func _take(scene,item: String) -> void:
	_walk(scene,scene.CAR_REAR)
	scene._context_shortcut(0)
	scene._take_gear(item)

func _run() -> void:
	var scene = load("res://scenes/campsite/first_campsite.tscn").instantiate()
	root.add_child(scene)
	await process_frame
	var errors: Array[String] = []
	if CamperArt.DAY.get_size() != Vector2(160,320) or CamperArt.NIGHT.get_size() != Vector2(160,320):
		errors.append("Camper atlas dimensions are invalid.")
	for i in 8:
		var direction := Vector2.from_angle(i * PI / 4.0)
		if CamperArt.direction_index(direction) != i:
			errors.append("Camper facing direction is incorrect.")
	if CamperArt.animation_frame(false,10.0) != 0:
		errors.append("Camper idle frame is incorrect.")
	for i in 4:
		if CamperArt.animation_frame(true,(float(i)+0.1)/9.0) != i+1:
			errors.append("Camper walk frame is incorrect.")
	for y in scene.SIZE:
		for x in scene.SIZE:
			var p := Vector2i(x, y)
			if scene.unproject(scene.iso(Vector2(p))) != p:
				errors.append("Isometric coordinate round trip failed.")
	if not scene._walkable(scene.START):
		errors.append("Spawn is blocked.")
	var tent: Vector2i = scene.CAMPSITE + Vector2i(1,0)
	scene._toggle_tent()
	scene._place(tent)
	if scene.tent_cell != scene.NONE:
		errors.append("Cannot pitch a tent before unpacking SUV.")
	_take(scene,"tent")
	_walk(scene,scene.CAMPSITE)
	scene._toggle_tent()
	scene._place(scene.CAMPSITE)
	if scene.tent_cell != scene.NONE:
		errors.append("Tent placement on player should be rejected.")
	scene._place(tent)
	if scene.tent_cell != tent or scene._walkable(tent):
		errors.append("Tent placement did not block tile.")
	scene._toggle_tent()
	if scene.tent_cell != scene.NONE or not scene._walkable(tent):
		errors.append("Tent packing failed.")
	_walk(scene,scene.CAR_REAR)
	scene._context_shortcut(0)
	scene._return_gear()
	scene._take_gear("fire")
	_walk(scene,scene.CAMPSITE)
	var fire: Vector2i = scene.CAMPSITE + Vector2i(0,-1)
	scene._toggle_fire()
	scene._place(fire)
	if scene.fire_cell != fire or not scene.fire_lit or scene._walkable(fire):
		errors.append("Campfire placement failed.")
	scene._toggle_fire()
	if scene.fire_lit:
		errors.append("Dousing fire failed.")
	var was_night: bool = scene.night
	scene._toggle_light()
	if scene.night == was_night:
		errors.append("Lighting toggle failed.")
	scene._select((scene.CAMPSITE + Vector2i(2,0)))
	if scene.steps.is_empty():
		errors.append("Click-to-walk path failed.")
	# Allow actual movement and redraw steps to run.
	for i in 40:
		scene._process(0.2)
	if scene.cell != (scene.CAMPSITE + Vector2i(2,0)):
		errors.append("Camper failed to reach clicked tile.")
	for error in errors:
		push_error(error)
	print("Campsite smoke test: ", "PASS" if errors.is_empty() else "FAIL")
	quit(0 if errors.is_empty() else 1)
