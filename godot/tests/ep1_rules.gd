extends Node

## Card checks for the diner loop. Names match the QA table.

var passed: Array[String] = []
var failed: Array[String] = []


func run(host: SceneTree, level: LevelBase) -> void:
	_test_locked_numbers()
	_test_cast_and_flags(level)
	_test_hp_start(level)
	if not _test_neutral_heat(level):
		_fail("test_viral_threshold", "skipped stack; neutral heat was not +10")
	else:
		_test_viral_threshold(level)
	_test_escalate_heat(level)
	_test_extreme_heat(level)
	_test_loot_cap(level)
	_test_loot_collect_once(level)
	_test_win_conditions(level)
	_test_recovery_rule(level)
	_test_recovery_ceiling(level)
	_test_hp_lose(level)
	await _test_outburst(host, level)


func _test_locked_numbers() -> void:
	var ok: bool = (
		is_equal_approx(Ep1DinerCard.HEAT_NEUTRAL, 10.0)
		and Ep1DinerCard.NEUTRAL_GOES_LIVE == false
		and is_equal_approx(Ep1DinerCard.HEAT_ESCALATE, 25.0)
		and Ep1DinerCard.ESCALATE_GOES_LIVE == true
		and is_equal_approx(Ep1DinerCard.HEAT_EXTREME, 40.0)
		and Ep1DinerCard.EXTREME_GOES_LIVE == true
		and is_equal_approx(Ep1DinerCard.VIRAL_THRESHOLD, 60.0)
		and is_equal_approx(Ep1DinerCard.OUTBURST_HEAT, 100.0)
		and is_equal_approx(Ep1DinerCard.OUTBURST_SECONDS, 15.0)
		and Ep1DinerCard.OUTBURST_INVINCIBLE == true
		and is_equal_approx(Ep1DinerCard.OUTBURST_HEAT_RESET, 0.0)
		and Ep1DinerCard.HELD_LOOT_MAX == 3
		and Ep1DinerCard.GOAL_ESCALATIONS == 3
		and Ep1DinerCard.GOAL_STEAL_VALUE == 100
		and Ep1DinerCard.GOAL_OUTBURSTS == 1
		and Ep1DinerCard.GOAL_RECOVERIES == 0
		and is_equal_approx(Ep1DinerCard.HP_START, 100.0)
		and Ep1DinerCard.WIN_TITLE == "Venue Dominated"
		and Ep1DinerCard.LOSE_TITLE == "Bit Ended"
		and is_equal_approx(HeatTier.VIRAL_THRESHOLD, 60.0)
		and is_equal_approx(HeatTier.MAX, 100.0)
	)
	_expect("test_locked_numbers", ok, "card constants drifted")


func _test_cast_and_flags(level: LevelBase) -> void:
	var roles := {"bartender": 0, "register": 0, "kitchen": 0}
	var managers := 0
	var extra := 0
	for n in level.get_tree().get_nodes_in_group("npc"):
		if not (n is GameNPC):
			continue
		var npc: GameNPC = n as GameNPC
		if npc.kind == GameNPC.Kind.MANAGER:
			managers += 1
		elif roles.has(npc.waiter_role):
			roles[npc.waiter_role] += 1
		else:
			extra += 1
		if npc.dialogue_options().size() != 3:
			extra += 1
	var deferred := 0
	for group in ["rival", "thief", "security", "powerup", "focus_stolen", "flavor_b", "racial_spike"]:
		deferred += level.get_tree().get_nodes_in_group(group).size()
	var flags_off: bool = (
		not level.spawn_focus_stolen
		and not level.spawn_flavor_b
		and not level.spawn_rival
		and not level.spawn_thieves
		and not level.spawn_security
		and not level.spawn_lawyer
	)
	var ok: bool = (
		roles["bartender"] == 1
		and roles["register"] == 1
		and roles["kitchen"] == 1
		and managers == 1
		and extra == 0
		and deferred == 0
		and flags_off
		and level.get_tree().get_first_node_in_group("player") != null
		and level.goal_escalations == 3
		and level.goal_steal_value == 100
		and level.goal_outbursts == 1
		and level.goal_recoveries == 0
	)
	_expect("test_cast", ok, "roles %s managers %s extra %s deferred %s" % [roles, managers, extra, deferred])


func _test_hp_start(level: LevelBase) -> void:
	_expect("test_hp_start", is_equal_approx(level.health, 100.0), "HP %s" % level.health)


