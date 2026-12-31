extends Control
## UI: one tabletop, four direct hotspots. Model lives outside this view.
const Responsive = preload("res://scripts/campsite/responsive_layout.gd")
const GrinderView = preload("res://scripts/campsite/grinder_view.gd")
var grinder_view: Control
var grinder_button: Button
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
var close_button: Button
var heading: Label
var tall := false
var art_rect := Rect2()
var stat_rect := Rect2()
var grinder_rect := Rect2()
var drip_rect := Rect2()
var kettle_rect := Rect2()
var beans_rect := Rect2()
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
	mouse_filter = Control.MOUSE_FILTER_STOP
	close_button = _button("Close",exit_action)
	heading = _label("Pour-over coffee",22)
	hint = _label("",14)
	hint.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	hint.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	info = _label("",12)
	info.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	fill_button = _button("+100 ml",_fill)
	heat_button = _button("Heat water",_heat)
	finish_button = _button("Finish pour",_finish)
	take_button = _button("Take cup",_take)
	# A real GUI button owns tap/release over the grinder, rather than
	# using its old tabletop rotation action. The full-screen view owns motion.
	grinder_button = Button.new()
	grinder_button.flat = true
	grinder_button.focus_mode = Control.FOCUS_NONE
	grinder_button.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
	grinder_button.tooltip_text = "Open hand grinder"
	var overlay := StyleBoxFlat.new()
	overlay.bg_color = Color(1,1,1,0.0)
	overlay.border_color = Color("#f6e5bd")
	overlay.set_border_width_all(1)
	grinder_button.add_theme_stylebox_override("hover",overlay)
	grinder_button.add_theme_stylebox_override("pressed",overlay)
	grinder_button.pressed.connect(open_grinder)
	add_child(grinder_button)
	grinder_view = GrinderView.new()
	add_child(grinder_view)
	grinder_view.build(close_grinder)
	apply_layout(Vector2(640,360),false)
	_say("Tap the bean tin, kettle or dripper; tap the grinder to grind.")
	hide()

func _button(title: String, cb: Callable) -> Button:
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
	drag = false # do not pour or grind using a stale coordinate after rotation
	active = ""
	last_speed = 0.0
	heading.visible = tall and not grinder_view.visible
	if tall:
		art_rect = Responsive.portrait_art(view)
		_rect(heading,Vector2(18,22),Vector2(view.x-112,32))
		_rect(close_button,Vector2(view.x-87,18),Vector2(69,48))
		var start := art_rect.end.y+34.0
		var stat_h := clampf((view.y-250-start-8.0)/2.0,54.0,94.0)
		stat_rect = Rect2(18,start,view.x-36,stat_h*2+8)
		_rect(hint,Vector2(18,view.y-246),Vector2(view.x-36,50))
		var bw := (view.x-44)/2.0
		_rect(fill_button,Vector2(18,view.y-188),Vector2(bw,56))
		_rect(heat_button,Vector2(26+bw,view.y-188),Vector2(bw,56))
		_rect(finish_button,Vector2(18,view.y-126),Vector2(bw,56))
		_rect(take_button,Vector2(26+bw,view.y-126),Vector2(bw,56))
		_rect(info,Vector2(18,view.y-57),Vector2(view.x-36,30))
	else:
		var origin := Responsive.landscape_origin(view)
		art_rect = Rect2(origin+Vector2(120,22),Vector2(400,250))
		_rect(close_button,origin+Vector2(540,25),Vector2(78,44))
		_rect(hint,origin+Vector2(32,275),Vector2(576,32))
		_rect(info,origin+Vector2(24,5),Vector2(592,18))
		_rect(fill_button,origin+Vector2(111,310),Vector2(90,46))
		_rect(heat_button,origin+Vector2(201,310),Vector2(105,46))
		_rect(finish_button,origin+Vector2(311,310),Vector2(105,46))
		_rect(take_button,origin+Vector2(421,310),Vector2(90,46))
	grinder_rect = Responsive.map_rect(GRINDER,PANEL,art_rect)
	_rect(grinder_button,grinder_rect.position,grinder_rect.size)
	drip_rect = Responsive.map_rect(DRIP,PANEL,art_rect)
	kettle_rect = Responsive.map_rect(KETTLE,PANEL,art_rect)
	beans_rect = Responsive.map_rect(BEANS,PANEL,art_rect)
	grinder_view.apply_layout(view,portrait)
	queue_redraw()

func open() -> void:
	grinder_view.close()
	_show_table_controls(true)
	active = ""
	drag = false
	show()
	_say("Take your time. Choose any of the four tools.")

func close() -> void:
	drag = false
	grinder_view.close()
	hide()

func _show_table_controls(shown: bool) -> void:
	for control in [close_button,hint,info,fill_button,heat_button,finish_button,take_button,grinder_button]:
		control.visible = shown
	heading.visible = shown and tall

func open_grinder() -> void:
	active = ""
	drag = false
	_show_table_controls(false)
	grinder_view.open(model)
	queue_redraw()

