extends CanvasLayer
## UI-only. Scene provides callbacks and view state. Coordinates are logical pixels.
const Responsive = preload("res://scripts/campsite/responsive_layout.gd")
const Trunk = preload("res://scripts/campsite/trunk_view.gd")
const DragIndicator = preload("res://scripts/campsite/drag_indicator.gd")
var drag_indicator: Control
var status: Label
var inventory: Label
var light_button: Button
var trunk_panel: Control
var top: Panel
var bottom: Panel
var tall := false

## Two reusable button slots; never show disabled or meaningless actions.
var context_buttons: Array[Button] = []
var context_actions: Array[Dictionary] = []
var _context_handler: Callable
var _armed_context: Array[String] = ["",""]
var _view := Vector2(640,360)

## Retained hidden for old scene/test clients; not functional controls.
var tent_button: Button
var fire_button: Button
var action_button: Button
var split_button: Button
var drop_button: Button
var hint: Label

func build(actions: Dictionary) -> void:
	_context_handler = actions.get("context",Callable())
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
	status.max_lines_visible = 2
	status.text_overrun_behavior = TextServer.OVERRUN_TRIM_ELLIPSIS
	status.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	light_button = _button("Night [T]",top,actions.light)
	for i in range(2):
		var b := _button("",bottom,_context_pressed.bind(i),i==0)
		b.button_down.connect(_context_down.bind(i))
		b.hide()
		context_buttons.append(b)
	# Compatibility-only nodes. They cannot receive input and stay hidden.
	tent_button = _retired_button()
	fire_button = _retired_button()
	action_button = _retired_button()
	split_button = _retired_button()
	drop_button = _retired_button()
	hint = _label("",bottom,10)
	hint.hide()
	trunk_panel = Trunk.new()
	add_child(trunk_panel)
	trunk_panel.build(actions)
	apply_layout(Vector2(640,360),false)

func _retired_button() -> Button:
	var b := _button("",bottom)
	b.disabled = true
	b.hide()
	return b

func _label(value: String, parent: Control, size_px: int) -> Label:
	var l := Label.new()
	l.text = value
	l.add_theme_font_size_override("font_size",size_px)
	l.add_theme_color_override("font_color",Responsive.TEXT)
	l.mouse_filter = Control.MOUSE_FILTER_IGNORE
	l.clip_text = true
	parent.add_child(l)
	return l

func _button(title: String,parent: Control,action: Callable = Callable(),primary: bool = false) -> Button:
	var button := Button.new()
	button.text = title
	button.add_theme_font_size_override("font_size",11)
	button.clip_text = true
	Responsive.style_button(button,primary)
	parent.add_child(button)
	if action.is_valid():
		button.pressed.connect(action)
	return button

func _rect(c: Control,p: Vector2,s: Vector2) -> void:
	c.position = p.round()
	c.size = s.round()

func apply_layout(view: Vector2,portrait: bool) -> void:
	_view = view
	tall = portrait
	_rect(drag_indicator,Vector2.ZERO,view)
	var w := view.x-24.0
	if tall:
		_rect(top,Vector2(12,12),Vector2(w,64))
		_rect(inventory,Vector2(12,5),Vector2(w-110,54))
		inventory.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		inventory.add_theme_font_size_override("font_size",15)
		_rect(light_button,Vector2(w-89,7),Vector2(79,50))
		light_button.add_theme_font_size_override("font_size",14)
	else:
		_rect(top,Vector2(12,10),Vector2(minf(w,616),48))
		_rect(inventory,Vector2(10,8),Vector2(top.size.x-116,32))
		inventory.autowrap_mode = TextServer.AUTOWRAP_OFF
		inventory.add_theme_font_size_override("font_size",12)
		_rect(light_button,Vector2(top.size.x-104,7),Vector2(94,34))
		light_button.add_theme_font_size_override("font_size",11)
	_layout_context()
	trunk_panel.apply_layout(view,portrait)

func _layout_context() -> void:
	var w := _view.x-24.0
	var margin := 10.0
	var status_h := 42.0 if tall else 32.0
	var button_h := 54.0 if tall else 44.0
	var h := margin*2+status_h
	if not context_actions.is_empty():
		h += button_h+4.0
	_rect(bottom,Vector2(12,_view.y-h-12),Vector2(w,h))
	_rect(status,Vector2(margin,margin),Vector2(w-margin*2,status_h))
	status.add_theme_font_size_override("font_size",14 if tall else 12)
	var inner := w-margin*2
	var bw := (inner-8.0)*0.5 if context_actions.size()==2 else inner
	for i in range(2):
		var b := context_buttons[i]
		b.visible = i<context_actions.size()
		if b.visible:
			_rect(b,Vector2(margin+i*(bw+8.0),margin+status_h+4.0),Vector2(bw,button_h))
			b.add_theme_font_size_override("font_size",15 if tall else 12)

func set_context(actions: Array) -> void:
	var next: Array[Dictionary] = []
	for entry in actions:
		if next.size()>=2:
			break
		if entry is Dictionary and entry.has("id") and entry.has("label"):
			next.append(entry.duplicate())
	if next==context_actions:
		return
	context_actions=next
	for i in range(context_actions.size()):
		context_buttons[i].text = str(context_actions[i].label)
	_layout_context()

func _context_down(index: int) -> void:
	_armed_context[index] = str(context_actions[index].id) if index<context_actions.size() else ""

func _context_pressed(index: int) -> void:
	if index>=context_actions.size() or not context_buttons[index].visible:
		_armed_context[index]=""
		return
	var id := str(context_actions[index].id)
	# A changing action while pressed (e.g. a fire burning out) must not
	# accidentally activate the newly assigned action on release.
	var armed := _armed_context[index]
	_armed_context[index]=""
	if (armed=="" or armed==id) and _context_handler.is_valid():
		_context_handler.call(id)

func touch_label(value: String) -> String:
	if not tall:
		return value
	var cut := value.find(" [")
	return value.substr(0,cut) if cut >= 0 else value

func update_trunk(opened: bool, available: Array[String], held: String, names: Dictionary, hands_free: bool) -> void:
	trunk_panel.refresh(opened,available,held,names,hands_free)
