extends Area2D

signal fire_fueled(amount: float)

var fuel := 100.0
var player_near := false
var phase := 0.0

func _ready() -> void:
	body_entered.connect(_on_body_entered)
	body_exited.connect(_on_body_exited)

func _process(delta: float) -> void:
	fuel = maxf(fuel - 0.8 * delta, 0.0)
	phase += delta * 7.0
	queue_redraw()

func _on_body_entered(body: Node2D) -> void:
	if body.name == "Player":
		player_near = true

func _on_body_exited(body: Node2D) -> void:
	if body.name == "Player":
		player_near = false

func add_fuel(amount: float) -> void:
	fuel = minf(fuel + amount, 100.0)
	fire_fueled.emit(amount)

func _draw() -> void:
	draw_circle(Vector2.ZERO, 36.0, Color(0.12, 0.08, 0.05, 0.35))
	for ring_point in [Vector2(-18, 10), Vector2(18, 10), Vector2(-12, 16), Vector2(12, 16)]:
		draw_circle(ring_point, 7.0, Color("#8a5a44"))

	if fuel > 0.0:
		var flicker := sin(phase) * 3.0
		draw_circle(Vector2(0, 2), 17.0 + flicker, Color(1.0, 0.25, 0.05, 0.9))
		draw_circle(Vector2(0, -2), 11.0 - flicker * 0.5, Color(1.0, 0.75, 0.15, 1.0))
