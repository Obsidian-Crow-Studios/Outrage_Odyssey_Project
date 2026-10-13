class_name QcCapture
extends Node

## Ship-gate proof: art/sound + layout/collision + slight → Heat → Live → Outburst.
## Run: OO_CAPTURE=1 godot --path godot/ --rendering-driver opengl3 --audio-driver Dummy res://scenes/levels/diner.tscn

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
		"engine_ok": Engine.get_version_info().get("major", 0) == 4 and Engine.get_version_info().get("minor", 0) == 7,
		"zoom": _cam_zoom(),
		"venue_center": var_to_str(level.venue_camera_center),
		"jada_anims": {},
		"shots": [],
		"ship_gate": {},
	}

	var player := level.player
	var frames := player.sprite.sprite_frames
	for anim in ["idle_se", "idle_n", "walk_se", "walk_ne", "walk_nw", "walk_sw", "walk_e", "smash_se"]:
		if frames and frames.has_animation(anim):
			report["jada_anims"][anim] = frames.get_frame_count(anim)

	report["audio"] = await _audio_report()
	report["cast"] = _cast_report()
	report["layout"] = _layout_report()
	report["camera"] = _camera_report()
	report["smash"] = _smash_hook_report()

	_hide_qc_overlays()
	## Wall wiring debug (mac7): dump stamp gx/gy + texture size once.
	var wall_dbg: Array = []
	for n in get_tree().get_nodes_in_group("wall"):
		if n is Sprite2D:
			var s := n as Sprite2D
			wall_dbg.append({
				"id": str(s.get_meta("tile_id", "")),
				"gx": s.get_meta("gx", null),
				"gy": s.get_meta("gy", null),
				"pos": var_to_str(s.global_position),
				"scale": var_to_str(s.scale),
				"tex_w": s.texture.get_width() if s.texture else -1,
				"tex_h": s.texture.get_height() if s.texture else -1,
			})
	report["walls"] = wall_dbg
	report["wall_count"] = wall_dbg.size()
	var wf := FileAccess.open(OUT_DIR + "/walls.json", FileAccess.WRITE)
	if wf:
		wf.store_string(JSON.stringify(report.get("walls", []), "	"))
		wf.close()
	## Prove seal ran: dump one sealed wall_se RGBA PNG.
	for n in get_tree().get_nodes_in_group("wall"):
		if n is Sprite2D and str(n.get_meta("tile_id", "")) == "wall_se" and n.texture:
			var img: Image = n.texture.get_image()
			if img:
				if img.is_compressed():
					img.decompress()
				img.save_png(OUT_DIR + "/wall_se_runtime_sealed.png")
			break

	for n in get_tree().get_nodes_in_group("npc"):
		if n is GameNPC:
			(n as GameNPC).is_frozen = true
	await _shot("01_venue_full")
	report["shots"].append("01_venue_full")
	await _shot("venue_full")
	report["shots"].append("venue_full")
	await _shot_zoom("01b_bar_stools_bartender", Vector2i(5, 2), 2.15)
	report["shots"].append("01b_bar_stools_bartender")
	await _shot_zoom("bar_counter_stools", Vector2i(5, 1), 2.45)
	report["shots"].append("bar_counter_stools")
	await _shot_zoom("booths_left_right", Vector2i(6, 5), 1.55)
	report["shots"].append("booths_left_right")
	await _shot_zoom("01c_kitchen_alcove", Vector2i(9, 0), 2.7)
	report["shots"].append("01c_kitchen_alcove")
	await _shot_zoom("kitchen_alcove", Vector2i(9, 0), 2.7)
	report["shots"].append("kitchen_alcove")
	await _shot_jada_opaque("01d_jada_opaque")
	report["shots"].append("01d_jada_opaque")
	await _shot_jada_opaque("jada_opaque")
	report["shots"].append("jada_opaque")
	await _shot("OO_CAPTURE_wall_tilemap_venue")
	report["shots"].append("OO_CAPTURE_wall_tilemap_venue")
	await _shot_zoom("OO_CAPTURE_wall_tilemap_north", Vector2i(2, 0), 3.15)
	report["shots"].append("OO_CAPTURE_wall_tilemap_north")
	await _shot_zoom("OO_CAPTURE_wall_tilemap_east", Vector2i(11, 3), 2.5)
	report["shots"].append("OO_CAPTURE_wall_tilemap_east")
	await _shot_zoom("OO_CAPTURE_wall_tilemap_south", Vector2i(5, 10), 2.35)
	report["shots"].append("OO_CAPTURE_wall_tilemap_south")
	await _shot_zoom("OO_CAPTURE_wall_tilemap_kitchen", Vector2i(9, 0), 2.7)
	report["shots"].append("OO_CAPTURE_wall_tilemap_kitchen")
	## mac28 tip closeups — south/east/west/north cells
	await _shot_zoom("OO_CAPTURE_corner_south", Vector2i(12, 10), 3.4)
	report["shots"].append("OO_CAPTURE_corner_south")
	await _shot_zoom("OO_CAPTURE_corner_east", Vector2i(12, -1), 3.4)
	report["shots"].append("OO_CAPTURE_corner_east")
	await _shot_zoom("OO_CAPTURE_corner_west", Vector2i(-1, 10), 3.4)
	report["shots"].append("OO_CAPTURE_corner_west")
	await _shot_zoom("OO_CAPTURE_corner_north", Vector2i(-1, -1), 3.4)
	report["shots"].append("OO_CAPTURE_corner_north")
	await _shot_ring_proof(report)
	for n in get_tree().get_nodes_in_group("npc"):
		if n is GameNPC:
			(n as GameNPC).is_frozen = false
	if OS.get_environment("OO_CAPTURE_LAYOUT") == "1":
		get_tree().quit()
		return

	var waiter: GameNPC = null
	var waiter_start := Vector2.ZERO
	var manager: GameNPC = null
	for n in get_tree().get_nodes_in_group("npc"):
		if n is GameNPC:
			var npc := n as GameNPC
			if npc.kind == GameNPC.Kind.WAITER:
				var role := str(npc.get_meta("waiter_role", ""))
				if waiter == null or role == "bartender":
					waiter = npc
					waiter_start = npc.global_position
			elif npc.kind == GameNPC.Kind.MANAGER:
				manager = npc

	report["collision"] = await _collision_probe()
	await _shot("02_collision_block")
	report["shots"].append("02_collision_block")

	var start_frame := player.sprite.frame
	player.facing = "se"
	player.set_move_target(player.global_position + Vector2(80, 40))
	var saw_change := false
	var frame_a := -1
	var frame_b := -1
	for _i in 36:
		await get_tree().process_frame
		if str(player.sprite.animation).begins_with("walk"):
			if frame_a < 0:
				frame_a = player.sprite.frame
				await _shot("03_jada_walk_a")
				await _save_jada_frame("03_jada_frame_a")
			elif player.sprite.frame != frame_a:
				frame_b = player.sprite.frame
				saw_change = true
				await _shot("03_jada_walk_b")
				await _save_jada_frame("03_jada_frame_b")
				break
	player.move_target = Vector2.INF
	player.velocity = Vector2.ZERO
	report["jada_walk_start_frame"] = start_frame
	report["jada_walk_frame_a"] = frame_a
	report["jada_walk_frame_b"] = frame_b
	report["jada_walk_cycled"] = saw_change

	await get_tree().create_timer(1.6).timeout
	var waiter_now := waiter.global_position if waiter else Vector2.ZERO
	report["npc_moved"] = waiter != null and waiter_start.distance_to(waiter_now) > 12.0
	report["waiter_delta"] = waiter_start.distance_to(waiter_now)
	report["stations_after_patrol"] = _stations_bounded()
	report["manager_present"] = manager != null
	await _shot("04_staff_patrol")
	report["shots"].append("04_staff_patrol")

	# slight → Heat → Live
	if waiter and waiter.can_talk():
		level._show_dialogue(waiter)
		await get_tree().process_frame
		await _shot("05_slight")
		report["shots"].append("05_slight")
		level._handle_dialogue(0)
		await get_tree().create_timer(0.25).timeout
		level._show_dialogue(waiter)
		await get_tree().process_frame
		level._handle_dialogue(1)
	else:
		level.go_live("escalate")
		level.heat = minf(level.heat + 25.0, 90.0)
	await get_tree().create_timer(0.4).timeout
	await _shot("06_heat_live")
	report["shots"].append("06_heat_live")
	report["heat_after_live"] = level.heat
	report["is_live"] = level.is_live
	report["rec_dot"] = level.rec_dot != null and level.rec_dot.visible

	for n in get_tree().get_nodes_in_group("loot"):
		if n is LootItem:
			level._collect(n as LootItem)
			break

	report["smash_live"] = await _smash_probe()
	await _shot("06b_jada_smash")
	report["shots"].append("06b_jada_smash")

	level.heat = HeatTier.MAX
	await get_tree().create_timer(0.65).timeout
	await _shot("07_outburst")
	report["shots"].append("07_outburst")
	report["outburst"] = _outburst_report()
	report["is_in_outburst"] = level.is_in_outburst

	report["cast_after"] = _cast_report()
	report["ship_gate"] = _gate(report)

	var path := OUT_DIR + "/qc_report.json"
	var f := FileAccess.open(path, FileAccess.WRITE)
	if f:
		f.store_string(JSON.stringify(report, "\t"))
		f.close()
	var gate: Dictionary = report["ship_gate"]
	print(
		"QC_CAPTURE_DONE ", path,
		" art=", gate.get("art_sound", false),
		" collision=", gate.get("layout_collision", false),
		" loop=", gate.get("demo_loop", false),
		" pass=", gate.get("all_pass", false)
	)
	await get_tree().create_timer(0.15).timeout
	get_tree().quit()


