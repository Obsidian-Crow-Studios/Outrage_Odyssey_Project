extends SceneTree

## Display runner for audio_snes_capture.gd. Autoload names are not in scope
## on a SceneTree script, so the shot logic lives on a Node.

func _initialize() -> void:
	call_deferred("_run")


func _run() -> void:
	var cap: Node = load("res://tests/audio_snes_capture.gd").new()
	root.add_child(cap)
	var code: int = await cap.run()
	quit(code)
