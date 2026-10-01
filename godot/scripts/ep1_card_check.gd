extends SceneTree

## Headless lock check: the diner play loop uses the frozen Ep1 interaction card.
## Run: godot --headless --path godot -s res://scripts/ep1_card_check.gd

var level: Node
var phase := "boot"
var elapsed := 0.0
var outburst_t0 := -1.0
var outburst_seen := false
var hp_hit := false
var feet: Dictionary = {}
var props_before: Array[Dictionary] = []


func _initialize() -> void:
	var packed: PackedScene = load("res://scenes/levels/diner.tscn")
	if packed == null:
		_fail("diner scene did not load")
		return
	level = packed.instantiate()
	root.add_child(level)
	phase = "play"


func _process(delta: float) -> bool:
	elapsed += delta
	if phase == "play":
		if not _check_play():
			return true
		level.heat = Ep1DinerCard.OUTBURST_HEAT
		phase = "outburst"
		return false
	if phase == "outburst":
		return _check_outburst()
	if phase == "finish":
		if not _check_endings():
			return true
		print("CARD_OK")
		quit(0)
		return true
	return false


func _check_play() -> bool:
	var diner := level as LevelBase
	if diner == null or diner.player == null:
		return _fail("diner or Jada missing")
	if not is_equal_approx(diner.health, Ep1DinerCard.HP_START):
		return _fail("HP start %s" % diner.health)
	if diner.goal_escalations != 3 or diner.goal_steal_value != 100 or diner.goal_outbursts != 1 or diner.goal_recoveries != 0:
		return _fail("goals %s/%s/%s/%s" % [diner.goal_escalations, diner.goal_steal_value, diner.goal_outbursts, diner.goal_recoveries])
	if diner.spawn_focus_stolen or diner.spawn_flavor_b or diner.spawn_rival or diner.spawn_thieves or diner.spawn_security or diner.spawn_lawyer:
		return _fail("deferred spawn flag is on")
	if not is_equal_approx(HeatTier.VIRAL_THRESHOLD, 60.0) or not is_equal_approx(HeatTier.MAX, 100.0):
		return _fail("viral/outburst threshold drifted")
	if not is_equal_approx(Ep1DinerCard.HEAT_EXTREME, 40.0):
		return _fail("extreme heat retuned")
	if not _drip_untouched():
		return false
	if not _cast_ok(diner):
		return false
	if not _opaque(diner.player) or not _opaque(diner.player.sprite):
		return _fail("Jada is transparent")
	diner.heat = 59.0
	if HeatTier.is_viral(diner.heat) or diner.is_live:
		return _fail("59 heat is viral or live")
	diner.heat = 60.0
	if not HeatTier.is_viral(diner.heat):
		return _fail("60 heat is not viral")
	diner.heat = 0.0
	diner.is_live = false
	var bartender := _role(diner, "bartender")
	if bartender == null or not bartender.can_talk():
		return _fail("bartender missing")
	_choose(diner, bartender, 0)
	if not is_equal_approx(diner.heat, 10.0) or diner.is_live or HeatTier.is_viral(diner.heat) or diner.escalations_done != 0:
		return _fail("neutral heat=%s live=%s esc=%s" % [diner.heat, diner.is_live, diner.escalations_done])
	diner.heat = 0.0
	_choose(diner, bartender, 1)
	if not is_equal_approx(diner.heat, 25.0) or not diner.is_live or HeatTier.is_viral(diner.heat) or diner.escalations_done != 1:
		return _fail("escalate heat=%s live=%s esc=%s" % [diner.heat, diner.is_live, diner.escalations_done])
	diner.heat = 0.0
	diner.is_live = false
	var manager := _kind(diner, GameNPC.Kind.MANAGER)
	if manager == null:
		return _fail("manager missing")
	_choose(diner, manager, 2)
	if not is_equal_approx(diner.heat, 40.0) or not diner.is_live or diner.escalations_done != 2:
		return _fail("extreme heat=%s live=%s esc=%s" % [diner.heat, diner.is_live, diner.escalations_done])
	if HeatTier.is_viral(diner.heat):
		return _fail("single extreme reached viral")
	if not _deferred_absent(diner):
		return _fail("deferred cast spawned")
	if not _held_caps(diner):
		return false
	if diner.held_label == null or diner.held_label.text != "Held: 3/3":
		return _fail("held HUD %s" % (diner.held_label.text if diner.held_label else "null"))
	_snapshot(diner)
	diner._destroy_props()
	if not _smash_kept(diner):
		return false
	diner.heat = 0.0
	return true