func _audio_report() -> Dictionary:
	var sfx_ok := {}
	var missing: Array = []
	for id in GameAudio.DINER_REQUIRED_SFX:
		var player := GameAudio._sfx.get(id) as AudioStreamPlayer
		var ok := player != null and player.stream != null
		sfx_ok[id] = ok
		if not ok:
			missing.append("sfx_" + id)
	var diner_bgm: Variant = GameAudio._loop_cache.get("bgm_venue_01_diner")
	var title_bgm: Variant = GameAudio._loop_cache.get("bgm_title")
	if diner_bgm == null:
		missing.append("bgm_venue_01_diner")
	if title_bgm == null:
		missing.append("bgm_title")
	## Masters must actually start — Dummy driver still marks playing.
	GameAudio.play("interact_slight")
	await get_tree().process_frame
	var slight := GameAudio._sfx.get("interact_slight") as AudioStreamPlayer
	var slight_playing := slight != null and slight.playing
	if not slight_playing:
		missing.append("interact_slight_not_playing")
	var diner_playing := GameAudio.music != null and GameAudio.music.playing and str(GameAudio._music_stem) == "bgm_venue_01_diner"
	if not diner_playing:
		missing.append("diner_bgm_not_playing")
	return {
		"sfx": sfx_ok,
		"diner_bgm": diner_bgm != null,
		"title_bgm": title_bgm != null,
		"interact_slight_playing": slight_playing,
		"diner_bgm_playing": diner_playing,
		"missing": missing,
		"all_diner_cues": missing.is_empty(),
	}


