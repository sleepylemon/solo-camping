extends CharacterBody2D

@export var walk_speed := 170.0
@export var sprint_speed := 280.0

var stamina := 100.0
var wood := 0
var facing := Vector2.DOWN

func _physics_process(delta: float) -> void:
	var direction := Input.get_vector("move_left", "move_right", "move_up", "move_down")
	if direction != Vector2.ZERO:
		facing = direction.normalized()

	var moving := direction != Vector2.ZERO
	var sprinting := moving and Input.is_action_pressed("sprint") and stamina > 0.0
	var speed := sprint_speed if sprinting else walk_speed

	velocity = direction * speed
	move_and_slide()

	if sprinting:
		stamina = maxf(stamina - 24.0 * delta, 0.0)
	else:
		stamina = minf(stamina + 14.0 * delta, 100.0)

	queue_redraw()

func _draw() -> void:
	draw_circle(Vector2.ZERO, 20.0, Color("#d9c2a3"))
	draw_circle(Vector2(0, -5), 12.0, Color("#6f4e37"))
	var look_point := facing * 14.0
	draw_circle(look_point, 4.0, Color("#f0c98a"))
