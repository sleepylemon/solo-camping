extends Node2D

const WoodScript = preload("res://scripts/wood.gd")

var elapsed_minutes := 18.0 * 60.0
var day := 1
var prompt_text := ""
var interact_pressed := false

@onready var player: CharacterBody2D = $Player
@onready var campfire: Area2D = $Campfire
@onready var stamina_bar: ProgressBar = $CanvasLayer/HUD/StaminaBar
@onready var stamina_label: Label = $CanvasLayer/HUD/StaminaLabel
@onready var wood_label: Label = $CanvasLayer/HUD/WoodLabel
@onready var fire_label: Label = $CanvasLayer/HUD/FireLabel
@onready var time_label: Label = $CanvasLayer/HUD/TimeLabel
@onready var prompt: Label = $CanvasLayer/HUD/Prompt

func _ready() -> void:
	stamina_bar.max_value = 100.0
	_create_terrain()
	_spawn_wood()

func _create_terrain() -> void:
	randomize()
	for x in range(-650, 651, 65):
		for y in range(-450, 451, 65):
			var tree_chance := randf()
			if tree_chance > 0.88:
				var tree := Node2D.new()
				tree.position = Vector2(x + randf_range(-20, 20), y + randf_range(-20, 20))
				if tree.position.distance_to(Vector2.ZERO) < 150:
					continue
				tree.set_script(preload("res://scripts/tree.gd"))
				add_child(tree)

func _spawn_wood() -> void:
	for i in range(14):
		var angle := randf() * TAU
		var distance := randf_range(180.0, 520.0)
		var wood := Area2D.new()
		wood.set_script(WoodScript)
		wood.position = Vector2(cos(angle), sin(angle)) * distance
		wood.add_child(_circle_collision(16.0))
		var wood_visual: Node = wood
		wood_visual.set("angle", randf() * TAU)
		add_child(wood)

func _circle_collision(radius: float) -> CollisionShape2D:
	var collision := CollisionShape2D.new()
	var shape := CircleShape2D.new()
	shape.radius = radius
	collision.shape = shape
	return collision

func _process(delta: float) -> void:
	elapsed_minutes += delta * 1.8
	if elapsed_minutes >= 24.0 * 60.0:
		elapsed_minutes -= 24.0 * 60.0
		day += 1

	_update_ui()
	queue_redraw()

	if Input.is_action_just_pressed("interact"):
		_try_interact()

func _try_interact() -> void:
	if campfire.player_near and player.wood > 0:
		player.wood -= 1
		campfire.add_fuel(25.0)

func _update_ui() -> void:
	stamina_bar.value = player.stamina
	stamina_label.text = "STAMINA %d" % int(player.stamina)
	wood_label.text = "WOOD %d" % player.wood
	fire_label.text = "FIRE %d%%" % int(campfire.fuel)

	var hour := int(elapsed_minutes) / 60
	var minute := int(elapsed_minutes) % 60
	time_label.text = "DAY %d • %02d:%02d" % [day, hour, minute]

	if campfire.player_near:
		prompt.text = "E  FUEL THE FIRE" if player.wood > 0 else "CAMPFIRE — FIND SOME WOOD"
	else:
		prompt.text = ""

func _draw() -> void:
	draw_rect(Rect2(-700, -500, 1400, 1000), Color("#466a3a"))
	var night := _night_amount()
	if night > 0.0:
		draw_rect(Rect2(-900, -700, 1800, 1400), Color(0.03, 0.06, 0.18, night * 0.72))

func _night_amount() -> float:
	var hour := elapsed_minutes / 60.0
	if hour >= 18.0:
		return minf((hour - 18.0) / 3.0, 1.0)
	if hour <= 6.0:
		return 1.0
	if hour <= 8.0:
		return maxf((8.0 - hour) / 2.0, 0.0)
	return 0.0