func _cast_report() -> Dictionary:
	var kinds: Array = []
	var waiter_n := 0
	var manager_n := 0
	var rival_n := 0
	var security_n := 0
	var thief_n := get_tree().get_nodes_in_group("thief").size()
	var lawyer_n := get_tree().get_nodes_in_group("powerup").size()
	var waiter_from_npc_dir := true
	var max_npc_tex_h := 0
	var npc_scales: Array = []
	for n in get_tree().get_nodes_in_group("npc"):
		if n is GameNPC:
			var npc := n as GameNPC
			kinds.append(npc.kind_name())
			var tex_h := 0
			if npc.sprite and npc.sprite.sprite_frames and npc.sprite.sprite_frames.has_animation("idle_se") and npc.sprite.sprite_frames.get_frame_count("idle_se") > 0:
				var tex := npc.sprite.sprite_frames.get_frame_texture("idle_se", 0)
				if tex:
					tex_h = tex.get_height()
			max_npc_tex_h = maxi(max_npc_tex_h, tex_h)
			npc_scales.append({"kind": npc.kind_name(), "tex_h": tex_h, "scale": npc.sprite.scale.y if npc.sprite else 0.0})
			match npc.kind:
				GameNPC.Kind.WAITER:
					waiter_n += 1
					var se := IsoFrames.load_npc("waiter", "idle", "se")
					var blob := IsoFrames.load_path("res://assets/npcs/waiter.png")
					if se == null:
						waiter_from_npc_dir = false
					elif blob and se == blob:
						waiter_from_npc_dir = false
				GameNPC.Kind.MANAGER:
					manager_n += 1
				GameNPC.Kind.RIVAL:
					rival_n += 1
				GameNPC.Kind.SECURITY:
					security_n += 1
	return {
		"kinds": kinds,
		"waiters": waiter_n,
		"managers": manager_n,
		"rivals": rival_n,
		"security": security_n,
		"thieves": thief_n,
		"lawyers": lawyer_n,
		"shippable_cast": waiter_n == 2 and manager_n == 1 and rival_n == 0 and security_n == 0 and thief_n == 0 and lawyer_n == 0,
		"waiter_roles": _waiter_roles(),
		"staff_opaque": _staff_opaque(),
		"waiter_from_npc_dir": waiter_from_npc_dir,
		"named_waiter_se": ResourceLoader.exists("res://assets/npc/waiter_idle_se.png"),
		"named_waiter_walk_f0": ResourceLoader.exists("res://assets/npc/waiter_walk_se_f0.png"),
		"named_manager_se": ResourceLoader.exists("res://assets/npc/manager_idle_se.png"),
		"no_waiter_blob": not ResourceLoader.exists("res://assets/npcs/waiter.png"),
		"no_manager_blob": not ResourceLoader.exists("res://assets/npcs/manager.png"),
		"max_npc_tex_h": max_npc_tex_h,
		"npc_fitted": max_npc_tex_h > 0 and max_npc_tex_h <= 72,
		"npc_scales": npc_scales,
	}


func _layout_report() -> Dictionary:
	var booths := 0
	var stools := 0
	var chairs := 0
	var counters := 0
	var tables := 0
	var plants := 0
	var blockers := 0
	var fp_stools := 0
	var fp_booths := 0
	var fp_counters := 0
	var fp_plants := 0
	for n in get_tree().get_nodes_in_group("prop"):
		if n is Sprite2D:
			var id := str((n as Sprite2D).get_meta("tile_id", ""))
			if id.begins_with("booth"):
				booths += 1
			elif id == "stool":
				stools += 1
			elif id.begins_with("chair"):
				chairs += 1
			elif id.begins_with("counter") or id == "register" or id == "hatch_se":
				counters += 1
			elif id.begins_with("table"):
				tables += 1
			elif id.begins_with("plant"):
				plants += 1
	var world := level.world
	for child in _all_nodes(world):
		if child is StaticBody2D:
			blockers += 1
			var fid := str(child.get_meta("tile_id", ""))
			if fid == "stool":
				fp_stools += 1
			elif fid.begins_with("booth"):
				fp_booths += 1
			elif fid.begins_with("counter") or fid == "register" or fid == "hatch_se":
				fp_counters += 1
			elif fid == "plant":
				fp_plants += 1
	return {
		"booths": booths,
		"stools": stools,
		"chairs": chairs,
		"counters": counters,
		"tables": tables,
		"plants": plants,
		"static_blockers": blockers,
		"fp_stools": fp_stools,
		"fp_booths": fp_booths,
		"fp_counters": fp_counters,
		"fp_plants": fp_plants,
		"diamonds": fp_stools == 2 and fp_booths == 2 and fp_counters >= 4 and fp_plants >= 2,
		"floor_w": 12,
		"floor_h": 10,
		"two_bar_stools": stools == 2,
		"two_booths": booths == 2,
		"stool_cells": _stool_cells(),
		"stools_at_bar": _stools_at_bar(),
		"register_flip": _register_flip(),
		"register_cell": _register_cell(),
		"continuous_bar": _continuous_bar(),
		"stations_bounded": _stations_bounded(),
		"kitchen_l": _kitchen_l(),
		"kitchen_worker": _kitchen_worker(),
		"kitchen_can_talk": _kitchen_can_talk(),
		"sidewalk_ring": _sidewalk_ring(),
		"ext_art_wired": _ext_art_wired(),
		"city_plate_full": _city_plate_full(),
		"envelope_wired": _envelope_wired(),
		"patrons": _patron_count(),
		"bartender_top_left": _bartender_top_left(),
		"bartender_off_stools": _bartender_off_stools(),
		"floor_checker": _floor_checker(),
		"jada_tex_opaque": _jada_tex_opaque(),
	}


func _waiter_roles() -> Dictionary:
	var bartender_n := 0
	var register_n := 0
	var roam_n := 0
	for n in get_tree().get_nodes_in_group("npc"):
		if n is GameNPC and (n as GameNPC).kind == GameNPC.Kind.WAITER:
			var npc := n as GameNPC
			var role := str(npc.get_meta("waiter_role", ""))
			if role == "":
				role = npc.waiter_role
			match role:
				"bartender":
					bartender_n += 1
				"register":
					register_n += 1
				_:
					roam_n += 1
	return {
		"bartender": bartender_n,
		"register": register_n,
		"roam": roam_n,
		"split": bartender_n == 1 and register_n == 1 and roam_n == 0,
		"patrol": bartender_n,
	}


func _staff_opaque() -> bool:
	for n in get_tree().get_nodes_in_group("npc"):
		if n is GameNPC:
			var npc := n as GameNPC
			if not _canvas_opaque(npc):
				return false
			if npc.sprite and not _actor_draw_opaque(npc.sprite):
				return false
	if level.player:
		if not _canvas_opaque(level.player):
			return false
		if level.player.sprite and not _actor_draw_opaque(level.player.sprite):
			return false
	return true


