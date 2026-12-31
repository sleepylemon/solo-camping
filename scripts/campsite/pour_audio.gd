extends Node
## Presentation-only pour-over Foley. The view supplies accepted pour/drain state.
## No pointer handling or brew-state mutation happens here.

const POUR_PATH := "res://assets/audio/coffee/pour_stream.wav"
const DRAIN_PATH := "res://assets/audio/coffee/pour_drain.wav"
const COMPLETE_PATH := "res://assets/audio/coffee/pour_complete.wav"

var _stream: AudioStreamPlayer
var _drips: AudioStreamPlayer
var _completion: AudioStreamPlayer
var _pour_requested := false
var _drain_requested := false
var pouring := false
var draining := false

func _ready() -> void:
	_stream = _make_player("PourStream", POUR_PATH, -10.0, true)
	_drips = _make_player("DrainDrips", DRAIN_PATH, -17.0, true)
	_completion = _make_player("PourComplete", COMPLETE_PATH, -14.0, false)
	_sync_loops()

func _make_player(label: String, path: String, volume: float, looping: bool) -> AudioStreamPlayer:
	var player := AudioStreamPlayer.new()
	player.name = label
	player.volume_db = volume
	var resource := load(path) as AudioStreamWAV
	if resource != null:
		if looping:
			# Loop properties belong to this instance, not the asset shared by scenes.
			resource = resource.duplicate() as AudioStreamWAV
			resource.loop_mode = AudioStreamWAV.LOOP_FORWARD
			resource.loop_begin = 0
			resource.loop_end = roundi(resource.get_length() * resource.mix_rate)
		player.stream = resource
	add_child(player)
	return player

func _set_loop(player: AudioStreamPlayer, on: bool, was_on: bool) -> bool:
	if not is_instance_valid(player) or player.stream == null:
		return false
	# The view may send the same state each physics tick. Never restart a loop
	# until its state actually changes (also avoids retries during Web autoplay lock).
	if on and not was_on:
		player.play()
	elif not on and was_on:
		player.stop()
	return on

func _sync_loops() -> void:
	var wants_stream := _pour_requested
	var wants_drips := _drain_requested and not wants_stream
	if wants_stream or wants_drips:
		if is_instance_valid(_completion) and _completion.playing:
			_completion.stop()
	pouring = _set_loop(_stream, wants_stream, pouring)
	draining = _set_loop(_drips, wants_drips, draining)

func set_pouring(on: bool) -> void:
	_pour_requested = on
	_sync_loops()

func set_draining(on: bool) -> void:
	_drain_requested = on
	_sync_loops()

func stop_all() -> void:
	_pour_requested = false
	_drain_requested = false
	_sync_loops()
	if is_instance_valid(_completion):
		_completion.stop()

func complete() -> void:
	_pour_requested = false
	_drain_requested = false
	_sync_loops()
	if is_instance_valid(_completion) and _completion.stream != null and not _completion.playing:
		_completion.play()

func _exit_tree() -> void:
	stop_all()
