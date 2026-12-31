extends SceneTree
const Coffee = preload("res://scripts/coffee/coffee_system.gd")
var errors: Array[String] = []
func _initialize() -> void:
	call_deferred("_run")
func check(ok: bool, why: String) -> void:
	if not ok:
		errors.append(why)
func go(s, at: Vector2i) -> void:
	s._select(at)
	for i in 120:
		s._process(0.15)
func _run() -> void:
	var m = Coffee.new()
	check(not m.start_heat() and not m.turn(TAU) and not m.pour(1,1),"Prerequisites.")
	check(m.prepare_filter(),"Filter first allowed.")
	check(m.fill() and m.fill() and m.start_heat(),"Heat independently.")
	check(m.scoop() and m.scoop(),"Two scoops.")
	for i in 3:
		m.turn(TAU)
	m.tick(6)
	check(m.grind == 1 and m.heat == 1,"Parallel steps.")
	check(m.prepare_filter() and m.rinsed and m.prepare_filter() and m.grounds,"Rinse, grounds.")
	for i in 3:
		m.pour(1,3)
	check(m.poured == 30 and m.bloom > 0 and not m.pour(1,3),"Bloom pause.")
	m.tick(4)
	for i in 10:
		m.pour(1,3)
	check(m.poured == 200 and m.finish(),"Pour volume clamped.")
	m.tick(3)
	check(m.finished and m.taste() != "","Finished cup.")
	var s=load("res://scenes/campsite/first_campsite.tscn").instantiate()
	root.add_child(s)
	await process_frame
	go(s,s.CAR_REAR)
	s._context_shortcut(0)
	s._process(0.01)
	check(s.trunk_open and s.hud.trunk_panel.visible,"Trunk view opens.")
	s._take_gear("table")
	go(s,s.CAMPSITE)
	s._context_shortcut(0)
	var at: Vector2i=s.CAMPSITE+Vector2i(1,0)
	s._place(at)
	go(s,s.CAR_REAR)
	s._context_shortcut(0)
	s._take_gear("coffee")
	check(s.gear.held=="coffee" and not s.gear.trunk.has("coffee"),"Box carried.")
	go(s,at)
	s._context_shortcut(0)
	check(s.gear.coffee_on_table and s.gear.held=="","Box mounts on table.")
	s._context_shortcut(0)
	check(s.coffee_view.visible,"Coffee view opens.")
	s.coffee=m
	s.coffee_view.model=m
	s._take_cup()
	check(s.cup_held and not s.coffee_view.visible,"Cup returns to world.")
	s._context_shortcut(0)
	check(not s.cup_held,"Sip.")
	go(s,at)
	s._close_coffee()
	s._context_shortcut(1)
	check(s.gear.held=="coffee" and not s.gear.coffee_on_table,"Pack box.")
	for e in errors:
		push_error(e)
	print("Coffee test: ","PASS" if errors.is_empty() else "FAIL")
	quit(0 if errors.is_empty() else 1)
