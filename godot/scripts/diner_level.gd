extends LevelBase

## Placeholder isometric diner. Swap in real TileMaps / character sheets later.


func _ready() -> void:
	super._ready()
	_build_iso_floor()
	_spawn_diner()
	_flash("WASD move · click staff/loot · E interact", Color.WHITE)

	var banner := hud.get_node_or_null("Root/LevelBanner") as Label
	if banner:
		banner.text = "Diner — Level 1 (iso placeholder)"
		banner.visible = true
		var tw := create_tween()
		tw.tween_interval(5.0)
		tw.tween_property(banner, "modulate:a", 0.0, 0.4)
		tw.tween_callback(banner.hide)


func _build_iso_floor() -> void:
	var floor_root := Node2D.new()
	floor_root.name = "IsoFloor"
	floor_root.z_index = -10
	world.add_child(floor_root)

	# 12x12 diamond grid — warm diner checkerboard
	for gy in 12:
		for gx in 12:
			var tile := IsoHelper.make_floor_tile((gx + gy) % 2 == 0)
			tile.position = IsoHelper.grid_to_world(gx, gy)
			floor_root.add_child(tile)

	# Counter strip (darker diamonds)
	for gx in 8:
		var counter := IsoHelper.make_diamond(Color(0.35, 0.22, 0.14), 64, 32)
		counter.position = IsoHelper.grid_to_world(gx + 2, 2)
		counter.z_index = 1
		counter.add_to_group("prop")
		floor_root.add_child(counter)


func _spawn_diner() -> void:
	# Booth / table placeholders (simple diamonds you can replace with tilesets)
	for i in 4:
		var table := IsoHelper.make_diamond(Color(0.4, 0.25, 0.12), 48, 24)
		table.position = IsoHelper.grid_to_world(3 + i * 2, 6)
		table.z_index = 2
		table.add_to_group("prop")
		world.add_child(table)

	# Origin offset so the grid sits centered under the camera
	world.position = Vector2(640, 180)

	_add_npc(GameNPC.Kind.WAITER, IsoHelper.grid_to_world(4, 5))
	_add_npc(GameNPC.Kind.WAITER, IsoHelper.grid_to_world(7, 5))
	var manager := _add_npc(GameNPC.Kind.MANAGER, IsoHelper.grid_to_world(5, 3))
	manager.max_interactions = 3

	_spawn_loot(IsoHelper.grid_to_world(3, 7), 15, "Fries")
	_spawn_loot(IsoHelper.grid_to_world(6, 7), 25, "Drink")
	_spawn_loot(IsoHelper.grid_to_world(8, 4), 40, "Tip Jar")

	# Player starts on the floor grid (world already offset)
	player.global_position = world.to_global(IsoHelper.grid_to_world(5, 8))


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
