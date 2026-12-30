extends CanvasLayer
## UI-only. Scene provides callbacks and view state. Coordinates are logical pixels.
const Responsive = preload("res://scripts/campsite/responsive_layout.gd")
const Trunk = preload("res://scripts/campsite/trunk_view.gd")
const DragIndicator = preload("res://scripts/campsite/drag_indicator.gd")
var drag_indicator: Control
var status: Label
var inventory: Label
var tent_button: Button
var fire_button: Button
var light_button: Button
var action_button: Button
var split_button: Button
var drop_button: Button
var trunk_panel: Control
var top: Panel
var bottom: Panel
var hint: Label
var tall := false

func build(actions: Dictionary) -> void:
	drag_indicator = DragIndicator.new()
	add_child(drag_indicator)
	top = Panel.new()
	top.add_theme_stylebox_override("panel",Responsive.panel())
	add_child(top)
	inventory = _label("",top,12)
	bottom = Panel.new()
	bottom.add_theme_stylebox_override("panel",Responsive.panel())
	add_child(bottom)
	status = _label("",bottom,13)
	status.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	tent_button = _button("Tent [E]",bottom,actions.tent)
	fire_button = _button("Fire [F]",bottom,actions.fire)
	light_button = _button("Night [T]",top,actions.light)
	action_button = _button("Action [R]",bottom,actions.interact,true)
	split_button = _button("Split [Q]",bottom,actions.split)
	drop_button = _button("Drop [G]",bottom,actions.drop)
	hint = _label("",bottom,10)
	hint.modulate = Responsive.MUTED
	trunk_panel = Trunk.new()
	add_child(trunk_panel)
	trunk_panel.build(actions)
	apply_layout(Vector2(640,360),false)

func _label(value: String, parent: Control, size_px: int) -> Label:
	var l := Label.new()
	l.text = value
	l.add_theme_font_size_override("font_size",size_px)
	l.add_theme_color_override("font_color",Responsive.TEXT)
	l.mouse_filter = Control.MOUSE_FILTER_IGNORE
	l.clip_text = true
	parent.add_child(l)
	return l

func _button(title: String,parent: Control,action: Callable,primary: bool = false) -> Button:
	var button := Button.new()
	button.text = title
	button.add_theme_font_size_override("font_size",11)
	button.clip_text = true
	Responsive.style_button(button,primary)
	parent.add_child(button)
	button.pressed.connect(action)
	return button

func _rect(c: Control,p: Vector2,s: Vector2) -> void:
	c.position = p.round()
	c.size = s.round()

func apply_layout(view: Vector2,portrait: bool) -> void:
	tall = portrait
	_rect(drag_indicator,Vector2.ZERO,view)
	var w := view.x-24.0
	if tall:
		_rect(top,Vector2(12,12),Vector2(w,70))
		_rect(inventory,Vector2(12,8),Vector2(w-110,54))
		inventory.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		inventory.add_theme_font_size_override("font_size",15)
		_rect(light_button,Vector2(w-89,10),Vector2(79,50))
		_rect(bottom,Vector2(12,view.y-210),Vector2(w,198))
		_rect(status,Vector2(12,8),Vector2(w-24,42))
		status.add_theme_font_size_override("font_size",14)
		var inner := w-24.0
		var action_w := floorf(inner*0.46)
		var other_w := floorf((inner-action_w-12.0)*0.5)
		_rect(action_button,Vector2(12,57),Vector2(action_w,56))
		_rect(split_button,Vector2(18+action_w,57),Vector2(other_w,56))
		_rect(drop_button,Vector2(24+action_w+other_w,57),Vector2(inner-action_w-other_w-12,56))
		_rect(tent_button,Vector2(12,120),Vector2((inner-6)/2,56))
		_rect(fire_button,Vector2(18+(inner-6)/2,120),Vector2((inner-6)/2,56))
		_rect(hint,Vector2(12,180),Vector2(inner,15))
		hint.text = "Drag to walk • Tap objects to interact"
		for b in [tent_button,fire_button,light_button,action_button,split_button,drop_button]:
			b.add_theme_font_size_override("font_size",14)
	else:
		_rect(top,Vector2(12,10),Vector2(minf(w,616),48))
		_rect(inventory,Vector2(10,8),Vector2(top.size.x-116,32))
		inventory.autowrap_mode = TextServer.AUTOWRAP_OFF
		inventory.add_theme_font_size_override("font_size",12)
		_rect(light_button,Vector2(top.size.x-104,7),Vector2(94,34))
		_rect(bottom,Vector2(12,view.y-110),Vector2(w,98))
		_rect(status,Vector2(8,4),Vector2(w-16,23))
		status.add_theme_font_size_override("font_size",11)
		var bw := (w-16.0-4.0*5)/5.0
		var row := [tent_button,fire_button,action_button,split_button,drop_button]
		for i in row.size():
			_rect(row[i],Vector2(8+i*(bw+5),29),Vector2(bw,46))
			row[i].add_theme_font_size_override("font_size",11)
		light_button.add_theme_font_size_override("font_size",11)
		_rect(hint,Vector2(8,79),Vector2(w-16,16))
		hint.text = "WASD / drag to walk • tap objects • R to interact"
	trunk_panel.apply_layout(view,portrait)

func touch_label(value: String) -> String:
	if not tall:
		return value
	var cut := value.find(" [")
	return value.substr(0,cut) if cut >= 0 else value

func update_trunk(opened: bool, available: Array[String], held: String, names: Dictionary, hands_free: bool) -> void:
	trunk_panel.refresh(opened,available,held,names,hands_free)