func close_grinder() -> void:
	grinder_view.close()
	_show_table_controls(true)
	queue_redraw()
	active = ""
	_say("Ground coffee is ready." if model.grind >= 1.0 else "Take your time. You can return to grinding.")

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
	info.text = "Poured %d ml" % int(model.poured) if tall else "Beans %d scoops     Grind %d%%     Water %d ml     Heat %d%%     Poured %d ml" % [model.beans,int(model.grind*100),model.water,int(model.heat*100),int(model.poured)]
	heat_button.text = "Heating..." if model.heating else "Heat water"
	fill_button.disabled = model.heating or model.heat > 0 or model.water >= 400
	heat_button.disabled = model.water == 0 or model.heating or model.heat >= 1
	finish_button.disabled = model.poured < 50 or model.bloom > 0 or model.draining > 0 or model.finished
	take_button.disabled = not model.finished
	if model.finished and last_hint != model.taste():
		last_hint = model.taste()
		_say(last_hint)
	queue_redraw()

func _gui_input(event: InputEvent) -> void:
	if grinder_view.visible:
		accept_event()
		return
	if event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_LEFT:
		accept_event()
		if not event.pressed:
			drag = false
			return
		var p: Vector2 = event.position
		if beans_rect.has_point(p):
			_say("One scoop." if model.scoop() else "There are enough beans.")
		elif grinder_rect.has_point(p):
			open_grinder()
		elif kettle_rect.has_point(p):
			active = "lift" if model.heat >= 1 and model.grounds and not model.finished else "kettle"
			drag = active == "lift"
			_say("Drag the kettle to the dripper." if drag else "Use +100 ml and Heat water.")
		elif drip_rect.has_point(p):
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
				angle = (p-drip_rect.get_center()).angle()
				last_speed = 0
				_say("Hold and circle to pour." if drag else "Wait a little.")
	elif event is InputEventMouseMotion and drag:
		accept_event()
		if active == "lift":
			if drip_rect.has_point(event.position):
				active = "drip"
				angle = (event.position-drip_rect.get_center()).angle()
				last_speed = 0
			return
		var center := drip_rect.get_center()
		var next: float = (event.position-center).angle()
		var change := absf(wrapf(next-angle,-PI,PI))
		angle = next
		last_speed = change / maxf(get_process_delta_time(),0.016)
		if not drip_rect.grow(16).has_point(event.position):
			drag = false

func _draw() -> void:
	if is_instance_valid(grinder_view) and grinder_view.visible:
		return
	draw_rect(Rect2(Vector2.ZERO,size),Color(0.13,0.20,0.15,0.61))
	draw_texture_rect(TABLE,art_rect,false)
	if active == "drip":
		draw_rect(drip_rect,Color("#f6e5bd"),false,1)
	elif active == "kettle" or active == "lift":
		draw_rect(kettle_rect,Color("#f6e5bd"),false,1)
	if model != null and model.bloom > 0:
		draw_arc(drip_rect.get_center(),18,0,TAU*(model.bloom/4.0),24,Color("#d9c89f"),2)

	if model != null and (model.draining > 0.0 or model.finished):
		var steam := Color("#eee2cb")
		var phase := float(Time.get_ticks_msec()%1200)/1200.0
		for i in 3:
			var y := drip_rect.position.y+drip_rect.size.y*0.25 - fposmod(phase*18.0+i*6.0,18.0)
			draw_rect(Rect2(drip_rect.get_center().x+sin(phase*TAU+i)*3,y,2,5),Color(steam,0.65))
	if tall and model != null:
		_draw_stats()

func _draw_stats() -> void:
	var f := ThemeDB.fallback_font
	var ww := (stat_rect.size.x-8.0)/2.0
	var hh := (stat_rect.size.y-8.0)/2.0
	var card_titles := ["Beans","Grind","Water","Heat"]
	var values := ["%d scoops" % model.beans,"%d%%" % int(model.grind*100),"%d ml" % model.water,"%d%%" % int(model.heat*100)]
	for i in 4:
		var p := stat_rect.position+Vector2((i%2)*(ww+8),floori(i/2.0)*(hh+8))
		var r := Rect2(p,Vector2(ww,hh))
		draw_style_box(Responsive.panel(),r)
		draw_string(f,p+Vector2(12,18),card_titles[i],HORIZONTAL_ALIGNMENT_LEFT,-1,13,Responsive.MUTED)
		draw_string(f,p+Vector2(12,39),values[i],HORIZONTAL_ALIGNMENT_LEFT,-1,18,Responsive.TEXT)
		if i == 1 or i == 3:
			var value: float = model.grind if i == 1 else model.heat
			var progress := Rect2(p+Vector2(12,hh-10),Vector2(ww-24,4))
			draw_rect(progress,Color("#48584b"))
			draw_rect(Rect2(progress.position,Vector2(progress.size.x*value,4)),Responsive.GOLD)
	for i in 4:
		var r: Rect2 = [beans_rect,grinder_rect,drip_rect,kettle_rect][i]
		var label_name: String = ["Beans","Grind","Drip","Kettle"][i]
		var label_w := f.get_string_size(label_name,HORIZONTAL_ALIGNMENT_LEFT,-1,12).x
		draw_string(f,Vector2(r.get_center().x-label_w/2,art_rect.end.y+18),label_name,HORIZONTAL_ALIGNMENT_LEFT,-1,12,Responsive.MUTED)
