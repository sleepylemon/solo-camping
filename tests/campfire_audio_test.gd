extends SceneTree
const FireAudio = preload("res://scripts/campfire/campfire_audio.gd")
var errors: Array[String] = []

func _initialize() -> void:
	call_deferred("_run")

func check(ok: bool, why: String) -> void:
	if not ok:
		errors.append(why)

func _run() -> void:
	var scene = load("res://scenes/campsite/first_campsite.tscn").instantiate()
	root.add_child(scene)
	await process_frame
	var s = scene.campfire_audio
	var wav = s.player.stream as AudioStreamWAV
	check(wav != null and wav.loop_mode == AudioStreamWAV.LOOP_FORWARD and wav.loop_end > 0, "Fire sound asset loops.")
	check(not s.player.playing, "New campsite is quiet without fire.")
	check(FireAudio.target_gain(true,1) > FireAudio.target_gain(true,5), "Distance attenuates fire.")
	check(FireAudio.target_gain(true,10) == 0 and FireAudio.target_gain(false,1) == 0, "Far or extinguished fire is silent.")
	s.update_fire(true,1.0,0.05)
	check(s.player.playing and s.gain > 0 and s.gain < FireAudio.MAX_GAIN, "Ignition fades in.")
	s.update_fire(true,1.0,1.0)
	check(is_equal_approx(s.gain,FireAudio.MAX_GAIN), "Nearby level is stable.")
	s.update_fire(true,5.0,1.0)
	check(s.gain > 0 and s.gain < FireAudio.MAX_GAIN, "Walking away fades down.")
	s.update_fire(true,15.0,1.0)
	check(not s.player.playing, "Out of earshot stops loop.")
	s.update_fire(true,1.0,1.0)
	s.update_fire(false,1.0,0.05)
	check(s.player.playing and s.gain < FireAudio.MAX_GAIN, "Douse begins fade.")
	s.update_fire(false,1.0,1.0)
	check(not s.player.playing and s.gain == 0, "Douse ends loop.")
	scene.queue_free()
	wav = null
	await process_frame
	# Allow both stopped loop playbacks to drain on the headless audio thread.
	await create_timer(0.4).timeout
	for e in errors:
		push_error(e)
	print("Campfire audio test: ", "PASS" if errors.is_empty() else "FAIL")
	quit(0 if errors.is_empty() else 1)