func _canvas_opaque(ci: CanvasItem) -> bool:
	if ci.modulate.a < 0.98:
		return false
	if ci.self_modulate.a < 0.98:
		return false
	return true


func _actor_draw_opaque(ci: CanvasItem) -> bool:
	if not _canvas_opaque(ci):
		return false
	if ci.material == null:
		return false
	if ci.texture_filter != CanvasItem.TEXTURE_FILTER_NEAREST:
		return false
	return true


func _stool_cells() -> Array:
	var cells: Array = []
	for n in get_tree().get_nodes_in_group("prop"):
		if n is Sprite2D and str((n as Sprite2D).get_meta("tile_id", "")) == "stool":
			cells.append([int((n as Sprite2D).get_meta("gx", -1)), int((n as Sprite2D).get_meta("gy", -1))])
	return cells


func _stools_at_bar() -> bool:
	var want := {Vector2i(6, 2): true, Vector2i(7, 2): true}
	var seen := 0
	for cell in _stool_cells():
		var key := Vector2i(int(cell[0]), int(cell[1]))
		if want.has(key):
			seen += 1
	return seen == 2


func _bartender_npc() -> GameNPC:
	for n in get_tree().get_nodes_in_group("npc"):
		if n is GameNPC and (n as GameNPC).kind == GameNPC.Kind.WAITER:
			var npc := n as GameNPC
			var role := str(npc.get_meta("waiter_role", ""))
			if role == "":
				role = npc.waiter_role
			if role == "bartender":
				return npc
	return null


func _bartender_top_left() -> bool:
	var npc := _bartender_npc()
	if npc == null:
		return false
	var cells: Array = npc.get_meta("station_cells", [])
	if cells.is_empty():
		return false
	for cell in cells:
		var c: Vector2i = cell
		if c.y != 0 or c.x < 1 or c.x > 3:
			return false
		if c == Vector2i(6, 2) or c == Vector2i(7, 2):
			return false
	for probe in npc.station_probes:
		var mapped := _world_to_cell(probe)
		if mapped == Vector2i(6, 2) or mapped == Vector2i(7, 2):
			return false
		if mapped.x >= 6:
			return false
	for pt in npc.patrol_points:
		var mapped_p := _world_to_cell(pt)
		if mapped_p == Vector2i(6, 2) or mapped_p == Vector2i(7, 2):
			return false
		if mapped_p.x >= 5:
			return false
		if mapped_p.y >= 2:
			return false
	return true


func _bartender_off_stools() -> bool:
	return _bartender_top_left()


func _world_to_cell(world_pos: Vector2) -> Vector2i:
	var diner := level as Node
	var world := diner.get_node_or_null("World") as Node2D if diner else null
	var layer := world.get_node_or_null("Floor") as TileMapLayer if world else null
	var local := world_pos
	if world:
		local = world.to_local(world_pos)
	if layer and layer.tile_set:
		return layer.local_to_map(local)
	return Vector2i(
		int(round(local.x / float(IsoHelper.TILE_W) + local.y / float(IsoHelper.TILE_H))),
		int(round(local.y / float(IsoHelper.TILE_H) - local.x / float(IsoHelper.TILE_W)))
	)


func _floor_checker() -> bool:
	var diner := level as Node
	if diner == null:
		return false
	var world := diner.get_node_or_null("World") as Node2D
	if world == null:
		return false
	var layer := world.get_node_or_null("Floor") as TileMapLayer
	if layer == null or layer.tile_set == null:
		return false
	if not layer.tile_set.has_source(0) or not layer.tile_set.has_source(1):
		return false
	var n_a := 0
	var n_b := 0
	var n_street := 0
	for gy in 10:
		for gx in 12:
			var src := layer.get_cell_source_id(Vector2i(gx, gy))
			if src == 0:
				n_a += 1
			elif src == 1:
				n_b += 1
			elif src >= 5:
				n_street += 1
	return n_a >= 40 and n_b >= 40 and n_street == 0


func _jada_tex_opaque() -> bool:
	if level.player == null or level.player.sprite == null:
		return false
	if not _actor_draw_opaque(level.player.sprite):
		return false
	var sprite := level.player.sprite
	if sprite.sprite_frames == null or not sprite.sprite_frames.has_animation("idle_se"):
		return false
	if sprite.sprite_frames.get_frame_count("idle_se") < 1:
		return false
	var tex := sprite.sprite_frames.get_frame_texture("idle_se", 0)
	if tex == null:
		return false
	var img := tex.get_image()
	if img == null:
		return false
	if img.is_compressed():
		img.decompress()
	var w := img.get_width()
	var h := img.get_height()
	var body := 0
	var ghost := 0
	var magenta_holes := 0
	for y in range(0, h, 1):
		for x in range(0, w, 1):
			var c := img.get_pixel(x, y)
			if c.r >= 0.84 and c.b >= 0.84 and c.g <= 0.24:
				magenta_holes += 1
			if c.a < 0.02:
				if c.r > 0.01 or c.g > 0.01 or c.b > 0.01:
					magenta_holes += 1
				continue
			if c.a < 0.98:
				ghost += 1
			else:
				body += 1
	return body >= 40 and ghost == 0 and magenta_holes == 0


func _continuous_bar() -> bool:
	var cells := {}
	for n in get_tree().get_nodes_in_group("prop"):
		if not (n is Sprite2D):
			continue
		var spr := n as Sprite2D
		if int(spr.get_meta("gy", -99)) != 1:
			continue
		var id := str(spr.get_meta("tile_id", ""))
		if id.begins_with("counter") or id == "register":
			cells[int(spr.get_meta("gx", -1))] = true
	## Flank the register so it cannot read as a disconnected island.
	return cells.has(1) and cells.has(4) and cells.has(5) and cells.has(6) and cells.has(7)


