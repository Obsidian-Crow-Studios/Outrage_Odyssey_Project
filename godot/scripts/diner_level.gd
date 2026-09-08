extends LevelBase

## Pass 2 diner kit: floors/walls + intact furniture + broken outburst + Jada.

const FLOOR_W := 12
const FLOOR_H := 12
const DOOR_X := 5
const SERVICE_Y := 3

# Same diamond as intact tiles. Debris must stay inside that cell.
const SWAP_1TO1 := {
	"booth_double_se": "booth_double_broken",
	"booth_single_se": "booth_single_broken",
	"table_empty": "table_cracked",
	"table_condiments": "table_cracked",
	"counter_l_se": "counter_l_broken",
	"counter_se": "counter_broken",
	"register": "register_broken",
	"hatch_se": "hatch_broken",
}

# New silhouettes — spawn as extras. Do not replace the intact cell.
const EXTRA_OUTBURST := [
	"table_toppled",
	"chair_fallen",
	"stool_snapped",
	"glass_shatter",
	"plate_spill",
	"cup_spill",
	"menu_flat",
	"plant_dumped",
]

const SOLID_PROPS := [
	"booth_double_se", "booth_single_se", "table_empty", "table_condiments",
	"counter_l_se", "counter_se", "register", "hatch_se", "trash", "plant",
]


func _ready() -> void:
	super._ready()
	GameAudio.play_venue(1)
	_build_diner()
	_frame_venue_camera()
	_flash("WASD move · click staff/loot · E interact", Color.WHITE)

	var banner := hud.get_node_or_null("Root/LevelBanner") as Label
	if banner:
		banner.text = "EP 01 — DINER"
		banner.visible = true
		var tw := create_tween()
		tw.tween_interval(5.0)
		tw.tween_property(banner, "modulate:a", 0.0, 0.4)
		tw.tween_callback(banner.hide)

	if _want_qc_capture():
		# Load by path so a QC script parse error cannot block F5 diner.
		var cap_script := load("res://scripts/qc_capture.gd") as GDScript
		if cap_script:
			var cap := cap_script.new() as Node
			add_child(cap)
			if cap.has_method("run"):
				cap.call("run", self)


func _want_qc_capture() -> bool:
	if OS.get_environment("OO_CAPTURE") == "1":
		return true
	for arg in OS.get_cmdline_user_args():
		if arg == "--oo-capture":
			return true
	return false


func _frame_venue_camera() -> void:
	var cam := _game_camera()
	if cam == null:
		return
	var min_p := Vector2(INF, INF)
	var max_p := Vector2(-INF, -INF)
	for gy in FLOOR_H:
		for gx in FLOOR_W:
			var p := world.to_global(_cell_world(gx, gy))
			min_p.x = minf(min_p.x, p.x)
			min_p.y = minf(min_p.y, p.y)
			max_p.x = maxf(max_p.x, p.x)
			max_p.y = maxf(max_p.y, p.y)
	# Walls / character heads. Keep padding tight; iso AABB has empty corners
	# so we zoom a bit past fit so the diner fills 16:9 instead of sitting in a void.
	min_p += Vector2(-14, -48)
	max_p += Vector2(14, 22)
	var size := max_p - min_p
	var vp := get_viewport_rect().size
	if vp.x < 8.0 or vp.y < 8.0:
		vp = Vector2(1280, 720)
	var fit := minf(vp.x / maxf(size.x, 1.0), vp.y / maxf(size.y, 1.0))
	var zoom := clampf(fit * 1.28, 1.85, 2.35)
	cam.zoom = Vector2(zoom, zoom)
	cam.position_smoothing_enabled = false
	cam.limit_left = int(min_p.x)
	cam.limit_top = int(min_p.y)
	cam.limit_right = int(max_p.x)
	cam.limit_bottom = int(max_p.y)
	cam.limit_smoothed = false
	venue_camera_center = (min_p + max_p) * 0.5
	_apply_venue_camera()


func _build_diner() -> void:
	world.position = Vector2(0, 0)
	var floor_layer := world.get_node_or_null("Floor") as TileMapLayer
	if floor_layer and _try_fill_floor_layer(floor_layer):
		pass
	else:
		_build_polygon_floor()
	_place_enclosure()
	_place_furniture()
	_spawn_cast()


