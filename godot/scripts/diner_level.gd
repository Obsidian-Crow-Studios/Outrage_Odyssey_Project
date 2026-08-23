extends LevelBase

## Pass 2 diner kit: floors/walls + intact furniture + broken outburst + Jada.

const FLOOR_W := 12
const FLOOR_H := 12
const DOOR_X := 5
const WINDOW_X := 3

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


func _ready() -> void:
	super._ready()
	GameAudio.play_bgm("bgm_venue_01_diner")
	_build_diner()
	_flash("WASD move · click staff/loot · E interact", Color.WHITE)

	var banner := hud.get_node_or_null("Root/LevelBanner") as Label
	if banner:
		banner.text = "Diner — Level 1"
		banner.visible = true
		var tw := create_tween()
		tw.tween_interval(5.0)
		tw.tween_property(banner, "modulate:a", 0.0, 0.4)
		tw.tween_callback(banner.hide)


func _build_diner() -> void:
	world.position = Vector2(640, 180)

	var floor_layer := world.get_node_or_null("Floor") as TileMapLayer
	if floor_layer and _try_fill_floor_layer(floor_layer):
		pass
	else:
		_build_polygon_floor()

	_place_enclosure()
	_place_furniture()
	_spawn_cast()


func _try_fill_floor_layer(layer: TileMapLayer) -> bool:
	var tileset := _make_iso_tileset()
	if tileset.get_source_count() < 1:
		return false
	layer.tile_set = tileset
	layer.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	for gy in FLOOR_H:
		for gx in FLOOR_W:
			var aisle := gx == DOOR_X or gy == 4
			var src_id := 1 if aisle and tileset.get_source_count() > 1 else 0
			if src_id >= tileset.get_source_count():
				src_id = 0
			layer.set_cell(Vector2i(gx, gy), src_id, Vector2i(0, 0))
	# Sidewalk just outside the entrance (toward camera).
	if TileCatalog.has_tile("floor_sidewalk") and tileset.get_source_count() > 2:
		for gx in range(DOOR_X - 1, DOOR_X + 2):
			layer.set_cell(Vector2i(gx, FLOOR_H), 2, Vector2i(0, 0))
	return true


func _make_iso_tileset() -> TileSet:
	var tileset := TileSet.new()
	tileset.tile_shape = TileSet.TILE_SHAPE_ISOMETRIC
	tileset.tile_layout = TileSet.TILE_LAYOUT_DIAMOND_DOWN
	tileset.tile_offset_axis = TileSet.TILE_OFFSET_AXIS_HORIZONTAL
	tileset.tile_size = Vector2i(IsoHelper.TILE_W, IsoHelper.TILE_H)
	var ids := ["floor_a", "floor_b", "floor_sidewalk"]
	for i in ids.size():
		var tex := TileCatalog.texture(ids[i])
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
	var props := world.get_node_or_null("Props") as Node2D
	if props == null:
		props = Node2D.new()
		props.name = "Props"
		props.y_sort_enabled = true
		world.add_child(props)

	# Back wall (SE faces) + inside corners. Door is on the camera-facing wall.
	_place_wall(props, "wall_corner_in", 0, 0, false)
	_place_wall(props, "wall_corner_in", FLOOR_W - 1, 0, true)
	for gx in range(1, FLOOR_W - 1):
		if gx == WINDOW_X:
			_place_wall(props, "window_se", gx, 0, false)
		else:
			_place_wall(props, "wall_se", gx, 0, false)

	# Side walls (SW faces).
	for gy in range(1, FLOOR_H):
		_place_wall(props, "wall_sw", 0, gy, false)
		_place_wall(props, "wall_sw", FLOOR_W - 1, gy, false)

	# Front wall toward camera: SE faces, doorway at DOOR_X (SE tile).
	for gx in range(1, FLOOR_W - 1):
		if gx == DOOR_X:
			_place_wall(props, "door_se", gx, FLOOR_H - 1, false)
		else:
			_place_wall(props, "wall_se", gx, FLOOR_H - 1, false)
	_place_wall(props, "wall_corner_out", 0, FLOOR_H - 1, false)
	_place_wall(props, "wall_corner_out", FLOOR_W - 1, FLOOR_H - 1, true)


func _place_furniture() -> void:
	var props := world.get_node_or_null("Props") as Node2D
	if props == null:
		return

	# Service counter along the back (SE). Hatch + register as separate modules.
	_place_prop(props, "counter_l_se", 2, 2, false, 4)
	_place_prop(props, "counter_se", 4, 2, false, 4)
	_place_prop(props, "register", 7, 2, false, 4)
	_place_prop(props, "hatch_se", 9, 1, false, 4)
	_place_prop(props, "stool", 4, 3, false, 5)
	_place_prop(props, "stool", 6, 3, false, 5)

	# Left booth (SE) + empty table; small props placed separately.
	_place_prop(props, "booth_double_se", 2, 6, false, 4)
	_place_prop(props, "table_empty", 3, 7, false, 4)
	_place_prop(props, "chair_se", 4, 7, false, 5)
	_place_prop(props, "plate", 3, 7, false, 6, Vector2(-4, -10))
	_place_prop(props, "glass", 3, 7, false, 6, Vector2(8, -6))

	# Right booth (SW twin via flip) + condiment table (not baked onto empties).
	_place_prop(props, "booth_double_se", 9, 6, true, 4)
	_place_prop(props, "table_condiments", 8, 7, true, 4)
	_place_prop(props, "chair_se", 8, 8, true, 5)

	# Center 2-top: empty table + chairs; cup as its own piece.
	_place_prop(props, "table_empty", 6, 6, false, 4)
	_place_prop(props, "chair_se", 6, 7, false, 5)
	_place_prop(props, "chair_se", 7, 6, true, 5)
	_place_prop(props, "cup", 6, 6, false, 6, Vector2(0, -8))

	# Single booth + stool near the right wall.
	_place_prop(props, "booth_single_se", 10, 4, true, 4)

	# Decor
	_place_prop(props, "trash", 10, 9, false, 4)
	_place_prop(props, "plant", 1, 9, false, 4)
	_place_prop(props, "menu_sign", 5, 11, false, 4)


