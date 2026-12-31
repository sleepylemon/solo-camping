extends Node
## Motion-controlled, nonmusical grinder Foley. No timers are started by a press.
## Root view supplies accepted angular movement, and calls stop on release/close.

const LOOP_PATH := "res://assets/audio/coffee/grinder_loop.wav"
const COMPLETE_PATH := "res://assets/audio/coffee/grinder_complete.wav"
const IDLE_TIMEOUT := 0.12
const MIN_MOTION := 0.001

var _grind: AudioStreamPlayer
var _completion: AudioStreamPlayer
var _idle := 0.0
var active := false

func _ready() -> void:
	_grind = AudioStreamPlayer.new()
	_grind.name = "GrinderLoop"
	_grind.volume_db = -18.0
	var source = load(LOOP_PATH) as AudioStreamWAV
	if source != null:
		var loop = source.duplicate() as AudioStreamWAV
		loop.loop_mode = AudioStreamWAV.LOOP_FORWARD
		loop.loop_begin = 0
		# Loop bounds are in sample frames, not compressed data bytes.
		loop.loop_end = roundi(loop.get_length() * loop.mix_rate)
		_grind.stream = loop
	add_child(_grind)
	_completion = AudioStreamPlayer.new()
	_completion.name = "GrinderComplete"
	_completion.volume_db = -17.0
	_completion.stream = load(COMPLETE_PATH) as AudioStream
	add_child(_completion)
	set_process(false)

func motion(delta_angle: float, delta_seconds: float) -> void:
	var amount := absf(delta_angle)
	if amount < MIN_MOTION or not is_instance_valid(_grind) or _grind.stream == null:
		return
	var radians_per_second := amount / clampf(delta_seconds, 1.0 / 240.0, 0.25)
	var intensity := clampf(radians_per_second / TAU, 0.0, 1.0)
	# Shift playback speed gently; keep all movement at comfortable ASMR levels.
	var target_pitch := lerpf(0.72, 1.38, intensity)
	var target_volume := lerpf(-24.0, -14.0, intensity)
	if not active:
		_grind.pitch_scale = target_pitch
		_grind.volume_db = target_volume
		_grind.play()
	else:
		_grind.pitch_scale = lerpf(_grind.pitch_scale, target_pitch, 0.35)
		_grind.volume_db = lerpf(_grind.volume_db, target_volume, 0.35)
	if _completion.playing:
		_completion.stop()
	active = true
	_idle = IDLE_TIMEOUT
	set_process(true)

func _process(delta: float) -> void:
	_idle = maxf(_idle - delta, 0.0)
	if _idle <= 0.0:
		_stop_loop()

func _stop_loop() -> void:
	if is_instance_valid(_grind):
		_grind.stop()
	active = false
	_idle = 0.0
	set_process(false)

func stop() -> void:
	_stop_loop()

func stop_all() -> void:
	_stop_loop()
	if is_instance_valid(_completion):
		_completion.stop()

func complete() -> void:
	_stop_loop()
	if is_instance_valid(_completion) and _completion.stream != null:
		_completion.play()

func _exit_tree() -> void:
	stop_all()
