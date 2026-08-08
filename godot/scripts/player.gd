extends CharacterBody2D
class_name Player

const SPEED := 220.0
const POSES := {
	"idle": "res://assets/jada/Jada_idle_handsHips.png",
	"point": "res://assets/jada/Jada_point.png",
	"angry": "res://assets/jada/Jada_angry_steam.png",
	"live": "res://assets/jada/Jada_crop_angry_live.png",
}

@onready var sprite: Sprite2D = $Sprite2D

var is_invincible := false
var move_target: Vector2 = Vector2.INF
var pose := "idle"


func _ready() -> void:
	motion_mode = MOTION_MODE_FLOATING
	set_pose("idle")


func _physics_process(_delta: float) -> void:
	var input_dir := Input.get_vector("move_left", "move_right", "move_up", "move_down")
	if input_dir != Vector2.ZERO:
		velocity = input_dir.normalized() * SPEED
		move_target = Vector2.INF
		if absf(input_dir.x) > 0.1:
			sprite.flip_h = input_dir.x < 0.0
	elif move_target != Vector2.INF:
		var to := move_target - global_position
		if to.length() < 6.0:
			move_target = Vector2.INF
			velocity = Vector2.ZERO
		else:
			velocity = to.normalized() * SPEED
			if absf(to.x) > 0.1:
				sprite.flip_h = to.x < 0.0
	else:
		velocity = Vector2.ZERO

	move_and_slide()


func set_move_target(world_pos: Vector2) -> void:
	move_target = world_pos


func set_pose(new_pose: String) -> void:
	if new_pose == pose and sprite.texture != null:
		return
	pose = new_pose
	var path: String = POSES.get(new_pose, POSES["idle"])
	if ResourceLoader.exists(path):
		sprite.texture = load(path) as Texture2D
		if sprite.texture:
			var tex_size := sprite.texture.get_size()
			# Smaller footprint for top-down / iso
			var target_h := 72.0
			var scale_factor := target_h / tex_size.y
			sprite.scale = Vector2(scale_factor, scale_factor)


func sync_pose(heat: float, is_live: bool, is_outburst: bool) -> void:
	if is_outburst or (is_live and HeatTier.is_viral(heat)):
		set_pose("live")
	elif HeatTier.is_viral(heat) or is_live:
		set_pose("angry")
	elif heat >= 30.0:
		set_pose("point")
	else:
		set_pose("idle")