func _city_plate_full() -> bool:
	var spr := level.get_node_or_null("CityPlateLayer/CityPlate") as Sprite2D
	if spr == null:
		spr = level.get_node_or_null("CityPlate") as Sprite2D
	if spr == null and level.has_method("_city_plate_sprite"):
		spr = level.call("_city_plate_sprite") as Sprite2D
	if spr == null or spr.texture == null or not spr.visible:
		return false
	if spr.region_enabled:
		return false
	var vp := level.get_viewport_rect().size
	if vp.x < 8.0 or vp.y < 8.0:
		vp = Vector2(1280, 720)
	var h := float(spr.texture.get_height()) * absf(spr.scale.y)
	var w := float(spr.texture.get_width()) * absf(spr.scale.x)
	return h >= vp.y * 0.92 and w >= vp.x * 0.92


func _envelope_wired() -> bool:
	if not _png_exists("res://assets/tiles/envelope/env_hvac.png"):
		return false
	if not _png_exists("res://assets/tiles/envelope/env_door_a.png"):
		return false
	if not _png_exists("res://assets/tiles/envelope/env_roof_smooth.png"):
		return false
	var n := 0
	var has_hvac := false
	var has_door := false
	for node in get_tree().get_nodes_in_group("envelope"):
		n += 1
		var id := str(node.get_meta("tile_id", ""))
		if id == "env_hvac":
			has_hvac = true
		if id == "env_door_a" or id == "env_door_b":
			has_door = true
	return n >= 6 and has_hvac and has_door


func _register_flip() -> bool:
	for n in get_tree().get_nodes_in_group("prop"):
		if n is Sprite2D and str((n as Sprite2D).get_meta("tile_id", "")) == "register":
			return bool((n as Sprite2D).get_meta("flip", false)) or (n as Sprite2D).flip_h
	return false


func _register_cell() -> Array:
	for n in get_tree().get_nodes_in_group("prop"):
		if n is Sprite2D and str((n as Sprite2D).get_meta("tile_id", "")) == "register":
			return [int((n as Sprite2D).get_meta("gx", -1)), int((n as Sprite2D).get_meta("gy", -1))]
	return []


func _stations_bounded() -> bool:
	for n in get_tree().get_nodes_in_group("npc"):
		if not (n is GameNPC):
			continue
		var npc := n as GameNPC
		if npc.kind != GameNPC.Kind.WAITER:
			continue
		if npc.station_home == Vector2.INF:
			return false
		if npc.global_position.distance_to(npc.station_home) > 80.0:
			return false
	return true


func _kitchen_l() -> bool:
	var has_stem := false
	var has_stem_b := false
	var has_window := false
	for n in get_tree().get_nodes_in_group("wall"):
		if not (n is Sprite2D):
			continue
		var spr := n as Sprite2D
		var gx := int(spr.get_meta("gx", -99))
		var gy := int(spr.get_meta("gy", -99))
		var id := str(spr.get_meta("tile_id", ""))
		if gx == 8 and gy == 0 and id == "wall_sw":
			has_stem = true
		if gx == 8 and gy == 1 and id == "wall_sw":
			has_stem_b = true
		if gx == 9 and gy == -1 and id.begins_with("window"):
			has_window = true
	return has_stem and has_stem_b and has_window


func _kitchen_worker() -> bool:
	for n in get_tree().get_nodes_in_group("npc"):
		if n is GameNPC and (n as GameNPC).kind == GameNPC.Kind.PATRON:
			var npc := n as GameNPC
			if str(npc.get_meta("waiter_role", "")) == "kitchen" or npc.waiter_role == "kitchen":
				if npc.sprite and npc.modulate.a >= 0.98:
					return true
	return false


func _patron_count() -> int:
	var n := 0
	for node in get_tree().get_nodes_in_group("npc"):
		if node is GameNPC and (node as GameNPC).kind == GameNPC.Kind.PATRON:
			n += 1
	return n


func _kitchen_can_talk() -> bool:
	for n in get_tree().get_nodes_in_group("npc"):
		if n is GameNPC and (n as GameNPC).kind == GameNPC.Kind.PATRON:
			var npc := n as GameNPC
			if npc.waiter_role == "kitchen" or str(npc.get_meta("waiter_role", "")) == "kitchen":
				return npc.can_talk()
	return false


func _ext_art_wired() -> bool:
	if not _png_exists("res://assets/tiles/exterior/ext_sidewalk.png"):
		return false
	if not _png_exists("res://assets/tiles/exterior/ext_street.png"):
		return false
	if not _png_exists("res://assets/tiles/exterior/ext_city_backdrop_plate.png"):
		return false
	## 3D iso slabs on the grid were the stair-stack. Success is flattened
	## TileMap diamonds, not stamped exterior_slice sprites.
	for n in get_tree().get_nodes_in_group("exterior_slice"):
		if n is Sprite2D:
			return false
	var diner := level as Node
	if diner == null:
		return false
	var world := diner.get_node_or_null("World") as Node2D
	if world == null:
		return false
	var layer := world.get_node_or_null("Floor") as TileMapLayer
	if layer == null or layer.tile_set == null:
		return false
	return layer.get_cell_source_id(Vector2i(-2, 4)) >= 0


func _png_exists(path: String) -> bool:
	return ResourceLoader.exists(path) or FileAccess.file_exists(path)


func _sidewalk_ring() -> bool:
	var diner := level as Node
	if diner == null:
		return false
	var world := diner.get_node_or_null("World") as Node2D
	if world == null:
		return false
	var layer := world.get_node_or_null("Floor") as TileMapLayer
	if layer == null or layer.tile_set == null:
		return false
	var hits := 0
	for gx in range(-2, 14):
		if layer.get_cell_source_id(Vector2i(gx, -2)) >= 0:
			hits += 1
		if layer.get_cell_source_id(Vector2i(gx, 11)) >= 0:
			hits += 1
	return hits >= 16


func _camera_report() -> Dictionary:
	var cam := level._game_camera()
	if cam == null or level.player == null:
		return {"opposing_pan": true, "reason": "missing"}
	var start_player := level.player.global_position
	var start_off := cam.offset
	var start_cam := cam.global_position
	level.player.global_position = start_player + Vector2(-48, 0)
	level._apply_venue_camera()
	var after_off := cam.offset
	var after_cam := cam.global_position
	level.player.global_position = start_player
	level._apply_venue_camera()
	## Old invert: offset = venue_center - player, so walking left raises offset.x.
	var opposing := after_off.x > start_off.x + 6.0
	var cam_dx := after_cam.x - start_cam.x
	var follows := cam_dx <= 2.0
	return {
		"opposing_pan": opposing,
		"follows_or_locked": follows and not opposing,
		"offset_delta_x": after_off.x - start_off.x,
		"cam_delta_x": cam_dx,
		"parent": cam.get_parent().name if cam.get_parent() else "",
	}


