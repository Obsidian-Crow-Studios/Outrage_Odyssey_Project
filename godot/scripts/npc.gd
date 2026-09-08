extends Area2D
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
			_play_idle()

var interact_count := 0
var is_frozen := false
var patrol_points: Array[Vector2] = []
var approach_player := false

@onready var sprite: AnimatedSprite2D = $Anim
@onready var label: Label = $Label

var _patrol_i := 0
var _wait := 0.0
var _playing := ""
var _walk_phase := 0.0
var _moving := false
const PIXEL_SCALE := 2.0
const FOOT_OFFSET := -32.0
const APPROACH_RANGE := 180.0
const APPROACH_STOP := 52.0


func _ready() -> void:
	y_sort_enabled = true
	sprite.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	sprite.centered = true
	sprite.offset = Vector2(0, FOOT_OFFSET)
	sprite.scale = Vector2(PIXEL_SCALE, PIXEL_SCALE)
	sprite.sprite_frames = _build_frames()
	_play_idle()
	match kind:
		Kind.WAITER:
			label.text = "Waiter"
			approach_player = true
			move_speed = 78.0
		Kind.MANAGER:
			label.text = "Manager"
			move_speed = 52.0
		Kind.SECURITY:
			label.text = "Security"
			move_speed = 120.0
		Kind.RIVAL:
			label.text = "Rival"
			move_speed = 60.0
			sprite.modulate = Color(1.12, 0.82, 1.05)
		Kind.PATRON:
			label.text = "Patron"
	label.position.y = -78.0


func _process(delta: float) -> void:
	if is_frozen:
		_play_locomotion(false)
		return
	if kind == Kind.SECURITY:
		_apply_walk_bob(delta, _moving)
		return
	_tick_move(delta)


func set_patrol(points: Array[Vector2]) -> void:
	patrol_points = points
	_patrol_i = 0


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


func _play_idle() -> void:
	_play_locomotion(false)


func _has_anim(name: String) -> bool:
	return sprite.sprite_frames != null and sprite.sprite_frames.has_animation(name) and sprite.sprite_frames.get_frame_count(name) > 0


func _play_locomotion(moving: bool) -> void:
	_moving = moving
	var dir := facing
	var flip := false
	var anim := ("walk_" if moving else "idle_") + dir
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
	var dest := _next_dest()
	if dest == Vector2.INF:
		_play_locomotion(false)
		_apply_walk_bob(delta, false)
		return
	if _wait > 0.0:
		_wait -= delta
		_play_locomotion(false)
		_apply_walk_bob(delta, false)
		return
	var to := dest - global_position
	if to.length() < 8.0:
		if not _is_approaching():
			_patrol_i = (_patrol_i + 1) % maxi(patrol_points.size(), 1)
			_wait = 0.35
		_play_locomotion(false)
		if to.length() > 0.5:
			face_vector(to)
		_apply_walk_bob(delta, false)
		return
	global_position += to.normalized() * move_speed * delta
	face_vector(to)
	_apply_walk_bob(delta, true)


func _next_dest() -> Vector2:
	if _is_approaching():
		var player := _player()
		if player:
			return player.global_position
	if patrol_points.is_empty():
		return Vector2.INF
	return patrol_points[_patrol_i]


func _is_approaching() -> bool:
	if not approach_player or kind != Kind.WAITER:
		return false
	var player := _player()
	if player == null:
		return false
	var d := global_position.distance_to(player.global_position)
	return d < APPROACH_RANGE and d > APPROACH_STOP


func _player() -> Node2D:
	return get_tree().get_first_node_in_group("player") as Node2D


func _apply_walk_bob(delta: float, moving: bool) -> void:
	if moving:
		_walk_phase += delta * 12.0
		sprite.offset.y = FOOT_OFFSET + sin(_walk_phase) * 2.0
	else:
		_walk_phase = 0.0
		sprite.offset.y = FOOT_OFFSET


func _build_frames() -> SpriteFrames:
	var frames := SpriteFrames.new()
	var role := role_id()
	for dir in IsoHelper.FACINGS:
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
			return PackedStringArray([
				'Neutral: "Excuse me?"',
				'Escalate: "Really? You\'re gonna do me like that?"',
				'Extreme: "Going Live. Everyone\'s about to see this."',
			])
