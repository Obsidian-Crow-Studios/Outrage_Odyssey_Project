extends CharacterBody2D
class_name Player

const SPEED := 180.0
const WALK_FPS := 8.0
const PIXEL_SCALE := 1.3

## Pass 2 Jada only — 8-bit iso frames. Old portraits are not used in-world.
const IDLE_FILES := {
	"sw": "idle_sw.png",
	"se": "idle_se.png",
	"ne": "idle_ne.png",
	"nw": "idle_nw.png",
}
# Desktop lock: full SE/SW cycles (jada_walk_*). Keep prior NE/NW.
# Missing files fall back to walk_se_00 / flip_h.
const WALK_FILES := {
	"se": ["jada_walk_se_00.png", "jada_walk_se_01.png", "jada_walk_se_02.png", "jada_walk_se_03.png"],
	"sw": ["jada_walk_sw_00.png", "jada_walk_sw_01.png", "jada_walk_sw_02.png", "jada_walk_sw_03.png"],
	"ne": ["walk_ne_00.png", "walk_ne_01.png", "walk_ne_02.png", "walk_ne_03.png"],
	"nw": ["walk_nw_00.png", "walk_nw_01.png", "walk_nw_02.png", "walk_nw_03.png"],
}

@onready var sprite: AnimatedSprite2D = $Anim

var is_invincible := false
var move_target: Vector2 = Vector2.INF
var pose := "idle"
var facing := "se"
var _was_moving := false
var _has_sw_walk := false


func _ready() -> void:
	motion_mode = MOTION_MODE_FLOATING
	sprite.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	sprite.centered = true
	sprite.sprite_frames = _build_frames()
	sprite.scale = Vector2(PIXEL_SCALE, PIXEL_SCALE)
	sprite.offset = Vector2(0.0, -30.0)
	sprite.play("idle_se")


func _physics_process(delta: float) -> void:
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

	if moving != _was_moving or moving:
		_play_locomotion(moving)
	_was_moving = moving
	move_and_slide()


func set_move_target(world_pos: Vector2) -> void:
	move_target = world_pos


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
	if sprite.animation != anim or not sprite.is_playing():
		if sprite.sprite_frames and sprite.sprite_frames.has_animation(anim):
			sprite.play(anim)
		elif sprite.sprite_frames and sprite.sprite_frames.has_animation("idle_se"):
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
	for dir in IsoHelper.FACINGS:
		var idle_name := "idle_%s" % dir
		frames.add_animation(idle_name)
		frames.set_animation_loop(idle_name, true)
		frames.set_animation_speed(idle_name, 1.0)
		var idle_tex := IsoFrames.load_jada(str(IDLE_FILES.get(dir, "")))
		if idle_tex:
			frames.add_frame(idle_name, idle_tex)
	for dir in WALK_FILES:
		var walk_name := "walk_%s" % dir
		frames.add_animation(walk_name)
		frames.set_animation_loop(walk_name, true)
		frames.set_animation_speed(walk_name, WALK_FPS)
		var files: Array = WALK_FILES[dir]
		for filename in files:
			var tex := IsoFrames.load_jada(str(filename))
			if tex:
				frames.add_frame(walk_name, tex)
		if frames.get_frame_count(walk_name) == 1:
			var f0 := frames.get_frame_texture(walk_name, 0)
			if f0:
				frames.add_frame(walk_name, f0)
	_has_sw_walk = frames.has_animation("walk_sw") and frames.get_frame_count("walk_sw") > 0
	return frames
