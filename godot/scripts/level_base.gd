extends Node2D
class_name LevelBase

const VIRAL_THRESHOLD := HeatTier.VIRAL_THRESHOLD

@onready var player: Player = $World/Actors/Player
@onready var world: Node2D = $World
@onready var hud: CanvasLayer = $HUD

var heat := 0.0:
	set(v):
		var previous := heat
		var clamped := clampf(v, 0.0, HeatTier.MAX)
		var crossed := not HeatTier.is_viral(previous) and HeatTier.is_viral(clamped)
		heat = clamped
		_update_heat_ui()
		if clamped > previous:
			GameAudio.heat_tick()
		if crossed:
			_enter_viral_heat()
		if player:
			player.sync_pose(heat, is_live, is_in_outburst)
		if heat >= HeatTier.MAX and not is_in_outburst:
			call_deferred("_outburst_mode")

var health := Ep1DinerCard.HP_START:
	set(v):
		health = clampf(v, 0.0, Ep1DinerCard.HP_START)
		_update_health_ui()
		if health <= 0.0:
			_game_over()

var clout := 0:
	set(v):
		clout = v
		if clout_label:
			clout_label.text = "Clout: %d" % clout

var held_items: Array = []  # Dictionaries {value, name}
var is_live := false:
	set(value):
		if is_live == value:
			return
		is_live = value
		# Win/lose stop the bed instead of crossfading. A live toggle during play
		# crossfades the diner WAV and the live player, which share one clock.
		if level_finished or not is_inside_tree():
			return
		GameAudio.set_live_layer(value)
var is_in_outburst := false
var level_finished := false
var security_frozen_until := 0.0
var chat_tick_acc := 0.0

var escalations_done := 0
var stolen_value := 0
var outbursts_done := 0
var recoveries_done := 0
var goal_escalations := Ep1DinerCard.GOAL_ESCALATIONS
var goal_steal_value := Ep1DinerCard.GOAL_STEAL_VALUE
var goal_outbursts := Ep1DinerCard.GOAL_OUTBURSTS
var goal_recoveries := Ep1DinerCard.GOAL_RECOVERIES

var venue_id := 1
var venue_name := ""
var current_npc: GameNPC = null
var venue_camera_center := Vector2.INF
var camera_shake := Vector2.ZERO
## Ep1 diner card: FOCUS STOLEN, Flavor B, rival, thief, security, Call Lawyer stay off.
var spawn_focus_stolen := Ep1DinerCard.SPAWN_FOCUS_STOLEN
var spawn_flavor_b := Ep1DinerCard.SPAWN_FLAVOR_B
var spawn_rival := Ep1DinerCard.SPAWN_RIVAL
var spawn_thieves := Ep1DinerCard.SPAWN_THIEVES
var spawn_security := Ep1DinerCard.SPAWN_SECURITY
var spawn_lawyer := Ep1DinerCard.SPAWN_LAWYER

# HUD refs
var hp_fill: ColorRect
var heat_fill: ColorRect
var heat_label: Label
var clout_label: Label
var objectives_label: Label
var held_label: Label
var live_banner: Label
var live_chat: Label
var rec_dot: ColorRect
var flash_label: Label
var dialogue_panel: PanelContainer
var dialogue_title: Label
var dialogue_buttons: VBoxContainer
var end_panel: PanelContainer
var end_title: Label
var end_subtitle: Label


func _ready() -> void:
	_build_hud()
	_refresh_objectives()
	player.sync_pose(heat, is_live, is_in_outburst)


func _process(delta: float) -> void:
	_apply_venue_camera()
	if level_finished:
		return
	_tick_live_chat(delta)
	_update_security(delta)
	_update_thieves()

	if Input.is_action_just_pressed("interact"):
		_try_interact_nearest()
	if Input.is_action_just_pressed("smash"):
		_try_player_smash()


func _input(event: InputEvent) -> void:
	# Use _input (not _unhandled_input) so gameplay clicks aren't eaten by Control nodes.
	if level_finished:
		return
	if dialogue_panel != null and dialogue_panel.visible:
		return
	if end_panel != null and end_panel.visible:
		return

	if event is InputEventMouseButton and event.pressed and event.button_index == MOUSE_BUTTON_LEFT:
		var world_pos := get_global_mouse_position()
		if _try_click_at(world_pos):
			get_viewport().set_input_as_handled()
			return
		# Don't steal clicks that land on HUD controls
		if _is_over_blocking_hud(event.position):
			return
		player.set_move_target(world_pos)
		get_viewport().set_input_as_handled()


