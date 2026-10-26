extends CharacterBody2D
class_name Player

const SPEED := 180.0
const WALK_FPS := 8.0
## One scale for every Jada frame, idle and walk. Walk cells are not refit.
const PIXEL_SCALE := 1.0
## Fitted idle sheets: texture bottom is the foot line.
const IDLE_FOOT_OFFSET := -32.0
const SMASH_FPS := 10.0

## Pass 2 idle sheets. Walk is the classic cell in assets/jada/walk/ (WALK_LOCK.md).
const IDLE_FILES := {
	"n": "jada_idle_n.png",
	"ne": "jada_idle_ne.png",
	"e": "jada_idle_e.png",
	"se": "jada_idle_se.png",
	"s": "jada_idle_s.png",
	"sw": "jada_idle_sw.png",
	"w": "jada_idle_w.png",
	"nw": "jada_idle_nw.png",
}

@onready var sprite: AnimatedSprite2D = $Anim

var is_invincible := false
var move_target: Vector2 = Vector2.INF
var pose := "idle"
var facing := "se"
var _was_moving := false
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
	sprite.texture_repeat = CanvasItem.TEXTURE_REPEAT_DISABLED
	sprite.centered = true
	sprite.sprite_frames = _build_frames()
	sprite.scale = Vector2(PIXEL_SCALE, PIXEL_SCALE)
	sprite.offset = Vector2(0.0, IDLE_FOOT_OFFSET)
	sprite.y_sort_enabled = false
	texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	IsoFrames.apply_actor_opaque_draw(sprite)
	sprite.play("idle_se")
	_playing = "idle_se"
	force_opaque()
	_apply_pose_modulate()


func _physics_process(delta: float) -> void:
	## Re-assert opaque every tick so invincible / LIVE / Outburst cannot ghost Jada.
	_apply_pose_modulate()
	if is_smashing:
		velocity = Vector2.ZERO
		move_and_slide()
		sprite.offset.y = IDLE_FOOT_OFFSET
		return
	var input_dir := Input.get_vector("move_left", "move_right", "move_up", "move_down")
	var moving := false
	if input_dir != Vector2.ZERO:
		## Keyboard up+right is (1, -1). Snap onto that screen diagonal so
		## walk_ne cannot play while she drifts along a shallower heading.
		facing = IsoHelper.facing_from_vector(input_dir)
		velocity = IsoHelper.travel_vector(facing).normalized() * SPEED
		move_target = Vector2.INF
		moving = true
	elif move_target != Vector2.INF:
		var to := move_target - global_position
		if to.length() < 6.0:
			move_target = Vector2.INF
			velocity = Vector2.ZERO
		else:
			facing = IsoHelper.facing_from_vector(to)
			if IsoHelper.is_diagonal_facing(facing):
				velocity = IsoHelper.travel_vector(facing).normalized() * SPEED
			else:
				velocity = to.normalized() * SPEED
			moving = true
	else:
		velocity = Vector2.ZERO

	if moving != _was_moving or facing != _last_facing:
		_play_locomotion(moving)
	_was_moving = moving
	_last_facing = facing
	if not is_smashing:
		sprite.scale = Vector2(PIXEL_SCALE, PIXEL_SCALE)
	_apply_foot_offset()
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
	for dir in IsoHelper.anim_fallbacks(facing):
		var anim := "smash_%s" % dir
		if sprite.sprite_frames and sprite.sprite_frames.has_animation(anim) and sprite.sprite_frames.get_frame_count(anim) > 0:
			_playing = anim
			sprite.flip_h = false
			sprite.play(anim)
			if not sprite.animation_finished.is_connected(_end_smash):
				sprite.animation_finished.connect(_end_smash, CONNECT_ONE_SHOT)
			return
	## No smash frames for this facing — brief squash so the kick still reads.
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
	var flip := false
	var anim := ""
	if moving:
		match facing:
			"ne":
				anim = "walk_ne" if _has_anim("walk_ne") else _idle_anim("ne")
			"se":
				anim = "walk_se" if _has_anim("walk_se") else _idle_anim("se")
			"sw":
				## WALK_LOCK: SW is the SE cycle with flip_h. No SW sheet.
				if _has_anim("walk_se"):
					anim = "walk_se"
					flip = true
				else:
					anim = _idle_anim("sw")
			"nw":
				## Own cycle. Never mirror NE to make NW.
				anim = "walk_nw" if _has_anim("walk_nw") else _idle_anim("nw")
			_:
				## N, E, S, W have no drawn cycle.
				anim = _idle_anim(facing)
	else:
		anim = _idle_anim(facing)
	sprite.flip_h = flip
	_apply_foot_offset()
	# Never restart a playing cycle — that froze Jada on frame 0.
	if _playing == anim and sprite.is_playing():
		return
	if _has_anim(anim):
		_playing = anim
		sprite.play(anim)
		_apply_foot_offset()


