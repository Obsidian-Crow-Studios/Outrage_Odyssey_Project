extends CharacterBody2D
class_name GameNPC

enum Kind { WAITER, MANAGER, SECURITY, PATRON, RIVAL }

@export var kind: Kind = Kind.WAITER
@export var max_interactions := 2
@export var move_speed := 70.0
@export var facing := "se":
	set(value):
		var changed := facing != value
		facing = value
		if changed and is_node_ready() and not _moving:
			_play_locomotion(false)

var interact_count := 0
var is_frozen := false
var patrol_points: Array[Vector2] = []
## Shippable Ep1 waiters stay on short station loops. Whole-diner roam is out.
var approach_player := false
var station_home := Vector2.INF
var station_probes: Array[Vector2] = []
var serve_radius := 110.0
var waiter_role := ""

@onready var sprite: AnimatedSprite2D = $Anim
@onready var label: Label = $Label

var _patrol_i := 0
var _wait := 0.0
var _playing := ""
var _moving := false
var _stuck := 0.0
const PIXEL_SCALE := 1.0
const FOOT_OFFSET := -32.0


func _ready() -> void:
	y_sort_enabled = true
	motion_mode = MOTION_MODE_FLOATING
	collision_layer = 4
	collision_mask = 1 | 2 | 4
	add_to_group("npc")
	var hull := get_node_or_null("CollisionPolygon2D") as CollisionPolygon2D
	if hull:
		hull.polygon = IsoHelper.diamond_points(36.0, 20.0)
	sprite.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	sprite.texture_repeat = CanvasItem.TEXTURE_REPEAT_DISABLED
	sprite.centered = true
	sprite.offset = Vector2(0, FOOT_OFFSET)
	sprite.scale = Vector2(PIXEL_SCALE, PIXEL_SCALE)
	sprite.y_sort_enabled = false
	texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	IsoFrames.apply_actor_opaque_draw(sprite)
	sprite.sprite_frames = _build_frames()
	_fit_to_jada_height()
	_play_locomotion(false)
	match kind:
		Kind.WAITER:
			label.text = "Waiter"
			move_speed = 42.0
		Kind.MANAGER:
			label.text = "Manager"
			move_speed = 0.0
		Kind.SECURITY:
			label.text = "Security"
			move_speed = 120.0
		Kind.RIVAL:
			label.text = "Rival"
			move_speed = 74.0
			sprite.modulate = Color(1.12, 0.82, 1.05)
		Kind.PATRON:
			label.text = "Patron"
	force_opaque()
	label.position.y = -70.0
	var click := get_node_or_null("Click") as Area2D
	if click:
		click.input_pickable = true
		click.collision_layer = 4
		click.collision_mask = 0


func _physics_process(delta: float) -> void:
	force_opaque()
	if is_frozen:
		velocity = Vector2.ZERO
		move_and_slide()
		_play_locomotion(false)
		return
	if kind == Kind.SECURITY:
		_play_locomotion(_moving)
		return
	_tick_move(delta)


func set_patrol(points: Array[Vector2]) -> void:
	patrol_points = points
	_patrol_i = 0


func set_station() -> void:
	patrol_points.clear()
	_patrol_i = 0
	station_home = Vector2.INF
	move_speed = 0.0
	approach_player = false
	velocity = Vector2.ZERO


func set_station_loop(home: Vector2, points: Array[Vector2], speed: float = 26.0, probes: Array = []) -> void:
	station_home = home
	patrol_points = points
	station_probes.clear()
	for probe in probes:
		station_probes.append(probe)
	_patrol_i = 0
	move_speed = speed
	approach_player = false
	## Stay on the station lane. Layer 2 counters would shove staff onto the floor.
	collision_mask = 0


func force_opaque() -> void:
	## Staff must stay solid. LIVE/Outburst must not ghost waiters/manager.
	## Assign whole Colors — `modulate.a = 1` on a copy does not write back.
	_clamp_canvas_opaque(self)
	texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	if sprite:
		_clamp_canvas_opaque(sprite)
		if kind != Kind.RIVAL:
			sprite.modulate = Color.WHITE
			sprite.self_modulate = Color.WHITE
		sprite.y_sort_enabled = false
		IsoFrames.apply_actor_opaque_draw(sprite)
	var n := get_parent()
	while n is CanvasItem:
		_clamp_canvas_opaque(n as CanvasItem)
		n = n.get_parent()