func _is_over_blocking_hud(screen_pos: Vector2) -> bool:
	if dialogue_panel != null and dialogue_panel.visible:
		return true
	if end_panel != null and end_panel.visible:
		return true
	var hovered := get_viewport().gui_get_hovered_control()
	if hovered == null:
		return false
	# Allow clicks through the full-screen Root (mouse filter ignore) and labels
	if hovered is Button:
		return true
	return false


func _try_click_at(world_pos: Vector2) -> bool:
	var space := get_world_2d().direct_space_state
	var params := PhysicsPointQueryParameters2D.new()
	params.position = world_pos
	params.collide_with_areas = true
	params.collide_with_bodies = true
	# interact(4) + loot(8) + thief(16) + security uses npc layer — query all
	params.collision_mask = 0xFFFFFFFF
	var hits := space.intersect_point(params, 32)
	for hit in hits:
		var n: Object = hit.collider
		if n is GamePowerUp:
			_activate_lawyer()
			(n as Node).queue_free()
			return true
		var npc := _as_npc(n)
		if npc and npc.can_talk():
			_show_dialogue(npc)
			return true
		if n is LootItem:
			_collect(n as LootItem)
			return true
		if n is Thief:
			var thief := n as Thief
			player.set_move_target(thief.global_position)
			if player.global_position.distance_to(thief.global_position) < 90.0:
				_recover_from_thief(thief)
			return true
	# Fallback: distance check in case physics misses Area2D
	return _try_interact_at_point(world_pos)


func _as_npc(n: Object) -> GameNPC:
	if n is GameNPC:
		return n as GameNPC
	if n is Node:
		var node := n as Node
		if node.get_parent() is GameNPC:
			return node.get_parent() as GameNPC
	return null


func _try_interact_at_point(world_pos: Vector2) -> bool:
	var best_node: Node2D = null
	var best_d := 48.0
	for n in get_tree().get_nodes_in_group("npc"):
		if n is GameNPC and (n as GameNPC).can_talk():
			var d := world_pos.distance_to((n as Node2D).global_position)
			if d < best_d:
				best_d = d
				best_node = n
	if best_node is GameNPC:
		_show_dialogue(best_node as GameNPC)
		return true
	best_d = 40.0
	best_node = null
	for n in get_tree().get_nodes_in_group("loot"):
		if n is LootItem:
			var d := world_pos.distance_to((n as Node2D).global_position)
			if d < best_d:
				best_d = d
				best_node = n
	if best_node is LootItem:
		_collect(best_node as LootItem)
		return true
	return false


func _try_interact_nearest() -> void:
	var best: GameNPC = null
	var best_d := 100.0
	for n in get_tree().get_nodes_in_group("npc"):
		if n is GameNPC and (n as GameNPC).can_talk():
			var d := player.global_position.distance_to((n as Node2D).global_position)
			if d < best_d:
				best_d = d
				best = n
	if best:
		_show_dialogue(best)
		return
	for n in get_tree().get_nodes_in_group("loot"):
		if n is LootItem:
			var d := player.global_position.distance_to((n as Node2D).global_position)
			if d < 80.0:
				_collect(n as LootItem)
				return
	for n in get_tree().get_nodes_in_group("powerup"):
		if n is GamePowerUp:
			var d := player.global_position.distance_to((n as Node2D).global_position)
			if d < 80.0:
				_activate_lawyer()
				(n as Node).queue_free()
				return


# --- HUD ---

