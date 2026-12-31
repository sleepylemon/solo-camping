extends SceneTree
const Gear = preload("res://scripts/equipment/equipment_system.gd")
var errors: Array[String] = []

func _initialize() -> void:
	call_deferred("_run")

func check(ok: bool, why: String) -> void:
	if not ok:
		errors.append(why)

func go(scene, at: Vector2i) -> void:
	scene._select(at)
	for i in 120:
		scene._process(0.15)

func _run() -> void:
	var model = Gear.new()
	check(model.trunk.size()==5 and model.held=="", "Arrival inventory.")
	check(model.take("tent"), "Take tent.")
	check(not model.take("chair") and not model.take("tent"), "Only one carried item, no duplicates.")
	check(not model.place("chair",Vector2i(1,1)), "Cannot place other item.")
	check(model.place("tent",Vector2i(1,1)) and model.held=="", "Place tent.")
	check(model.pack("tent") and model.held=="tent", "Pack tent.")
	check(model.return_held() and model.trunk.size()==5, "Return to trunk.")
	var scene=load("res://scenes/campsite/first_campsite.tscn").instantiate()
	root.add_child(scene)
	await process_frame
	for x in range(scene.CAR_FOOTPRINT.position.x,scene.CAR_FOOTPRINT.end.x):
		for y in range(scene.CAR_FOOTPRINT.position.y,scene.CAR_FOOTPRINT.end.y):
			check(not scene._walkable(Vector2i(x,y)), "SUV footprint must block movement.")
	scene._take_gear("table")
	check(scene.gear.held=="", "Cannot take gear remotely.")
	go(scene,scene.CAR_REAR)
	check(scene._in_reach(scene.CAR_REAR), "Reachable trunk.")
	scene._context_shortcut(0)
	check(scene.trunk_open, "Open trunk.")
	scene._take_gear("table")
	check(scene.gear.held=="table" and not scene.trunk_open, "Take and close trunk.")
	go(scene,scene.CAMPSITE)
	check(scene.cell==scene.CAMPSITE and scene.gear.held=="table", "Carry table to campsite.")
	scene._context_shortcut(0)
	scene._place(scene.CAR_REAR)
	check(scene.gear.held=="table", "Cannot place on SUV.")
	var table: Vector2i = scene.CAMPSITE + Vector2i(1,0)
	scene._place(table)
	check(scene.gear.item_at(table)=="table" and not scene._walkable(table), "Place table and collide.")
	scene._select(table)
	scene._context_shortcut(0)
	check(scene.gear.held=="table" and scene._walkable(table), "Pack table.")
	go(scene,scene.CAR_REAR)
	scene._context_shortcut(0)
	scene._return_gear()
	check(scene.gear.trunk.has("table") and scene.gear.held=="", "Return table.")
	# Chair follows the same generic equipment path.
	scene._take_gear("chair")
	go(scene,scene.CAMPSITE)
	scene._context_shortcut(0)
	var chair: Vector2i = scene.CAMPSITE + Vector2i(0,1)
	scene._place(chair)
	check(scene.gear.item_at(chair)=="chair", "Place chair.")
	for error in errors:
		push_error(error)
	print("Equipment / SUV test: ", "PASS" if errors.is_empty() else "FAIL")
	quit(0 if errors.is_empty() else 1)
