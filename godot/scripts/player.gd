extends CharacterBody2D
class_name Player

const SPEED := 220.0
const WALK_FPS := 10.0
const TARGET_PORTRAIT_H := 72.0
const PIXEL_SCALE := 3

## Approved Jada camera: top-down 45° iso diagonals (SW/SE/NE/NW).
## Idle + walk come from jada-iso-pass1 slices. Old portraits are pose fallback only.
const FRAME_DIR := "res://assets/jada/"
const IDLE_FILES := {
	"sw": "idle_sw.png",
	"se": "idle_se.png",
	"ne": "idle_ne.png",
	"nw": "idle_nw.png",
}
const WALK_FILES := {
	"sw": ["walk_sw_0.png", "walk_sw_1.png", "walk_sw_2.png", "walk_sw_3.png"],
	"se": ["walk_se_0.png", "walk_se_1.png", "walk_se_2.png", "walk_se_3.png"],
	"ne": ["walk_ne_0.png", "walk_ne_1.png", "walk_ne_2.png", "walk_ne_3.png"],
	"nw": ["walk_nw_0.png", "walk_nw_1.png", "walk_nw_2.png", "walk_nw_3.png"],
}
const POSE_FILES := {
	"point": "pose_point.png",
	"angry": "pose_angry.png",
	"live": "pose_live.png",
	"glam": "pose_glam.png",
	"hurt": "pose_hurt.png",
}
const TEMP_POSES := {
	"idle": "res://assets/jada/Jada_idle_handsHips.png",
	"point": "res://assets/jada/Jada_point.png",
	"angry": "res://assets/jada/Jada_angry_steam.png",
	"live": "res://assets/jada/Jada_crop_angry_live.png",
	"glam": "res://assets/jada/Jada_idle_handsHips.png",
	"hurt": "res://assets/jada/Jada_angry_steam.png",
}

@onready var sprite: Sprite2D = $Sprite2D

var is_invincible := false
var move_target: Vector2 = Vector2.INF
var pose := "idle"
var facing := "se"
var _walk_acc := 0.0
var _walk_frame := 0
var _was_moving := false


func _ready() -> void:
	motion_mode = MOTION_MODE_FLOATING
	sprite.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	_refresh_sprite(false)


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

	if moving:
		_walk_acc += delta
		var step := 1.0 / WALK_FPS
		while _walk_acc >= step:
			_walk_acc -= step
			_walk_frame = (_walk_frame + 1) % 4
	else:
		_walk_acc = 0.0
		_walk_frame = 0

	if moving != _was_moving or moving:
		_refresh_sprite(moving)
	_was_moving = moving

	move_and_slide()


func set_move_target(world_pos: Vector2) -> void:
	move_target = world_pos


func set_pose(new_pose: String) -> void:
	if new_pose == pose and sprite.texture != null and not _was_moving:
		return
	pose = new_pose
	_refresh_sprite(_was_moving)


func sync_pose(heat: float, is_live: bool, is_outburst: bool) -> void:
	if is_outburst or (is_live and HeatTier.is_viral(heat)):
		set_pose("live")
	elif HeatTier.is_viral(heat) or is_live:
		set_pose("angry")
	elif heat >= 30.0:
		set_pose("point")
	else:
		set_pose("idle")


func _refresh_sprite(moving: bool) -> void:
	var tex: Texture2D = null
	var used_temp := false
	if moving:
		tex = _walk_texture(facing, _walk_frame)
		if tex == null:
			tex = _idle_texture(facing)
	elif pose != "idle":
		tex = _load_frame(POSE_FILES.get(pose, ""))
		if tex == null:
			tex = _load_abs(TEMP_POSES.get(pose, TEMP_POSES["idle"]))
			used_temp = tex != null
	if tex == null:
		tex = _idle_texture(facing)
	if tex == null:
		tex = _load_abs(TEMP_POSES["idle"])
		used_temp = tex != null

	if tex == null:
		return
	sprite.texture = tex
	# Approved iso frames already have all 4 dirs. Only mirror leftover portraits.
	sprite.flip_h = used_temp and (facing == "sw" or facing == "nw")
	_apply_scale(tex)


func _idle_texture(dir: String) -> Texture2D:
	return _load_frame(IDLE_FILES.get(dir, ""))


func _walk_texture(dir: String, frame: int) -> Texture2D:
	var files: Array = WALK_FILES.get(dir, [])
	if frame < 0 or frame >= files.size():
		return null
	return _load_frame(str(files[frame]))


func _load_frame(filename: String) -> Texture2D:
	if filename == "":
		return null
	return _load_abs(FRAME_DIR + filename)


func _load_abs(path: String) -> Texture2D:
	if path == "" or not ResourceLoader.exists(path):
		return null
	return load(path) as Texture2D


func _apply_scale(tex: Texture2D) -> void:
	var tex_size := tex.get_size()
	if tex_size.y <= 96.0:
		sprite.scale = Vector2(PIXEL_SCALE, PIXEL_SCALE)
		sprite.offset = Vector2(0.0, -tex_size.y * 0.42)
	else:
		var scale_factor := TARGET_PORTRAIT_H / tex_size.y
		sprite.scale = Vector2(scale_factor, scale_factor)
		sprite.offset = Vector2(0.0, -28.0)
