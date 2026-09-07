extends Control


func _ready() -> void:
	GameAudio.play_bgm("bgm_title")


func _on_start_pressed() -> void:
	get_tree().change_scene_to_file("res://scenes/levels/diner.tscn")


func _on_quit_pressed() -> void:
	get_tree().quit()
