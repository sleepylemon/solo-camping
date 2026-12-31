extends SceneTree
const GrinderAudio = preload("res://scripts/coffee/grinder/grinder_audio.gd")
var errors: Array[String] = []

func _initialize() -> void:
	call_deferred("_run")

func check(ok: bool, why: String) -> void:
	if not ok:
		errors.append(why)

func _run() -> void:
	var s = GrinderAudio.new()
	root.add_child(s)
	await process_frame
	check(s._grind.stream != null and s._completion.stream != null, "Both audio assets loaded.")
	check(not s.active and not s._grind.playing, "Opening is silent.")
	s.motion(0.0, 0.016)
	check(not s.active, "Zero motion is silent.")
	s.motion(0.015, 0.10)
	check(s.active and s._grind.playing, "Accepted angular movement starts loop.")
	var slow_pitch: float = s._grind.pitch_scale
	var slow_volume: float = s._grind.volume_db
	for i in range(8):
		s.motion(-0.35, 0.02)
	check(s._grind.pitch_scale > slow_pitch and s._grind.volume_db > slow_volume,
		"Faster rotation in either direction increases sound pace and intensity.")
	s._process(GrinderAudio.IDLE_TIMEOUT+0.01)
	check(not s.active and not s._grind.playing, "Idle timeout stops sound when held motionless.")
	s.motion(0.08, 0.1)
	s.stop()
	check(not s.active and not s._grind.playing, "Release stops loop immediately.")
	s.motion(0.08, 0.1)
	s.complete()
	check(not s.active and not s._grind.playing and s._completion.playing, "Completion changes loop to final cue.")
	s.stop()
	check(s._completion.playing, "Release does not interrupt completion cue.")
	s.stop_all()
	check(not s._completion.playing, "Modal close stops every sound.")
	var loop = s._grind.stream as AudioStreamWAV
	check(loop != null and loop.loop_mode == AudioStreamWAV.LOOP_FORWARD and loop.loop_end > 0,
		"PCM sound loops over its sample domain.")
	# Drain audio-server callbacks before headless SceneTree shutdown.
	loop = null
	s.queue_free()
	await process_frame
	await create_timer(0.16).timeout
	for error in errors:
		push_error(error)
	print("Grinder audio test: ", "PASS" if errors.is_empty() else "FAIL")
	quit(0 if errors.is_empty() else 1)