func _test_neutral_heat(level: LevelBase) -> bool:
	var npc := _role(level, "bartender")
	if npc == null:
		_fail("test_neutral_heat", "bartender missing")
		return false
	_prepare_choice(level, npc)
	if not _press_choice(level, npc, 0):
		_fail("test_neutral_heat", "neutral button missing")
		return false
	var ok: bool = (
		is_equal_approx(level.heat, 10.0)
		and not level.is_live
		and level.escalations_done == 0
		and not HeatTier.is_viral(level.heat)
	)
	_expect("test_neutral_heat", ok, "heat %s live %s esc %s" % [level.heat, level.is_live, level.escalations_done])
	return ok


func _test_viral_threshold(level: LevelBase) -> void:
	_quiet(level)
	level.heat = 59.0
	var below := not HeatTier.is_viral(level.heat) and level.heat_label.text == "Heat"
	level.heat = 60.0
	var at := HeatTier.is_viral(level.heat) and level.heat_label.text == "Viral Heat"
	_quiet(level)
	var npc := _kind(level, GameNPC.Kind.MANAGER)
	if npc == null:
		_fail("test_viral_threshold", "manager missing")
		return
	npc.max_interactions = 20
	npc.interact_count = 0
	for _i in 6:
		if not _press_choice(level, npc, 0):
			_fail("test_viral_threshold", "neutral button missing during stack")
			return
	var stacked: bool = (
		is_equal_approx(level.heat, 60.0)
		and HeatTier.is_viral(level.heat)
		and not level.is_live
		and level.escalations_done == 0
	)
	_expect("test_viral_threshold", below and at and stacked, "below %s at %s stacked heat %s live %s" % [below, at, level.heat, level.is_live])
	_quiet(level)


func _test_escalate_heat(level: LevelBase) -> void:
	var npc := _role(level, "register")
	if npc == null:
		_fail("test_escalate_heat", "register attendant missing")
		return
	_prepare_choice(level, npc)
	if not _press_choice(level, npc, 1):
		_fail("test_escalate_heat", "escalate button missing")
		return
	var ok: bool = (
		is_equal_approx(level.heat, 25.0)
		and level.is_live
		and level.escalations_done == 1
		and not HeatTier.is_viral(level.heat)
	)
	_expect("test_escalate_heat", ok, "heat %s live %s esc %s" % [level.heat, level.is_live, level.escalations_done])
	_quiet(level)


func _test_extreme_heat(level: LevelBase) -> void:
	var npc := _role(level, "kitchen")
	if npc == null:
		_fail("test_extreme_heat", "kitchen worker missing")
		return
	_prepare_choice(level, npc)
	if not _press_choice(level, npc, 2):
		_fail("test_extreme_heat", "extreme button missing")
		return
	var ok: bool = (
		is_equal_approx(level.heat, 40.0)
		and level.is_live
		and level.escalations_done == 1
		and not HeatTier.is_viral(level.heat)
	)
	_expect("test_extreme_heat", ok, "heat %s live %s esc %s" % [level.heat, level.is_live, level.escalations_done])
	_quiet(level)


func _test_loot_cap(level: LevelBase) -> void:
	_clear_loot_state(level)
	var scene: PackedScene = load("res://scenes/loot_item.tscn")
	var gained := 0
	var fourth: LootItem = null
	for i in 4:
		var item: LootItem = scene.instantiate()
		item.value = 10 + i
		item.item_name = "Cap%d" % i
		level.add_child(item)
		var before := level.held_items.size()
		level._collect(item)
		if level.held_items.size() > before:
			gained += 1
		else:
			fourth = item
	var ok: bool = (
		gained == 3
		and level.held_items.size() == 3
		and level.stolen_value == 33
		and fourth != null
		and is_instance_valid(fourth)
		and not fourth.is_queued_for_deletion()
		and level.held_label.text == "Held: 3/3"
	)
	_expect("test_loot_cap", ok, "gained %s held %s stolen %s hud %s" % [gained, level.held_items.size(), level.stolen_value, level.held_label.text])
	if fourth and is_instance_valid(fourth):
		fourth.queue_free()


