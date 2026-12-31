extends Control
## Top-down pour-over. CoffeeSystem is the only authority for water/bloom/finish.
const TableArt = preload("res://scripts/coffee/grinder/grinder_art.gd")
const PourArt = preload("res://scripts/coffee/pour/pour_art.gd")
const PourInput = preload("res://scripts/coffee/pour/pour_input.gd")
const PourAudio = preload("res://scripts/coffee/pour/pour_audio.gd")
const INK := Color("#6e554b")
const SAGE := Color("#91a18a")
const CREAM := Color("#fff2dc")
const HONEY := Color("#e8c68e")
var model
var gesture := PourInput.new()
var sound: Node
var back_button: Button
var finish_button: Button
var title_label: Label
var status: Label
var instruction: Label
var center := Vector2.ZERO
var radius := 100.0
var bed_radius: float:
	get: return radius*0.58
var art_rect := Rect2()
var panel_rect := Rect2()
var progress_rect := Rect2()
var pouring := false
var water_level := 0.0
var last_motion_usec := 0
var was_finished := false
var audio_suspended := false
var take_action: Callable

func build(on_back: Callable, on_take: Callable) -> void:
	take_action = on_take
	mouse_filter = Control.MOUSE_FILTER_STOP
	texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	title_label = _label("Pour-over",22,INK)
	status = _label("",20,CREAM)
	instruction = _label("",14,CREAM)
	instruction.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	back_button = _button("← Coffee table",on_back)
	finish_button = _button("Finish pour",_finish_or_take)
	sound = PourAudio.new()
	add_child(sound)
	get_window().focus_exited.connect(_focus_lost)
	get_window().focus_entered.connect(_focus_gained)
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

func _button(value: String, action: Callable) -> Button:
	var b := Button.new()
	b.text=value
	b.focus_mode = Control.FOCUS_NONE
	b.clip_text=true
	b.add_theme_font_size_override("font_size",14)
	for style in ["normal","hover","pressed","focus","disabled"]:
		var box := StyleBoxFlat.new()
		box.bg_color = SAGE.lightened(0.10) if style == "hover" else (Color("#bac0ad") if style == "disabled" else SAGE)
		box.border_color=INK
		box.set_border_width_all(3)
		box.set_corner_radius_all(2)
		b.add_theme_stylebox_override(style,box)
	for color_name in ["font_color","font_hover_color","font_pressed_color","font_focus_color"]:
		b.add_theme_color_override(color_name,CREAM)
	b.add_theme_color_override("font_disabled_color",INK)
	b.pressed.connect(action)
	add_child(b)
	return b

func _place(c: Control, r: Rect2) -> void:
	c.position = r.position.round()
	c.size = r.size.round()

func apply_layout(view: Vector2, tall: bool) -> void:
	size=view
	_cancel_all_audio()
	_place(back_button,Rect2(14,14,132,46))
	_place(title_label,Rect2(150,14,view.x-164,46) if tall else Rect2(view.x/2-110,14,220,46))
	var side: float
	if tall:
		var top := 76.0
		panel_rect = Rect2(16,view.y-192,view.x-32,176)
		var available := panel_rect.position.y-top-12.0
		side = minf(view.x-26.0,available)/1.1
		center = Vector2(view.x/2,top+available/2).round()
	else:
		var column := view.x*0.55
		side = minf(column-20.0,view.y-82.0)/1.1
		center = Vector2(column/2,64+(view.y-64)/2).round()
		panel_rect = Rect2(column+8,view.y/2-64,view.x-column-24,176)
	radius=side/2
	# Include margin for kettle sprite near the rim.
	art_rect=Rect2(center-Vector2.ONE*radius*1.1,Vector2.ONE*radius*2.2)
	_place(status,Rect2(panel_rect.position+Vector2(8,8),Vector2(panel_rect.size.x-16,30)))
	progress_rect=Rect2(panel_rect.position+Vector2(16,44),Vector2(panel_rect.size.x-32,18))
	_place(instruction,Rect2(panel_rect.position+Vector2(8,70),Vector2(panel_rect.size.x-16,44)))
	_place(finish_button,Rect2(panel_rect.position+Vector2(12,119),Vector2(panel_rect.size.x-24,46)))
	queue_redraw()

func open(m) -> void:
	if model != m:
		gesture.reset()
		water_level=0
	model=m
	_cancel_all_audio()
	was_finished=model.finished
	if model.finished:
		water_level=0
	show()
	_refresh()

func close() -> void:
	_cancel_all_audio()
	hide()

func _focus_lost() -> void:
	audio_suspended=true
	_cancel_all_audio()

func _focus_gained() -> void:
	audio_suspended=false