func _check_outburst() -> bool:
	var diner := level as LevelBase
	if diner.is_in_outburst and not outburst_seen:
		outburst_seen = true
		outburst_t0 = elapsed
		if not diner.player.is_invincible:
			return _fail("outburst did not make Jada invincible")
	if outburst_seen and diner.is_in_outburst and not hp_hit:
		hp_hit = true
		var before := diner.health
		diner._apply_security_hit(40.0)
		if not is_equal_approx(diner.health, before):
			return _fail("HP dropped during outburst")
	if outburst_seen and not diner.is_in_outburst:
		var dur := elapsed - outburst_t0
		if dur < 14.5 or dur > 17.5:
			return _fail("outburst lasted %s s" % dur)
		if not is_equal_approx(diner.heat, 0.0):
			return _fail("heat after outburst %s" % diner.heat)
		if diner.player.is_invincible:
			return _fail("invincible stuck after outburst")
		if diner.outbursts_done < 1:
			return _fail("outburst did not count")
		if not _opaque(diner.player) or not _opaque(diner.player.sprite):
			return _fail("Jada transparent after outburst")
		if not _smash_kept(diner):
			return false
		phase = "finish"
		return false
	if elapsed > 22.0:
		return _fail("outburst did not finish")
	return false


func _check_endings() -> bool:
	var diner := level as LevelBase
	diner.escalations_done = diner.goal_escalations
	diner.stolen_value = diner.goal_steal_value
	diner.outbursts_done = diner.goal_outbursts
	diner.recoveries_done = 0
	diner._refresh_objectives()
	if diner.end_title == null or diner.end_title.text != "Venue Dominated":
		return _fail("win title %s" % (diner.end_title.text if diner.end_title else "null"))
	var packed: PackedScene = load("res://scenes/levels/diner.tscn")
	var other: LevelBase = packed.instantiate()
	root.add_child(other)
	if not is_equal_approx(other.health, 100.0):
		return _fail("second diner HP")
	if other.spawn_focus_stolen or other.spawn_flavor_b or other.spawn_rival or other.spawn_thieves or other.spawn_security or other.spawn_lawyer:
		return _fail("second diner flipped a spawn flag")
	other.health = 0.0
	if other.end_title == null or other.end_title.text != "Bit Ended":
		return _fail("lose title %s" % (other.end_title.text if other.end_title else "null"))
	return true


func _choose(diner: LevelBase, npc: GameNPC, index: int) -> void:
	diner._show_dialogue(npc)
	diner._handle_dialogue(index)


func _held_caps(diner: LevelBase) -> bool:
	var scene: PackedScene = load("res://scenes/loot_item.tscn")
	var gained := 0
	for i in 4:
		var item: LootItem = scene.instantiate()
		item.value = 1
		item.item_name = "Probe"
		diner.add_child(item)
		var before := diner.held_items.size()
		diner._collect(item)
		if diner.held_items.size() > before:
			gained += 1
	if gained != 3 or diner.held_items.size() != 3:
		return _fail("held %s gained %s" % [diner.held_items.size(), gained])
	return true


func _snapshot(diner: LevelBase) -> void:
	feet.clear()
	props_before.clear()
	for n in diner.get_tree().get_nodes_in_group("footprint"):
		if n is Node2D:
			feet[n.get_instance_id()] = (n as Node2D).global_position
	for n in diner.get_tree().get_nodes_in_group("prop"):
		if n is Sprite2D:
			var spr := n as Sprite2D
			var parent := spr.get_parent() as Node2D
			props_before.append({
				"id": spr.get_instance_id(),
				"tile": str(spr.get_meta("tile_id", "")),
				"pos": parent.global_position if parent else spr.global_position,
			})


