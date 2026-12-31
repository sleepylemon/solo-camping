extends SceneTree
const PourAudio = preload("res://scripts/coffee/pour/pour_audio.gd")
var errors: Array[String] = []

func _initialize() -> void:
	call_deferred("_run")

func check(ok: bool, why: String) -> void:
	if not ok:
		errors.append(why)

func _run() -> void:
	var s = PourAudio.new()
	root.add_child(s)
	await process_frame
	check(s._stream.stream != null and s._drips.stream != null and s._completion.stream != null, "All pour Foley assets loaded.")
	check(not s.pouring and not s.draining and not s._stream.playing and not s._drips.playing, "Opening is silent.")
	s.set_pouring(true)
	check(s.pouring and s._stream.playing, "Accepted pour starts stream.")
	s.set_draining(true)
	check(s.pouring and not s.draining and not s._drips.playing, "Pour stream has precedence over requested drips.")
	s.set_pouring(true)
	check(s.pouring and s._stream.playing, "Repeated true maintains stream.")
	s.set_pouring(false)
	check(not s.pouring and not s._stream.playing and s.draining and s._drips.playing, "Release stops pour stream immediately; explicit drain request starts drips.")
	s.set_draining(false)
	check(not s.draining and not s._drips.playing, "Ending drain stops drips.")
	s.set_draining(true)
	s.complete()
	check(not s.draining and not s.pouring and s._completion.playing, "Completion clears loops and plays last drip.")
	s.set_pouring(false)
	s.set_draining(false)
	check(s._completion.playing, "No-op false updates do not cut completion cue.")
	s.stop_all()
	check(not s._stream.playing and not s._drips.playing and not s._completion.playing, "Close/focus loss silences all sounds.")
	var loop = s._stream.stream as AudioStreamWAV
	check(loop != null and loop.loop_mode == AudioStreamWAV.LOOP_FORWARD and loop.loop_end > 0, "Pour stream loops in sample domain.")
	loop = s._drips.stream as AudioStreamWAV
	check(loop != null and loop.loop_mode == AudioStreamWAV.LOOP_FORWARD and loop.loop_end > 0, "Drain stream loops in sample domain.")
	loop = null
	s.queue_free()
	await process_frame
	await create_timer(0.16).timeout
	for error in errors:
		push_error(error)
	print("Pour audio test: ", "PASS" if errors.is_empty() else "FAIL")
	quit(0 if errors.is_empty() else 1)
