extends Area2D

signal collected

var angle := 0.0

func _ready() -> void:
	body_entered.connect(_on_body_entered)

func _on_body_entered(body: Node2D) -> void:
	if body.name == "Player":
		body.wood += 1
		collected.emit()
		queue_free()

func _draw() -> void:
	draw_line(Vector2(-12, 0).rotated(angle), Vector2(12, 0).rotated(angle), Color("#7a4e2d"), 5.0)
	draw_circle(Vector2(-12, 0).rotated(angle), 3.0, Color("#b78350"))
	draw_circle(Vector2(12, 0).rotated(angle), 3.0, Color("#b78350"))
