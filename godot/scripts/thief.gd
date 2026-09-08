extends CharacterBody2D
class_name Thief

var stolen: LootItem = null
var target_item: LootItem = null
const SPEED := 180.0
const PIXEL_SCALE := 2.0
const FOOT_OFFSET := -32.0

@onready var sprite: AnimatedSprite2D = $Anim

var facing := "se"
var _playing := ""
var _walk_phase := 0.0


func _ready() -> void:
	y_sort_enabled = true
	sprite.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	sprite.centered = true
	sprite.offset = Vector2(0, FOOT_OFFSET)
	sprite.scale = Vector2(PIXEL_SCALE, PIXEL_SCALE)
	sprite.sprite_frames = _build_frames()
	_play_anim(false)


func chase(item: LootItem) -> void:
	target_item = item


func _physics_process(delta: float) -> void:
	if stolen != null:
		velocity = Vector2(-180.0, -80.0)
		facing = IsoHelper.facing_from_vector(velocity)
		_play_anim(true)
		_bob(delta, true)
		move_and_slide()
		stolen.global_position = global_position + Vector2(0, -24)
		if global_position.x < -200.0 or global_position.y < -200.0:
			queue_free()
		return

	if target_item == null or not is_instance_valid(target_item):
		velocity = Vector2.ZERO
		_play_anim(false)
		_bob(delta, false)
		return

	var to_item := target_item.global_position - global_position
	if to_item.length() < 28.0:
		grab(target_item)
		return

	velocity = to_item.normalized() * SPEED
	facing = IsoHelper.facing_from_vector(velocity)
	_play_anim(true)
	_bob(delta, true)
	move_and_slide()


func grab(item: LootItem) -> void:
	if stolen != null:
		return
	stolen = item
	target_item = null
	item.get_parent().remove_child(item)
	add_child(item)
	item.position = Vector2(0, -40)


func _has_anim(name: String) -> bool:
	return sprite.sprite_frames != null and sprite.sprite_frames.has_animation(name) and sprite.sprite_frames.get_frame_count(name) > 0


func _play_anim(moving: bool) -> void:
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


func _bob(delta: float, moving: bool) -> void:
	if moving:
		_walk_phase += delta * 12.0
		sprite.offset.y = FOOT_OFFSET + sin(_walk_phase) * 2.0
	else:
		_walk_phase = 0.0
		sprite.offset.y = FOOT_OFFSET


func _build_frames() -> SpriteFrames:
	var frames := SpriteFrames.new()
	for dir in IsoHelper.FACINGS:
		var idle_name := "idle_%s" % dir
		frames.add_animation(idle_name)
		frames.set_animation_loop(idle_name, true)
		frames.set_animation_speed(idle_name, 1.0)
		var idle_cycle := IsoFrames.load_npc_cycle("thief", "idle", dir)
		var idle_tex: Texture2D = idle_cycle[0] if not idle_cycle.is_empty() else null
		if idle_tex:
			frames.add_frame(idle_name, idle_tex)
		var walk_name := "walk_%s" % dir
		frames.add_animation(walk_name)
		frames.set_animation_loop(walk_name, true)
		frames.set_animation_speed(walk_name, 7.0)
		var walk_cycle := IsoFrames.make_walk_cycle(IsoFrames.load_npc_cycle("thief", "walk", dir), idle_tex)
		for tex in walk_cycle:
			if tex:
				frames.add_frame(walk_name, tex)
	return frames