# Art Director names that are not the sliced filenames.
const TILE_ALIASES := {
	"booth_double_torn": "booth_double_broken",
	"booth_single_torn": "booth_single_broken",
	"stool_tipped": "stool_snapped",
	"register_open": "register_broken",
	"vent_block": "block_broken",
}


func _tex(tile_id: String) -> Texture2D:
	var folders := PackedStringArray([
		"res://assets/tiles/diner/",
		"res://assets/tiles/",
		"res://assets/props/",
	])
	var names := PackedStringArray([tile_id])
	if TILE_ALIASES.has(tile_id):
		names.append(str(TILE_ALIASES[tile_id]))
	for key in TILE_ALIASES:
		if str(TILE_ALIASES[key]) == tile_id:
			names.append(str(key))
	for folder in folders:
		for i in names.size():
			var path: String = folder + names[i] + ".png"
			if ResourceLoader.exists(path):
				var loaded := load(path) as Texture2D
				if loaded:
					return loaded
	return null


func _has_tex(tile_id: String) -> bool:
	return _tex(tile_id) != null


func _try_fill_floor_layer(layer: TileMapLayer) -> bool:
	var tileset := _make_iso_tileset()
	if tileset.get_source_count() < 1:
		return false
	layer.tile_set = tileset
	layer.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	var n := tileset.get_source_count()
	var id_a := 0
	var id_b := 1 if n > 1 else 0
	var id_walk := 2 if n > 2 else id_b
	var id_mat := 3 if n > 3 else id_a
	var id_dirty := 4 if n > 4 else id_a
	for gy in FLOOR_H:
		for gx in FLOOR_W:
			var src_id := id_a if (gx + gy) % 2 == 0 else id_b
			if gy <= 2:
				src_id = id_b  # kitchen / service cream
			if gx == DOOR_X:
				src_id = id_b  # door aisle
			if gy == SERVICE_Y:
				src_id = id_b
			if gx == 8 and gy == 1:
				src_id = id_dirty
			if gx == DOOR_X and gy >= FLOOR_H - 2:
				src_id = id_mat
			layer.set_cell(Vector2i(gx, gy), src_id, Vector2i(0, 0))
	if n > 2 and _has_tex("floor_sidewalk"):
		for gx in range(DOOR_X - 1, DOOR_X + 2):
			layer.set_cell(Vector2i(gx, FLOOR_H), id_walk, Vector2i(0, 0))
	return true


func _make_iso_tileset() -> TileSet:
	var tileset := TileSet.new()
	tileset.tile_shape = TileSet.TILE_SHAPE_ISOMETRIC
	tileset.tile_layout = TileSet.TILE_LAYOUT_DIAMOND_DOWN
	tileset.tile_offset_axis = TileSet.TILE_OFFSET_AXIS_HORIZONTAL
	tileset.tile_size = Vector2i(IsoHelper.TILE_W, IsoHelper.TILE_H)
	var ids := ["floor_a", "floor_b", "floor_sidewalk", "floor_mat", "floor_dirty"]
	for i in ids.size():
		var tex := _tex(ids[i])
		if tex == null:
			continue
		var src := TileSetAtlasSource.new()
		src.texture = tex
		src.texture_region_size = Vector2i(IsoHelper.TILE_W, IsoHelper.TILE_H)
		src.create_tile(Vector2i(0, 0))
		tileset.add_source(src, i)
	return tileset


func _build_polygon_floor() -> void:
	var floor_root := Node2D.new()
	floor_root.name = "IsoFloor"
	floor_root.z_index = -10
	world.add_child(floor_root)
	for gy in FLOOR_H:
		for gx in FLOOR_W:
			var tile := IsoHelper.make_floor_tile((gx + gy) % 2 == 0)
			tile.position = IsoHelper.grid_to_world(gx, gy)
			floor_root.add_child(tile)


