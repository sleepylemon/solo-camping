extends Node2D

var sway := randf_range(-0.08, 0.08)

func _process(_delta: float) -> void:
	sway += randf_range(-0.002, 0.002)
	sway = clampf(sway, -0.1, 0.1)
	queue_redraw()

func _draw() -> void:
	draw_circle(Vector2(0, -18), 24.0, Color("#27492d"))
	draw_circle(Vector2(-12, -24), 18.0, Color("#315b35"))
	draw_circle(Vector2(12, -22), 19.0, Color("#355f38"))
	draw_rect(Rect2(-5, -8, 10, 30), Color("#5c4029"))
