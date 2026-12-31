extends SceneTree
const GrinderArt = preload("res://scripts/coffee/grinder/grinder_art.gd")
var errors: Array[String] = []

func _initialize() -> void:
	call_deferred("_run")

func check(ok: bool, why: String) -> void:
	if not ok:
		errors.append(why)

func button(p: Vector2, pressed: bool) -> void:
	var e := InputEventMouseButton.new()
	e.position = p
	e.global_position = p
	e.button_index = MOUSE_BUTTON_LEFT
	e.button_mask = MOUSE_BUTTON_MASK_LEFT if pressed else 0
	e.pressed = pressed
	root.push_input(e,true)

func tap(p: Vector2) -> void:
	button(p,true)
	button(p,false)

func move(p: Vector2) -> void:
	var e := InputEventMouseMotion.new()
	e.position = p
	e.global_position = p
	e.button_mask = MOUSE_BUTTON_MASK_LEFT
	root.push_input(e,true)

func turn(g: Control, revolutions: int, direction: float = 1.0) -> void:
	var r: float = g.radius*0.8
	var c: Vector2 = g.center
	var initial: float = g.crank_angle
	var start := c+Vector2.from_angle(initial)*r
	button(start,true)
	for i in range(1,24*revolutions+1):
		move(c+Vector2.from_angle(initial+direction*i*TAU/24)*r)
	button(start,false)

func _run() -> void:
	var scene = load("res://scenes/campsite/first_campsite.tscn").instantiate()
	root.add_child(scene)
	root.size=Vector2i(390,844)
	await process_frame
	await process_frame
	var coffee: Control = scene.coffee_view
	coffee.open()
	var g: Control = coffee.grinder_view
	var model = scene.coffee
	tap(coffee.grinder_rect.get_center())
	check(g.visible and coffee.visible and not coffee.grinder_button.visible and not coffee.close_button.visible, "Tap opens dedicated grinder and hides tabletop controls using viewport dispatch.")
	turn(g,1)
	check(model.grind==0 and model.remaining_beans_fraction()==0, "Empty grinder cannot grind.")
	tap(g.back_button.get_global_rect().get_center())
	check(not g.visible and coffee.visible and coffee.grinder_button.visible,"Back returns to tabletop.")
	tap(coffee.beans_rect.get_center())
	tap(coffee.beans_rect.get_center())
	check(model.beans==2,"Bean tin still loads beans.")
	tap(coffee.grinder_rect.get_center())
	var loaded: int = GrinderArt.bean_count(model.beans,model.remaining_beans_fraction())
	check(loaded==16 and model.grind==0,"Two scoops show 16 illustrative beans.")
	# A press or center-crossing jump must not produce progress.
	var c: Vector2=g.center
	var r: float=g.radius*0.8
	var at := Vector2.from_angle(float(g.crank_angle))*r
	button(c+at,true)
	move(c)
	move(c-at)
	button(c-at,false)
	check(model.grind==0,"Tap or center-crossing does not grind.")
	button(c-at,true)
	move(c+Vector2.from_angle(float(g.crank_angle)+0.2)*r)
	button(c+at,false)
	check(model.grind==0,"Dragging the hopper rather than the knob does not grind.")
	turn(g,1)
	check(is_equal_approx(model.grind,1.0/3.0),"One physical rotation earns one third.")
	var remaining: int=GrinderArt.bean_count(model.beans,model.remaining_beans_fraction())
	check(remaining<loaded and remaining>0 and model.beans==2,"Visible beans decrease, recipe dose unchanged.")
	var progress: float=model.grind
	var angle: float=g.crank_angle
	tap(g.back_button.get_global_rect().get_center())
	tap(coffee.grinder_rect.get_center())
	check(is_equal_approx(model.grind,progress) and is_equal_approx(g.crank_angle,angle),"Reopen keeps grind and crank position.")
	button(g.center+Vector2.from_angle(float(g.crank_angle))*r,true)
	move(g.center+Vector2.from_angle(float(g.crank_angle)+0.3)*r)
	progress=model.grind
	root.size=Vector2i(844,390)
	await process_frame
	await process_frame
	check(g.visible and not g.dragging and model.grind==progress,"Rotate keeps close-up and progress but cancels drag.")
	button(g.center,false)
	turn(g,2,-1.0)
	check(model.grind==1.0 and model.remaining_beans_fraction()==0 and GrinderArt.bean_count(model.beans,model.remaining_beans_fraction())==0,"Both directions work; complete grind empties hopper.")
	check(not model.turn(TAU) and not scene.drag.active,"Completion fixed; world movement blocked.")
	await process_frame
	tap(g.back_button.get_global_rect().get_center())
	check(not g.visible and coffee.visible,"Done returns to tabletop.")
	model.fill()
	model.start_heat()
	model.tick(6)
	tap(coffee.drip_rect.get_center())
	tap(coffee.drip_rect.get_center())
	tap(coffee.drip_rect.get_center())
	check(model.grounds and model.rinsed,"Existing brewing can use the ground coffee.")
	scene._close_coffee()
	check(not coffee.visible and not g.visible,"Closing coffee closes child view.")
	for error in errors:
		push_error(error)
	print("Grinder test: ","PASS" if errors.is_empty() else "FAIL")
	scene.queue_free()
	await process_frame
	await create_timer(0.16).timeout
	quit(0 if errors.is_empty() else 1)
