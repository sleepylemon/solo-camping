extends SceneTree
const PourInput = preload("res://scripts/coffee/pour/pour_input.gd")
var errors: Array[String] = []

func _initialize() -> void:
	call_deferred("_run")

func check(ok: bool, why: String) -> void:
	if not ok:
		errors.append(why)

func _run() -> void:
	var pour := PourInput.new()
	var center := Vector2(170,260)
	var radius := 120.0
	var east := center+Vector2(radius*0.80,0)
	var outside := center+Vector2(radius*1.2,0)
	check(pour.wetness.size()==24,"Three rings, eight sectors.")
	check(not pour.held and not pour.inside and pour.speed==0.0,"Idle by default.")
	pour.wet(12.0,center,radius)
	check(pour.wetness.count(0.0)==24,"Idle pointer does not wet bed.")
	check(not pour.begin(outside,center,radius),"Begin outside denied.")
	check(not pour.held and not pour.inside,"Outside cannot hold.")
	check(pour.target.is_equal_approx(center+Vector2(radius,0)),"Outside target clamped to rim.")
	check(not pour.begin(center,center,0.0),"Invalid geometry denied.")

	check(pour.begin(east,center,radius),"Begin inside allowed.")
	check(pour.held and pour.inside and pour.speed==0.0,"Held and inside without imaginary movement.")
	check(pour.target.is_equal_approx(east),"Target follows pointer.")
	pour.wet(3.0,center,radius)
	check(pour.wetness[16]>0.0 and pour.wetness[23]>0.0,"Neighboring outer sectors on both sides of angular seam wetted.")
	check(pour.wetness[20]==0.0,"Opposite sector remains dry.")
	check(pour.wetness[16]>pour.wetness[8],"Local ring wetter than neighboring ring.")
	var retained := pour.wetness.duplicate()
	pour.wet(0.0,center,radius)
	pour.wet(-3.0,center,radius)
	check(pour.wetness==retained,"Unaccepted or negative volume has no effect.")

	var south := center+Vector2(0,radius*0.80)
	pour.move(south,center,radius,0.25)
	check(is_equal_approx(pour.speed,TAU),"Quarter-circle angular speed in radians per second.")
	pour.move(east,center,radius,0.25)
	check(is_equal_approx(pour.speed,TAU),"Reverse circle speed is nonnegative.")
	pour.move(south,center,radius,0.0)
	check(pour.speed==0.0,"Zero elapsed does not produce infinite speed.")
	pour.wet(3.0,center,radius)
	check(pour.wetness[17]>retained[17] and pour.wetness[18]>retained[18],"Moving target wets new sectors.")
	check(pour.wetness[16]>=retained[16],"Existing wetness never decreases.")

	pour.move(outside,center,radius,0.25)
	check(pour.held and not pour.inside and pour.speed==0.0,"Leaving bed pauses pour but retains held pointer.")
	check(is_zero_approx(pour.target.distance_to(center+Vector2(radius,0))),"Outside target remains safe.")
	retained = pour.wetness.duplicate()
	pour.wet(100.0,center,radius)
	check(pour.wetness==retained,"Outside bed cannot gain wetness.")
	pour.move(south,center,radius,0.25)
	check(pour.held and pour.inside and pour.speed==0.0,"Returning inside resumes without angular jump.")
	pour.wet(2.0,center,radius)
	check(pour.wetness!=retained,"Resume increases wetness.")

	pour.move(center,center,radius,0.25)
	check(pour.held and pour.inside and pour.speed==0.0,"Center is valid pour target and angular guard.")
	pour.wet(2.0,center,radius)
	for i in range(8):
		check(pour.wetness[i]>0.0,"Center wets each inner sector.")
	pour.move(east,center,radius,0.25)
	check(pour.speed==0.0,"Moving out of center reanchors.")
	pour.move(center-Vector2(radius*0.80,0),center,radius,0.25)
	check(pour.speed==0.0,"Chord through center cannot earn angular speed.")
	pour.wet(300.0,center,radius)
	for cell in pour.wetness:
		check(cell>=0.0 and cell<=1.0,"Wetness bounded in unit range.")

	pour.cancel()
	check(not pour.held and not pour.inside and pour.speed==0.0,"Cancel releases pointer and angular state.")
	retained = pour.wetness.duplicate()
	pour.move(east,center,radius,0.25)
	pour.wet(3.0,center,radius)
	check(pour.wetness==retained,"Canceled gesture does not wet bed.")
	check(pour.begin(east,center,radius),"New valid hold accepted.")
	check(pour.wetness==retained,"Reopen and new gesture preserve visual wetness.")
	pour.reset()
	check(not pour.held and not pour.inside and pour.wetness.size()==24 and pour.wetness.count(0.0)==24,"Reset clears all cells and pointer for new coffee.")

	for error in errors:
		push_error(error)
	print("Pour input test: ","PASS" if errors.is_empty() else "FAIL")
	quit(0 if errors.is_empty() else 1)
