extends RefCounted
## Burn time advances only when the campsite simulation is active.
const FIREWOOD_SECONDS := 30.0
var fuel := 0.0
var lit := false

func reset() -> void:
	fuel = 0.0
	lit = false

func feed() -> void:
	fuel += FIREWOOD_SECONDS
	lit = true

func toggle() -> bool:
	if not lit and fuel <= 0.0:
		return false
	lit = not lit
	return true

## True only on the frame the fire burns out.
func tick(delta: float) -> bool:
	if not lit:
		return false
	fuel = maxf(0.0, fuel - delta)
	lit = fuel > 0.0
	return not lit