func _place_enclosure() -> void:
	var props := world.get_node_or_null("Actors") as Node2D
	if props == null:
		props = Node2D.new()
		props.name = "Actors"
		props.y_sort_enabled = true
		world.add_child(props)

	_place_wall(props, "wall_corner_in", 0, 0, false, true)
	_place_wall(props, "wall_corner_in", FLOOR_W - 1, 0, true, true)
	for gx in range(1, FLOOR_W - 1):
		if gx in [2, 4, 8, 10]:
			_place_wall(props, "window_se", gx, 0, false, true)
		else:
			_place_wall(props, "wall_se", gx, 0, false, true)

	for gy in range(1, FLOOR_H):
		_place_wall(props, "wall_sw", 0, gy, false, true)
		_place_wall(props, "wall_sw", FLOOR_W - 1, gy, false, true)

	for gx in range(1, FLOOR_W - 1):
		if gx == DOOR_X:
			_place_wall(props, "door_se", gx, FLOOR_H - 1, false, false)
		else:
			_place_wall(props, "wall_se", gx, FLOOR_H - 1, false, true)
	_place_wall(props, "wall_corner_out", 0, FLOOR_H - 1, false, true)
	_place_wall(props, "wall_corner_out", FLOOR_W - 1, FLOOR_H - 1, true, true)


func _place_furniture() -> void:
	var props := world.get_node_or_null("Actors") as Node2D
	if props == null:
		return

	# Kitchen / pass: L-counter, straight, register, hatch. Stools on the guest side.
	_place_prop(props, "counter_l_se", 2, 1, false, true)
	_place_prop(props, "counter_se", 4, 1, false, true)
	_place_prop(props, "register", 6, 1, false, true)
	_place_prop(props, "hatch_se", 8, 1, false, true)
	_place_prop(props, "trash", 10, 1, false, true)
	_place_prop(props, "stool", 3, 2, false, false)
	_place_prop(props, "stool", 4, 2, false, false)
	_place_prop(props, "stool", 5, 2, false, false)
	_place_prop(props, "stool", 6, 2, false, false)

	# Left booth run (SE) + 2-tops.
	_place_prop(props, "booth_double_se", 1, 5, false, true)
	_place_prop(props, "table_empty", 2, 5, false, true)
	_place_prop(props, "chair_se", 3, 5, false, false)
	_place_prop(props, "plate", 2, 5, false, false, Vector2(-4, -10))
	_place_prop(props, "glass", 2, 5, false, false, Vector2(8, -6))

	_place_prop(props, "booth_double_se", 1, 7, false, true)
	_place_prop(props, "table_condiments", 2, 7, false, true)
	_place_prop(props, "chair_se", 3, 7, false, false)
	_place_prop(props, "cup", 2, 7, false, false, Vector2(0, -8))

	# Right booth run (SW twins via flip_h).
	_place_prop(props, "booth_double_se", 10, 5, true, true)
	_place_prop(props, "table_empty", 9, 5, true, true)
	_place_prop(props, "chair_se", 8, 5, true, false)
	_place_prop(props, "plate", 9, 5, true, false, Vector2(4, -8))

	_place_prop(props, "booth_single_se", 10, 7, true, true)
	_place_prop(props, "table_condiments", 9, 7, true, true)
	_place_prop(props, "chair_se", 8, 7, true, false)

	# Center 2-tops — leave the door aisle (gx 5) clear.
	_place_prop(props, "table_empty", 6, 6, false, true)
	_place_prop(props, "chair_se", 6, 7, false, false)
	_place_prop(props, "chair_se", 7, 6, true, false)
	_place_prop(props, "cup", 6, 6, false, false, Vector2(0, -8))

	_place_prop(props, "table_empty", 7, 8, false, true)
	_place_prop(props, "chair_se", 7, 9, false, false)
	_place_prop(props, "chair_se", 8, 8, true, false)
	_place_prop(props, "glass", 7, 8, false, false, Vector2(2, -6))

	# Decor
	_place_prop(props, "plant", 1, 9, false, true)
	_place_prop(props, "plant", 10, 9, true, true)
	_place_prop(props, "menu_sign", 4, 10, false, false)


func _place_wall(parent: Node2D, tile_id: String, gx: int, gy: int, flip: bool, solid: bool) -> void:
	var spr := _make_sprite(tile_id, gx, gy, flip, Vector2.ZERO)
	if spr == null:
		return
	parent.add_child(spr)
	if solid:
		_add_blocker(parent, gx, gy, 20.0)


func _place_prop(parent: Node2D, tile_id: String, gx: int, gy: int, flip: bool, solid: bool, extra := Vector2.ZERO) -> Sprite2D:
	var spr := _make_sprite(tile_id, gx, gy, flip, extra)
	if spr == null:
		return null
	spr.add_to_group("prop")
	spr.set_meta("tile_id", tile_id)
	spr.set_meta("flip", flip)
	spr.set_meta("gx", gx)
	spr.set_meta("gy", gy)
	parent.add_child(spr)
	if solid or tile_id in SOLID_PROPS:
		_add_blocker(parent, gx, gy, 11.0)
	return spr


