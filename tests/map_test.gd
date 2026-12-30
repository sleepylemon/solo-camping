extends SceneTree
const Layout = preload("res://scripts/campsite/pine_lake_layout.gd")
const TerrainArt = preload("res://scripts/campsite/terrain_art.gd")
var errors: Array[String] = []

func _initialize() -> void:
	call_deferred("_run")

func check(ok: bool, why: String) -> void:
	if not ok:
		errors.append(why)

func _run() -> void:
	var scene = load("res://scenes/campsite/first_campsite.tscn").instantiate()
	root.add_child(scene)
	await process_frame
	check(Layout.SIZE == 30 and Layout.ROWS.size() == 30 and scene.tiles.size() == 900, "30x30 map.")
	check(TerrainArt.DAY.get_size() == Vector2(512,192) and TerrainArt.NIGHT.get_size() == Vector2(512,192), "Road atlas rows for both palettes.")
	var road_count := 0
	var water_touches_edge := false
	for y in Layout.SIZE:
		check(Layout.ROWS[y].length() == Layout.SIZE, "Row width.")
		for x in Layout.SIZE:
			var p := Vector2i(x,y)
			check(Layout.at(p) in [".","~",":","=","1","2","3","b","r"], "Valid authored map cell.")
			check(Layout.is_road(p) == (Layout.at(p) == "="), "Only the short access strip is road.")
			if Layout.is_road(p):
				road_count += 1
				check(not scene.trees.has(p) and not scene.lake.has(p), "Road clear of forest and water.")
				check(scene._walkable(p) == not Layout.CAR_FOOTPRINT.has_point(p), "Road open except parked car.")
			if scene.lake.has(p):
				check(x < 6 and not scene._walkable(p), "Lake limited to the left edge and solid.")
				water_touches_edge = water_touches_edge or x == 0
	check(road_count == 21 and Layout.ROAD.end.x == Layout.SIZE and Layout.ROAD.position.x == Layout.CAR_FOOTPRINT.position.x, "Single entry from boundary ends at car.")
	check(water_touches_edge, "Lake extends beyond boundary.")
	check(scene.cell == Layout.START and scene._walkable(Layout.START), "Spawn beside SUV.")
	check(not scene.navigation.get_id_path(Layout.START, Layout.CAMPSITE).is_empty(), "Arrival to campsite is reachable.")
	check(not scene.navigation.get_id_path(Layout.START, Layout.CAR_REAR + Vector2i(0,1)).is_empty(), "Rear unloading cell is reachable.")
	check(not scene.in_bounds(Vector2i(30,3)) and not scene.in_bounds(Vector2i(-1,15)), "No walking off map.")
	for error in errors:
		push_error(error)
	print("Pine Lake layout test: ", "PASS" if errors.is_empty() else "FAIL")
	quit(0 if errors.is_empty() else 1)