func _idle_anim(dir: String) -> String:
	for d in IsoHelper.anim_fallbacks(dir):
		var name := "idle_%s" % d
		if _has_anim(name):
			return name
	return "idle_se"


func _apply_foot_offset() -> void:
	if sprite == null:
		return
	var y := IDLE_FOOT_OFFSET
	if String(sprite.animation).begins_with("walk_"):
		y = IsoFrames.walk_foot_offset()
	sprite.offset = Vector2(0.0, y)


func _has_anim(name: String) -> bool:
	return sprite.sprite_frames != null and sprite.sprite_frames.has_animation(name) and sprite.sprite_frames.get_frame_count(name) > 0


func force_opaque() -> void:
	## Walk the CanvasItem chain. Parent modulate.a < 1 still multiplies after
	## the opaque-cut shader, so World/Actors must stay a=1.
	_clamp_canvas_opaque(self)
	texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	if sprite:
		_clamp_canvas_opaque(sprite)
		IsoFrames.apply_actor_opaque_draw(sprite)
		sprite.visible = true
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


func _apply_pose_modulate() -> void:
	# Keep the 8-bit sheet on screen; heat/Live is juice, not a portrait swap.
	# Explicit a=1. Invincible used to set modulate.a = 0.7 and ghost the cast.
	if sprite == null:
		return
	match pose:
		"live":
			sprite.modulate = Color(1.15, 0.72, 0.95, 1.0)
		"angry":
			sprite.modulate = Color(1.12, 0.82, 0.82, 1.0)
		"point":
			sprite.modulate = Color(1.08, 0.95, 0.82, 1.0)
		_:
			sprite.modulate = Color.WHITE
	sprite.self_modulate = Color.WHITE
	modulate = Color(1, 1, 1, 1)
	self_modulate = Color.WHITE
	force_opaque()
	## Pose tint is on sprite.modulate; force_opaque only clamps alpha so it
	## must not run after a WHITE reset. Re-apply tint alpha after the walk.
	var tint := sprite.modulate
	tint.a = 1.0
	sprite.modulate = tint
	sprite.self_modulate = Color.WHITE


func _build_frames() -> SpriteFrames:
	var frames := SpriteFrames.new()
	for dir in IsoHelper.FACINGS_8:
		var idle_name := "idle_%s" % dir
		frames.add_animation(idle_name)
		frames.set_animation_loop(idle_name, true)
		frames.set_animation_speed(idle_name, 1.0)
		var tex := IsoFrames.load_jada(str(IDLE_FILES.get(dir, "jada_idle_%s.png" % dir)))
		if tex == null:
			tex = IsoFrames.load_jada("idle_%s.png" % dir)
		if tex:
			frames.add_frame(idle_name, tex)

	for dir in IsoHelper.FACINGS_8:
		var walk: Array[Texture2D] = []
		## NE 0..3 and NW 0..3 play in file order. Never mirror NE to make NW.
		## SE se_0 and se_1 are the locked right-foot / left-foot plants.
		## se_2 is the feet-together rest. Play plant, rest, plant, rest.
		## SW mirrors that SE cycle. N/E/S/W idle while moving.
		if dir == "ne" or dir == "se" or dir == "nw":
			var cells := IsoFrames.load_jada_walk(dir)
			if cells.size() >= 2:
				walk = cells
		if dir == "se" and walk.size() == 3:
			var se_cycle: Array[Texture2D] = [walk[0], walk[2], walk[1], walk[2]]
			walk = se_cycle
		_add_walk(frames, dir, walk)
	_add_smash_anims(frames)
	return frames


func _add_smash_anims(frames: SpriteFrames) -> void:
	## SE sheet is the shipped kick; other facings reuse it until Art drops them.
	var se_tex := IsoFrames.load_jada_smash("se")
	for dir in IsoFrames.SMASH_DIRS_8:
		var smash_name := "smash_%s" % dir
		frames.add_animation(smash_name)
		frames.set_animation_loop(smash_name, false)
		frames.set_animation_speed(smash_name, SMASH_FPS)
		var texs := IsoFrames.load_jada_smash(dir)
		if texs.is_empty():
			texs = se_tex
		for tex in texs:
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
