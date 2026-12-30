extends Control
## UI: one tabletop, four direct hotspots. Model lives outside this view.
const TABLE = preload("res://assets/sprites/coffee/table.png")
var model
var exit_action: Callable
var take_action: Callable
var hint: Label
var info: Label
var fill_button: Button
var heat_button: Button
var finish_button: Button
var take_button: Button
var active := ""
var drag := false
var angle := 0.0
var last_speed := 0.0
var last_hint := ""
var warning_cooldown := 0.0
const PANEL := Rect2(104,24,432,270)
const GRINDER := Rect2(209,75,100,160)
const DRIP := Rect2(310,100,100,135)
const KETTLE := Rect2(409,65,103,174)
const BEANS := Rect2(125,122,82,112)

func build(m, on_exit: Callable, on_take: Callable) -> void:
	model = m
	exit_action = on_exit
	take_action = on_take
	size = Vector2(640,360)
	mouse_filter = Control.MOUSE_FILTER_STOP
	var close := _button("Close",Vector2(540,25),exit_action)
	close.size.x = 78
	hint = Label.new()
	hint.position = Vector2(32,298)
	hint.size = Vector2(576,22)
	hint.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	hint.add_theme_font_size_override("font_size",12)
	add_child(hint)
	info = Label.new()
	info.position = Vector2(24,5)
	info.size = Vector2(592,18)
	info.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	info.add_theme_font_size_override("font_size",11)
	add_child(info)
	fill_button = _button("+100 ml",Vector2(111,325),_fill)
	heat_button = _button("Heat water",Vector2(201,325),_heat)
	finish_button = _button("Finish pour",Vector2(311,325),_finish)
	take_button = _button("Take cup",Vector2(421,325),_take)
	_say("Tap the bean tin, kettle or dripper; circle the grinder.")
	hide()

func _button(title: String, at: Vector2, cb: Callable) -> Button:
	var b := Button.new()
	b.text = title
	b.position = at
	b.size = Vector2(90,28)
	b.add_theme_font_size_override("font_size",11)
	b.focus_mode = Control.FOCUS_NONE
	b.pressed.connect(cb)
	add_child(b)
	return b

func open() -> void:
	active = ""
	drag = false
	show()
	_say("Take your time. Choose any of the four tools.")

func _say(value: String) -> void:
	if hint != null:
		hint.text = "Uncle: " + value

func _fill() -> void:
	_say("A little water." if model.fill() else "Enough water for now.")

func _heat() -> void:
	_say("I'll let the water warm." if model.start_heat() else "Fill the kettle first, or let it warm.")

func _finish() -> void:
	_say("Now we wait." if model.finish() else "A little more water first.")

func _take() -> void:
	if model.finished:
		take_action.call()

func _process(delta: float) -> void:
	if not visible:
		return
	warning_cooldown = maxf(0.0,warning_cooldown-delta)
	if drag and active == "drip":
		if model.pour(delta,last_speed):
			if last_speed > 6.0 and warning_cooldown == 0.0:
				_say("Easy now, slow circles.")
				warning_cooldown = 3.0
		elif model.bloom > 0.0:
			_say("Let the coffee bloom a moment.")
		elif model.poured >= model.water:
			_say("The kettle is empty. Finish the pour.")
	info.text = "Beans %d scoops     Grind %d%%     Water %d ml     Heat %d%%     Poured %d ml" % [model.beans,int(model.grind*100),model.water,int(model.heat*100),int(model.poured)]
	fill_button.disabled = model.heating or model.heat > 0 or model.water >= 400
	heat_button.disabled = model.water == 0 or model.heating or model.heat >= 1
	finish_button.disabled = model.poured < 50 or model.bloom > 0 or model.draining > 0 or model.finished
	take_button.disabled = not model.finished
	if model.finished and last_hint != model.taste():
		last_hint = model.taste()
		_say(last_hint)
	queue_redraw()

func _gui_input(event: InputEvent) -> void:
	if event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_LEFT:
		accept_event()
		if not event.pressed:
			drag = false
			return
		var p: Vector2 = event.position
		if BEANS.has_point(p):
			_say("One scoop." if model.scoop() else "There are enough beans.")
		elif GRINDER.has_point(p):
			active = "grind"
			drag = model.beans > 0 and model.grind < 1
			angle = (p-GRINDER.get_center()).angle()
			_say("Circle the handle slowly." if drag else "Add beans first, or the grind is ready.")
		elif KETTLE.has_point(p):
			active = "lift" if model.heat >= 1 and model.grounds and not model.finished else "kettle"
			drag = active == "lift"
			_say("Drag the kettle to the dripper." if drag else "Use +100 ml and Heat water.")
		elif DRIP.has_point(p):
			if model.finished:
				_take()
			elif not model.grounds:
				if model.prepare_filter():
					_say("Filter in." if not model.rinsed else ("Grounds ready. Circle to pour." if model.grounds else "Filter rinsed. Grind your beans."))
				else:
					_say("Wait for hot water and ground coffee.")
			else:
				active = "drip"
				drag = model.heat >= 1 and model.bloom <= 0 and not model.finished and model.draining <= 0
				angle = (p-DRIP.get_center()).angle()
				last_speed = 0
				_say("Hold and circle to pour." if drag else "Wait a little.")
	elif event is InputEventMouseMotion and drag:
		accept_event()
		if active == "lift":
			if DRIP.has_point(event.position):
				active = "drip"
				angle = (event.position-DRIP.get_center()).angle()
				last_speed = 0
			return
		var center := GRINDER.get_center() if active == "grind" else DRIP.get_center()
		var next: float = (event.position-center).angle()
		var change := absf(wrapf(next-angle,-PI,PI))
		angle = next
		last_speed = change / maxf(get_process_delta_time(),0.016)
		if active == "grind":
			model.turn(minf(change,PI/2))
			if model.grind >= 1.0:
				drag = false
				_say("Ground coffee is ready.")
		elif not DRIP.grow(16).has_point(event.position):
			drag = false

func _draw() -> void:
	draw_rect(Rect2(Vector2.ZERO,size),Color(0.13,0.20,0.15,0.61))
	draw_texture_rect(TABLE,PANEL,false)
	if active == "grind":
		draw_rect(GRINDER,Color("#f6e5bd"),false,1)
	elif active == "drip":
		draw_rect(DRIP,Color("#f6e5bd"),false,1)
	elif active == "kettle" or active == "lift":
		draw_rect(KETTLE,Color("#f6e5bd"),false,1)
	if model != null and model.bloom > 0:
		draw_arc(DRIP.get_center(),18,0,TAU*(model.bloom/4.0),24,Color("#d9c89f"),2)

	if model != null and (model.draining > 0.0 or model.finished):
		var steam := Color("#eee2cb")
		var phase := float(Time.get_ticks_msec()%1200)/1200.0
		for i in 3:
			var y := 134.0 - fposmod(phase*18.0+i*6.0,18.0)
			draw_rect(Rect2(358+sin(phase*TAU+i)*3,y,2,5),Color(steam,0.65))