func _all_nodes(n: Node) -> Array[Node]:
	var out: Array[Node] = [n]
	for c in n.get_children():
		out.append_array(_all_nodes(c))
	return out


func _collision_probe() -> Dictionary:
	var diner := level
	for n in get_tree().get_nodes_in_group("npc"):
		if n is GameNPC:
			(n as GameNPC).is_frozen = true
	var probes: Array = []
	var specs: Array = [
		{"id": "stool", "gx": 6, "start": Vector2i(5, 4)},
		{"id": "plant", "gx": 0, "start": Vector2i(3, 6)},
		{"id": "booth_double_se", "gx": 0, "start": Vector2i(2, 4)},
		{"id": "counter_se", "gx": 7, "start": Vector2i(7, 3)},
	]
	for spec in specs:
		var want := str(spec["id"])
		var want_gx := int(spec["gx"])
		var start_cell: Vector2i = spec["start"]
		var target: Sprite2D = null
		for n in get_tree().get_nodes_in_group("prop"):
			if n is Sprite2D:
				var spr := n as Sprite2D
				if str(spr.get_meta("tile_id", "")) == want and int(spr.get_meta("gx", -1)) == want_gx:
					target = spr
					break
		if target == null:
			probes.append({"id": want, "blocked": false, "reason": "missing"})
			continue
		if diner.has_method("_cell_world"):
			level.player.global_position = diner.world.to_global(diner.call("_cell_world", start_cell.x, start_cell.y))
		await get_tree().physics_frame
		await get_tree().physics_frame
		var start := level.player.global_position
		level.player.set_move_target(target.global_position)
		var last := start
		for _i in 90:
			await get_tree().physics_frame
			var now := level.player.global_position
			if now.distance_to(last) < 0.12 and _i > 10:
				break
			last = now
		level.player.move_target = Vector2.INF
		level.player.velocity = Vector2.ZERO
		var dist := level.player.global_position.distance_to(target.global_position)
		var overlapping := dist < 22.0
		var moved := start.distance_to(level.player.global_position) > 4.0
		var blocked := (not overlapping) and dist >= 22.0
		probes.append({
			"id": want,
			"dist": dist,
			"overlapping": overlapping,
			"moved": moved,
			"blocked": blocked,
			"start_cell": var_to_str(start_cell),
		})
	if diner.has_method("_cell_world"):
		level.player.global_position = diner.world.to_global(diner.call("_cell_world", 6, 8))
	level.player.move_target = Vector2.INF
	for n in get_tree().get_nodes_in_group("npc"):
		if n is GameNPC:
			(n as GameNPC).is_frozen = false
	var all_blocked := true
	for p in probes:
		if not bool(p.get("blocked", false)):
			all_blocked = false
	var any_overlap := false
	for p in probes:
		if bool(p.get("overlapping", false)):
			any_overlap = true
	## Keep legacy keys for the gate (stool is first probe).
	var stool: Dictionary = probes[0] if not probes.is_empty() else {}
	return {
		"probes": probes,
		"all_blocked": all_blocked,
		"blocked": all_blocked,
		"visually_overlapping_if_lt_22": any_overlap,
		"dist_to_prop_center": stool.get("dist", 0.0),
		"prop_id": stool.get("id", ""),
	}


func _smash_hook_report() -> Dictionary:
	var player := level.player
	var has_try := player != null and player.has_method("try_smash")
	var frames := player.sprite.sprite_frames if player else null
	var smash_anims: Array = []
	if frames:
		for dir in IsoFrames.SMASH_DIRS_8:
			var name := "smash_%s" % dir
			if frames.has_animation(name):
				smash_anims.append({"dir": dir, "frames": frames.get_frame_count(name)})
	return {
		"hook_present": has_try and smash_anims.size() == 8,
		"try_smash": has_try,
		"smash_anims": smash_anims,
		"input_mapped": InputMap.has_action("smash"),
		"actions_dir": ResourceLoader.exists("res://assets/jada/actions/jada_smash_se_00.png"),
		"pass2_smash": ResourceLoader.exists("res://assets/jada/pass2/jada_smash_se_00.png"),
		"jada_idle_n": ResourceLoader.exists("res://assets/jada/pass2/jada_idle_n.png"),
		"jada_walk_se_f0": ResourceLoader.exists("res://assets/jada/pass2/jada_walk_se_f0.png"),
		"diner_chair_tipped": ResourceLoader.exists("res://assets/tiles/diner/diner_chair_tipped.png") or ResourceLoader.exists("res://assets/props/diner_chair_tipped.png"),
	}


func _smash_probe() -> Dictionary:
	var diner := level
	level.heat = maxf(level.heat, 35.0)
	var chair: Sprite2D = null
	for n in get_tree().get_nodes_in_group("prop"):
		if n is Sprite2D and str((n as Sprite2D).get_meta("tile_id", "")) == "chair_se":
			chair = n as Sprite2D
			break
	if chair == null or not diner.has_method("_cell_world"):
		return {"broke": false, "reason": "no_chair"}
	level.player.global_position = chair.global_position + Vector2(0, 28)
	await get_tree().physics_frame
	diner.call("_try_player_smash")
	await get_tree().create_timer(0.72).timeout
	var broke := chair != null and bool(chair.get_meta("swapped", false))
	return {
		"broke": broke,
		"tile_after": str(chair.get_meta("tile_id", "")) if chair else "",
		"player_smashing": level.player.is_smashing,
	}


