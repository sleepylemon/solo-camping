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
const Trunk = preload("res://scripts/campsite/trunk_view.gd")
var trunk_panel: Control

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
	trunk_panel = Trunk.new()
	add_child(trunk_panel)
	trunk_panel.build(actions)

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
	trunk_panel.refresh(opened,available,held,names,hands_free)
