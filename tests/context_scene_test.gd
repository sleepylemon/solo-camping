extends SceneTree
## End-to-end scene/HUD integration: resolve, render, dispatch and reject stale.
var errors: Array[String] = []

func _initialize() -> void:
	call_deferred("_run")

func check(ok: bool, why: String) -> void:
	if not ok:
		errors.append(why)

func ids(s) -> Array[String]:
	s._update_hud()
	var result: Array[String] = []
	for a in s.hud.context_actions:
		result.append(a.id)
	return result

func _run() -> void:
	var s = load("res://scenes/campsite/first_campsite.tscn").instantiate()
	root.add_child(s)
	await process_frame
	check(ids(s).is_empty(),"No actions at startup.")
	# Actual HUD buttons are bound to the context dispatcher.
	s._select(s.CAR_REAR)
	for i in 120:
		s._process(0.2)
	check(ids(s) == ["trunk"],"Near SUV has one action.")
	if not s.hud.context_actions.is_empty():
		s.hud.context_buttons[0].pressed.emit()
	check(s.trunk_open and ids(s).is_empty(),"Context opens trunk; bar hides during modal.")
	s._take_gear("table")
	check(ids(s) == ["place"],"Carrying table shows Place.")
	s._on_context_action("pack")
	check(s.gear.held == "table","Stale Pack was ignored.")
	s._on_context_action("place")
	check(ids(s) == ["rotate","cancel"],"Table placement shows Rotate + Cancel.")
	var before: bool = s.placement_rotated
	s._on_context_action("rotate")
	check(s.placement_rotated != before,"Rotate invokes world orientation.")
	s._on_context_action("cancel")
	check(s.placement == "" and ids(s) == ["place"],"Cancel exits placement.")
	# Model invariant: all context controls return to a quiet bar during motion.
	s._take_step(s.cell + Vector2i(1,0))
	check(ids(s).is_empty(),"Movement hides actions even while carrying equipment.")
	s.queue_free()
	await process_frame
	for e in errors:
		push_error(e)
	print("Context scene test: ", "PASS" if errors.is_empty() else "FAIL")
	quit(0 if errors.is_empty() else 1)
