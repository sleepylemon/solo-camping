extends SceneTree
const Gear = preload("res://scripts/equipment/equipment_system.gd")
var errors: Array[String] = []

func _initialize() -> void:
	call_deferred("_run")

func check(ok: bool, why: String) -> void:
	if not ok:
		errors.append(why)

func stand_at(s, at: Vector2i) -> void:
	s.cell = at
	s.next_cell = at
	s.player_grid = Vector2(at)
	s.steps.clear()

func _run() -> void:
	var gear = Gear.new()
	check(gear.trunk == ["tent", "fire", "table", "chair", "coffee"], "Catalog preserves trunk contents and order.")
	check(not Gear.can_place("coffee") and not Gear.can_place("unknown"), "Mounted and unknown items have no ground footprint.")
	check(Gear.can_rotate("table") and not Gear.can_rotate("chair"), "Rotation follows the footprint.")
	var a := Vector2i(7,8)
	check(gear.take("table") and gear.place("table",a), "Default table placement succeeds.")
	check(gear.position_of("table") == a and gear.occupied_cells("table") == [a,a+Vector2i(1,0)], "Default table footprint is +X anchored.")
	check(gear.item_at(a+Vector2i(1,0)) == "table", "Second tile aliases the table.")
	check(gear.take("chair") and not gear.place("chair",a+Vector2i(1,0)), "Model rejects overlap with second table tile.")
	check(gear.return_held() and gear.take("coffee") and gear.mount_coffee(), "Coffee mounts on one table.")
	check(not gear.pack("table"), "Mounted coffee prevents packing table.")
	check(gear.pack_coffee() and gear.return_held() and gear.pack("table"), "Unmount then pack.")
	check(gear.item_at(a) == "" and gear.item_at(a+Vector2i(1,0)) == "", "Both aliases freed.")
	check(gear.place("table",a,true) and gear.is_rotated("table"), "Rotated table placed.")
	check(gear.occupied_cells("table") == [a,a+Vector2i(0,1)], "Rotated table extends +Y.")
	check(gear.item_at(a+Vector2i(1,0)) == "" and gear.item_at(a+Vector2i(0,1)) == "table", "Rotated occupancy is correct.")

	var scene = load("res://scenes/campsite/first_campsite.tscn").instantiate()
	root.add_child(scene)
	await process_frame
	stand_at(scene,scene.CAMPSITE)
	scene.gear.take("table")
	scene._begin_placement("table")
	var player: Vector2i = scene.CAMPSITE
	var table: Vector2i = player+Vector2i(1,0)
	var x_tile: Vector2i = table+Vector2i(1,0)
	var y_tile: Vector2i = table+Vector2i(0,1)
	check(scene.placement == "table" and not scene.placement_rotated and scene.placement_preview != scene.NONE, "Begin placement shows a nearby default preview.")
	check(scene._placement_valid("table",table,false), "Two clear nearby X tiles are valid.")
	check(not scene._placement_valid("table",player-Vector2i(1,0),false), "Extension cannot overlap player.")
	check(not scene._placement_valid("table",player+Vector2i(3,0),false), "Both cells must be in placement range.")
	check(not scene._placement_valid("table",Vector2i(29,29),false), "Cannot extend off map.")
	scene.navigation.set_point_solid(x_tile,true)
	check(not scene._placement_valid("table",table,false), "Blocked extension invalidates otherwise free anchor.")
	scene._place(table)
	check(scene.gear.held == "table" and scene.gear.position_of("table") == scene.NONE and scene._walkable(table), "Invalid confirmation never partially places.")
	scene.navigation.set_point_solid(x_tile,false)
	scene.wood.stumps[x_tile] = true
	check(not scene._placement_valid("table",table,false), "Stump on extension is disallowed.")
	scene.wood.stumps.erase(x_tile)
	scene._place(table)
	check(scene.gear.held == "" and scene.gear.occupied_cells("table") == [table,x_tile], "Place default table from preview.")
	check(not scene._walkable(table) and not scene._walkable(x_tile), "Both cells block navigation.")
	stand_at(scene,x_tile+Vector2i(1,0))
	check(scene._in_reach(table) and scene._in_reach(x_tile), "Either table tile is in reach from extension side.")
	scene._select(x_tile)
	check(scene.selected == table and scene.steps.is_empty(), "Tapping extension canonicalizes selection; no unnecessary walk.")
	scene._context_shortcut(0)
	check(scene.gear.held == "table" and scene._walkable(table) and scene._walkable(x_tile), "Pack from extension side frees both cells.")

	stand_at(scene,player)
	scene._begin_placement("table")
	scene.placement_preview = table
	scene._rotate_placement()
	check(scene.placement_rotated and scene.placement_preview == table, "Rotation preserves preview anchor.")
	scene._place(table)
	check(scene.gear.is_rotated("table") and not scene._walkable(table) and not scene._walkable(y_tile) and scene._walkable(x_tile), "Rotated table blocks Y extension only.")
	stand_at(scene,y_tile+Vector2i(0,1))
	check(scene._in_reach(table), "Rotated extension side reaches anchor alias.")
	scene.gear.take("coffee")
	scene._select(y_tile)
	scene._context_shortcut(0)
	check(scene.gear.coffee_on_table, "Mount coffee while standing at extension side.")
	scene._select(y_tile)
	check(scene.selected == table and not scene.coffee_view.visible, "Selecting mounted table permits contextual choices rather than auto-opening.")
	scene._context_shortcut(0)
	check(scene.coffee_view.visible, "Brew opens from extension side.")
	scene._close_coffee()
	scene._context_shortcut(1)
	check(scene.gear.held == "coffee" and not scene.gear.coffee_on_table, "Coffee packs at either side.")
	scene.gear.return_held()
	# Select from farther away: path should end adjacent to either occupied cell.
	stand_at(scene,player+Vector2i(0,3))
	scene._select(y_tile)
	for i in 80:
		scene._process(0.15)
		if scene.steps.is_empty() and scene._settled():
			break
	check(scene._in_reach(table), "Auto-walk reaches the union of both table cells.")
	scene._context_shortcut(0)
	check(scene.gear.held == "table" and scene._walkable(table) and scene._walkable(y_tile), "Rotated footprint fully released by packing.")

	scene.queue_free()
	await process_frame
	await create_timer(0.16).timeout
	for error in errors:
		push_error(error)
	print("Footprint / rotation test: ", "PASS" if errors.is_empty() else "FAIL")
	quit(0 if errors.is_empty() else 1)
