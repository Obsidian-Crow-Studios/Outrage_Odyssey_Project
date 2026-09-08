class_name QcCapture
extends Node

## Headless / F5 proof: walk frames, NPC motion, venue camera, Live/Outburst.
## Run: OO_CAPTURE=1 godot --path godot/ res://scenes/levels/diner.tscn
## or: godot --path godot/ -- --oo-capture

const OUT_DIR := "/tmp/oo-capture"

var level: LevelBase


func run(host: LevelBase) -> void:
	level = host
	DirAccess.make_dir_recursive_absolute(OUT_DIR)
	await get_tree().process_frame
	await get_tree().process_frame
	await get_tree().create_timer(0.45).timeout

	var report: Dictionary = {
		"godot": Engine.get_version_info(),
		"zoom": _cam_zoom(),
		"venue_center": var_to_str(level.venue_camera_center),
		"jada_anims": {},
		"npc_moved": false,
		"shots": [],
		"diagnosis": _diagnosis(),
	}

	var player := level.player
	var frames := player.sprite.sprite_frames
	for anim in ["idle_se", "walk_se", "walk_ne", "walk_nw", "walk_sw"]:
		if frames and frames.has_animation(anim):
			report["jada_anims"][anim] = frames.get_frame_count(anim)

	await _shot("01_venue_full")
	report["shots"].append("01_venue_full")

	# Collision probe: walk Jada onto the center 2-top (gx 6, gy 6).
	var layer := level.world.get_node_or_null("Floor") as TileMapLayer
	var table_local := IsoHelper.grid_to_world(6, 6)
	if layer and layer.tile_set:
		table_local = layer.map_to_local(Vector2i(6, 6))
	var table_pos := level.world.to_global(table_local)
	var from_pos := player.global_position
	player.set_move_target(table_pos)
	for _j in 55:
		await get_tree().process_frame
	player.move_target = Vector2.INF
	player.velocity = Vector2.ZERO
	var reached := player.global_position.distance_to(table_pos)
	report["collision_probe"] = {
		"from": var_to_str(from_pos),
		"table": var_to_str(table_pos),
		"landed": var_to_str(player.global_position),
		"dist_to_table_center": reached,
		"visually_overlapping_if_lt_28": reached < 28.0,
	}
	await _shot("01b_jada_into_table")
	report["shots"].append("01b_jada_into_table")
	player.global_position = from_pos

	var waiter: GameNPC = null
	var waiter_start := Vector2.ZERO
	var rival_start := Vector2.ZERO
	for n in get_tree().get_nodes_in_group("npc"):
		if n is GameNPC:
			var npc := n as GameNPC
			if npc.kind == GameNPC.Kind.WAITER and waiter == null:
				waiter = npc
				waiter_start = npc.global_position
			elif npc.kind == GameNPC.Kind.RIVAL:
				rival_start = npc.global_position

	# Walk SE so Pass2 frames must advance.
	var start_frame := player.sprite.frame
	var start_anim := str(player.sprite.animation)
	player.facing = "se"
	player.set_move_target(player.global_position + Vector2(160, 90))
	var saw_change := false
	var frame_a := -1
	var frame_b := -1
	for _i in 40:
		await get_tree().process_frame
		if str(player.sprite.animation).begins_with("walk"):
			if frame_a < 0:
				frame_a = player.sprite.frame
				await _shot("02_jada_walk_a")
				await _save_jada_frame("02_jada_frame_a")
			elif player.sprite.frame != frame_a:
				frame_b = player.sprite.frame
				saw_change = true
				await _shot("02_jada_walk_b")
				await _save_jada_frame("02_jada_frame_b")
				break
	player.move_target = Vector2.INF
	player.velocity = Vector2.ZERO
	report["jada_walk_start_anim"] = start_anim
	report["jada_walk_start_frame"] = start_frame
	report["jada_walk_frame_a"] = frame_a
	report["jada_walk_frame_b"] = frame_b
	report["jada_walk_cycled"] = saw_change

	var waiter_mid := waiter.global_position if waiter else Vector2.ZERO
	await get_tree().create_timer(2.0).timeout
	var waiter_now := waiter.global_position if waiter else Vector2.ZERO
	var rival_now := Vector2.ZERO
	for n in get_tree().get_nodes_in_group("npc"):
		if n is GameNPC and (n as GameNPC).kind == GameNPC.Kind.RIVAL:
			rival_now = (n as Node2D).global_position
			break
	report["npc_moved"] = waiter != null and waiter_start.distance_to(waiter_now) > 18.0
	report["waiter_delta"] = waiter_start.distance_to(waiter_now)
	report["waiter_mid_delta"] = waiter_start.distance_to(waiter_mid)
	report["rival_delta"] = rival_start.distance_to(rival_now)
	await _shot("03_npc_moving")

	# Gameplay beat: interact → Live → Outburst smash.
	if waiter and waiter.can_talk():
		level._show_dialogue(waiter)
		await get_tree().process_frame
		level._handle_dialogue(1)
	else:
		level.go_live("escalate")
		level.heat = minf(level.heat + 25.0, 90.0)
	await get_tree().create_timer(0.35).timeout
	await _shot("04_going_live")

	for n in get_tree().get_nodes_in_group("loot"):
		if n is LootItem:
			level._collect(n as LootItem)
			break

	level.heat = HeatTier.MAX
	await get_tree().create_timer(0.55).timeout
	await _shot("05_outburst")

	level._drop_held_items()
	await get_tree().create_timer(0.45).timeout
	for n in get_tree().get_nodes_in_group("thief"):
		if n is Thief:
			level._recover_from_thief(n as Thief)
			break
	await get_tree().create_timer(0.2).timeout
	await _shot("06_recover")

	var path := OUT_DIR + "/qc_report.json"
	var f := FileAccess.open(path, FileAccess.WRITE)
	if f:
		f.store_string(JSON.stringify(report, "\t"))
		f.close()
	print("QC_CAPTURE_DONE ", path, " cycled=", saw_change, " npc_moved=", report["npc_moved"])
	await get_tree().create_timer(0.15).timeout
	get_tree().quit()