func _test_loot_collect_once(level: LevelBase) -> void:
	_clear_loot_state(level)
	var scene: PackedScene = load("res://scenes/loot_item.tscn")
	var item: LootItem = scene.instantiate()
	item.value = 7
	item.item_name = "Once"
	level.add_child(item)
	level._collect(item)
	level._collect(item)
	var ok := level.held_items.size() == 1 and level.stolen_value == 7
	_expect("test_loot_collect_once", ok, "held %s stolen %s" % [level.held_items.size(), level.stolen_value])
	_clear_loot_state(level)


func _test_win_conditions(level: LevelBase) -> void:
	_arm(level, 3, 100, 1, 0)
	var won := level.level_finished and level.end_title.text == "Venue Dominated"
	_expect("test_win_all", won, "title %s finished %s" % [level.end_title.text, level.level_finished])

	_arm(level, 2, 100, 1, 0)
	_expect("test_win_requires_escalations", not level.level_finished, "finished with 2 escalations")

	_arm(level, 3, 99, 1, 0)
	_expect("test_win_requires_stolen", not level.level_finished, "finished at $%s" % level.stolen_value)

	_arm(level, 3, 100, 0, 0)
	_expect("test_win_requires_outburst", not level.level_finished, "finished with 0 outbursts")

	_arm(level, 4, 150, 2, 0)
	var over := level.level_finished and level.end_title.text == "Venue Dominated"
	_expect("test_win_overshoot", over, "title %s" % level.end_title.text)
	_quiet(level)


func _test_recovery_rule(level: LevelBase) -> void:
	var no_cast := true
	for group in ["thief", "security", "rival", "powerup"]:
		if not level.get_tree().get_nodes_in_group(group).is_empty():
			no_cast = false
	var goal_ok := level.goal_recoveries == 0 and level.recoveries_done == 0 and not level.spawn_thieves
	_arm(level, 3, 100, 1, 0)
	var win_at_zero := level.level_finished and level.end_title.text == "Venue Dominated"
	_quiet(level)

	_clear_loot_state(level)
	level.recoveries_done = 0
	for _i in Ep1DinerCard.HELD_LOOT_MAX:
		level.held_items.append({"value": 1, "name": "Full"})
	var blocked := _spawn_thief(level, 20, "Blocked")
	level._recover_from_thief(blocked)
	var blocked_ok := level.recoveries_done == 0 and level.held_items.size() == Ep1DinerCard.HELD_LOOT_MAX
	_free_thief(blocked)

	_clear_loot_state(level)
	level.recoveries_done = 0
	var thief := _spawn_thief(level, 20, "Recovered")
	level._recover_from_thief(thief)
	level._recover_from_thief(thief)
	var once_ok := level.recoveries_done == 1 and level.held_items.size() == 1
	_free_thief(thief)

	var ok := no_cast and goal_ok and win_at_zero and blocked_ok and once_ok
	_expect(
		"test_recovery_rule",
		ok,
		"cast %s goal %s win0 %s blocked %s once rec=%s held=%s" % [no_cast, goal_ok, win_at_zero, blocked_ok, level.recoveries_done, level.held_items.size()]
	)
	_clear_loot_state(level)
	level.recoveries_done = 0
	_quiet(level)


func _test_recovery_ceiling(level: LevelBase) -> void:
	var saved_goal := level.goal_recoveries
	level.goal_recoveries = 0
	_arm(level, 3, 100, 1, 0)
	var zero_wins := level.level_finished and level.end_title.text == Ep1DinerCard.WIN_TITLE
	_expect("test_recovery_zero_wins", zero_wins, "title %s finished %s" % [level.end_title.text, level.level_finished])

	_arm(level, 3, 100, 1, 1)
	var one_blocks := not level.level_finished and level.end_title.text != Ep1DinerCard.WIN_TITLE
	_expect("test_recovery_one_blocks", one_blocks, "finished %s title %s" % [level.level_finished, level.end_title.text])

	_arm(level, 2, 100, 1, 0)
	var missing_esc := not level.level_finished
	_arm(level, 3, 99, 1, 0)
	var missing_steal := not level.level_finished
	_arm(level, 3, 100, 0, 0)
	var missing_outburst := not level.level_finished
	_expect(
		"test_incomplete_objectives_block",
		missing_esc and missing_steal and missing_outburst,
		"esc %s steal %s outburst %s" % [missing_esc, missing_steal, missing_outburst]
	)

	level.goal_recoveries = 2
	_arm(level, 3, 100, 1, 1)
	var below := not level.level_finished
	_arm(level, 3, 100, 1, 2)
	var met := level.level_finished and level.end_title.text == Ep1DinerCard.WIN_TITLE
	_arm(level, 3, 100, 1, 3)
	var over := level.level_finished and level.end_title.text == Ep1DinerCard.WIN_TITLE
	_expect(
		"test_recovery_positive_goal_is_minimum",
		below and met and over,
		"below %s met %s over %s" % [below, met, over]
	)

	level.goal_recoveries = saved_goal
	level.recoveries_done = 0
	_quiet(level)


