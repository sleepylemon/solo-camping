extends RefCounted
## Prototype brewing model: free order, explicit prerequisites, no fail state.
var beans := 0
var grind := 0.0
var water := 0
var heat := 0.0
var heating := false
var filter_ready := false
var rinsed := false
var grounds := false
var poured := 0.0
var bloom := 0.0
var draining := 0.0
var finished := false
var speed_sum := 0.0
var samples := 0

func scoop() -> bool:
	if beans >= 4 or grind > 0.0 or grounds:
		return false
	beans += 1
	return true

func fill() -> bool:
	if heating or heat > 0 or water >= 400 or poured > 0:
		return false
	water += 100
	return true

func start_heat() -> bool:
	if water == 0 or heat >= 1.0:
		return false
	heating = true
	return true

func tick(delta: float) -> void:
	if heating:
		heat = minf(1.0, heat + delta / 6.0)
		if heat >= 1.0:
			heating = false
	if poured >= 30.0:
		bloom = maxf(0.0,bloom-delta)
	if draining > 0.0:
		draining = maxf(0.0,draining-delta)
		if draining == 0.0:
			finished = true

func turn(amount: float) -> bool:
	if beans == 0 or grind >= 1.0 or grounds or amount <= 0.0:
		return false
	grind = minf(1.0,grind+amount/(TAU*3.0))
	if grind > 1.0-0.000001:
		grind = 1.0
	return true

func remaining_beans_fraction() -> float:
	return 0.0 if beans == 0 else 1.0-grind

func prepare_filter() -> bool:
	if not filter_ready:
		filter_ready = true
		return true
	if not rinsed and heat >= 1.0:
		rinsed = true
		return true
	if rinsed and grind >= 1.0 and not grounds:
		grounds = true
		return true
	return false

func pour(delta: float, angular_speed: float) -> bool:
	if not grounds or heat < 1.0 or bloom > 0.0 or draining > 0.0 or finished or poured >= water:
		return false
	var old := poured
	poured = minf(float(water),poured+delta*24.0)
	if old < 30.0 and poured >= 30.0:
		poured = 30.0
		bloom = 4.0
	if poured > 30.0:
		speed_sum += angular_speed
		samples += 1
	return true

func finish() -> bool:
	if poured < 50.0 or bloom > 0.0 or draining > 0.0 or finished:
		return false
	draining = 3.0
	return true

func taste() -> String:
	var ratio := poured / maxf(1.0,beans*12.0)
	if ratio < 12.0:
		return "Strong today. Still smells wonderful."
	if ratio > 21.0:
		return "A light cup. Just right for a quiet morning."
	if samples > 0 and speed_sum/samples > 6.0:
		return "A little uneven, but a lovely warm cup."
	return "Mmm. A lovely balanced cup."
