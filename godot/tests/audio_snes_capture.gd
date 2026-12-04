extends Node

## In-engine shots of the diner bed, the Live crossfade, and Outburst.
## Writes docs/captures/audio_snes/. Run via audio_snes_capture_run.gd.
## Not part of the headless suite.

func run() -> int:
	var dir := ProjectSettings.globalize_path("res://").path_join("../docs/captures/audio_snes")
	DirAccess.make_dir_recursive_absolute(dir)
	get_tree().change_scene_to_file("res://scenes/levels/diner.tscn")
	var level: LevelBase = null
	for _i in 300:
		await get_tree().process_frame
		var scene := get_tree().current_scene
		if scene != null and scene.has_method("go_live") and GameAudio.music != null and GameAudio.music.playing and GameAudio.current_cue() == "bgm_venue_01_diner":
			level = scene as LevelBase
			if GameAudio.bed_playback_position() > 0.25:
				break
	if level == null:
		push_error("capture: diner did not start")
		return 1
	var diner := await _shot(level, dir, "01_diner")
	level.go_live("escalate")
	for _i in 180:
		await get_tree().process_frame
		if GameAudio.layer_volume_db(1) > -1.0 and GameAudio.current_cue() == "bgm_venue_01_diner_live":
			break
	var live := await _shot(level, dir, "02_live")
	level.heat = HeatTier.MAX
	for _i in 400:
		await get_tree().process_frame
		if GameAudio.current_cue() == "bgm_outburst":
			break
	var outburst := await _shot(level, dir, "03_outburst")
	var readme := """# Episode 1 SNES bed — in-engine captures

Godot 4.7, diner scene. The label in each shot is the cue state at the grab. Nobody listened to these frames; the names come from `GameAudio`.

| Shot | File | Music cue | Audible layers | SFX playing |
|---|---|---|---|---|
| Diner running | `01_diner.png` | `%s` | %s | %s |
| Live | `02_live.png` | `%s` | %s | %s |
| Outburst | `03_outburst.png` | `%s` | %s | %s |
""" % [
		diner["cue"], diner["layers"], diner["sfx"],
		live["cue"], live["layers"], live["sfx"],
		outburst["cue"], outburst["layers"], outburst["sfx"],
	]
	var f := FileAccess.open(dir.path_join("README.md"), FileAccess.WRITE)
	f.store_string(readme)
	f.close()
	print("CAPTURE_OK ", dir)
	print(readme)
	return 0


func _shot(level: LevelBase, dir: String, stem: String) -> Dictionary:
	var info := {
		"cue": GameAudio.current_cue(),
		"layers": ", ".join(GameAudio.music_layers()),
		"sfx": ", ".join(GameAudio.playing_sfx()),
	}
	if str(info["layers"]) == "":
		info["layers"] = "(none)"
	if str(info["sfx"]) == "":
		info["sfx"] = "(none)"
	var layer := CanvasLayer.new()
	layer.layer = 128
	var panel := ColorRect.new()
	panel.color = Color(0.05, 0.04, 0.08, 0.82)
	panel.position = Vector2(16, 620)
	panel.size = Vector2(760, 84)
	var label := Label.new()
	label.position = Vector2(28, 628)
	label.size = Vector2(740, 72)
	label.add_theme_font_size_override("font_size", 20)
	label.add_theme_color_override("font_color", Color(1, 0.95, 0.85))
	label.text = "MUSIC  %s\nLAYERS  %s\nSFX  %s" % [info["cue"], info["layers"], info["sfx"]]
	level.add_child(layer)
	layer.add_child(panel)
	layer.add_child(label)
	await RenderingServer.frame_post_draw
	await get_tree().process_frame
	await RenderingServer.frame_post_draw
	var image := get_viewport().get_texture().get_image()
	var path := dir.path_join(stem + ".png")
	var err := image.save_png(path)
	print("SHOT ", stem, " err=", err, " ", image.get_width(), "x", image.get_height(), " cue=", info["cue"], " sfx=", info["sfx"])
	layer.queue_free()
	return info
