extends SceneTree

func _initialize() -> void:
	call_deferred("_run")

func _run() -> void:
	var scene = load("res://scenes/campsite/first_campsite.tscn").instantiate()
	root.add_child(scene)
	await process_frame
	var errors: Array[String] = []
	for y in 20:
		for x in 20:
			var p := Vector2i(x, y)
			if scene.unproject(scene.iso(Vector2(p))) != p:
				errors.append("Isometric coordinate round trip failed.")
	if not scene._walkable(scene.START):
		errors.append("Spawn is blocked.")
	var tent := Vector2i(11, 12)
	scene._toggle_tent()
	scene._place(scene.START)
	if scene.tent_cell != scene.NONE:
		errors.append("Tent placement on player should be rejected.")
	scene._place(tent)
	if scene.tent_cell != tent or scene._walkable(tent):
		errors.append("Tent placement did not block tile.")
	scene._toggle_tent()
	if scene.tent_cell != scene.NONE or not scene._walkable(tent):
		errors.append("Tent packing failed.")
	var fire := Vector2i(10, 11)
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
	scene._select(Vector2i(12, 12))
	if scene.steps.is_empty():
		errors.append("Click-to-walk path failed.")
	# Allow actual movement and redraw steps to run.
	for i in 40:
		scene._process(0.2)
	if scene.cell != Vector2i(12, 12):
		errors.append("Camper failed to reach clicked tile.")
	for error in errors:
		push_error(error)
	print("Campsite smoke test: ", "PASS" if errors.is_empty() else "FAIL")
	quit(0 if errors.is_empty() else 1)