func _test_hp_lose(level: LevelBase) -> void:
	_quiet(level)
	level.health = 40.0
	level.health = 0.0
	var lost := level.level_finished and level.end_title.text == "Bit Ended" and level.end_panel.visible
	# A finished loss stays a loss even if the checklist is filled afterward.
	level.escalations_done = 3
	level.stolen_value = 100
	level.outbursts_done = 1
	level.recoveries_done = 0
	level._refresh_objectives()
	var stayed := level.end_title.text == "Bit Ended" and not (level.end_title.text == "Venue Dominated")
	_expect("test_hp_lose", lost and stayed, "title %s finished %s" % [level.end_title.text, level.level_finished])
	_quiet(level)
	level.health = 100.0


func _test_outburst(host: SceneTree, level: LevelBase) -> void:
	_quiet(level)
	_clear_loot_state(level)
	level.escalations_done = 0
	level.stolen_value = 0
	level.outbursts_done = 0
	level.recoveries_done = 0
	level.health = 100.0
	level.player.is_invincible = false
	var before: Array[Dictionary] = []
	var swaps: Dictionary = level.get_script().get_script_constant_map().get("SWAP_1TO1", {})
	for n in level.get_tree().get_nodes_in_group("prop"):
		if not (n is Sprite2D):
			continue
		var spr: Sprite2D = n as Sprite2D
		var tile := str(spr.get_meta("tile_id", ""))
		if not swaps.has(tile):
			continue
		var parent: Node2D = spr.get_parent() as Node2D
		before.append({
			"id": spr.get_instance_id(),
			"tile": tile,
			"pos": parent.global_position if parent else spr.global_position,
		})
	level.heat = Ep1DinerCard.OUTBURST_HEAT
	var started := false
	for _i in 12:
		await host.process_frame
		if level.is_in_outburst:
			started = true
			break
	if not started:
		_fail("test_outburst_trigger", "heat 100 did not start an outburst")
		_fail("test_outburst_invulnerable", "no outburst")
		_fail("test_outburst_duration", "no outburst")
		_fail("test_outburst_heat_reset", "no outburst")
		_fail("test_furniture_swap", "no outburst")
		return
	var trigger_ok := level.is_in_outburst and level.outbursts_done >= 1 and level.player.is_invincible
	_expect("test_outburst_trigger", trigger_ok, "flag %s done %s inv %s" % [level.is_in_outburst, level.outbursts_done, level.player.is_invincible])

	var hp_before := level.health
	level._apply_security_hit(40.0)
	var inv_ok: bool = (
		level.player.is_invincible
		and not level.level_finished
		and is_equal_approx(level.health, hp_before)
	)
	_expect("test_outburst_invulnerable", inv_ok, "hp %s -> %s finished %s" % [hp_before, level.health, level.level_finished])

	var by_id := {}
	for n in level.get_tree().get_nodes_in_group("prop"):
		if n is Sprite2D:
			by_id[n.get_instance_id()] = n
	var swapped := 0
	var moved := 0
	var missed: Array[String] = []
	for rec in before:
		var spr: Sprite2D = by_id.get(rec["id"], null) as Sprite2D
		if spr == null or not is_instance_valid(spr):
			missed.append("removed %s" % rec["tile"])
			continue
		var parent: Node2D = spr.get_parent() as Node2D
		var pos := parent.global_position if parent else spr.global_position
		if pos.distance_to(rec["pos"]) > 0.5:
			moved += 1
		var broken := str(swaps[rec["tile"]])
		if str(spr.get_meta("tile_id", "")) == broken:
			swapped += 1
		else:
			missed.append("%s stayed %s" % [rec["tile"], spr.get_meta("tile_id", "")])
	var swap_ok := before.size() > 0 and swapped == before.size() and moved == 0 and missed.is_empty()
	_expect("test_furniture_swap", swap_ok, "swapped %s/%s moved %s missed %s" % [swapped, before.size(), moved, missed])

	var t0 := Time.get_ticks_msec()
	while level.is_in_outburst and Time.get_ticks_msec() - t0 < 20000:
		await host.process_frame
	var dur := (Time.get_ticks_msec() - t0) / 1000.0
	var dur_ok := not level.is_in_outburst and dur >= 14.0 and dur <= 17.5
	_expect("test_outburst_duration", dur_ok, "lasted %s s still %s" % [dur, level.is_in_outburst])
	var reset_ok := is_equal_approx(level.heat, 0.0) and not level.player.is_invincible
	_expect("test_outburst_heat_reset", reset_ok, "heat %s inv %s" % [level.heat, level.player.is_invincible])

	# The hit path has to work again once the 15s ends, or the invuln check was vacuous.
	var after := level.health
	level._apply_security_hit(10.0)
	var wore_off := is_equal_approx(level.health, after - 10.0)
	if not wore_off:
		_fail("test_outburst_invulnerable", "post-outburst hit did not land (hp %s -> %s)" % [after, level.health])