func _clamp_canvas_opaque(ci: CanvasItem) -> void:
	var m := ci.modulate
	m.a = 1.0
	ci.modulate = m
	var s := ci.self_modulate
	s.a = 1.0
	ci.self_modulate = s


func role_id() -> String:
	match kind:
		Kind.WAITER: return "waiter"
		Kind.MANAGER: return "manager"
		Kind.SECURITY: return "security"
		Kind.RIVAL: return "rival"
		_: return "waiter"


func face_vector(dir: Vector2) -> void:
	if dir == Vector2.ZERO:
		return
	facing = IsoHelper.facing_from_vector(dir)
	_play_locomotion(dir.length() > 4.0)


func _fit_to_jada_height() -> void:
	## Pass2 Art frames are uncropped (waiter ~64×180, manager ~180×294).
	## Fit visual height to Jada's 48×64 so the diner stays readable.
	if sprite.sprite_frames == null or not sprite.sprite_frames.has_animation("idle_se"):
		return
	if sprite.sprite_frames.get_frame_count("idle_se") < 1:
		return
	var tex := sprite.sprite_frames.get_frame_texture("idle_se", 0)
	if tex == null:
		return
	var h := float(tex.get_height())
	if h <= 72.0:
		return
	var s := 64.0 / h
	sprite.scale = Vector2(s, s)


func _has_anim(name: String) -> bool:
	return sprite.sprite_frames != null and sprite.sprite_frames.has_animation(name) and sprite.sprite_frames.get_frame_count(name) > 0


func _play_locomotion(moving: bool) -> void:
	_moving = moving
	var dir := facing
	var flip := false
	var anim := ("walk_" if moving else "idle_") + dir
	if not _has_anim(anim):
		for fallback in IsoHelper.anim_fallbacks(dir):
			var candidate := ("walk_" if moving else "idle_") + fallback
			if _has_anim(candidate):
				dir = fallback
				anim = candidate
				break
	if not _has_anim(anim) and dir == "sw":
		dir = "se"
		flip = true
		anim = ("walk_" if moving else "idle_") + dir
	if moving and not _has_anim(anim):
		anim = "idle_" + dir
	if not _has_anim(anim):
		anim = "idle_se"
	sprite.flip_h = flip
	if _playing == anim and sprite.is_playing():
		return
	if _has_anim(anim):
		_playing = anim
		sprite.play(anim)


func _tick_move(delta: float) -> void:
	var serving := _player_wants_service()
	var dest := station_home if serving and station_home != Vector2.INF else _next_dest()
	if dest == Vector2.INF:
		velocity = Vector2.ZERO
		move_and_slide()
		_play_locomotion(false)
		return
	if _wait > 0.0:
		_wait -= delta
		velocity = Vector2.ZERO
		move_and_slide()
		_play_locomotion(false)
		_clamp_to_station()
		return
	var to := dest - global_position
	if to.length() < 10.0:
		global_position = dest
		if serving:
			_wait = 0.22
			facing = "se"
		else:
			_patrol_i = (_patrol_i + 1) % maxi(patrol_points.size(), 1)
			_wait = 0.95
			facing = "se"
		_stuck = 0.0
		velocity = Vector2.ZERO
		move_and_slide()
		_play_locomotion(false)
		_clamp_to_station()
		return
	velocity = to.normalized() * move_speed
	face_vector(to)
	move_and_slide()
	_clamp_to_station()
	if get_real_velocity().length() < 6.0:
		_stuck += delta
		if _stuck > 0.4:
			## Blocked: stop and face. Do not skip/teleport off the station.
			velocity = Vector2.ZERO
			move_and_slide()
			_play_locomotion(false)
			face_vector(to)
			_clamp_to_station()
	else:
		_stuck = 0.0


