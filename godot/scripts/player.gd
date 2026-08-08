extends CharacterBody2D
class_name Player

const SPEED := 280.0
const POSES := {
	"idle": "res://assets/jada/Jada_idle_handsHips.png",
	"point": "res://assets/jada/Jada_point.png",
	"angry": "res://assets/jada/Jada_angry_steam.png",
	"live": "res://assets/jada/Jada_crop_angry_live.png",
}

@onready var sprite: Sprite2D = $Sprite2D

var is_invincible := false
var move_target_x: float = NAN
var pose := "idle"


func _ready() -> void:
	set_pose("idle")


func _physics_process(_delta: float) -> void:
	var dir := Input.get_axis("move_left", "move_right")
	if dir != 0.0:
		velocity.x = dir * SPEED
		move_target_x = NAN
		sprite.flip_h = dir < 0.0
	elif not is_nan(move_target_x):
		var dx := move_target_x - global_position.x
		if absf(dx) < 4.0:
			move_target_x = NAN
			velocity.x = 0.0
		else:
			velocity.x = signf(dx) * SPEED
			sprite.flip_h = dx < 0.0
	else:
		velocity.x = 0.0

	velocity.y = 0.0
	move_and_slide()


func set_move_target(x: float) -> void:
	move_target_x = x


func set_pose(new_pose: String) -> void:
	if new_pose == pose and sprite.texture != null:
		return
	pose = new_pose
	var path: String = POSES.get(new_pose, POSES["idle"])
	if ResourceLoader.exists(path):
		sprite.texture = load(path) as Texture2D
		# Keep on-screen size stable
		if sprite.texture:
			var tex_size := sprite.texture.get_size()
			var target_h := 160.0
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