func _prepare_choice(level: LevelBase, npc: GameNPC) -> void:
	_quiet(level)
	npc.max_interactions = 20
	npc.interact_count = 0
	npc.is_frozen = false


func _press_choice(level: LevelBase, npc: GameNPC, index: int) -> bool:
	if not is_instance_valid(npc):
		return false
	npc.is_frozen = false
	level._show_dialogue(npc)
	var buttons := level.dialogue_buttons.get_children()
	# queue_free from a previous panel is deferred; only the live buttons count.
	var live: Array[Button] = []
	for child in buttons:
		if child is Button and not (child as Button).is_queued_for_deletion():
			live.append(child)
	if index < 0 or index >= live.size():
		return false
	live[index].pressed.emit()
	return true


func _quiet(level: LevelBase) -> void:
	level.level_finished = false
	if level.end_panel:
		level.end_panel.visible = false
	if level.end_title:
		level.end_title.text = ""
	if level.current_npc and is_instance_valid(level.current_npc):
		level.current_npc.is_frozen = false
	level.current_npc = null
	if level.dialogue_panel:
		level.dialogue_panel.visible = false
	level.is_live = false
	if level.live_banner:
		level.live_banner.visible = false
	level.heat = 0.0
	level.escalations_done = 0
	if level.is_in_outburst:
		level.is_in_outburst = false
	if level.player:
		level.player.is_invincible = false


func _arm(level: LevelBase, escalations: int, stolen: int, outbursts: int, recoveries: int) -> void:
	_quiet(level)
	level.escalations_done = escalations
	level.stolen_value = stolen
	level.outbursts_done = outbursts
	level.recoveries_done = recoveries
	level.health = 100.0
	level._refresh_objectives()


func _clear_loot_state(level: LevelBase) -> void:
	level.held_items.clear()
	level.stolen_value = 0
	level._refresh_objectives()


func _spawn_thief(level: LevelBase, value: int, item_name: String) -> Thief:
	var loot_scene: PackedScene = load("res://scenes/loot_item.tscn")
	var thief_scene: PackedScene = load("res://scenes/thief.tscn")
	var thief: Thief = thief_scene.instantiate()
	# Park off the player so the per-frame recover scan does not also fire.
	thief.position = Vector2(-4000, -4000)
	level.add_child(thief)
	var item: LootItem = loot_scene.instantiate()
	item.value = value
	item.item_name = item_name
	thief.add_child(item)
	thief.stolen = item
	return thief


func _free_thief(thief: Thief) -> void:
	if thief and is_instance_valid(thief):
		thief.stolen = null
		thief.queue_free()


func _role(level: LevelBase, role: String) -> GameNPC:
	for n in level.get_tree().get_nodes_in_group("npc"):
		if n is GameNPC and (n as GameNPC).waiter_role == role:
			return n
	return null


func _kind(level: LevelBase, kind: GameNPC.Kind) -> GameNPC:
	for n in level.get_tree().get_nodes_in_group("npc"):
		if n is GameNPC and (n as GameNPC).kind == kind:
			return n
	return null


func _expect(name: String, ok: bool, detail: String) -> void:
	if ok:
		_pass(name)
	else:
		_fail(name, detail)


func _pass(name: String) -> void:
	passed.append(name)
	print("PASS %s" % name)


func _fail(name: String, detail: String) -> void:
	failed.append("%s — %s" % [name, detail])
	print("FAIL %s — %s" % [name, detail])