func _outburst_report() -> Dictionary:
	var swapped := 0
	var extras := 0
	var extra_ids: Array = []
	for n in get_tree().get_nodes_in_group("prop"):
		if n is Sprite2D:
			var spr := n as Sprite2D
			if bool(spr.get_meta("swapped", false)):
				swapped += 1
			if bool(spr.get_meta("outburst_extra", false)):
				extras += 1
				extra_ids.append(str(spr.get_meta("tile_id", "")))
	var debris_ok := true
	var debris_scales: Array = []
	for n in get_tree().get_nodes_in_group("prop"):
		if n is Sprite2D:
			var spr := n as Sprite2D
			var id := str(spr.get_meta("tile_id", ""))
			if id in ["plate_spill", "cup_spill", "menu_flat", "trash", "glass_shatter"]:
				var vis := 0.0
				if spr.texture:
					vis = float(spr.texture.get_width()) * spr.scale.x
				debris_scales.append({"id": id, "scale": spr.scale.x, "vis_w": vis})
				if vis > 36.0:
					debris_ok = false
	return {
		"swapped_1to1": swapped,
		"extras": extras,
		"extra_ids": extra_ids,
		"full_extras": extras >= 7,
		"has_swaps": swapped >= 6,
		"no_extra_stool": not extra_ids.has("stool_snapped") and not extra_ids.has("stool"),
		"debris_ok": debris_ok,
		"debris_scales": debris_scales,
	}


func _gate(report: Dictionary) -> Dictionary:
	var audio: Dictionary = report["audio"]
	var cast: Dictionary = report["cast"]
	var collision: Dictionary = report.get("collision", {})
	var outburst: Dictionary = report.get("outburst", {})
	var layout: Dictionary = report.get("layout", {})
	var smash: Dictionary = report.get("smash", {})
	var art := bool(audio.get("all_diner_cues", false)) and bool(cast.get("shippable_cast", false)) and bool(cast.get("named_waiter_se", false)) and bool(cast.get("named_waiter_walk_f0", false)) and bool(cast.get("named_manager_se", false)) and bool(cast.get("waiter_from_npc_dir", false)) and bool(cast.get("no_waiter_blob", false)) and bool(cast.get("no_manager_blob", false)) and bool(cast.get("npc_fitted", false)) and bool(report.get("engine_ok", false))
	var camera: Dictionary = report.get("camera", {})
	var roles: Dictionary = cast.get("waiter_roles", {})
	var layout_ok := bool(collision.get("blocked", false)) and not bool(collision.get("visually_overlapping_if_lt_22", true)) and int(layout.get("stools", 0)) == 2 and bool(layout.get("two_bar_stools", false)) and bool(layout.get("stools_at_bar", false)) and bool(layout.get("register_flip", false)) and int(layout.get("booths", 0)) == 2 and bool(layout.get("two_booths", false)) and int(layout.get("chairs", 0)) >= 2 and int(layout.get("plants", 0)) >= 2 and bool(layout.get("diamonds", false)) and bool(layout.get("continuous_bar", false)) and bool(layout.get("city_plate_full", false)) and bool(layout.get("envelope_wired", false)) and bool(roles.get("split", false)) and bool(cast.get("staff_opaque", false)) and bool(layout.get("stations_bounded", false)) and bool(report.get("stations_after_patrol", false)) and not bool(camera.get("opposing_pan", true)) and bool(camera.get("follows_or_locked", false)) and bool(layout.get("kitchen_l", false)) and bool(layout.get("kitchen_worker", false)) and bool(layout.get("sidewalk_ring", false)) and bool(layout.get("ext_art_wired", false)) and bool(layout.get("kitchen_can_talk", false)) and bool(layout.get("bartender_top_left", false)) and bool(layout.get("bartender_off_stools", false)) and bool(layout.get("floor_checker", false)) and bool(layout.get("jada_tex_opaque", false))
	var smash_live: Dictionary = report.get("smash_live", {})
	var cast_after: Dictionary = report.get("cast_after", {})
	var after_clean := int(cast_after.get("lawyers", 1)) == 0 and int(cast_after.get("rivals", 1)) == 0 and int(cast_after.get("security", 1)) == 0 and int(cast_after.get("thieves", 1)) == 0
	var loop_ok := bool(report.get("is_live", false)) and bool(report.get("is_in_outburst", false)) and bool(outburst.get("full_extras", false)) and bool(outburst.get("has_swaps", false)) and bool(report.get("rec_dot", false)) and bool(smash.get("hook_present", false)) and bool(smash_live.get("broke", false)) and bool(outburst.get("debris_ok", false)) and bool(outburst.get("no_extra_stool", false)) and after_clean and bool(cast_after.get("staff_opaque", false))
	return {
		"art_sound": art,
		"layout_collision": layout_ok,
		"demo_loop": loop_ok,
		"all_pass": art and layout_ok and loop_ok,
	}


func _cam_zoom() -> float:
	var cam := level._game_camera()
	if cam:
		return cam.zoom.x
	return 0.0


func _hide_qc_overlays() -> void:
	## WASD flash sits on the screen center and reads as ghost Jada in close-ups.
	if level.flash_label:
		level.flash_label.visible = false
		level.flash_label.text = ""
	var banner := level.hud.get_node_or_null("Root/LevelBanner") as CanvasItem if level.hud else null
	if banner:
		banner.visible = false


func _shot(name: String) -> void:
	await RenderingServer.frame_post_draw
	var tex := get_viewport().get_texture()
	if tex == null:
		return
	var img := tex.get_image()
	if img:
		img.save_png(OUT_DIR + "/" + name + ".png")


func _crop_saved(src: String, dest: String, w: int, h: int, up: int) -> void:
	var img := Image.new()
	if img.load(OUT_DIR + "/" + src + ".png") != OK:
		return
	w = mini(w, img.get_width())
	h = mini(h, img.get_height())
	var cx := img.get_width() / 2
	var cy := img.get_height() / 2 - up
	## Prefer the maroon hair/skirt cluster so the crop is Jada, not empty floor.
	var sx := 0
	var sy := 0
	var sn := 0
	for y in range(0, img.get_height(), 2):
		for x in range(0, img.get_width(), 2):
			var c := img.get_pixel(x, y)
			if c.r > 0.22 and c.r < 0.55 and c.g < 0.22 and c.b < 0.28 and c.r > c.g + 0.08:
				sx += x
				sy += y
				sn += 1
	if sn > 20:
		cx = sx / sn
		cy = sy / sn
	var x0 := clampi(cx - w / 2, 0, img.get_width() - w)
	var y0 := clampi(cy - h / 2, 0, img.get_height() - h)
	var cut := img.get_region(Rect2i(x0, y0, w, h))
	cut.save_png(OUT_DIR + "/" + dest + ".png")