func _player_wants_service() -> bool:
	if station_home == Vector2.INF:
		return false
	var p := get_tree().get_first_node_in_group("player") as Node2D
	if p == null:
		return false
	if p.global_position.distance_to(station_home) < serve_radius:
		return true
	for probe in station_probes:
		if p.global_position.distance_to(probe) < serve_radius:
			return true
	return false


func _clamp_to_station() -> void:
	if waiter_role == "" or (patrol_points.is_empty() and station_home == Vector2.INF):
		return
	var min_x := INF
	var max_x := -INF
	var min_y := INF
	var max_y := -INF
	for p in patrol_points:
		min_x = minf(min_x, p.x)
		max_x = maxf(max_x, p.x)
		min_y = minf(min_y, p.y)
		max_y = maxf(max_y, p.y)
	if station_home != Vector2.INF:
		min_x = minf(min_x, station_home.x)
		max_x = maxf(max_x, station_home.x)
		min_y = minf(min_y, station_home.y)
		max_y = maxf(max_y, station_home.y)
	if min_x == INF:
		return
	var pad := 12.0
	global_position.x = clampf(global_position.x, min_x - pad, max_x + pad)
	global_position.y = clampf(global_position.y, min_y - pad, max_y + pad)


func _next_dest() -> Vector2:
	if patrol_points.is_empty():
		return Vector2.INF
	return patrol_points[_patrol_i]


func _build_frames() -> SpriteFrames:
	var frames := SpriteFrames.new()
	var role := role_id()
	for dir in IsoHelper.FACINGS_8:
		var idle_name := "idle_%s" % dir
		frames.add_animation(idle_name)
		frames.set_animation_loop(idle_name, true)
		frames.set_animation_speed(idle_name, 1.0)
		var idle_cycle := IsoFrames.load_npc_cycle(role, "idle", dir)
		var idle_tex: Texture2D = idle_cycle[0] if not idle_cycle.is_empty() else null
		if idle_tex:
			frames.add_frame(idle_name, idle_tex)
		var walk_name := "walk_%s" % dir
		frames.add_animation(walk_name)
		frames.set_animation_loop(walk_name, true)
		frames.set_animation_speed(walk_name, 7.0)
		## No drawn cycle yet: one placeholder frame holds this direction's idle.
		## Real sheets play in order at 7 fps. make_walk_cycle does not bob.
		var walk_cycle := IsoFrames.make_walk_cycle(IsoFrames.load_npc_cycle(role, "walk", dir), idle_tex)
		for tex in walk_cycle:
			if tex:
				frames.add_frame(walk_name, tex)
	return frames


func can_talk() -> bool:
	return kind != Kind.SECURITY and kind != Kind.RIVAL and interact_count < max_interactions and not is_frozen


func kind_name() -> String:
	match kind:
		Kind.WAITER: return "waiter"
		Kind.MANAGER: return "manager"
		Kind.SECURITY: return "security"
		Kind.RIVAL: return "rival"
		_: return "patron"


func dialogue_options() -> PackedStringArray:
	match kind:
		Kind.WAITER:
			return PackedStringArray([
				'Neutral: "Can I get that refill?"',
				'Escalate: "I\'ve been waiting longer than that table."',
				'Extreme: "I\'m going Live. Get me the manager — now."',
			])
		Kind.MANAGER:
			return PackedStringArray([
				'Neutral: "Can we fix my order?"',
				'Escalate: "I paid for an experience. This isn\'t it."',
				'Extreme: "Chat\'s watching. Call corporate — and my lawyer."',
			])
		_:
			if waiter_role == "kitchen" or str(get_meta("waiter_role", "")) == "kitchen":
				return PackedStringArray([
					'Neutral: "Order up — fries are staging."',
					'Escalate: "That ticket\'s been sitting. Hurry it."',
					'Extreme: "Going Live on this kitchen. Chat wants the cook."',
				])
			return PackedStringArray([
				'Neutral: "Excuse me?"',
				'Escalate: "Really? You\'re gonna do me like that?"',
				'Extreme: "Going Live. Everyone\'s about to see this."',
			])
