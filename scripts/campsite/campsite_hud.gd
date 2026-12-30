extends CanvasLayer
## UI-only. The scene supplies callbacks and view state.
var status: Label
var inventory: Label
var tent_button: Button
var fire_button: Button
var light_button: Button
var action_button: Button
var split_button: Button
var drop_button: Button
var trunk_panel: PanelContainer
var trunk_items: Dictionary = {}
var trunk_return: Button

func build(actions: Dictionary) -> void:
	var style := StyleBoxFlat.new()
	style.bg_color = Color("#192928ed")
	style.border_color = Color("#63776a")
	style.set_border_width_all(1)
	style.content_margin_left = 8
	style.content_margin_right = 8
	style.content_margin_top = 4
	style.content_margin_bottom = 4
	var top := PanelContainer.new()
	top.position = Vector2(12,10)
	top.add_theme_stylebox_override("panel",style)
	add_child(top)
	inventory = Label.new()
	inventory.add_theme_font_size_override("font_size",12)
	inventory.modulate = Color("#e8dbc0")
	top.add_child(inventory)
	var bottom := PanelContainer.new()
	bottom.position = Vector2(12,268)
	bottom.size = Vector2(616,80)
	bottom.add_theme_stylebox_override("panel",style.duplicate())
	add_child(bottom)
	var col := VBoxContainer.new()
	col.add_theme_constant_override("separation",3)
	bottom.add_child(col)
	status = Label.new()
	status.add_theme_font_size_override("font_size",11)
	col.add_child(status)
	var row := HBoxContainer.new()
	row.add_theme_constant_override("separation",5)
	col.add_child(row)
	tent_button = _button("Tent [E]",row,actions.tent)
	fire_button = _button("Fire [F]",row,actions.fire)
	light_button = _button("Morning [T]",row,actions.light)
	action_button = _button("Action [R]",row,actions.interact)
	split_button = _button("Split [Q]",row,actions.split)
	drop_button = _button("Drop [G]",row,actions.drop)
	var hint := Label.new()
	hint.text = "WASD / tap to walk   •   select SUV, tree or gear   •   R to interact"
	hint.add_theme_font_size_override("font_size",10)
	hint.modulate = Color("#b6c5b3")
	col.add_child(hint)
	trunk_panel = PanelContainer.new()
	trunk_panel.position = Vector2(448,42)
	trunk_panel.size = Vector2(180,0)
	trunk_panel.add_theme_stylebox_override("panel",style.duplicate())
	add_child(trunk_panel)
	var trunk_col := VBoxContainer.new()
	trunk_col.add_theme_constant_override("separation",4)
	trunk_panel.add_child(trunk_col)
	var heading := Label.new()
	heading.text = "SUV — TRUNK"
	heading.add_theme_font_size_override("font_size",12)
	trunk_col.add_child(heading)
	for item: String in ["tent","fire","table","chair"]:
		var item_button := Button.new()
		item_button.focus_mode = Control.FOCUS_NONE
		item_button.custom_minimum_size = Vector2(160,25)
		item_button.add_theme_font_size_override("font_size",11)
		item_button.pressed.connect(actions.take.bind(item))
		trunk_col.add_child(item_button)
		trunk_items[item] = item_button
	trunk_return = Button.new()
	trunk_return.text = "Return held gear"
	trunk_return.custom_minimum_size = Vector2(160,25)
	trunk_return.add_theme_font_size_override("font_size",11)
	trunk_return.focus_mode = Control.FOCUS_NONE
	trunk_return.pressed.connect(actions.return_gear)
	trunk_col.add_child(trunk_return)
	var close := Button.new()
	close.text = "Close trunk"
	close.add_theme_font_size_override("font_size",11)
	close.focus_mode = Control.FOCUS_NONE
	close.pressed.connect(actions.close_trunk)
	trunk_col.add_child(close)
	trunk_panel.hide()

func _button(title: String,row: HBoxContainer,action: Callable) -> Button:
	var button := Button.new()
	button.text = title
	button.focus_mode = Control.FOCUS_NONE
	button.custom_minimum_size = Vector2(92,28)
	button.add_theme_font_size_override("font_size",11)
	row.add_child(button)
	button.pressed.connect(action)
	return button

func update_trunk(opened: bool, available: Array[String], held: String, names: Dictionary, hands_free: bool) -> void:
	trunk_panel.visible = opened
	for item: String in trunk_items:
		var btn: Button = trunk_items[item]
		btn.text = "Take %s" % names[item] if available.has(item) else "%s — out" % names[item]
		btn.disabled = not hands_free or not available.has(item)
	trunk_return.disabled = held == ""