func _build_hud() -> void:
	var root := hud.get_node("Root") as Control

	hp_fill = root.get_node("HPBar/Fill") as ColorRect
	heat_fill = root.get_node("HeatBar/Fill") as ColorRect
	heat_label = root.get_node("HeatLabel") as Label
	clout_label = root.get_node("CloutLabel") as Label
	objectives_label = root.get_node("Objectives") as Label
	held_label = root.get_node("HeldLabel") as Label
	live_banner = root.get_node("LiveBanner") as Label
	live_chat = root.get_node("LiveChat") as Label
	rec_dot = root.get_node_or_null("RecDot") as ColorRect
	flash_label = root.get_node("Flash") as Label
	dialogue_panel = root.get_node("DialoguePanel") as PanelContainer
	dialogue_title = root.get_node("DialoguePanel/Margin/VBox/Title") as Label
	dialogue_buttons = root.get_node("DialoguePanel/Margin/VBox/Buttons") as VBoxContainer
	end_panel = root.get_node("EndPanel") as PanelContainer
	end_title = root.get_node("EndPanel/Margin/VBox/Title") as Label
	end_subtitle = root.get_node("EndPanel/Margin/VBox/Subtitle") as Label

	live_banner.visible = false
	if rec_dot:
		rec_dot.visible = false
	dialogue_panel.visible = false
	end_panel.visible = false
	flash_label.text = ""

	var retry := root.get_node("EndPanel/Margin/VBox/Retry") as Button
	var menu := root.get_node("EndPanel/Margin/VBox/Menu") as Button
	retry.pressed.connect(func(): get_tree().change_scene_to_file("res://scenes/levels/diner.tscn"))
	menu.pressed.connect(func(): get_tree().change_scene_to_file("res://scenes/main_menu.tscn"))

	_update_heat_ui()
	_update_health_ui()


func _update_heat_ui() -> void:
	if heat_fill == null:
		return
	var bar := heat_fill.get_parent() as Control
	heat_fill.anchor_left = 0.0
	heat_fill.anchor_top = 0.0
	heat_fill.anchor_bottom = 1.0
	heat_fill.anchor_right = heat / HeatTier.MAX
	heat_fill.offset_left = 0.0
	heat_fill.offset_top = 0.0
	heat_fill.offset_bottom = 0.0
	heat_fill.offset_right = 0.0
	if bar:
		heat_fill.set_anchors_and_offsets_preset(Control.PRESET_LEFT_WIDE)
		heat_fill.anchor_right = heat / HeatTier.MAX
	var viral := HeatTier.is_viral(heat)
	heat_fill.color = Color(1.0, 0.35, 0.55) if viral else Color(1.0, 0.55, 0.15)
	heat_label.text = HeatTier.label_for(heat)
	heat_label.modulate = Color(1.0, 0.45, 0.7) if viral else Color(1.0, 0.65, 0.2)


func _update_health_ui() -> void:
	if hp_fill == null:
		return
	hp_fill.anchor_left = 0.0
	hp_fill.anchor_top = 0.0
	hp_fill.anchor_bottom = 1.0
	hp_fill.offset_left = 0.0
	hp_fill.offset_top = 0.0
	hp_fill.offset_bottom = 0.0
	hp_fill.offset_right = 0.0
	hp_fill.anchor_right = health / Ep1DinerCard.HP_START
	hp_fill.color = Color(0.2, 0.85, 0.35) if health > 50.0 else Color(0.9, 0.2, 0.2)


func _refresh_objectives() -> void:
	if objectives_label == null:
		return
	objectives_label.text = "%d/%d Escalate / go Live\nStolen $%d/$%d\n%d/%d Outburst\n%d/%d Recover drop" % [
		escalations_done, goal_escalations,
		stolen_value, goal_steal_value,
		outbursts_done, goal_outbursts,
		recoveries_done, goal_recoveries,
	]
	if held_label:
		held_label.text = "Held: %d/%d" % [held_items.size(), Ep1DinerCard.HELD_LOOT_MAX]
	if _objectives_complete() and not level_finished:
		_win_level()


func _objectives_complete() -> bool:
	# Ep1's recovery goal is a ceiling of 0. A positive goal is a minimum.
	var recoveries_ok := false
	if goal_recoveries == 0:
		recoveries_ok = recoveries_done == 0
	else:
		recoveries_ok = recoveries_done >= goal_recoveries
	return (
		escalations_done >= goal_escalations
		and stolen_value >= goal_steal_value
		and outbursts_done >= goal_outbursts
		and recoveries_ok
	)


# --- Clout / Live / Heat ---

func gain_clout(base: int, reason: String = "") -> void:
	var amount := base
	if HeatTier.is_viral(heat) and is_live:
		amount = int(base * 2.0)
	elif HeatTier.is_viral(heat) or is_live:
		amount = int(base * 1.4)
	clout += amount
	if reason != "":
		_flash("+%d Clout · %s" % [amount, reason], Color.YELLOW)