func _place_wall(parent: Node2D, tile_id: String, gx: int, gy: int, flip: bool) -> void:
	var tex := TileCatalog.texture(tile_id)
	if tex == null:
		return
	var sprite := Sprite2D.new()
	sprite.texture = tex
	sprite.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	sprite.centered = true
	sprite.flip_h = flip
	# Footprint diamond sits in the bottom TILE_H of the wall canvas.
	var h := tex.get_height()
	sprite.offset = Vector2(0.0, IsoHelper.TILE_H * 0.5 - h * 0.5)
	sprite.position = _cell_world(gx, gy)
	sprite.z_index = 3
	sprite.y_sort_enabled = true
	parent.add_child(sprite)


func _place_prop(parent: Node2D, tile_id: String, gx: int, gy: int, flip: bool, z: int, extra := Vector2.ZERO) -> Sprite2D:
	var tex := TileCatalog.texture(tile_id)
	if tex == null:
		return null
	var sprite := Sprite2D.new()
	sprite.texture = tex
	sprite.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	sprite.centered = true
	sprite.flip_h = flip
	_apply_footprint_offset(sprite, tex)
	sprite.position = _cell_world(gx, gy) + extra
	sprite.z_index = z
	sprite.y_sort_enabled = true
	sprite.add_to_group("prop")
	sprite.set_meta("tile_id", tile_id)
	sprite.set_meta("flip", flip)
	parent.add_child(sprite)
	return sprite


func _apply_footprint_offset(sprite: Sprite2D, tex: Texture2D) -> void:
	var h := tex.get_height()
	sprite.offset = Vector2(0.0, IsoHelper.TILE_H * 0.5 - h * 0.5)


func _destroy_props() -> void:
	# Jada Outburst: 1:1 texture swaps + a few extra smash props. Keep the diner playable.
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
		var tex := TileCatalog.texture(broken_id)
		if tex == null:
			continue
		spr.texture = tex
		_apply_footprint_offset(spr, tex)
		spr.set_meta("tile_id", broken_id)
		spr.set_meta("swapped", true)
		gain_clout(15, "chaos clip")
		smashed = true
	if _scatter_outburst_extras() > 0:
		smashed = true
	if smashed:
		GameAudio.play("outburst_smash")


func _scatter_outburst_extras() -> int:
	var props := world.get_node_or_null("Props") as Node2D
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
		if not TileCatalog.has_tile(extra_id):
			continue
		# SE art; flip on the SW / right side of the room like door/window.
		var spr := _place_prop(props, extra_id, gx, gy, gx >= int(FLOOR_W / 2.0), 5)
		if spr:
			spr.set_meta("outburst_extra", true)
			gain_clout(15, "chaos clip")
			spawned += 1
	return spawned


func _can_scatter_at(gx: int, gy: int) -> bool:
	if gx <= 0 or gy <= 0 or gx >= FLOOR_W - 1 or gy >= FLOOR_H - 1:
		return false
	# Keep the door aisle and service lane clear.
	if gx == DOOR_X or gy == 4:
		return false
	return true


func _world_to_cell(local_pos: Vector2) -> Vector2i:
	var layer := world.get_node_or_null("Floor") as TileMapLayer
	if layer and layer.tile_set:
		return layer.local_to_map(local_pos)
	# Inverse of IsoHelper.grid_to_world.
	var gx := int(round((local_pos.x / (IsoHelper.TILE_W * 0.5) + local_pos.y / (IsoHelper.TILE_H * 0.5)) * 0.5))
	var gy := int(round((local_pos.y / (IsoHelper.TILE_H * 0.5) - local_pos.x / (IsoHelper.TILE_W * 0.5)) * 0.5))
	return Vector2i(gx, gy)


func _spawn_cast() -> void:
	_add_npc(GameNPC.Kind.WAITER, _cell_world(4, 5))
	_add_npc(GameNPC.Kind.WAITER, _cell_world(7, 5))
	var manager := _add_npc(GameNPC.Kind.MANAGER, _cell_world(5, 3))
	manager.max_interactions = 3

	_spawn_loot(_cell_world(3, 7), 15, "Fries")
	_spawn_loot(_cell_world(6, 7), 25, "Drink")
	_spawn_loot(_cell_world(8, 4), 40, "Tip Jar")

	player.global_position = world.to_global(_cell_world(5, 8))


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
	npc.z_index = 5
	npc.add_to_group("npc")
	if kind == GameNPC.Kind.SECURITY:
		npc.add_to_group("security")
	npc.input_pickable = true
	world.add_child(npc)
	return npc