func cancel_drag() -> void:
	gesture.cancel()
	last_motion_usec=0
	pouring=false
	if is_instance_valid(sound):
		sound.set_pouring(false)
	queue_redraw()

func _cancel_all_audio() -> void:
	cancel_drag()
	if is_instance_valid(sound):
		sound.stop_all()

func _can_pour() -> bool:
	return model != null and model.grounds and model.heat >= 1.0 and model.bloom <= 0.0 and model.draining <= 0.0 and not model.finished and model.poured < model.water

func _can_finish() -> bool:
	return model != null and model.poured >= 50.0 and model.bloom <= 0.0 and model.draining <= 0.0 and not model.finished

func _finish_or_take() -> void:
	if model == null:
		return
	if model.finished:
		take_action.call()
	elif _can_finish() and model.finish():
		cancel_drag()
		_refresh()

func _refresh() -> void:
	if model == null:
		return
	status.text="%d / %d ml" % [floori(model.poured+0.001),model.water]
	finish_button.text="Take cup" if model.finished else "Finish pour"
	finish_button.disabled=not model.finished and not _can_finish()
	if model.finished:
		instruction.text="Your coffee is ready."
	elif model.draining>0:
		instruction.text="Let the last drops fall..."
	elif model.bloom>0:
		instruction.text="Bloom · Wait %.1f s" % model.bloom
	elif model.poured>=model.water:
		instruction.text="All water poured. Finish pour."
	elif not model.grounds or model.heat<1:
		instruction.text="Prepare grounds and hot water first."
	else:
		instruction.text="Hold and pour in circles"
	queue_redraw()

func _process(delta: float) -> void:
	if not is_visible_in_tree() or model == null:
		return
	pouring=false
	water_level=maxf(0.0,water_level-delta*0.22)
	if _can_pour() and gesture.held and gesture.inside and not audio_suspended:
		var before: float=model.poured
		var speed: float=gesture.speed if Time.get_ticks_usec()-last_motion_usec<150000 else 0.0
		if model.pour(delta,speed):
			var amount: float=maxf(0.0,model.poured-before)
			pouring=amount>0.0
			gesture.wet(amount,center,bed_radius)
			water_level=minf(1.0,water_level+amount/75.0)
		# At bloom/empty stop immediately. A fresh hold resumes after bloom.
		if not _can_pour():
			cancel_drag()
	elif gesture.held and not _can_pour():
		cancel_drag()
	if model.finished:
		water_level=0
	if not audio_suspended:
		sound.set_pouring(pouring)
		sound.set_draining(model.draining>0.0)
		if model.finished and not was_finished:
			sound.complete()
	was_finished=model.finished
	_refresh()

func _input(event: InputEvent) -> void:
	if not is_visible_in_tree():
		return
	if event is InputEventScreenTouch and event.canceled:
		_cancel_all_audio()
	if not gesture.held:
		return
	if event is InputEventMouseMotion:
		_move_pointer(event.position)
		get_viewport().set_input_as_handled()
	elif event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_LEFT and not event.pressed:
		cancel_drag()
		get_viewport().set_input_as_handled()

func _gui_input(event: InputEvent) -> void:
	if model == null:
		return
	if event is InputEventMouseButton and event.button_index==MOUSE_BUTTON_LEFT:
		accept_event()
		if not event.pressed:
			cancel_drag()
			return
		if _can_pour() and not audio_suspended and gesture.begin(event.position,center,bed_radius):
			last_motion_usec=Time.get_ticks_usec()
	elif event is InputEventMouseMotion and gesture.held:
		accept_event()
		_move_pointer(event.position)

func _move_pointer(p: Vector2) -> void:
	var now := Time.get_ticks_usec()
	var elapsed := clampf(float(now-last_motion_usec)/1000000.0,0.008,0.25)
	last_motion_usec=now
	gesture.move(p,center,bed_radius,elapsed)
	if not gesture.inside:
		pouring=false
		sound.set_pouring(false)
	queue_redraw()

func _draw() -> void:
	TableArt.draw_table(self,size)
	if model != null:
		PourArt.draw(self,center,radius,gesture.target,gesture.wetness,water_level,model.bloom,pouring,model.grounds)
	draw_rect(panel_rect,INK)
	draw_rect(panel_rect.grow(-4),SAGE)
	draw_rect(progress_rect.grow(3),CREAM)
	draw_rect(progress_rect,INK)
	var progress: float=clampf(model.poured/maxf(1.0,model.water),0,1) if model!=null else 0.0
	var cell_w:=progress_rect.size.x/20.0
	for i in 20:
		draw_rect(Rect2(progress_rect.position+Vector2(i*cell_w+2,2),Vector2(cell_w-4,progress_rect.size.y-4)),HONEY if i<roundi(progress*20.0) else Color("#b6bba2"))
