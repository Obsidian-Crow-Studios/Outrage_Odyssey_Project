extends LevelBase

## Pass 2 camera lock (2:1 diamond TileMap). Bitmaps here are TEMP stand-ins.
## Pass 1 3/4 sheets are not the diner look — wait for Pass 2 tiles / Jada.

const FLOOR_W := 12
const FLOOR_H := 12
const DOOR_X := 5


func _ready() -> void:
	super._ready()
	_build_diner()
	_flash("WASD move · click staff/loot · E interact", Color.WHITE)

	var banner := hud.get_node_or_null("Root/LevelBanner") as Label
	if banner:
		banner.text = "Diner — Level 1 (TEMP tiles)"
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

	_place_structure()
	_spawn_cast()


func _try_fill_floor_layer(layer: TileMapLayer) -> bool:
	var tileset := _make_iso_tileset()
	if tileset.get_source_count() < 1:
		return false
	layer.tile_set = tileset
	layer.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	for gy in FLOOR_H:
		for gx in FLOOR_W:
			var src_id := 0 if (gx + gy) % 2 == 0 else mini(1, tileset.get_source_count() - 1)
			if gx == DOOR_X and gy == FLOOR_H - 1 and TileCatalog.has_tile("floor_mat"):
				# Mat sits as a prop so the floor cell stays a diamond.
				layer.set_cell(Vector2i(gx, gy), src_id, Vector2i(0, 0))
			else:
				layer.set_cell(Vector2i(gx, gy), src_id, Vector2i(0, 0))
	return true


func _make_iso_tileset() -> TileSet:
	var tileset := TileSet.new()
	tileset.tile_shape = TileSet.TILE_SHAPE_ISOMETRIC
	tileset.tile_layout = TileSet.TILE_LAYOUT_DIAMOND_DOWN
	tileset.tile_offset_axis = TileSet.TILE_OFFSET_AXIS_HORIZONTAL
	tileset.tile_size = Vector2i(IsoHelper.TILE_W, IsoHelper.TILE_H)
	var ids := ["floor_a", "floor_b"]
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


func _place_structure() -> void:
	var props := world.get_node_or_null("Props") as Node2D
	if props == null:
		props = Node2D.new()
		props.name = "Props"
		props.y_sort_enabled = true
		world.add_child(props)

	# Perimeter wall slots. Entrance is toward camera (high gy).
	for gx in FLOOR_W:
		if gx == DOOR_X:
			_place_prop(props, "door", gx, 0, 3, Color(0.28, 0.18, 0.12))
		else:
			_place_prop(props, "wall_center", gx, 0, 3, Color(0.32, 0.24, 0.18))
	for gy in range(1, FLOOR_H):
		_place_prop(props, "wall_left", 0, gy, 3, Color(0.32, 0.24, 0.18))
		_place_prop(props, "wall_right", FLOOR_W - 1, gy, 3, Color(0.32, 0.24, 0.18))

	# Service counter along the back wall, door-aligned gap kept clear.
	for gx in range(2, 10):
		var id := "counter_end" if gx == 2 or gx == 9 else "counter"
		_place_prop(props, id, gx, 2, 2, Color(0.35, 0.22, 0.14))
	_place_prop(props, "register", 8, 2, 4, Color(0.42, 0.42, 0.45))

	# Booths: seat / table / seat clusters down the aisle.
	for i in 3:
		var bx := 3 + i * 3
		_place_prop(props, "booth_left", bx, 6, 2, Color(0.55, 0.16, 0.16))
		_place_prop(props, "booth_table", bx + 1, 6, 2, Color(0.4, 0.25, 0.12))
		_place_prop(props, "booth_right", bx + 1, 7, 2, Color(0.55, 0.16, 0.16))

	_place_prop(props, "floor_mat", DOOR_X, FLOOR_H - 1, 1, Color(0.28, 0.18, 0.10))


func _place_prop(parent: Node2D, tile_id: String, gx: int, gy: int, z: int, fallback: Color) -> void:
	var pos := _cell_world(gx, gy)
	var tex := TileCatalog.texture(tile_id)
	if tex:
		var sprite := Sprite2D.new()
		sprite.texture = tex
		sprite.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
		sprite.position = pos
		sprite.z_index = z
		sprite.centered = true
		# Pixel tiles stay chunky; larger TEMP sheets are left at native size.
		if tex.get_size().y <= 96.0:
			sprite.scale = Vector2(2, 2)
		sprite.add_to_group("prop")
		parent.add_child(sprite)
		return
	var diamond := IsoHelper.make_diamond(fallback, 56, 28)
	diamond.position = pos
	diamond.z_index = z
	diamond.add_to_group("prop")
	parent.add_child(diamond)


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
