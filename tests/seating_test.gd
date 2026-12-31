extends SceneTree
var errors: Array[String] = []
func _initialize() -> void:
	call_deferred("_run")
func check(ok: bool, why: String) -> void:
	if not ok:
		errors.append(why)
func go(s, at: Vector2i) -> void:
	s._select(at)
	for i in 160:
		s._process(0.15)
		if s._settled() and s.steps.is_empty():
			break
func _run() -> void:
	var s=load("res://scenes/campsite/first_campsite.tscn").instantiate()
	root.add_child(s)
	await process_frame
	s._sit()
	check(not s.seated,"Cannot sit without chair.")
	go(s,s.CAR_REAR)
	s._context_shortcut(0)
	s._take_gear("chair")
	go(s,s.CAMPSITE)
	s._context_shortcut(0)
	var chair: Vector2i=s.CAMPSITE+Vector2i(0,1)
	s._place(chair)
	go(s,chair)
	s._context_shortcut(0)
	check(s.seated and s.gear.position_of("chair")==chair and not s._walkable(chair),"Sit without freeing chair collision.")
	var approach: Vector2i=s.cell
	s._context_shortcut(1)
	check(s.seated and s.gear.placed.has("chair"),"Cannot pack occupied chair.")
	s._context_shortcut(0)
	check(not s.seated and s.cell==approach,"Stand on original clear tile.")
	# Cup ownership is tested end-to-end by coffee_test. Exercise seated cup interaction here.
	s.cup_held=true
	go(s,chair)
	s._context_shortcut(0)
	check(s.seated and s.cup_held,"Can sit with cup.")
	s._context_shortcut(0)
	check(s.seated and not s.cup_held and s.sip_time > 0.0,"Sip while remaining seated.")
	s._process(2.0)
	check(s.seated and s.sip_time==0.0,"Sip animation ends; rest persists.")
	var dest: Vector2i=s.CAMPSITE+Vector2i(-1,0)
	go(s,dest)
	check(not s.seated and s.cell==dest,"Selecting ground stands and walks.")
	go(s,chair)
	s._context_shortcut(1)
	check(s.gear.held=="chair" and s._walkable(chair),"Pack vacated chair with Q.")
	for e in errors:
		push_error(e)
	print("Seating test: ","PASS" if errors.is_empty() else "FAIL")
	quit(0 if errors.is_empty() else 1)
