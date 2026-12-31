extends RefCounted
## Pure angular gesture. The owner routes the one emulated mouse/touch pointer
## and cancels on release, focus loss, resize or leaving the view.
const KNOB_RADIUS_FACTOR := 0.80
const TOUCH_RADIUS_FACTOR := 0.24
const INNER_RADIUS_FACTOR := 0.24
const OUTER_RADIUS_FACTOR := 1.18
const MAX_STEP := PI/2.0
const MIN_STEP := 0.0001

var active := false
var _anchored := false
var _previous := Vector2.ZERO

static func knob_center(center: Vector2, radius: float, angle: float) -> Vector2:
	return center + Vector2.from_angle(angle)*radius*KNOB_RADIUS_FACTOR

func begin(pointer: Vector2, center: Vector2, radius: float, crank_angle: float) -> bool:
	cancel()
	if not _valid_geometry(pointer,center,radius) or not is_finite(crank_angle):
		return false
	if pointer.distance_to(knob_center(center,radius,crank_angle)) > radius*TOUCH_RADIUS_FACTOR:
		return false
	if not _in_ring(pointer,center,radius):
		return false
	active = true
	_anchored = true
	_previous = pointer-center
	return true

func update(pointer: Vector2, center: Vector2, radius: float) -> float:
	if not active:
		return 0.0
	if not _valid_geometry(pointer,center,radius) or not _in_ring(pointer,center,radius):
		_anchored = false
		return 0.0
	var next := pointer-center
	if not _anchored:
		_previous = next
		_anchored = true
		return 0.0

	var previous := _previous
	_previous = next
	var delta := wrapf(next.angle()-previous.angle(),-PI,PI)
	# Sampled pointer path must not teleport across a large angle, nor chord
	# through the central dead zone. The new position always becomes the anchor.
	var closest := Geometry2D.get_closest_point_to_segment(Vector2.ZERO,previous,next)
	if absf(delta)>MAX_STEP+MIN_STEP or closest.length()<radius*INNER_RADIUS_FACTOR:
		return 0.0
	return 0.0 if absf(delta)<MIN_STEP else delta

func cancel() -> void:
	active = false
	_anchored = false
	_previous = Vector2.ZERO

static func _valid_geometry(pointer: Vector2, center: Vector2, radius: float) -> bool:
	return radius>0.0 and is_finite(radius) and pointer.is_finite() and center.is_finite()

static func _in_ring(pointer: Vector2, center: Vector2, radius: float) -> bool:
	var distance := pointer.distance_to(center)
	return distance>=radius*INNER_RADIUS_FACTOR and distance<=radius*OUTER_RADIUS_FACTOR
