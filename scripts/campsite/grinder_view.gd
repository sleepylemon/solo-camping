extends Control
## Dedicated grinder close-up. Mouse emulation also handles touch input.
const Responsive = preload("res://scripts/campsite/responsive_layout.gd")
const GrinderArt = preload("res://scripts/campsite/grinder_art.gd")
var model
var back_action: Callable
var back_button: Button
var title_label: Label
var status: Label
var instruction: Label
var progress_rect := Rect2()
var art_rect := Rect2()
var center := Vector2.ZERO
var radius := 100.0
var dragging := false
var anchored := false
var previous_angle := 0.0
var crank_angle := -PI/2.0

func build(on_back: Callable) -> void:
	back_action = on_back
	mouse_filter = Control.MOUSE_FILTER_STOP
	title_label = _label("Hand grinder",24)
	status = _label("",17)
	instruction = _label("",14)
	instruction.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	back_button = Button.new()
	back_button.text = "Back to coffee"
	Responsive.style_button(back_button,true)
	back_button.add_theme_font_size_override("font_size",16)
	back_button.pressed.connect(back_action)
	add_child(back_button)
	get_window().focus_exited.connect(cancel_drag)
	hide()

func _label(value: String, font_size: int) -> Label:
	var l := Label.new()
	l.text = value
	l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	l.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	l.add_theme_font_size_override("font_size",font_size)
	l.add_theme_color_override("font_color",Responsive.TEXT)
	l.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(l)
	return l

func _place(c: Control, r: Rect2) -> void:
	c.position = r.position.round()
	c.size = r.size.round()

func apply_layout(view: Vector2, tall: bool) -> void:
	size = view
	cancel_drag()
	var side: float
	var panel: Rect2
	if tall:
		side = minf(320.0,minf(view.x-44.0,view.y-248.0))
		center = Vector2(view.x*0.5,view.y*0.43).round()
		panel = Rect2(28,center.y+side*0.5+16,view.x-56,176)
		_place(title_label,Rect2(18,center.y-side*0.5-64,view.x-36,42))
	else:
		side = minf(270.0,view.y-60.0)
		center = Vector2(view.x*0.5-136,view.y*0.5).round()
		panel = Rect2(view.x*0.5+22,view.y*0.5-67,view.x*0.5-48,176)
		_place(title_label,Rect2(panel.position.x,panel.position.y-54,panel.size.x,42))
	radius = side*0.5
	art_rect = Rect2(center-Vector2.ONE*radius,Vector2.ONE*side)
	_place(status,Rect2(panel.position,Vector2(panel.size.x,30)))
	progress_rect = Rect2(panel.position+Vector2(6,38),Vector2(panel.size.x-12,12))
	_place(instruction,Rect2(panel.position+Vector2(0,58),Vector2(panel.size.x,56)))
	_place(back_button,Rect2(panel.position+Vector2(0,122),Vector2(panel.size.x,48)))
	queue_redraw()

func open(m) -> void:
	if model != m:
		crank_angle = -PI/2.0
	model = m
	cancel_drag()
	show()
	_refresh()

func close() -> void:
	cancel_drag()
	hide()

func cancel_drag() -> void:
	dragging = false
	anchored = false

func _refresh() -> void:
	if model == null:
		return
	var finished: bool = model.grind >= 1
	status.text = "Ground coffee ready" if finished else "%d%% ground  •  %d scoops loaded" % [roundi(model.grind*100),model.beans]
	instruction.text = "Return to the dripper to use your grounds." if finished else ("Add beans at the coffee table first." if model.beans == 0 else "Hold the handle and move your finger in a circle.")
	back_button.text = "Done — back to coffee" if finished else "Back to coffee"
	queue_redraw()

func _in_ring(p: Vector2) -> bool:
	var distance := p.distance_to(center)
	return distance >= radius*0.24 and distance <= radius*1.18

func _input(event: InputEvent) -> void:
	if is_visible_in_tree() and event is InputEventScreenTouch and event.canceled:
		cancel_drag()

func _gui_input(event: InputEvent) -> void:
	if model == null:
		return
	if event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_LEFT:
		accept_event()
		if not event.pressed:
			cancel_drag()
			return
		dragging = model.beans > 0 and model.grind < 1.0 and _in_ring(event.position)
		anchored = dragging
		previous_angle = (event.position-center).angle()
	elif event is InputEventMouseMotion and dragging:
		accept_event()
		if not _in_ring(event.position):
			anchored = false
			return
		var next: float = (event.position-center).angle()
		var delta := wrapf(next-previous_angle,-PI,PI)
		previous_angle = next
		# Ignore center crossings and teleport-like jumps. Re-anchor without credit.
		if not anchored or absf(delta)>PI/2.0:
			anchored = true
			return
		if absf(delta)>0.0001 and model.turn(absf(delta)):
			crank_angle = wrapf(crank_angle+delta,-PI,PI)
			_refresh()
			if model.grind >= 1.0:
				cancel_drag()

func _draw() -> void:
	draw_rect(Rect2(Vector2.ZERO,size),Color("#1e3028"))
	# Subtle tabletop inset and contrasting warm wooden grinder.
	draw_style_box(Responsive.panel(Color("#293c31"),Color("#526b50"),14),art_rect.grow(10))
	if model != null:
		GrinderArt.draw(self,center,radius,model.beans,model.remaining_beans_fraction(),crank_angle)
		draw_rect(progress_rect,Color("#42564a"))
		draw_rect(Rect2(progress_rect.position,Vector2(progress_rect.size.x*model.grind,progress_rect.size.y)),Responsive.GOLD)