func _make_sprite(tile_id: String, gx: int, gy: int, flip: bool, extra: Vector2) -> Sprite2D:
	var tex := _tex(tile_id)
	if tex == null:
		return null
	var sprite := Sprite2D.new()
	sprite.texture = tex
	sprite.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	sprite.centered = true
	sprite.flip_h = flip
	_apply_footprint_offset(sprite, tex)
	sprite.position = _cell_world(gx, gy) + extra
	sprite.y_sort_enabled = true
	sprite.z_index = 0
	if tile_id in ["plate", "glass", "cup"]:
		sprite.scale = Vector2(0.42, 0.42)
	return sprite


func _add_blocker(parent: Node2D, gx: int, gy: int, radius: float) -> void:
	# Keep the door opening and the guest-side service lane walkable.
	# Do not punch a hole through the back wall along the door column.
	if gx == DOOR_X and gy >= FLOOR_H - 2:
		return
	if gy == SERVICE_Y and gx > 0 and gx < FLOOR_W - 1:
		return
	var body := StaticBody2D.new()
	body.collision_layer = 2
	body.collision_mask = 0
	body.position = _cell_world(gx, gy)
	var shape := CollisionShape2D.new()
	var circle := CircleShape2D.new()
	circle.radius = radius
	shape.shape = circle
	body.add_child(shape)
	parent.add_child(body)


func _apply_footprint_offset(sprite: Sprite2D, tex: Texture2D) -> void:
	var h := tex.get_height()
	sprite.offset = Vector2(0.0, IsoHelper.TILE_H * 0.5 - h * 0.5)


func _destroy_props() -> void:
	# Jada Outburst: 1:1 texture swaps + extra smash props, with punch/flash juice.
	var smashed := false
	for n in get_tree().get_nodes_in_group("prop"):
		if not (n is Sprite2D):
			continue
		var spr := n as Sprite2D
		if bool(spr.get_meta("outburst_extra", false)):
			continue
		if bool(spr.get_meta("swapped", false)):
			continue
		var tile_id := str(spr.get_meta("tile_id", ""))
		if not SWAP_1TO1.has(tile_id):
			continue
		var broken_id: String = SWAP_1TO1[tile_id]
		var tex := _tex(broken_id)
		if tex == null:
			continue
		_smash_swap(spr, tex, broken_id)
		gain_clout(15, "chaos clip")
		smashed = true
	if _scatter_outburst_extras() > 0:
		smashed = true
	if smashed:
		GameAudio.play("outburst_smash")
		_shake_camera(7.0, 0.28)


func _smash_swap(spr: Sprite2D, tex: Texture2D, broken_id: String) -> void:
	spr.set_meta("tile_id", broken_id)
	spr.set_meta("swapped", true)
	var tw := create_tween()
	tw.set_parallel(false)
	tw.tween_property(spr, "scale", Vector2(1.2, 1.2), 0.05)
	tw.tween_callback(func():
		if not is_instance_valid(spr):
			return
		spr.texture = tex
		_apply_footprint_offset(spr, tex)
		spr.modulate = Color(1.6, 1.6, 1.6)
	)
	tw.tween_property(spr, "scale", Vector2(1.0, 1.0), 0.14).set_trans(Tween.TRANS_BOUNCE).set_ease(Tween.EASE_OUT)
	tw.parallel().tween_property(spr, "modulate", Color.WHITE, 0.16)