func _diagnosis() -> Dictionary:
	var sfx_missing: Array[String] = []
	for id in GameAudio.SFX:
		var sfx_path := str(GameAudio.SFX_DIR) + str(GameAudio.SFX[id])
		if not ResourceLoader.exists(sfx_path):
			sfx_missing.append(sfx_path)
	var bgm_missing: Array[String] = []
	var stems: PackedStringArray = [GameAudio.BGM_TITLE, GameAudio.BGM_VENUE_DINER]
	for stem in stems:
		var bgm_path := str(GameAudio.MUSIC_DIR) + str(stem) + ".wav"
		if not ResourceLoader.exists(bgm_path):
			bgm_missing.append(bgm_path)
	var jada_desktop: Array[String] = []
	for name in ["jada_walk_se_00.png", "jada_walk_se_03.png", "jada_walk_sw_00.png", "jada_walk_sw_03.png"]:
		if IsoFrames.load_jada(name) == null:
			jada_desktop.append("res://assets/jada/pass2/" + name)
	var npc_roles := ["waiter", "manager", "rival", "thief", "security"]
	var npc_lock_hits := 0
	var npc_placeholder_hits := 0
	for role in npc_roles:
		var lock_path := "res://assets/npc/%s_idle_se.png" % role
		var ph_path := "res://assets/npcs/%s.png" % role
		if ResourceLoader.exists(lock_path):
			npc_lock_hits += 1
		elif ResourceLoader.exists(ph_path):
			npc_placeholder_hits += 1
	var blockers := 0
	var actors := level.world.get_node_or_null("Actors") as Node2D
	if actors:
		for n in actors.get_children():
			if n is StaticBody2D:
				blockers += 1
	var player := level.player
	return {
		"sfx_missing": sfx_missing,
		"bgm_missing": bgm_missing,
		"sfx_missing_count": sfx_missing.size(),
		"jada_desktop_walk_missing": jada_desktop,
		"npc_lock_idle_se_hits": npc_lock_hits,
		"npc_placeholder_hits": npc_placeholder_hits,
		"static_blockers": blockers,
		"player_collision_layer": player.collision_layer if player else -1,
		"player_collision_mask": player.collision_mask if player else -1,
		"player_shape_radius": 10.0,
		"world_y_sort": level.world.y_sort_enabled,
		"actors_y_sort": actors.y_sort_enabled if actors else false,
	}


func _cam_zoom() -> float:
	var cam := level._game_camera()
	if cam:
		return cam.zoom.x
	return 0.0


func _shot(name: String) -> void:
	await RenderingServer.frame_post_draw
	var tex := get_viewport().get_texture()
	if tex == null:
		return
	var img := tex.get_image()
	if img:
		img.save_png(OUT_DIR + "/" + name + ".png")


func _save_jada_frame(name: String) -> void:
	var sprite := level.player.sprite
	if sprite.sprite_frames == null:
		return
	var tex := sprite.sprite_frames.get_frame_texture(sprite.animation, sprite.frame)
	if tex == null:
		return
	var img := tex.get_image()
	if img == null:
		return
	img.resize(img.get_width() * 6, img.get_height() * 6, Image.INTERPOLATE_NEAREST)
	img.save_png(OUT_DIR + "/" + name + ".png")
