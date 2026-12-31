extends RefCounted
## Pure pour-over pointer state and visual-only wetness. CoffeeSystem still
## decides accepted water, bloom, drainage and finish; feed only accepted ml.
## Cell order: inner-to-outer rings, then clockwise sectors from +X.
const RINGS := 3
const SECTORS := 8
const CELL_COUNT := RINGS*SECTORS
const CENTER_GUARD := 0.12
const WETNESS_PER_ML := 0.12
const SPREAD_RADIUS := 0.46

var held := false
var inside := false
var target := Vector2.ZERO
var speed := 0.0
var wetness := PackedFloat32Array()

var _anchored := false
var _previous := Vector2.ZERO

func _init() -> void:
	reset()

func begin(pointer: Vector2, center: Vector2, bed_radius: float) -> bool:
	cancel()
	if not _valid_geometry(pointer,center,bed_radius):
		return false
	var offset := pointer-center
	target = center+offset.limit_length(bed_radius)
	if offset.length()>bed_radius:
		return false
	held = true
	inside = true
	_previous = offset/bed_radius
	_anchored = _previous.length()>=CENTER_GUARD
	return true

func move(pointer: Vector2, center: Vector2, bed_radius: float, elapsed: float) -> void:
	speed = 0.0
	if not held:
		return
	if not _valid_geometry(pointer,center,bed_radius):
		inside = false
		_anchored = false
		return
	var offset := pointer-center
	target = center+offset.limit_length(bed_radius)
	inside = offset.length()<=bed_radius
	if not inside:
		_anchored = false
		return
	var next := offset/bed_radius
	if next.length()<CENTER_GUARD:
		_anchored = false
		return
	# Reentry and central crossings cannot invent angular speed. In both cases
	# a held pointer can continue pouring immediately; circles are never required.
	if _anchored and elapsed>0.0 and is_finite(elapsed):
		var closest := Geometry2D.get_closest_point_to_segment(Vector2.ZERO,_previous,next)
		if closest.length()>=CENTER_GUARD:
			var delta := wrapf(next.angle()-_previous.angle(),-PI,PI)
			speed = absf(delta)/maxf(elapsed,1.0/240.0)
	_previous = next
	_anchored = true

func wet(amount_ml: float, center: Vector2, bed_radius: float) -> void:
	if not held or not inside or amount_ml<=0.0 or not is_finite(amount_ml):
		return
	if not _valid_geometry(target,center,bed_radius):
		return
	var position := (target-center)/bed_radius
	if position.length()>1.0001:
		return
	# A continuous, local kernel softly wets adjacent ring/sector cells. It
	# naturally spreads across inner cells at the center and the angular seam.
	for ring in RINGS:
		for sector in SECTORS:
			var theta := (sector+0.5)*TAU/SECTORS
			var cell := Vector2.from_angle(theta)*(ring+0.5)/RINGS
			var distance := cell.distance_to(position)
			var influence := 1.0-smoothstep(0.0,SPREAD_RADIUS,distance)
			var index := ring*SECTORS+sector
			wetness[index] = clampf(wetness[index]+amount_ml*WETNESS_PER_ML*influence,0.0,1.0)

func cancel() -> void:
	held = false
	inside = false
	speed = 0.0
	_anchored = false
	_previous = Vector2.ZERO

func reset() -> void:
	cancel()
	target = Vector2.ZERO
	wetness.resize(CELL_COUNT)
	wetness.fill(0.0)

static func _valid_geometry(pointer: Vector2, center: Vector2, bed_radius: float) -> bool:
	return bed_radius>0.0 and is_finite(bed_radius) and pointer.is_finite() and center.is_finite()
