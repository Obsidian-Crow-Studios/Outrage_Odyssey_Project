extends CharacterBody2D
class_name Player

const SPEED := 180.0
const WALK_FPS := 8.0
const PIXEL_SCALE := 1.0
const FOOT_OFFSET := -32.0
const SMASH_FPS := 10.0

## Pass 2 Jada only — 8-bit iso frames. Old portraits are not used in-world.
const IDLE_FILES := {
	"sw": "idle_sw.png",
	"se": "idle_se.png",
	"ne": "idle_ne.png",
	"nw": "idle_nw.png",
}

@onready var sprite: AnimatedSprite2D = $Anim

var is_invincible := false
var move_target: Vector2 = Vector2.INF
var pose := "idle"
var facing := "se"
var _was_moving := false
var _has_sw_walk := false
var _playing := ""
var _walk_phase := 0.0
var _last_facing := "se"
var is_smashing := false


func _ready() -> void:
	add_to_group("player")
	motion_mode = MOTION_MODE_FLOATING
	collision_mask = 2 | 4
	var hull := get_node_or_null("CollisionPolygon2D") as CollisionPolygon2D
	if hull:
		hull.polygon = IsoHelper.diamond_points(40.0, 22.0)
	sprite.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	sprite.centered = true
	sprite.sprite_frames = _build_frames()
	sprite.scale = Vector2(PIXEL_SCALE, PIXEL_SCALE)
	sprite.offset = Vector2(0.0, FOOT_OFFSET)
	sprite.play("idle_se")
	_playing = "idle_se"


func _physics_process(delta: float) -> void:
	if is_smashing:
		velocity = Vector2.ZERO
		move_and_slide()
		sprite.offset.y = FOOT_OFFSET
		return
	var input_dir := Input.get_vector("move_left", "move_right", "move_up", "move_down")
	var moving := false
	if input_dir != Vector2.ZERO:
		velocity = input_dir.normalized() * SPEED
		move_target = Vector2.INF
		facing = IsoHelper.facing_from_vector(input_dir)
		moving = true
	elif move_target != Vector2.INF:
		var to := move_target - global_position
		if to.length() < 6.0:
			move_target = Vector2.INF
			velocity = Vector2.ZERO
		else:
			velocity = to.normalized() * SPEED
			facing = IsoHelper.facing_from_vector(to)
			moving = true
	else:
		velocity = Vector2.ZERO

	if moving != _was_moving or facing != _last_facing:
		_play_locomotion(moving)
	_was_moving = moving
	_last_facing = facing
	sprite.offset.y = FOOT_OFFSET
	move_and_slide()


func set_move_target(world_pos: Vector2) -> void:
	move_target = world_pos


func try_smash() -> bool:
	if is_smashing:
		return false
	is_smashing = true
	move_target = Vector2.INF
	velocity = Vector2.ZERO
	_play_smash()
	return true


func _play_smash() -> void:
	var dir := facing
	var anim := "smash_%s" % dir
	if sprite.sprite_frames and sprite.sprite_frames.has_animation(anim) and sprite.sprite_frames.get_frame_count(anim) > 0:
		_playing = anim
		sprite.play(anim)
		if not sprite.animation_finished.is_connected(_end_smash):
			sprite.animation_finished.connect(_end_smash, CONNECT_ONE_SHOT)
		return
	## Stub hook — Art will drop jada_smash_* 8-dir sheets into pass2/.
	var tw := create_tween()
	tw.tween_property(sprite, "scale", Vector2(1.18, 0.88), 0.05)
	tw.tween_property(sprite, "rotation", 0.18 if facing.ends_with("e") else -0.18, 0.06)
	tw.tween_property(sprite, "scale", Vector2(0.92, 1.12), 0.07)
	tw.tween_property(sprite, "rotation", 0.0, 0.07)
	tw.parallel().tween_property(sprite, "scale", Vector2.ONE, 0.08)
	tw.finished.connect(_end_smash, CONNECT_ONE_SHOT)


func _end_smash() -> void:
	is_smashing = false
	sprite.rotation = 0.0
	sprite.scale = Vector2(PIXEL_SCALE, PIXEL_SCALE)
	_play_locomotion(_was_moving)