func _smash_kept(diner: LevelBase) -> bool:
	var by_id := {}
	for n in diner.get_tree().get_nodes_in_group("prop"):
		if n is Sprite2D:
			by_id[n.get_instance_id()] = n
	for rec in props_before:
		var spr: Sprite2D = by_id.get(rec["id"], null) as Sprite2D
		if spr == null or not is_instance_valid(spr):
			return _fail("smash removed furniture")
		var parent := spr.get_parent() as Node2D
		var pos := parent.global_position if parent else spr.global_position
		if pos.distance_to(rec["pos"]) > 0.5:
			return _fail("smash moved %s" % rec["tile"])
		var tile := str(rec["tile"])
		var swaps: Dictionary = diner.get_script().get_script_constant_map().get("SWAP_1TO1", {})
		if swaps.has(tile):
			var broken := str(swaps[tile])
			if str(spr.get_meta("tile_id", "")) != broken:
				return _fail("smash left %s intact" % tile)
	for id in feet:
		var node := instance_from_id(int(id)) as Node2D
		if node == null or not is_instance_valid(node):
			return _fail("footprint removed")
		if node.global_position.distance_to(feet[id]) > 0.5:
			return _fail("footprint moved")
	return true


func _cast_ok(diner: LevelBase) -> bool:
	var roles := {"bartender": 0, "register": 0, "kitchen": 0}
	var managers := 0
	for n in diner.get_tree().get_nodes_in_group("npc"):
		if not (n is GameNPC):
			continue
		var npc := n as GameNPC
		if not _opaque(npc) or (npc.sprite and not _opaque(npc.sprite)):
			return _fail("staff transparent")
		if npc.kind == GameNPC.Kind.RIVAL or npc.kind == GameNPC.Kind.SECURITY:
			return _fail("deferred npc spawned")
		if npc.kind == GameNPC.Kind.MANAGER:
			managers += 1
		if roles.has(npc.waiter_role):
			roles[npc.waiter_role] += 1
	if roles["bartender"] != 1 or roles["register"] != 1 or roles["kitchen"] != 1 or managers != 1:
		return _fail("cast %s managers %s" % [roles, managers])
	if diner.get_tree().get_nodes_in_group("player").is_empty():
		return _fail("Jada missing")
	if not _deferred_absent(diner):
		return _fail("deferred cast present at start")
	return true


func _deferred_absent(diner: LevelBase) -> bool:
	for group in ["rival", "thief", "security", "powerup", "focus_stolen", "flavor_b", "racial_spike"]:
		if not diner.get_tree().get_nodes_in_group(group).is_empty():
			return false
	return true


func _role(diner: LevelBase, role: String) -> GameNPC:
	for n in diner.get_tree().get_nodes_in_group("npc"):
		if n is GameNPC and (n as GameNPC).waiter_role == role:
			return n
	return null


func _kind(diner: LevelBase, kind: GameNPC.Kind) -> GameNPC:
	for n in diner.get_tree().get_nodes_in_group("npc"):
		if n is GameNPC and (n as GameNPC).kind == kind:
			return n
	return null


func _opaque(ci: CanvasItem) -> bool:
	return ci != null and ci.modulate.a >= 0.98 and ci.self_modulate.a >= 0.98


func _drip_untouched() -> bool:
	var src := FileAccess.get_file_as_string("res://scripts/level_base.gd")
	if not src.contains("chat_tick_acc >= 1.2"):
		return _fail("viral drip interval changed")
	if not src.contains("randi_range(8, 18)"):
		return _fail("viral drip amount changed")
	if src.contains("distance_to") and src.contains("200.0") and src.contains("_destroy_props"):
		return _fail("destroy radius is back")
	return true


func _fail(msg: String) -> bool:
	print("CARD_FAIL: %s" % msg)
	push_error(msg)
	quit(1)
	return false
