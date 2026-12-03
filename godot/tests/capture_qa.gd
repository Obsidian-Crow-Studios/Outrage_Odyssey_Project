extends SceneTree

## In-engine stills for the Ep1 QA note. Not part of the headless suite.
##   xvfb-run -a godot --path godot --rendering-driver opengl3 --audio-driver Dummy -s res://tests/capture_qa.gd

func _initialize() -> void:
	var project := ProjectSettings.globalize_path("res://").rstrip("/")
	var out := project.get_base_dir().path_join("docs/captures/qa_ep1")
	DirAccess.make_dir_recursive_absolute(out)
	change_scene_to_file("res://scenes/main_menu.tscn")
	for _i in 6:
		await process_frame
	await RenderingServer.frame_post_draw
	_shot(out, "01_main_menu.png")

	var menu = current_scene
	if menu and menu.has_method("_on_start_pressed"):
		menu._on_start_pressed()
	var level = null
	for _i in 40:
		await process_frame
		var scene = current_scene
		if scene and scene.get("player") != null and scene.get("heat_label") != null:
			level = scene
			break
	for _i in 8:
		await process_frame
	await RenderingServer.frame_post_draw
	_shot(out, "02_diner_start.png")

	var npc = null
	for n in level.get_tree().get_nodes_in_group("npc"):
		if str(n.get("waiter_role")) == "bartender":
			npc = n
			break
	if npc == null:
		print("CAPTURE_FAIL no bartender")
		quit(1)
		return
	level._show_dialogue(npc)
	var live: Array[Button] = []
	for child in level.dialogue_buttons.get_children():
		if child is Button and not (child as Button).is_queued_for_deletion():
			live.append(child)
	if live.size() < 2:
		print("CAPTURE_FAIL choices ", live.size())
		quit(1)
		return
	live[1].pressed.emit()
	for _i in 10:
		await process_frame
	await RenderingServer.frame_post_draw
	_shot(out, "03_hud_after_escalate.png")
	print("CAPTURE_OK heat ", level.heat, " live ", level.is_live)
	quit(0)


func _shot(out: String, file_name: String) -> void:
	var img := root.get_texture().get_image()
	if img == null:
		print("CAPTURE_FAIL no image ", file_name)
		return
	var path := out.path_join(file_name)
	var err := img.save_png(path)
	print("SHOT ", path, " ", img.get_width(), "x", img.get_height(), " err ", err)