func set_pose(new_pose: String) -> void:
	pose = new_pose
	_apply_pose_modulate()


func sync_pose(heat: float, is_live: bool, is_outburst: bool) -> void:
	if is_outburst:
		set_pose("live")
	elif is_live and HeatTier.is_viral(heat):
		set_pose("live")
	elif HeatTier.is_viral(heat) or is_live:
		set_pose("angry")
	elif heat >= 30.0:
		set_pose("point")
	else:
		set_pose("idle")


func _play_locomotion(moving: bool) -> void:
	var dir := facing
	var flip := false
	if moving and facing == "sw" and not _has_sw_walk:
		dir = "se"
		flip = true
	var anim := ("walk_" if moving else "idle_") + dir
	sprite.flip_h = flip
	# Never restart a playing cycle — that froze Jada on frame 0.
	if _playing == anim and sprite.is_playing():
		return
	if sprite.sprite_frames and sprite.sprite_frames.has_animation(anim) and sprite.sprite_frames.get_frame_count(anim) > 0:
		_playing = anim
		sprite.play(anim)
	elif sprite.sprite_frames and sprite.sprite_frames.has_animation("idle_se"):
		_playing = "idle_se"
		sprite.play("idle_se")


func _apply_pose_modulate() -> void:
	# Keep the 8-bit sheet on screen; heat/Live is juice, not a portrait swap.
	match pose:
		"live":
			sprite.modulate = Color(1.15, 0.72, 0.95)
		"angry":
			sprite.modulate = Color(1.12, 0.82, 0.82)
		"point":
			sprite.modulate = Color(1.08, 0.95, 0.82)
		_:
			sprite.modulate = Color.WHITE
	if is_invincible:
		sprite.modulate.a = 0.7
	else:
		sprite.modulate.a = 1.0


func _build_frames() -> SpriteFrames:
	var frames := SpriteFrames.new()
	var idle_tex: Dictionary = {}
	for dir in IsoHelper.FACINGS:
		var idle_name := "idle_%s" % dir
		frames.add_animation(idle_name)
		frames.set_animation_loop(idle_name, true)
		frames.set_animation_speed(idle_name, 1.0)
		var tex := IsoFrames.load_jada(str(IDLE_FILES.get(dir, "")))
		if tex:
			idle_tex[dir] = tex
			frames.add_frame(idle_name, tex)

	var se_walk := IsoFrames.make_walk_cycle(IsoFrames.load_jada_walk("se"), idle_tex.get("se") as Texture2D)
	var sw_walk := IsoFrames.make_walk_cycle(IsoFrames.load_jada_walk("sw"), idle_tex.get("sw") as Texture2D)
	_has_sw_walk = IsoFrames.unique_count(IsoFrames.load_jada_walk("sw")) >= 2
	if not _has_sw_walk:
		sw_walk.clear()

	_add_walk(frames, "se", se_walk)
	if _has_sw_walk:
		_add_walk(frames, "sw", sw_walk)
	_add_walk(frames, "ne", IsoFrames.make_walk_cycle(IsoFrames.load_jada_walk("ne"), idle_tex.get("ne") as Texture2D))
	_add_walk(frames, "nw", IsoFrames.make_walk_cycle(IsoFrames.load_jada_walk("nw"), idle_tex.get("nw") as Texture2D))
	_add_smash_anims(frames)
	return frames


func _add_smash_anims(frames: SpriteFrames) -> void:
	## Ready for N/NE/E/SE/S/SW/W/NW when Art lands jada_smash_* frames.
	for dir in IsoFrames.SMASH_DIRS_8:
		var smash_name := "smash_%s" % dir
		frames.add_animation(smash_name)
		frames.set_animation_loop(smash_name, false)
		frames.set_animation_speed(smash_name, SMASH_FPS)
		for tex in IsoFrames.load_jada_smash(dir):
			if tex:
				frames.add_frame(smash_name, tex)


func _add_walk(frames: SpriteFrames, dir: String, textures: Array[Texture2D]) -> void:
	var walk_name := "walk_%s" % dir
	frames.add_animation(walk_name)
	frames.set_animation_loop(walk_name, true)
	frames.set_animation_speed(walk_name, WALK_FPS)
	for tex in textures:
		if tex:
			frames.add_frame(walk_name, tex)
