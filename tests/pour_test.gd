extends SceneTree
const Coffee = preload("res://scripts/campsite/coffee_system.gd")
var errors: Array[String]=[]

func _initialize() -> void:
	call_deferred("_run")

func check(ok: bool, why: String) -> void:
	if not ok:
		errors.append(why)

func button(p: Vector2, pressed: bool) -> void:
	var e:=InputEventMouseButton.new()
	e.position=p
	e.global_position=p
	e.button_index=MOUSE_BUTTON_LEFT
	e.button_mask=MOUSE_BUTTON_MASK_LEFT if pressed else 0
	e.pressed=pressed
	root.push_input(e,true)

func tap(p: Vector2) -> void:
	button(p,true)
	button(p,false)

func move(p: Vector2) -> void:
	var e:=InputEventMouseMotion.new()
	e.position=p
	e.global_position=p
	e.button_mask=MOUSE_BUTTON_MASK_LEFT
	root.push_input(e,true)

func tick(scene: Node, view: Control, seconds: float) -> void:
	var steps:=ceili(seconds*20)
	for i in steps:
		scene._process(seconds/steps)
		view._process(seconds/steps)

func _run() -> void:
	var scene=load("res://scenes/campsite/first_campsite.tscn").instantiate()
	root.add_child(scene)
	root.size=Vector2i(390,844)
	await process_frame
	await process_frame
	scene.set_process(false)
	var coffee: Control=scene.coffee_view
	var view: Control=coffee.pour_view
	view.set_process(false)
	coffee.open()
	var m=scene.coffee
	tap(coffee.drip_rect.get_center())
	check(m.filter_ready and not view.visible,"First dripper tap prepares filter.")
	m.scoop()
	m.scoop()
	for i in 3:
		m.turn(TAU)
	m.fill()
	m.fill()
	m.start_heat()
	m.tick(6)
	tap(coffee.drip_rect.get_center())
	tap(coffee.drip_rect.get_center())
	check(m.rinsed and m.grounds and not view.visible,"Rinse and grounds still follow tabletop preparation.")
	# No legacy tabletop pouring: dripper is a real button that opens overlay.
	tap(coffee.drip_rect.get_center())
	check(view.visible and coffee.visible and not coffee.dripper_button.visible and not coffee.grinder_button.visible,"Dripper opens full screen and hides table controls.")
	check(m.poured==0,"Opening does not pour.")
	var c:Vector2=view.center
	var r:float=view.bed_radius
	button(c+Vector2(r*1.5,0),true)
	tick(scene,view,0.5)
	button(c+Vector2(r*1.5,0),false)
	check(m.poured==0,"Outside bed cannot begin pour.")
	button(c+Vector2(r*0.4,0),true)
	tick(scene,view,0.5)
	var pre:float=m.poured
	check(pre>0 and pre<30 and view.gesture.held,"Holding inside pours.")
	move(c+Vector2(r*2,0))
	tick(scene,view,0.5)
	check(m.poured==pre and not view.pouring,"Outside pauses pour without releasing.")
	move(c+Vector2(0,r*0.5))
	tick(scene,view,1.0)
	check(m.poured==30 and m.bloom>0 and not view.gesture.held,"Bloom limits exactly 30 ml and cancels hold.")
	button(c,false)
	button(c,true)
	tick(scene,view,1.0)
	check(m.poured==30 and not view.gesture.held,"Cannot pour during bloom.")
	button(c,false)
	var wet:PackedFloat32Array=view.gesture.wetness.duplicate()
	tap(view.back_button.get_global_rect().get_center())
	check(not view.visible and coffee.dripper_button.visible,"Back restores tabletop.")
	tap(coffee.drip_rect.get_center())
	check(view.visible and view.gesture.wetness==wet and m.poured==30,"Reopen keeps progress and wetness.")
	tick(scene,view,4)
	check(m.bloom==0 and m.poured==30,"Bloom waiting does not auto-pour.")
	button(view.center,true)
	tick(scene,view,0.5)
	button(view.center,false)
	pre=m.poured
	tick(scene,view,1)
	check(m.poured==pre and not view.pouring,"Release stops water.")
	button(view.center,true)
	tick(scene,view,0.5)
	pre=m.poured
	root.size=Vector2i(844,390)
	await process_frame
	await process_frame
	check(view.visible and not view.gesture.held and m.poured==pre,"Rotate preserves state and cancels gesture.")
	button(view.center,false)
	button(view.center+Vector2(view.bed_radius*0.4,0),true)
	tick(scene,view,10)
	button(view.center,false)
	check(m.poured==200 and not view.pouring,"Water volume clamps to kettle capacity.")
	tap(view.finish_button.get_global_rect().get_center())
	check(m.draining>0 and not m.finished,"Finish starts drawdown.")
	tick(scene,view,3.1)
	check(m.finished and view.water_level==0 and view.finish_button.text=="Take cup","Drawdown completes and exposes Take cup.")
	tap(view.finish_button.get_global_rect().get_center())
	check(scene.cup_held and not coffee.visible and not view.visible,"Take cup closes close-up and returns to campsite.")
	coffee.open()
	check(not view.visible and scene.coffee!=m,"New brew resets model.")
	coffee.close()
	for error in errors:
		push_error(error)
	print("Pour test: ","PASS" if errors.is_empty() else "FAIL")
	scene.queue_free()
	await process_frame
	await create_timer(0.16).timeout
	quit(0 if errors.is_empty() else 1)