func go_live(intensity: String) -> void:
	if not is_live:
		is_live = true
		live_banner.visible = true
		if rec_dot:
			rec_dot.visible = true
			_pulse_rec_dot()
		_flash("Going Live…", Color.RED)
		player.sync_pose(heat, is_live, is_in_outburst)
		GameAudio.going_live()
	if intensity == "escalate":
		gain_clout(35 if HeatTier.is_viral(heat) else 20, "Live viewers")
	else:
		gain_clout(70 if HeatTier.is_viral(heat) else 40, "Live comments exploding")
		live_chat.text = "OMG she's Live at the diner"
		live_chat.modulate.a = 1.0


func _enter_viral_heat() -> void:
	GameAudio.play("viral_threshold")
	_flash("VIRAL HEAT — chat is flooding in", Color(1, 0.4, 0.7))
	if is_live:
		gain_clout(40, "Viral Live spike")


func _tick_live_chat(delta: float) -> void:
	if not is_live or not HeatTier.is_viral(heat) or level_finished:
		return
	chat_tick_acc += delta
	if chat_tick_acc >= 1.2:
		chat_tick_acc = 0.0
		var drip := randi_range(8, 18)
		clout += drip
		var comments := [
			'chat: "refill drama??" +%d' % drip,
			'chat: "manager arc loading" +%d' % drip,
			"+%d from watchers" % drip,
			"commenters spamming +%d" % drip,
		]
		live_chat.text = comments[randi() % comments.size()]
		live_chat.modulate.a = 1.0


func _outburst_mode() -> void:
	if is_in_outburst:
		return
	is_in_outburst = true
	outbursts_done += 1
	player.is_invincible = Ep1DinerCard.OUTBURST_INVINCIBLE
	player.sync_pose(heat, true, true)
	# Quantize onto the 132 BPM bar, then Going Live if she was not already.
	GameAudio.begin_outburst()
	if not is_live:
		go_live("extreme")
	gain_clout(220 if HeatTier.is_viral(heat) else 120, "Outburst peak Live")
	_flash("OUTBURST — peak Live moment", Color.MAGENTA)
	_magnet_steal()
	_destroy_props()
	_strip_deferred_cast()
	_refresh_objectives()

	await get_tree().create_timer(Ep1DinerCard.OUTBURST_SECONDS).timeout
	if not is_instance_valid(self):
		return
	is_in_outburst = false
	player.is_invincible = false
	player.modulate = Color.WHITE
	player.self_modulate = Color.WHITE
	if player.sprite:
		player.sprite.modulate = Color.WHITE
		player.sprite.self_modulate = Color.WHITE
	heat = Ep1DinerCard.OUTBURST_HEAT_RESET
	player.sync_pose(heat, is_live, false)
	# Back to the diner bed, or the live layer if she is still Live, on a bar line.
	GameAudio.end_outburst()
	_refresh_objectives()


# --- Dialogue ---

func _show_dialogue(npc: GameNPC) -> void:
	current_npc = npc
	npc.is_frozen = true
	dialogue_panel.visible = true
	dialogue_title.text = "%s — slight spotted" % npc.kind_name().capitalize()
	GameAudio.play("interact_slight")
	for c in dialogue_buttons.get_children():
		c.queue_free()
	var opts := npc.dialogue_options()
	for i in opts.size():
		var btn := Button.new()
		btn.text = opts[i]
		btn.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		var idx := i
		btn.pressed.connect(func(): _handle_dialogue(idx))
		dialogue_buttons.add_child(btn)


