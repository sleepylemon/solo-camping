extends Control
const Responsive = preload("res://scripts/campsite/responsive_layout.gd")
const IMAGE = preload("res://assets/sprites/coffee/trunk.png")
const PANEL := Rect2(104,22,432,270)
const ZONES := {
	"tent":Rect2(185,119,72,108),
	"chair":Rect2(258,105,64,122),
	"table":Rect2(327,162,71,67),
	"fire":Rect2(409,181,63,47),
	"coffee":Rect2(407,132,67,47)
}
const ITEM_ORDER := ["tent","chair","table","fire","coffee"]
var available: Array[String] = []
var held := ""
var free := true
var names: Dictionary = {}
var take: Callable
var return_item: Callable
var close: Callable
var return_button: Button
var close_button: Button
var label: Label
var heading: Label
var item_buttons: Dictionary = {}
var art_rect := PANEL
var zones: Dictionary = ZONES.duplicate()
var tall := false

func build(actions: Dictionary) -> void:
	take = actions.take
	return_item = actions.return_gear
	close = actions.close_trunk
	mouse_filter = Control.MOUSE_FILTER_STOP
	close_button = _button("Close",close)
	return_button = _button("Return held gear",return_item)
	heading = _label("SUV trunk",22)
	label = _label("",14)
	label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	for item in ITEM_ORDER:
		item_buttons[item] = _button("",_take_item.bind(item))
	apply_layout(Vector2(640,360),false)
	hide()

func _button(title: String,cb: Callable) -> Button:
	var b := Button.new()
	b.text = title
	Responsive.style_button(b)
	b.add_theme_font_size_override("font_size",14)
	b.clip_text = true
	b.pressed.connect(cb)
	add_child(b)
	return b

func _label(value: String,size_px: int) -> Label:
	var l := Label.new()
	l.text = value
	l.add_theme_font_size_override("font_size",size_px)
	l.add_theme_color_override("font_color",Responsive.TEXT)
	l.mouse_filter = Control.MOUSE_FILTER_IGNORE
	l.clip_text = true
	add_child(l)
	return l

func _rect(c: Control,p: Vector2,s: Vector2) -> void:
	c.position = p.round()
	c.size = s.round()

func apply_layout(view: Vector2,portrait: bool) -> void:
	size = view
	tall = portrait
	heading.visible = tall
	for b: Button in item_buttons.values():
		b.visible = tall
	if tall:
		art_rect = Responsive.portrait_art(view)
		_rect(heading,Vector2(18,22),Vector2(view.x-112,32))
		_rect(close_button,Vector2(view.x-87,18),Vector2(69,48))
		var list_y := art_rect.end.y+20.0
		var return_y := view.y-110.0
		var step := minf(62.0,(return_y-list_y-10.0)/5.0)
		for i in ITEM_ORDER.size():
			var b: Button = item_buttons[ITEM_ORDER[i]]
			_rect(b,Vector2(18,list_y+i*step),Vector2(view.x-36,step-6))
		_rect(return_button,Vector2(18,return_y),Vector2(view.x-36,56))
		_rect(label,Vector2(18,view.y-48),Vector2(view.x-36,35))
	else:
		var origin := Responsive.landscape_origin(view)
		art_rect = Rect2(origin+Vector2(120,20),Vector2(400,250))
		_rect(close_button,origin+Vector2(540,24),Vector2(78,44))
		_rect(return_button,origin+Vector2(240,308),Vector2(160,46))
		_rect(label,origin+Vector2(104,278),Vector2(432,24))
	for item in ZONES:
		zones[item] = Responsive.map_rect(ZONES[item],PANEL,art_rect)
	queue_redraw()

func refresh(opened: bool, items: Array[String], carried: String, names_arg: Dictionary, hands_free: bool) -> void:
	visible = opened
	available = items
	held = carried
	free = hands_free
	names = names_arg
	return_button.disabled = held == ""
	label.text = "Tap equipment to lift it." if free else "Return your held gear first."
	for item in ITEM_ORDER:
		var b: Button = item_buttons[item]
		b.disabled = not free or not available.has(item)
		b.text = "%s   •   %s" % [names.get(item,item), "Take" if available.has(item) else "Out"]
	queue_redraw()

func _take_item(item: String) -> void:
	if available.has(item) and free:
		take.call(item)
	else:
		label.text = "%s is already out." % names.get(item,item) if not available.has(item) else "Hands full."

func _gui_input(event: InputEvent) -> void:
	if event is InputEventMouseButton and event.pressed and event.button_index == MOUSE_BUTTON_LEFT:
		accept_event()
		for item: String in zones:
			if zones[item].has_point(event.position):
				_take_item(item)
				return

func _draw() -> void:
	draw_rect(Rect2(Vector2.ZERO,size),Color(0.08,0.15,0.11,0.83))
	draw_texture_rect(IMAGE,art_rect,false)
	for item: String in zones:
		var r: Rect2 = zones[item]
		if not available.has(item):
			draw_rect(r,Color(0.13,0.18,0.15,0.72))
			draw_string(ThemeDB.fallback_font,r.position+Vector2(9,20),"OUT",HORIZONTAL_ALIGNMENT_LEFT,-1,12,Responsive.TEXT)
		elif free and r.has_point(get_local_mouse_position()):
			draw_rect(r,Responsive.TEXT,false,2)
