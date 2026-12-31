extends SceneTree
const Fire = preload("res://scripts/campfire/campfire_system.gd")
const Wood = preload("res://scripts/wood/wood_system.gd")
var errors: Array[String] = []

func _initialize() -> void:
	call_deferred("_run")

func check(ok: bool, why: String) -> void:
	if not ok:
		errors.append(why)

func _run() -> void:
	var flame := Fire.new()
	check(not flame.toggle(), "Empty fire cannot ignite.")
	flame.feed()
	flame.tick(5.0)
	check(flame.toggle() and not flame.tick(60.0) and flame.fuel == 25.0, "Dousing preserves fuel.")
	check(flame.toggle() and flame.tick(25.0) and not flame.tick(1.0), "Burnout fires once.")
	flame.feed()
	flame.reset()
	check(not flame.lit and flame.fuel == 0.0, "Packing clears fuel.")
	# Pure state tests: count conservation, capacity, repeated actions.
	var model = Wood.new()
	var a := Vector2i(1,1)
	var b := Vector2i(2,2)
	check(model.fell_tree(a), "First chop must spawn a log.")
	check(not model.fell_tree(a), "Repeated chop must not create duplicate wood.")
	check(model.pick_up(a)==1 and model.carried_tier==Wood.Tier.LARGE, "Pick up large.")
	check(model.pick_up(a)==0, "Empty tile must not create an item.")
	check(model.drop(b)==1 and model.largest_at(b)==Wood.Tier.LARGE, "Drop large.")
	check(model.split(b)==Wood.Tier.MEDIUM and model.pile_size(b)==2, "Large -> 2 medium.")
	check(model.split(b)==Wood.Tier.SMALL and model.pile_size(b)==3, "First medium -> 2 small.")
	check(model.split(b)==Wood.Tier.SMALL and model.pile_size(b)==4, "Second medium -> total 4 small.")
	check(model.split(b)==0, "Small cannot split again.")
	check(model.pick_up(b)==4 and model.carried_count==4, "Carry maximum 4 small.")
	check(model.consume_firewood() and model.carried_count==3, "Consume exactly one small.")
	check(model.drop(b)==3 and model.carried_count==0, "Drop remainder.")
	# End-to-end scene: selection path, timed chop, collision, carry/drop, split and fire.
	var scene=load("res://scenes/campsite/first_campsite.tscn").instantiate()
	root.add_child(scene)
	await process_frame
	# Set up fire kit before carrying wood; this exercises mutual exclusion of hands.
	scene._select(scene.CAR_REAR)
	for i in 100:
		scene._process(0.2)
	scene._context_shortcut(0)
	scene._take_gear("fire")
	scene._select(scene.CAMPSITE)
	for i in 100:
		scene._process(0.2)
	scene._toggle_fire()
	var fire: Vector2i = scene.CAMPSITE + Vector2i(0,-1)
	scene._place(fire)
	check(scene.fire_cell==fire,"Fire kit from SUV can be placed.")
	var tree: Vector2i = scene.NONE
	var closest := INF
	for p: Vector2i in scene.trees:
		for d: Vector2i in scene.DIRECTIONS:
			var at := p+d
			if scene._walkable(at):
				var path: Array=scene.navigation.get_id_path(scene.cell,at)
				if not path.is_empty() and path.size()<closest:
					tree=p
					closest=path.size()
	check(tree!=scene.NONE,"Reachable tree exists.")
	if tree!=scene.NONE:
		scene._select(tree)
		for i in 150:
			scene._process(0.15)
			if scene._in_reach(tree):
				break
		check(scene._in_reach(tree),"Path reaches tree.")
		scene._context_shortcut(0)
		check(scene.chopping>0.0,"Chop begins.")
		for i in 20:
			scene._process(0.1)
		check(not scene.trees.has(tree) and scene.wood.stumps.has(tree) and scene._walkable(tree),"Chop changes tree to passable stump.")
		scene._context_shortcut(0)
		check(scene.wood.carried_count==1,"Pick up fallen log.")
		var drop_at: Vector2i=scene.cell
		scene._drop_wood()
		check(scene.wood.has_wood(drop_at),"Drop large.")
		scene._context_shortcut(1)
		scene._context_shortcut(1)
		scene._context_shortcut(1)
		check(scene.wood.pile_size(drop_at)==4,"Split tree to four small.")
		scene._context_shortcut(0)
		check(scene.wood.carried_count==4,"Pick up all four small.")
		scene._select(fire)
		for i in 150:
			scene._process(0.15)
			if scene._in_reach(fire):
				break
		check(scene._in_reach(fire),"Path reaches fire after carrying wood.")
		var before:float=scene.fire_fuel
		scene._context_shortcut(0)
		check(scene.fire_fuel>before and scene.wood.carried_count==3,"Fuel transfers one small log to burn time.")
		scene._process(scene.fire_fuel+0.1)
		check(not scene.fire_lit and scene.fire_fuel==0.0,"Fire expires without game over.")
	# Fire expiry updates the model before the next audio tick; allow that tick
	# and the audio server callback to complete before the immediate test quit.
	scene._process(1.0)
	await create_timer(0.16).timeout
	scene.queue_free()
	await process_frame
	await create_timer(0.16).timeout
	for error in errors:
		push_error(error)
	print("Wood system test: ", "PASS" if errors.is_empty() else "FAIL")
	quit(0 if errors.is_empty() else 1)