func _handle_dialogue(index: int) -> void:
	var npc := current_npc
	dialogue_panel.visible = false
	current_npc = null
	if npc == null:
		return
	npc.is_frozen = false
	npc.interact_count += 1
	match index:
		0:
			heat += Ep1DinerCard.heat_for_choice(0)
			if Ep1DinerCard.goes_live(0):
				go_live("neutral")
			gain_clout(15, "polite clapback")
		1:
			heat += Ep1DinerCard.heat_for_choice(1)
			escalations_done += 1
			if Ep1DinerCard.goes_live(1):
				go_live("escalate")
			_spawn_loot(npc.global_position, 20, "Fries")
		2:
			heat += Ep1DinerCard.heat_for_choice(2)
			escalations_done += 1
			if Ep1DinerCard.goes_live(2):
				go_live("extreme")
			gain_clout(25, "manager demand")
			if spawn_security and randf() < 0.35:
				_apply_security_hit(20.0)
			if spawn_lawyer and (npc.kind == GameNPC.Kind.MANAGER or randf() < 0.4):
				_spawn_lawyer(npc.global_position)
			_spawn_loot(npc.global_position, 30, "Drink")
	if not npc.can_talk():
		_flash("left the chat", Color.LIGHT_GRAY)
		npc.queue_free()
	_refresh_objectives()


# --- Loot / thieves / lawyer ---

func _actor_root() -> Node2D:
	var actors := world.get_node_or_null("Actors") as Node2D
	return actors if actors else world


func _spawn_loot(at: Vector2, value: int, item_name: String, on_table := false) -> void:
	var scene := preload("res://scenes/loot_item.tscn")
	var item: LootItem = scene.instantiate()
	item.value = value
	item.item_name = item_name
	if on_table:
		item.set_meta("on_table", true)
	_actor_root().add_child(item)
	if on_table:
		## Fallback when the caller did not parent onto a table root.
		item.position = at + Vector2(0.0, -6.0)
		item.z_index = 1
		if item.has_method("_seat_visual"):
			item._seat_visual()
	else:
		item.position = at + Vector2(randf_range(-12, 12), randf_range(-8, 8))
		item.z_index = 0
	item.input_pickable = true


func _spawn_lawyer(at: Vector2) -> void:
	if not spawn_lawyer:
		return
	var scene := preload("res://scenes/power_up.tscn")
	var p: GamePowerUp = scene.instantiate()
	p.global_position = at + Vector2(0, -50)
	p.add_to_group("powerup")
	_actor_root().add_child(p)
	_flash("Lawyer dropped!", Color.PURPLE)


func _strip_deferred_cast() -> void:
	## Venue flags win: diner keeps deferred cast out of Outburst.
	if not spawn_focus_stolen:
		for n in get_tree().get_nodes_in_group("focus_stolen"):
			if n is Node:
				(n as Node).queue_free()
	if not spawn_flavor_b:
		for n in get_tree().get_nodes_in_group("flavor_b"):
			if n is Node:
				(n as Node).queue_free()
		for n in get_tree().get_nodes_in_group("racial_spike"):
			if n is Node:
				(n as Node).queue_free()
	if not spawn_lawyer:
		for n in get_tree().get_nodes_in_group("powerup"):
			if n is Node:
				(n as Node).queue_free()
	if not spawn_thieves:
		for n in get_tree().get_nodes_in_group("thief"):
			if n is Node:
				(n as Node).queue_free()
	if not spawn_rival:
		for n in get_tree().get_nodes_in_group("rival"):
			if n is Node:
				(n as Node).queue_free()
	if not spawn_security:
		for n in get_tree().get_nodes_in_group("security"):
			if n is Node:
				(n as Node).queue_free()
		for n in get_tree().get_nodes_in_group("npc"):
			if n is GameNPC and (n as GameNPC).kind == GameNPC.Kind.SECURITY:
				(n as Node).queue_free()
	if not spawn_rival:
		for n in get_tree().get_nodes_in_group("npc"):
			if n is GameNPC and (n as GameNPC).kind == GameNPC.Kind.RIVAL:
				(n as Node).queue_free()


func _try_player_smash() -> void:
	pass


func _collect(item: LootItem) -> void:
	if item == null or not is_instance_valid(item):
		return
	# queue_free is deferred, so a second click or the outburst magnet in the
	# same frame would otherwise count one pickup twice.
	if bool(item.get_meta("collected", false)) or item.is_queued_for_deletion():
		return
	if held_items.size() >= Ep1DinerCard.HELD_LOOT_MAX:
		return
	item.set_meta("collected", true)
	held_items.append({"value": item.value, "name": item.item_name})
	stolen_value += item.value
	var bonus := int(item.value * 1.5) if (HeatTier.is_viral(heat) and is_live) else item.value
	gain_clout(bonus, "stole %s" % item.item_name)
	GameAudio.play("steal_loot")
	item.queue_free()
	_refresh_objectives()


