extends CharacterBody2D
class_name Thief

var stolen: LootItem = null
var target_item: LootItem = null
const SPEED := 180.0

@onready var sprite: AnimatedSprite2D = $Anim

var facing := "se"


func _ready() -> void:
	y_sort_enabled = true
	sprite.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	sprite.centered = true
	sprite.offset = Vector2(0, -28)
	sprite.sprite_frames = _build_frames()
	_play_anim(false)


func chase(item: LootItem) -> void:
	target_item = item


func _physics_process(delta: float) -> void:
	if stolen != null:
		velocity = Vector2(-180.0, -80.0)
		facing = IsoHelper.facing_from_vector(velocity)
		_play_anim(true)
		move_and_slide()
		stolen.global_position = global_position + Vector2(0, -24)
		if global_position.x < -200.0 or global_position.y < -200.0:
			queue_free()
		return

	if target_item == null or not is_instance_valid(target_item):
		velocity = Vector2.ZERO
		_play_anim(false)
		return

	var to_item := target_item.global_position - global_position
	if to_item.length() < 28.0:
		grab(target_item)
		return

	velocity = to_item.normalized() * SPEED
	facing = IsoHelper.facing_from_vector(velocity)
	_play_anim(true)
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
	if sprite.animation != anim or not sprite.is_playing():
		if _has_anim(anim):
			sprite.play(anim)


func _build_frames() -> SpriteFrames:
	var frames := SpriteFrames.new()
	for dir in IsoHelper.FACINGS:
		var idle_name := "idle_%s" % dir
		frames.add_animation(idle_name)
		frames.set_animation_loop(idle_name, true)
		var idle_tex := IsoFrames.load_npc("thief", "idle", dir)
		if idle_tex:
			frames.add_frame(idle_name, idle_tex)
		var walk_name := "walk_%s" % dir
		frames.add_animation(walk_name)
		frames.set_animation_loop(walk_name, true)
		frames.set_animation_speed(walk_name, 7.0)
		var walk_tex := IsoFrames.load_npc("thief", "walk", dir)
		if walk_tex:
			frames.add_frame(walk_name, walk_tex)
			frames.add_frame(walk_name, walk_tex)
	return frames
