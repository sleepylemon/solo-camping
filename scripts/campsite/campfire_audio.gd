extends Node
## Campfire ambience only. World state owns fuel, ignition and placement.

const FIRE_PATH := "res://assets/audio/campfire/crackle.wav"
const FULL_RADIUS := 1.5
const SILENT_RADIUS := 10.0
const MAX_GAIN := 0.42
const FADE_RATE := 1.8

var player: AudioStreamPlayer
var gain := 0.0

func _ready() -> void:
	player = AudioStreamPlayer.new()
	player.name = "CampfireCrackle"
	var stream := load(FIRE_PATH) as AudioStreamWAV
	if stream != null:
		stream = stream.duplicate() as AudioStreamWAV
		stream.loop_mode = AudioStreamWAV.LOOP_FORWARD
		stream.loop_begin = 0
		stream.loop_end = roundi(stream.get_length() * stream.mix_rate)
		player.stream = stream
	player.volume_db = -80.0
	add_child(player)

static func target_gain(lit: bool, distance: float) -> float:
	if not lit:
		return 0.0
	var proximity := 1.0 - smoothstep(FULL_RADIUS, SILENT_RADIUS, distance)
	return MAX_GAIN * proximity

func update_fire(lit: bool, distance: float, delta: float) -> void:
	if not is_instance_valid(player) or player.stream == null:
		return
	var target := target_gain(lit, distance)
	gain = move_toward(gain, target, maxf(delta, 0.0) * FADE_RATE)
	player.volume_db = linear_to_db(maxf(gain, 0.0001))
	if gain > 0.0 and not player.playing:
		player.play()
	elif gain <= 0.0 and player.playing:
		player.stop()
