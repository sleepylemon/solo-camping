extends SceneTree
const Gesture = preload("res://scripts/coffee/grinder/grinder_input.gd")
var errors: Array[String] = []

func _initialize() -> void:
	call_deferred("_run")

func check(ok: bool, why: String) -> void:
	if not ok:
		errors.append(why)

func _run() -> void:
	var gesture := Gesture.new()
	var center := Vector2(170,260)
	var radius := 120.0
	var start := -PI/2.0
	var knob := Gesture.knob_center(center,radius,start)
	check(gesture.update(knob,center,radius)==0.0,"No motion before press.")
	check(not gesture.begin(center,center,radius,start),"Center does not begin gesture.")
	check(not gesture.begin(center+Vector2(radius*0.8,0),center,radius,start),"Away from visible knob does not begin gesture.")
	check(not gesture.begin(knob,center,0.0,start),"Invalid radius does not start.")
	check(gesture.begin(knob+Vector2(12,0),center,radius,start),"Generous knob hit area.")
	gesture.cancel()
	check(not gesture.active and gesture.update(knob,center,radius)==0.0,"Cancel stops gesture.")
	for direction in [-1.0,1.0]:
		check(gesture.begin(knob,center,radius,start),"Begin from visible knob.")
		check(gesture.update(knob,center,radius)==0.0,"Stationary press earns no motion.")
		var total := 0.0
		for i in range(1,73):
			var p := Gesture.knob_center(center,radius,start+direction*i*TAU/24.0)
			var delta := gesture.update(p,center,radius)
			check(is_equal_approx(delta,direction*TAU/24.0),"Correct signed angular increment.")
			total += delta
		check(is_equal_approx(total,direction*3.0*TAU),"Three exact revolutions through wrap boundary.")
		gesture.cancel()
	check(gesture.begin(knob,center,radius,start),"Begin crossing test.")
	check(gesture.update(center,center,radius)==0.0,"Central dead zone rejects movement.")
	var opposite := Gesture.knob_center(center,radius,start+PI)
	check(gesture.update(opposite,center,radius)==0.0,"Reenter ring anchors without credit.")
	check(gesture.update(knob,center,radius)==0.0,"Teleport across center rejects movement.")
	var next := Gesture.knob_center(center,radius,start+0.2)
	check(is_equal_approx(gesture.update(next,center,radius),0.2),"Resume from rejected sample.")
	var outside := center+Vector2.from_angle(start+0.3)*radius*1.4
	check(gesture.update(outside,center,radius)==0.0,"Leaving outer ring rejects motion.")
	check(gesture.update(next,center,radius)==0.0,"Returning from outside reanchors.")
	gesture.cancel()
	check(gesture.begin(knob,center,radius,start),"Begin chord crossing test.")
	var shallow := center+Vector2.from_angle(start)*radius*0.25
	check(gesture.update(shallow,center,radius)==0.0,"Radial motion contributes no turn.")
	var crossing := center+Vector2.from_angle(start+PI/3.0)*radius*0.25
	check(gesture.update(crossing,center,radius)==0.0,"Chord through deadzone is rejected.")
	gesture.cancel()
	for error in errors:
		push_error(error)
	print("Grinder input test: ","PASS" if errors.is_empty() else "FAIL")
	quit(0 if errors.is_empty() else 1)
