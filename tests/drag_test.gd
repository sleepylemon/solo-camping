extends SceneTree
const DragMove = preload("res://scripts/campsite/drag_move.gd")
var errors: Array[String] = []

func _initialize() -> void:
	call_deferred("_run")

func check(ok: bool, why: String) -> void:
	if not ok:
		errors.append(why)

func button(p: Vector2, pressed: bool) -> void:
	var e := InputEventMouseButton.new()
	e.button_index = MOUSE_BUTTON_LEFT
	e.button_mask = MOUSE_BUTTON_MASK_LEFT if pressed else 0
	e.pressed = pressed
	e.position = p
	e.global_position = p
	root.push_input(e,true)

func motion(p: Vector2) -> void:
	var e := InputEventMouseMotion.new()
	e.button_mask = MOUSE_BUTTON_MASK_LEFT
	e.position = p
	e.global_position = p
	root.push_input(e,true)

func tick(s: Node, count: int) -> void:
	for i in count:
		s._process(0.25)

func _run() -> void:
	var model := DragMove.new()
	var start := Vector2(100,100)
	model.begin(start,Vector2(12,34))
	model.move(start+Vector2(8,0))
	check(not model.dragging and model.direction()==Vector2.ZERO,"Small finger jitter is a tap.")
	for i in range(8):
		var offset := Vector2.from_angle(i*PI/4)*100.0
		model.move(start+offset)
		check(model.direction()==offset.normalized().round(),"Eight screen directions "+str(i))
		check(is_equal_approx(model.knob().distance_to(start),DragMove.RADIUS),"Knob capped to radius.")
	model.move(start)
	check(model.dragging and model.direction()==Vector2.ZERO,"Returning to center stops without turning drag into tap.")
	model.cancel()
	check(not model.active and model.direction()==Vector2.ZERO,"Cancel resets pointer.")

	var s = load("res://scenes/campsite/first_campsite.tscn").instantiate()
	root.add_child(s)
	root.size=Vector2i(390,844)
	await process_frame
	await process_frame
	s.set_process(false)
	s.camera.force_update_scroll()
	var car: Vector2 = s.get_global_transform_with_canvas()*s.iso(s.CAR_CENTER)
	button(car,true)
	check(s.drag.active and s.selected==s.NONE,"World press waits to distinguish tap from drag.")
	button(car,false)
	check(not s.drag.active and s.selected==s.CAR_REAR,"Tap still selects the SUV.")
	# Park in an open campsite to test directions independently of the car.
	s.cell=s.CAMPSITE
	s.next_cell=s.cell
	s.player_grid=Vector2(s.cell)
	s.steps.clear()
	s.camera.position=s.iso(s.player_grid)+Vector2(0,-12)
	s.camera.force_update_scroll()
	var origin: Vector2=root.get_visible_rect().size*Vector2(0.5,0.38)
	button(origin,true)
	motion(origin+Vector2(65,0))
	check(s.drag.dragging and s.selected==s.NONE and s.steps.is_empty(),"Drag clears tap target/path.")
	var initial: Vector2i=s.cell
	tick(s,6)
	check(s.cell!=initial and s.iso(Vector2(s.cell)).x>s.iso(Vector2(initial)).x,"Held drag moves continuously right.")
	var before_up: Vector2i=s.next_cell
	motion(origin+Vector2(0,-65))
	tick(s,6)
	check(s.iso(Vector2(s.next_cell)).y<s.iso(Vector2(before_up)).y,"Dragging changes direction without lifting.")
	motion(origin)
	tick(s,5)
	var centered: Vector2i=s.cell
	tick(s,5)
	check(s.cell==centered,"Center dead zone stops.")
	# Release over a HUD button should not activate it.
	var night: bool=s.night
	button(s.hud.light_button.get_global_rect().get_center(),false)
	tick(s,8)
	check(not s.drag.active and s.cell==centered and s.night==night,"Release over UI does not click it or enqueue movement.")
	# Releasing during motion finishes at most the current step.
	button(origin,true)
	motion(origin+Vector2(0,60))
	tick(s,1)
	var committed: Vector2i=s.next_cell
	button(origin+Vector2(0,60),false)
	tick(s,8)
	check(s.cell==committed and s.steps.is_empty(),"Release finishes only the current step.")
	# Force a blocked diagonal and both orthogonal neighbors: no corner cut.
	var here: Vector2i=s.cell
	var blocked: Array[Vector2i]=[here+Vector2i(1,-1),here+Vector2i(1,0),here+Vector2i(0,-1)]
	var prior: Array[bool]=[]
	for tile in blocked:
		prior.append(s.navigation.is_point_solid(tile))
		s.navigation.set_point_solid(tile,true)
	button(origin,true)
	motion(origin+Vector2(65,0))
	tick(s,8)
	check(s.cell==here and s.next_cell==here,"Drag respects solid cells and corner rules.")
	button(origin+Vector2(65,0),false)
	for i in blocked.size():
		s.navigation.set_point_solid(blocked[i],prior[i])
	# Conversely, genuine HUD clicks remain GUI input.
	var light: Vector2=s.hud.light_button.get_global_rect().get_center()
	button(light,true)
	check(not s.drag.active,"HUD press does not start joystick.")
	button(light,false)
	check(s.night!=night,"HUD tap still activates button.")
	s.coffee_view.open()
	button(s.coffee_view.beans_rect.get_center(),true)
	check(not s.drag.active,"Coffee modal owns input.")
	button(s.coffee_view.beans_rect.get_center(),false)
	check(s.coffee.beans==1,"Coffee tap works.")
	s._close_coffee()
	button(origin,true)
	motion(origin+Vector2(50,0))
	s._cancel_drag()
	check(s._movement_direction()==Vector2.ZERO,"Focus loss cancellation stops input.")
	button(origin,true)
	motion(origin+Vector2(50,0))
	root.size=Vector2i(844,390)
	await process_frame
	await process_frame
	check(not s.drag.active,"Orientation change cancels active drag.")
	for error in errors:
		push_error(error)
	print("Drag test: ","PASS" if errors.is_empty() else "FAIL")
	quit(0 if errors.is_empty() else 1)
