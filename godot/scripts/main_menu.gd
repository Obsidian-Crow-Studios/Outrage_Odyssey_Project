extends Control


func _ready() -> void:
	GameAudio.play_bgm("bgm_title")
	if OS.get_environment("OO_AUDIO_PROBE") == "1":
		_audio_probe_to_diner()


func _audio_probe_to_diner() -> void:
	## Headless hook: menu bed, then the diner. Idle unless OO_AUDIO_PROBE=1.
	print("AUDIO_PROBE_BEGIN")
	await get_tree().process_frame
	await get_tree().create_timer(0.35).timeout
	GameAudio.log_probe("menu")
	get_tree().change_scene_to_file("res://scenes/levels/diner.tscn")


func _on_start_pressed() -> void:
	get_tree().change_scene_to_file("res://scenes/levels/diner.tscn")


func _on_quit_pressed() -> void:
	GameAudio.request_quit()
