extends Control
## Top-down grinder UI. CoffeeSystem owns progress; input and audio are separate.
const GrinderArt = preload("res://scripts/coffee/grinder/grinder_art.gd")
const GrinderInput = preload("res://scripts/coffee/grinder/grinder_input.gd")
const GrinderAudio = preload("res://scripts/coffee/grinder/grinder_audio.gd")
const INK := Color("#6e554b")
const SAGE := Color("#91a18a")
const CREAM := Color("#fff2dc")
const HONEY := Color("#e8c68e")
var model
var back_action: Callable
var back_button: Button
var title_label: Label
var status: Label
var instruction: Label
var progress_rect := Rect2()
var panel_rect := Rect2()
var art_rect := Rect2()
var center := Vector2.ZERO
var radius := 100.0
var gesture := GrinderInput.new()
var sound: Node
var dragging: bool:
	get: return gesture.active
var crank_angle := -PI/4.0
var last_motion_usec := 0

func build(on_back: Callable) -> void:
	back_action = on_back
	mouse_filter = Control.MOUSE_FILTER_STOP
	texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	title_label = _label("Hand grinder",22,INK)
	status = _label("",20,CREAM)
	instruction = _label("",14,CREAM)
	instruction.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	back_button = Button.new()
	back_button.text = "← Coffee table"
	back_button.clip_text = true
	back_button.focus_mode = Control.FOCUS_NONE
	back_button.add_theme_font_size_override("font_size",14)
	for style in ["normal","hover","pressed","focus"]:
		var bg := SAGE.lightened(0.1) if style == "hover" else SAGE
		var box := StyleBoxFlat.new()
		box.bg_color = bg
		box.border_color = INK
		box.set_border_width_all(3)
		box.set_corner_radius_all(2)
		back_button.add_theme_stylebox_override(style,box)
	for color_name in ["font_color","font_hover_color","font_pressed_color","font_focus_color"]:
		back_button.add_theme_color_override(color_name,CREAM)
	back_button.pressed.connect(back_action)
	add_child(back_button)
	sound = GrinderAudio.new()
	add_child(sound)
	get_window().focus_exited.connect(_cancel_all_audio)
	hide()

func _label(value: String, font_size: int, color: Color) -> Label:
	var l := Label.new()
	l.text = value
	l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	l.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	l.add_theme_font_size_override("font_size",font_size)
	l.add_theme_color_override("font_color",color)
	l.mouse_filter = Control.MOUSE_FILTER_IGNORE
	l.clip_text = true
	add_child(l)
	return l

func _place(c: Control, r: Rect2) -> void:
	c.position = r.position.round()
	c.size = r.size.round()

func apply_layout(view: Vector2, tall: bool) -> void:
	size = view
	_cancel_all_audio()
	_place(back_button,Rect2(14,14,132,46))
	_place(title_label,Rect2(150,14,view.x-164,46) if tall else Rect2(view.x/2-110,14,220,46))
	var side: float
	if tall:
		var top := 76.0
		panel_rect = Rect2(16,view.y-152,view.x-32,136)
		var available := panel_rect.position.y-top-12.0
		side = minf(view.x-18.0,available)
		center = Vector2(view.x/2,top+available/2).round()
	else:
		var column := view.x*0.55
		side = minf(column-16,view.y-78)
		center = Vector2(column/2,64+(view.y-64)/2).round()
		panel_rect = Rect2(column+8,view.y/2-48,view.x-column-24,136)
	radius = side/2.0
	art_rect = Rect2(center-Vector2.ONE*radius,Vector2.ONE*side)
	_place(status,Rect2(panel_rect.position+Vector2(8,8),Vector2(panel_rect.size.x-16,30)))
	progress_rect = Rect2(panel_rect.position+Vector2(16,47),Vector2(panel_rect.size.x-32,18))
	_place(instruction,Rect2(panel_rect.position+Vector2(10,72),Vector2(panel_rect.size.x-20,54)))
	queue_redraw()

func open(m) -> void:
	if model != m:
		crank_angle = -PI/4.0
	model = m
	cancel_drag()
	show()
	_refresh()

func close() -> void:
	_cancel_all_audio()
	hide()

func _cancel_all_audio() -> void:
	cancel_drag()
	if is_instance_valid(sound):
		sound.stop_all()

func cancel_drag() -> void:
	gesture.cancel()
	last_motion_usec = 0
	if is_instance_valid(sound):
		sound.stop()

func _refresh() -> void:
	if model == null:
		return
	var finished: bool = model.grind >= 1
	status.text = "Ground coffee ready" if finished else "%d%% ground" % roundi(model.grind*100)
	instruction.text = "Back to coffee table for the dripper." if finished else ("Add beans at the coffee table first." if model.beans == 0 else "Hold and turn the handle")
	queue_redraw()

func _input(event: InputEvent) -> void:
	if not is_visible_in_tree():
		return
	if event is InputEventScreenTouch and event.canceled:
		cancel_drag()
	# Own pointer motion/release once the knob is held, even above other UI.
	if not gesture.active:
		return
	if event is InputEventMouseMotion:
		_rotate(event.position)
		get_viewport().set_input_as_handled()
	elif event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_LEFT and not event.pressed:
		cancel_drag()
		get_viewport().set_input_as_handled()

func _gui_input(event: InputEvent) -> void:
	if model == null:
		return
	if event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_LEFT:
		accept_event()
		if not event.pressed:
			cancel_drag()
			return
		if model.beans > 0 and model.grind < 1.0 and gesture.begin(event.position,center,radius,crank_angle):
			last_motion_usec = Time.get_ticks_usec()
	elif event is InputEventMouseMotion and gesture.active:
		# Also supports direct scene tests; real owned movement is consumed in _input.
		accept_event()
		_rotate(event.position)

func _rotate(pointer: Vector2) -> void:
	var d := gesture.update(pointer,center,radius)
	if absf(d) < 0.0001:
		return
	var now := Time.get_ticks_usec()
	var elapsed := clampf(float(now-last_motion_usec)/1000000.0,0.008,0.25)
	last_motion_usec = now
	if model.turn(absf(d)):
		crank_angle = wrapf(crank_angle+d,-PI,PI)
		sound.motion(d,elapsed)
		_refresh()
		if model.grind >= 1.0:
			cancel_drag()
			sound.complete()

func _draw() -> void:
	GrinderArt.draw_table(self,size)
	if model != null:
		GrinderArt.draw(self,center,radius,model.beans,model.remaining_beans_fraction(),crank_angle)
		# A short dotted direction cue only before the first turn.
		if model.beans > 0 and model.grind == 0 and not dragging:
			for i in range(8):
				var a := crank_angle-0.82+i*0.085
				var p := (center+Vector2.from_angle(a)*radius*0.91).round()
				draw_rect(Rect2(p-Vector2(2,2),Vector2(4,4)),CREAM)
	draw_rect(panel_rect,INK)
	draw_rect(panel_rect.grow(-4),SAGE)
	draw_rect(progress_rect.grow(3),CREAM)
	draw_rect(progress_rect,INK)
	var progress: float = model.grind if model != null else 0.0
	var cell_w := progress_rect.size.x/20.0
	for i in 20:
		var fill := HONEY if i<roundi(progress*20.0) else Color("#b6bba2")
		draw_rect(Rect2(progress_rect.position+Vector2(i*cell_w+2,2),Vector2(cell_w-4,progress_rect.size.y-4)),fill)
