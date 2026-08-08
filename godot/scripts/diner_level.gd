extends LevelBase


func _ready() -> void:
	super._ready()
	_spawn_diner()
	_flash("Tap staff · A/D or click to move · E to interact", Color.WHITE)

	var banner := hud.get_node("Root/LevelBanner") as Label
	if banner:
		banner.text = "Diner — Level 1"
		banner.visible = true
		var tw := create_tween()
		tw.tween_interval(5.0)
		tw.tween_property(banner, "modulate:a", 0.0, 0.4)
		tw.tween_callback(banner.hide)


func _spawn_diner() -> void:
	# Tables / props
	for i in 4:
		var table := ColorRect.new()
		table.size = Vector2(70, 40)
		table.color = Color(0.45, 0.28, 0.12)
		table.position = Vector2(220 + i * 90, 1080)
		table.add_to_group("prop")
		world.add_child(table)

	_add_npc(GameNPC.Kind.WAITER, Vector2(400, 980))
	_add_npc(GameNPC.Kind.WAITER, Vector2(540, 980))
	var manager := _add_npc(GameNPC.Kind.MANAGER, Vector2(280, 980))
	manager.max_interactions = 3

	_spawn_loot(Vector2(460, 900), 15, "Fries")
	_spawn_loot(Vector2(560, 900), 25, "Drink")
	_spawn_loot(Vector2(220, 900), 40, "Tip Jar")


func _add_npc(kind: GameNPC.Kind, at: Vector2) -> GameNPC:
	var scene := preload("res://scenes/npc.tscn")
	var npc: GameNPC = scene.instantiate()
	npc.kind = kind
	npc.global_position = at
	npc.add_to_group("npc")
	if kind == GameNPC.Kind.SECURITY:
		npc.add_to_group("security")
	world.add_child(npc)
	return npc
