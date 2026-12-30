extends Control
## Input-transparent feedback, drawn beneath menus and HUD panels.
const DragMove = preload("res://scripts/campsite/drag_move.gd")
var model: DragMove

func _ready() -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE

func _draw() -> void:
	if model == null or not model.active or not model.dragging:
		return
	var center := model.origin
	draw_circle(center,DragMove.RADIUS,Color(0.09,0.15,0.12,0.34),true,-1.0,true)
	draw_arc(center,DragMove.RADIUS,0,TAU,48,Color(0.95,0.91,0.72,0.65),2.0,true)
	draw_circle(center,DragMove.DEAD_ZONE,Color(0.95,0.91,0.72,0.16),true,-1.0,true)
	draw_circle(model.knob(),18.0,Color(0.09,0.15,0.12,0.72),true,-1.0,true)
	draw_circle(model.knob(),14.0,Color(0.95,0.91,0.72,0.8),true,-1.0,true)