func _drop_held_items() -> void:
	if held_items.is_empty():
		return
	_flash("Oof — loot flew!", Color.ORANGE)
	var dropped: Array[LootItem] = []
	for entry in held_items:
		var scene := preload("res://scenes/loot_item.tscn")
		var item: LootItem = scene.instantiate()
		item.value = entry.value
		item.item_name = entry.name
		item.global_position = player.global_position + Vector2(randf_range(-80, 80), -40)
		_actor_root().add_child(item)
		dropped.append(item)
	held_items.clear()
	_refresh_objectives()
	if spawn_thieves:
		_spawn_thieves(dropped)


func _spawn_thieves(items: Array) -> void:
	if not spawn_thieves:
		return
	var count := mini(2, items.size())
	if count > 0:
		GameAudio.play("thief")
	for i in count:
		var scene := preload("res://scenes/thief.tscn")
		var thief: Thief = scene.instantiate()
		thief.global_position = player.global_position + Vector2(-120 - i * 40, -40)
		_actor_root().add_child(thief)
		thief.chase(items[i])


func _recover_from_thief(thief: Thief) -> void:
	if thief == null or not is_instance_valid(thief):
		return
	# Click and the proximity scan can both land in one frame. Count it once.
	if bool(thief.get_meta("recovered", false)) or thief.is_queued_for_deletion():
		return
	if thief.stolen == null:
		return
	var item := thief.stolen
	if held_items.size() >= Ep1DinerCard.HELD_LOOT_MAX:
		return
	thief.set_meta("recovered", true)
	thief.stolen = null
	held_items.append({"value": item.value, "name": item.item_name})
	stolen_value += item.value
	recoveries_done += 1
	var heal := mini(50, 15 + item.value / 2)
	health = mini(Ep1DinerCard.HP_START, health + float(heal))
	gain_clout(item.value * 2, "snatched back on Live")
	_flash("Recovered! +%d HP" % heal, Color.GREEN)
	thief.queue_free()
	_refresh_objectives()


func _activate_lawyer() -> void:
	security_frozen_until = Time.get_ticks_msec() / 1000.0 + 12.0
	_flash("Lawyer on the line — security frozen!", Color.PURPLE)
	gain_clout(30, "legal flex")
	for n in get_tree().get_nodes_in_group("security"):
		if n is GameNPC:
			(n as GameNPC).is_frozen = true
			var sec := n as CanvasItem
			sec.modulate = Color(0.62, 0.62, 0.85, 1.0)
	get_tree().create_timer(12.0).timeout.connect(_unfreeze_security, CONNECT_ONE_SHOT)


func _unfreeze_security() -> void:
	for n in get_tree().get_nodes_in_group("security"):
		if n is GameNPC:
			(n as GameNPC).is_frozen = false
			(n as CanvasItem).modulate.a = 1.0


func _apply_security_hit(amount: float) -> void:
	if player.is_invincible or level_finished:
		return
	var before := health
	health -= amount
	_flash("-%d HP" % int(amount), Color.RED)
	if before - health >= 20.0 or health < 50.0:
		_drop_held_items()
	_spawn_security_if_needed()


func _spawn_security_if_needed() -> void:
	if not spawn_security:
		return
	for n in get_tree().get_nodes_in_group("security"):
		return
	var scene := preload("res://scenes/npc.tscn")
	var sec: GameNPC = scene.instantiate()
	sec.kind = GameNPC.Kind.SECURITY
	sec.global_position = player.global_position + Vector2(180, -80)
	sec.add_to_group("security")
	sec.add_to_group("npc")
	_actor_root().add_child(sec)


func _update_security(delta: float) -> void:
	var now := Time.get_ticks_msec() / 1000.0
	var frozen := now < security_frozen_until
	for n in get_tree().get_nodes_in_group("security"):
		if n is GameNPC:
			var sec := n as GameNPC
			if frozen or sec.is_frozen or player.is_invincible:
				continue
			var to_player: Vector2 = player.global_position - sec.global_position
			if to_player.length() > 8.0:
				sec.face_vector(to_player)
				sec.global_position += to_player.normalized() * 120.0 * delta
			if to_player.length() < 42.0:
				if not sec.has_meta("hit_cd") or now > sec.get_meta("hit_cd"):
					_apply_security_hit(20.0)
					sec.set_meta("hit_cd", now + 1.4)


