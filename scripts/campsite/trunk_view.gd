extends Control
const IMAGE = preload("res://assets/sprites/coffee/trunk.png")
const PANEL := Rect2(104,22,432,270)
const ZONES := {
	"tent":Rect2(185,119,72,108),
	"chair":Rect2(258,105,64,122),
	"table":Rect2(327,162,71,67),
	"fire":Rect2(409,181,63,47),
	"coffee":Rect2(407,132,67,47)
}
var available: Array[String] = []
var held := ""
var free := true
var names: Dictionary = {}
var take: Callable
var return_item: Callable
var close: Callable
var return_button: Button
var label: Label

func build(actions: Dictionary) -> void:
	take = actions.take
	return_item = actions.return_gear
	close = actions.close_trunk
	size = Vector2(640,360)
	mouse_filter = Control.MOUSE_FILTER_STOP
	var b := Button.new()
	b.text = "Close"
	b.position = Vector2(540,24)
	b.size = Vector2(78,28)
	b.focus_mode = Control.FOCUS_NONE
	b.pressed.connect(close)
	add_child(b)
	return_button = Button.new()
	return_button.text = "Return held gear"
	return_button.position = Vector2(240,321)
	return_button.size = Vector2(160,28)
	return_button.focus_mode = Control.FOCUS_NONE
	return_button.pressed.connect(return_item)
	add_child(return_button)
	label = Label.new()
	label.position = Vector2(104,298)
	label.size = Vector2(432,20)
	label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	label.add_theme_font_size_override("font_size",11)
	add_child(label)
	hide()

func refresh(opened: bool, items: Array[String], carried: String, names_arg: Dictionary, hands_free: bool) -> void:
	visible = opened
	available = items
	held = carried
	free = hands_free
	names = names_arg
	return_button.disabled = held == ""
	label.text = "Tap equipment to lift it." if free else "Return your held gear first."
	queue_redraw()

func _gui_input(event: InputEvent) -> void:
	if event is InputEventMouseButton and event.pressed and event.button_index == MOUSE_BUTTON_LEFT:
		accept_event()
		for item: String in ZONES:
			if ZONES[item].has_point(event.position):
				if available.has(item) and free:
					take.call(item)
				else:
					label.text = "%s is already out." % names.get(item,item) if not available.has(item) else "Hands full."
				return

func _draw() -> void:
	draw_rect(Rect2(Vector2.ZERO,size),Color(0.12,0.17,0.13,0.70))
	draw_texture_rect(IMAGE,PANEL,false)
	for item: String in ZONES:
		var r: Rect2 = ZONES[item]
		if not available.has(item):
			draw_rect(r,Color(0.13,0.18,0.15,0.72))
			draw_string(ThemeDB.fallback_font,r.position+Vector2(9,20),"OUT",HORIZONTAL_ALIGNMENT_LEFT,-1,12,Color("#eee4ca"))
		elif free and r.has_point(get_local_mouse_position()):
			draw_rect(r,Color("#eee4ca"),false,2)
