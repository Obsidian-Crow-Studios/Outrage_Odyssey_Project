extends LevelBase

## Diner enclosure from shipped Pass 2 floors + iso walls.
## Furniture is not approved — no booths/tables. Jada stays TEMP.

const FLOOR_W := 12
const FLOOR_H := 12
const DOOR_X := 5
const WINDOW_X := 3


func _ready() -> void:
	super._ready()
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
