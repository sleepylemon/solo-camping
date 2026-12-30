extends RefCounted
## Screen-space floating joystick. All distances use logical viewport pixels.
const DEAD_ZONE := 14.0
const RADIUS := 52.0
var active := false
var dragging := false
var origin := Vector2.ZERO
var current := Vector2.ZERO
var world_origin := Vector2.ZERO

func begin(screen: Vector2, world: Vector2) -> void:
	active = true
	dragging = false
	origin = screen
	current = screen
	world_origin = world

func move(screen: Vector2) -> void:
	if not active:
		return
	current = screen
	if current.distance_to(origin) >= DEAD_ZONE:
		dragging = true

func direction() -> Vector2:
	var offset := current - origin
	if not active or not dragging or offset.length() < DEAD_ZONE:
		return Vector2.ZERO
	var snapped := Vector2.from_angle(roundi(offset.angle() / (PI / 4.0)) * PI / 4.0)
	return snapped.round()

func knob() -> Vector2:
	return origin + (current - origin).limit_length(RADIUS)

func cancel() -> void:
	active = false
	dragging = false