func _scatter_outburst_extras() -> int:
	var props := world.get_node_or_null("Actors") as Node2D
	if props == null:
		return 0
	var cell := _world_to_cell(world.to_local(player.global_position))
	var pool: Array = EXTRA_OUTBURST.duplicate()
	pool.shuffle()
	var offsets: Array[Vector2i] = [
		Vector2i(-1, 0), Vector2i(1, 0), Vector2i(0, 1), Vector2i(0, -1),
		Vector2i(-1, 1), Vector2i(1, -1), Vector2i(-2, 1), Vector2i(2, -1),
	]
	var spawned := 0
	for off in offsets:
		if spawned >= 5 or pool.is_empty():
			break
		var gx: int = cell.x + off.x
		var gy: int = cell.y + off.y
		if not _can_scatter_at(gx, gy):
			continue
		var extra_id: String = str(pool.pop_front())
		if not _has_tex(extra_id):
			continue
		var spr := _place_prop(props, extra_id, gx, gy, gx >= int(FLOOR_W / 2.0), false)
		if spr:
			spr.set_meta("outburst_extra", true)
			spr.scale = Vector2(0.2, 0.2)
			var tw := create_tween()
			tw.tween_property(spr, "scale", Vector2(1.0, 1.0), 0.18).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
			gain_clout(15, "chaos clip")
			spawned += 1
	return spawned


func _can_scatter_at(gx: int, gy: int) -> bool:
	if gx <= 0 or gy <= 0 or gx >= FLOOR_W - 1 or gy >= FLOOR_H - 1:
		return false
	if gx == DOOR_X or gy == SERVICE_Y:
		return false
	return true


func _world_to_cell(local_pos: Vector2) -> Vector2i:
	var layer := world.get_node_or_null("Floor") as TileMapLayer
	if layer and layer.tile_set:
		return layer.local_to_map(local_pos)
	var gx := int(round((local_pos.x / (IsoHelper.TILE_W * 0.5) + local_pos.y / (IsoHelper.TILE_H * 0.5)) * 0.5))
	var gy := int(round((local_pos.y / (IsoHelper.TILE_H * 0.5) - local_pos.x / (IsoHelper.TILE_W * 0.5)) * 0.5))
	return Vector2i(gx, gy)


func _spawn_cast() -> void:
	var waiter_a := _add_npc(GameNPC.Kind.WAITER, _cell_world(4, 4))
	waiter_a.facing = "se"
	waiter_a.set_patrol(_patrol_world([
		Vector2i(3, 4), Vector2i(8, 4), Vector2i(8, 6), Vector2i(3, 6),
	]))
	var waiter_b := _add_npc(GameNPC.Kind.WAITER, _cell_world(7, 4))
	waiter_b.facing = "sw"
	waiter_b.set_patrol(_patrol_world([
		Vector2i(9, 4), Vector2i(4, 4), Vector2i(4, 7), Vector2i(9, 7),
	]))
	var manager := _add_npc(GameNPC.Kind.MANAGER, _cell_world(6, 3))
	manager.max_interactions = 3
	manager.facing = "se"
	manager.set_patrol(_patrol_world([
		Vector2i(4, 3), Vector2i(8, 3), Vector2i(7, 3), Vector2i(5, 3),
	]))
	var rival := _add_npc(GameNPC.Kind.RIVAL, _cell_world(10, 8))
	rival.facing = "sw"
	rival.set_patrol(_patrol_world([
		Vector2i(10, 8), Vector2i(8, 9), Vector2i(10, 10), Vector2i(9, 8),
	]))

	_spawn_loot(_cell_world(2, 5), 15, "Fries")
	_spawn_loot(_cell_world(6, 6), 25, "Drink")
	_spawn_loot(_cell_world(9, 5), 40, "Tip Jar")

	player.global_position = world.to_global(_cell_world(DOOR_X, 8))


func _patrol_world(cells: Array) -> Array[Vector2]:
	var points: Array[Vector2] = []
	for cell in cells:
		var c: Vector2i = cell
		points.append(world.to_global(_cell_world(c.x, c.y)))
	return points


func _cell_world(gx: int, gy: int) -> Vector2:
	var layer := world.get_node_or_null("Floor") as TileMapLayer
	if layer and layer.tile_set:
		return layer.map_to_local(Vector2i(gx, gy))
	return IsoHelper.grid_to_world(gx, gy)


func _add_npc(kind: GameNPC.Kind, local_pos: Vector2) -> GameNPC:
	var scene := preload("res://scenes/npc.tscn")
	var npc: GameNPC = scene.instantiate()
	npc.kind = kind
	npc.position = local_pos
	npc.z_index = 0
	npc.add_to_group("npc")
	if kind == GameNPC.Kind.SECURITY:
		npc.add_to_group("security")
	if kind == GameNPC.Kind.RIVAL:
		npc.add_to_group("rival")
	npc.input_pickable = true
	world.get_node("Actors").add_child(npc)
	return npc