func _update_thieves() -> void:
	for n in get_tree().get_nodes_in_group("thief"):
		if n is Thief:
			var thief := n as Thief
			if thief.stolen != null and player.global_position.distance_to(thief.global_position) < 55.0:
				_recover_from_thief(thief)


func _magnet_steal() -> void:
	for n in get_tree().get_nodes_in_group("loot"):
		if held_items.size() >= Ep1DinerCard.HELD_LOOT_MAX:
			break
		if n is LootItem and player.global_position.distance_to((n as Node2D).global_position) < 220.0:
			_collect(n as LootItem)


func _destroy_props() -> void:
	## In-place intact→broken swap lives on the venue. No destroy radius.
	pass


# --- End states ---

func _win_level() -> void:
	if level_finished:
		return
	level_finished = true
	is_live = false
	live_banner.visible = false
	if rec_dot:
		rec_dot.visible = false
	end_title.text = Ep1DinerCard.WIN_TITLE
	end_subtitle.text = "Clout: %d\nTrend Potential: High" % clout
	end_panel.visible = true
	# Venue Dominated sting plays with the bed stopped. bgm_ending is still
	# absent; the delayed request is unchanged and stays silent until that wav exists.
	GameAudio.stop_for_stinger()
	GameAudio.play("win_venue_dominated")
	get_tree().create_timer(1.05).timeout.connect(func() -> void:
		if is_instance_valid(self):
			GameAudio.play_ending()
	)


func _game_over() -> void:
	if level_finished:
		return
	level_finished = true
	is_live = false
	live_banner.visible = false
	if rec_dot:
		rec_dot.visible = false
	end_title.text = Ep1DinerCard.LOSE_TITLE
	end_subtitle.text = "Security shut it down.\nClout: %d" % clout
	end_panel.visible = true
	# Bit Ended sting plays with the bed stopped.
	GameAudio.stop_for_stinger()
	GameAudio.play("lose_bit_ended")


func start_rival_focus() -> void:
	if not spawn_rival:
		return
	GameAudio.enter_rival()
	if get_tree().get_nodes_in_group("rival").is_empty():
		var scene := preload("res://scenes/rival.tscn")
		var rival: GameNPC = scene.instantiate()
		rival.kind = GameNPC.Kind.RIVAL
		rival.global_position = player.global_position + Vector2(140, -60)
		rival.add_to_group("rival")
		_actor_root().add_child(rival)


func defeat_rival() -> void:
	GameAudio.exit_rival()


func _pulse_rec_dot() -> void:
	if rec_dot == null:
		return
	var tw := create_tween()
	tw.set_loops()
	tw.tween_property(rec_dot, "modulate:a", 0.25, 0.45)
	tw.tween_property(rec_dot, "modulate:a", 1.0, 0.45)


func _apply_venue_camera() -> void:
	var cam := _game_camera()
	if cam == null:
		return
	## Parent-follow + offset = venue_center - player inverts pan (move left → camera right).
	if player and cam.get_parent() == player:
		var host: Node = world if world else self
		player.remove_child(cam)
		host.add_child(cam)
	if venue_camera_center != Vector2.INF:
		cam.global_position = venue_camera_center
	cam.offset = camera_shake


func _game_camera() -> Camera2D:
	var world_cam := get_node_or_null("World/Camera2D") as Camera2D
	if world_cam:
		return world_cam
	if player:
		var on_player := player.get_node_or_null("Camera2D") as Camera2D
		if on_player:
			return on_player
	return null


func _shake_camera(amount: float = 6.0, time: float = 0.25) -> void:
	var tw := create_tween()
	var steps := maxi(4, int(time / 0.04))
	for i in steps:
		var jitter := Vector2(randf_range(-amount, amount), randf_range(-amount, amount))
		tw.tween_property(self, "camera_shake", jitter, time / float(steps))
	tw.tween_property(self, "camera_shake", Vector2.ZERO, 0.05)


func _flash(text: String, color: Color) -> void:
	flash_label.text = text
	flash_label.modulate = color
	flash_label.modulate.a = 1.0
	var tw := create_tween()
	tw.tween_property(flash_label, "modulate:a", 0.0, 1.2)