func _shot_ring_proof(report: Dictionary) -> void:
	## Full diner plus a close-up of each corner and each window run.
	var diner := level as Node
	var entries: Array = []
	if diner and diner.has_method("wall_ring_entries"):
		entries = diner.call("wall_ring_entries")
	var fails: PackedStringArray = PackedStringArray()
	if diner and diner.has_method("_wall_join_failures"):
		fails = diner.call("_wall_join_failures", entries)
	var fail_list: Array = []
	for msg in fails:
		fail_list.append(str(msg))
	report["ring_sprites"] = entries.size()
	report["ring_join_ok"] = fail_list.is_empty() and entries.size() > 0
	report["ring_join_fails"] = fail_list
	var dump := {"sprites": [], "fails": fail_list, "ok": report["ring_join_ok"]}
	for e in entries:
		var tl: Vector2 = e["tl"]
		var sz: Vector2 = e["size"]
		dump["sprites"].append({
			"name": e["name"],
			"tl": [tl.x, tl.y],
			"size": [sz.x, sz.y],
			"scale": [e["scale"].x, e["scale"].y],
			"centered": e["centered"],
			"flip_h": e["flip_h"],
			"rot": e["rot"],
			"filter": e["filter"],
		})
	var wf := FileAccess.open(OUT_DIR + "/wall_ring_measure.json", FileAccess.WRITE)
	if wf:
		wf.store_string(JSON.stringify(dump, "\t"))
		wf.close()
	await _shot("ring_diner_full")
	report["shots"].append("ring_diner_full")
	await _shot_world("ring_corner_north", _ring_aim(entries, ["corner_north"]), 2.4)
	await _shot_world("ring_corner_east", _ring_aim(entries, ["corner_east"]), 2.4)
	await _shot_world("ring_corner_south", _ring_aim(entries, ["corner_south"]), 2.4)
	await _shot_world("ring_corner_west", _ring_aim(entries, ["corner_west"]), 2.4)
	await _shot_world("ring_windows_ne", _ring_aim(entries, ["ne_solid", "ne_window"]), 1.7)
	await _shot_world("ring_windows_nw", _ring_aim(entries, ["nw_solid", "nw_window"]), 1.7)
	report["shots"].append("ring_corner_north")
	report["shots"].append("ring_corner_east")
	report["shots"].append("ring_corner_south")
	report["shots"].append("ring_corner_west")
	report["shots"].append("ring_windows_ne")
	report["shots"].append("ring_windows_nw")


func _ring_aim(entries: Array, wanted: Array) -> Vector2:
	var acc := Vector2.ZERO
	var n := 0
	for e in entries:
		if not wanted.has(str(e["name"])):
			continue
		var tl: Vector2 = e["tl"]
		var sz: Vector2 = e["size"]
		acc += tl + sz * 0.5
		n += 1
	if n == 0:
		return level.venue_camera_center
	return acc / float(n)


func _shot_world(name: String, local: Vector2, zoom: float) -> void:
	var cam := level._game_camera()
	if cam == null:
		await _shot(name)
		return
	var saved_center: Vector2 = level.venue_camera_center
	var saved_zoom := cam.zoom
	level.venue_camera_center = level.world.to_global(local)
	cam.zoom = Vector2(zoom, zoom)
	level._apply_venue_camera()
	await get_tree().process_frame
	await get_tree().process_frame
	await _shot(name)
	level.venue_camera_center = saved_center
	cam.zoom = saved_zoom
	level._apply_venue_camera()
	await get_tree().process_frame


func _shot_zoom(name: String, cell: Vector2i, zoom: float) -> void:
	var cam := level._game_camera()
	if cam == null:
		await _shot(name)
		return
	var saved_center: Vector2 = level.venue_camera_center
	var saved_zoom := cam.zoom
	var local: Vector2 = IsoHelper.grid_to_world(cell.x, cell.y)
	if level.has_method("_cell_world"):
		local = level.call("_cell_world", cell.x, cell.y)
	level.venue_camera_center = level.world.to_global(local)
	cam.zoom = Vector2(zoom, zoom)
	level._apply_venue_camera()
	if level.has_method("_sync_city_plate"):
		level._sync_city_plate()
	await get_tree().process_frame
	await get_tree().process_frame
	await _shot(name)
	level.venue_camera_center = saved_center
	cam.zoom = saved_zoom
	level._apply_venue_camera()
	await get_tree().process_frame


func _shot_jada_opaque(name: String) -> void:
	var player := level.player
	if player == null:
		await _shot(name)
		return
	var saved := player.global_position
	if level.has_method("_cell_world"):
		player.global_position = level.world.to_global(level.call("_cell_world", 5, 5))
	player.velocity = Vector2.ZERO
	player.move_target = Vector2.INF
	player.facing = "se"
	if player.has_method("force_opaque"):
		player.force_opaque()
	## Walk SE uses the dark tank; idle cream-on-cream reads as a ghost close-up.
	if player.sprite and player.sprite.sprite_frames and player.sprite.sprite_frames.has_animation("walk_se"):
		player.sprite.play("walk_se")
		player.sprite.frame = 0
		player.sprite.pause()
	elif player.has_method("_play_locomotion"):
		player.call("_play_locomotion", false)
	await _shot_zoom(name, Vector2i(5, 5), 3.4)
	_crop_saved(name, name + "_crop", 200, 260, 50)
	await _shot_zoom(name + "_legs", Vector2i(5, 5), 5.2)
	_crop_saved(name + "_legs", name + "_legs_crop", 220, 280, 30)
	_save_jada_frame(name + "_tex")
	player.global_position = saved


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
