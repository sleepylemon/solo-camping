extends SceneTree
const Responsive = preload("res://scripts/ui/responsive_layout.gd")
const Coffee = preload("res://scripts/coffee/coffee_system.gd")
var errors: Array[String] = []

func _initialize() -> void:
	call_deferred("_run")

func check(ok: bool, why: String) -> void:
	if not ok:
		errors.append(why)

func inside(r: Rect2, view: Vector2) -> bool:
	return Rect2(Vector2.ZERO,view).grow(1.0).encloses(r)

func click(view: Control,p: Vector2) -> void:
	var event := InputEventMouseButton.new()
	event.position = p
	event.button_index = MOUSE_BUTTON_LEFT
	event.pressed = true
	view._gui_input(event)
	event.pressed = false
	view._gui_input(event)

func click_root(p: Vector2) -> void:
	var event := InputEventMouseButton.new()
	event.position = p
	event.global_position = p
	event.button_index = MOUSE_BUTTON_LEFT
	event.pressed = true
	root.push_input(event,true)
	event.pressed = false
	root.push_input(event,true)

func _run() -> void:
	var s = load("res://scenes/campsite/first_campsite.tscn").instantiate()
	root.add_child(s)
	await process_frame
	var sizes := [Vector2i(320,568),Vector2i(390,844),Vector2i(430,932),Vector2i(768,1024),Vector2i(568,320),Vector2i(844,390),Vector2i(1024,768),Vector2i(1280,720)]
	for target: Vector2i in sizes:
		root.size = target
		await process_frame
		await process_frame
		await process_frame
		var view: Vector2 = root.get_visible_rect().size
		var tall := target.y > target.x
		var tag := str(target)
		print("Responsive ",target," -> ",view," zoom ",s.camera.zoom)
		check(s.portrait_mode == tall and s.hud.tall == tall, "Orientation "+tag)
		check(absf(view.aspect()-Vector2(target).aspect()) < 0.015,"No letterboxing "+tag)
		check(s.camera.zoom.is_equal_approx(Vector2.ONE*(2.7 if tall else 1.0)),"Uniform camera scale "+tag)
		check(s.hud.trunk_panel.size.is_equal_approx(view) and s.coffee_view.size.is_equal_approx(view),"Modal coverage "+tag)
		check(inside(s.hud.top.get_rect(),view) and inside(s.hud.bottom.get_rect(),view),"HUD fits "+tag)
		check(inside(s.hud.light_button.get_global_rect(),view),"Day/night control inside "+tag)
		# Exercise all context counts immediately without waiting for scene state.
		s.hud.set_context([])
		var compact: float = s.hud.bottom.size.y
		check(not s.hud.context_buttons[0].visible and not s.hud.context_buttons[1].visible,"No idle action buttons "+tag)
		s.hud.set_context([{"id":"chop","label":"Chop"}])
		check(s.hud.context_buttons[0].visible and not s.hud.context_buttons[1].visible,"One eligible button "+tag)
		s.hud.set_context([{"id":"pick","label":"Pick up"},{"id":"split","label":"Split"}])
		check(s.hud.bottom.size.y>compact and inside(s.hud.bottom.get_rect(),view),"Compact HUD grows only with actions "+tag)
		for b: Button in s.hud.context_buttons:
			check(b.visible and inside(b.get_global_rect(),view) and b.size.y>=44,"Context touch target inside "+tag+" "+b.text)
			check(not b.get_rect().intersects(s.hud.status.get_rect()),"Context avoids status "+tag)
		check(not s.hud.context_buttons[0].get_rect().intersects(s.hud.context_buttons[1].get_rect()),"Context buttons do not overlap "+tag)
		check(not s.hud.tent_button.visible and not s.hud.fire_button.visible and not s.hud.action_button.visible and not s.hud.split_button.visible and not s.hud.drop_button.visible,"Legacy controls hidden "+tag)
		s.hud.set_context([])
		var trunk: Control = s.hud.trunk_panel
		check(inside(trunk.art_rect,view),"Trunk art inside "+tag)
		check(inside(trunk.close_button.get_rect(),view) and inside(trunk.return_button.get_rect(),view),"Trunk controls inside "+tag)
		for item in trunk.zones:
			check(trunk.art_rect.encloses(trunk.zones[item]),"Trunk hotspot inside art "+tag+" "+item)
			var b: Button = trunk.item_buttons[item]
			check(b.visible == tall,"List visibility "+tag)
			if tall:
				check(b.size.y >= 40 and inside(b.get_rect(),view),"Touch target "+tag+" "+item)
		var coffee: Control = s.coffee_view
		check(inside(coffee.art_rect,view),"Coffee art inside "+tag)
		for z: Rect2 in [coffee.beans_rect,coffee.grinder_rect,coffee.drip_rect,coffee.kettle_rect]:
			check(coffee.art_rect.encloses(z),"Coffee hotspot inside art "+tag)
		for b: Button in [coffee.close_button,coffee.fill_button,coffee.heat_button,coffee.finish_button,coffee.take_button]:
			check(inside(b.get_rect(),view),"Coffee controls inside "+tag+" "+b.text)
			if tall:
				check(b.size.y>=44,"Coffee touch target "+tag)
		if tall:
			check(coffee.stat_rect.end.y<=coffee.hint.position.y,"Coffee stats do not overlap hint "+tag)
		# The resized hotspot must actually call the same model logic.
		var old = s.coffee
		var model = Coffee.new()
		coffee.model = model
		click(coffee,coffee.beans_rect.get_center())
		check(model.beans == 1,"Bean tap maps correctly "+tag)
		click(coffee,coffee.grinder_rect.get_center())
		var grinder: Control = coffee.grinder_view
		check(grinder.visible and inside(grinder.art_rect,view) and inside(grinder.back_button.get_rect(),view),"Grinder close-up fits "+tag)
		check(inside(grinder.panel_rect,view) and not grinder.panel_rect.intersects(grinder.art_rect) and not grinder.title_label.get_rect().intersects(grinder.back_button.get_rect()),"Grinder controls fit without overlap "+tag)
		var center: Vector2 = grinder.center
		var r: float = grinder.radius*0.8
		var event := InputEventMouseButton.new()
		event.button_index=MOUSE_BUTTON_LEFT
		event.pressed=true
		var initial: float = grinder.crank_angle
		event.position=center+Vector2.from_angle(initial)*r
		grinder._gui_input(event)
		for i in range(1,12):
			var m := InputEventMouseMotion.new()
			m.position=center+Vector2.from_angle(initial+i*PI/6.0)*r
			grinder._gui_input(m)
		check(model.grind>0.0,"Circular grinder gesture works "+tag)
		coffee.apply_layout(view,tall)
		check(grinder.visible and not grinder.dragging and model.beans==1 and model.grind>0.0,"Resize cancels stale grinder drag without losing progress "+tag)
		coffee.close_grinder()
		# The pour-over view has its own touch bounds; no overlapping header/panel.
		model.grounds=true
		model.heat=1.0
		model.water=200
		coffee.open_pour()
		var pour: Control=coffee.pour_view
		check(pour.visible and inside(pour.art_rect,view) and inside(pour.panel_rect,view),"Pour close-up fits "+tag)
		check(not pour.art_rect.intersects(pour.panel_rect) and not pour.title_label.get_rect().intersects(pour.back_button.get_rect()),"Pour controls do not overlap "+tag)
		check(inside(pour.finish_button.get_rect(),view) and pour.finish_button.size.y>=44,"Pour finish touch target "+tag)
		coffee.close_pour()
		coffee.model = old
		# The transformed camera coordinates still round trip to a world tile.
		s.camera.force_update_scroll()
		var tile: Vector2i = s.START
		var screen: Vector2 = s.get_global_transform_with_canvas()*s.iso(Vector2(tile))
		check(s.unproject(s.get_global_transform_with_canvas().affine_inverse()*screen)==tile,"Touch world projection "+tag)
	# Actual trunk selection uses the mapped position, not the old fixed rectangle.
	root.size=Vector2i(390,844)
	await process_frame
	await process_frame
	s._select(s.CAR_REAR)
	for i in 100:
		s._process(0.15)
	s._context_shortcut(0)
	s._process(0.01)
	var trunk: Control=s.hud.trunk_panel
	check(trunk.visible,"Open portrait trunk.")
	click_root(trunk.zones["coffee"].get_center())
	await process_frame
	check(s.gear.held=="coffee" and not s.trunk_open,"Portrait trunk hotspot takes gear.")
	# Rotate an open coffee modal; it must keep the same model, and an actual
	# viewport-dispatched tap works on the remapped bean tin.
	s.coffee_view.open()
	s.coffee.scoop()
	root.size=Vector2i(844,390)
	await process_frame
	await process_frame
	check(s.coffee_view.visible and s.coffee.beans==1,"Rotation preserves visible coffee state.")
	click_root(s.coffee_view.beans_rect.get_center())
	await process_frame
	check(s.coffee.beans==2,"Viewport-dispatched coffee tap after rotation.")
	for error in errors:
		push_error(error)
	print("Responsive test: ","PASS" if errors.is_empty() else "FAIL")
	s.queue_free()
	await process_frame
	await create_timer(0.16).timeout
	quit(0 if errors.is_empty() else 1)
