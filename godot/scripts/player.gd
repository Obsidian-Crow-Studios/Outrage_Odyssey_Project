extends CharacterBody2D
class_name Player

const SPEED := 180.0
const WALK_FPS := 8.0
## One scale for every Jada frame, idle and walk. Walk cells are not refit.
const PIXEL_SCALE := 1.0
## Fitted idle sheets: texture bottom is the foot line.
const IDLE_FOOT_OFFSET := -32.0
const SMASH_FPS := 10.0

## Normal standing: Pass 2 arms-down idles. See ArtSource/_delivery/walk-classic/WARDROBE.md.
## LIVE standing reuses the phone-up rest cells. Do not refit them.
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

## Phone-up standing. Pass1 row-0 idles (se_2, live/ne_2, live/nw_2) are feet
## together with arms down, so they are not used here. There is no feet-together
## phone-up cell on that sheet. Standing LIVE uses the phone-up plant of the
## same facing: locked se_0, live/ne_0, live/nw_0. SW is flip_h of SE.
## N borrows NE. E and S borrow SE. W mirrors SE.
const LIVE_IDLE_FILES := {
	"se": "res://assets/jada/walk/se_0.png",
	"ne": "res://assets/jada/walk/live/ne_0.png",
	"nw": "res://assets/jada/walk/live/nw_0.png",
}

@onready var sprite: AnimatedSprite2D = $Anim

var is_invincible := false
var move_target: Vector2 = Vector2.INF
var pose := "idle"
## Phone-up wardrobe: Going Live, viral heat, or Outburst. Idle and walks both
## switch. Heat tint stays on sprite.modulate. Set from sync_pose.
var is_live := false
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


func sync_pose(heat: float, is_live_now: bool, is_outburst: bool) -> void:
	## Escalate and Extreme set is_live on the level. Viral heat and Outburst
	## use the same phone-up idle and walks. Outburst also covers the frame
	## before go_live flips the level flag.
	var phone_up := is_live_now or is_outburst or HeatTier.is_viral(heat)
	var live_changed := phone_up != is_live
	is_live = phone_up
	if is_outburst:
		set_pose("live")
	elif is_live_now and HeatTier.is_viral(heat):
		set_pose("live")
	elif HeatTier.is_viral(heat) or is_live_now:
		set_pose("angry")
	elif heat >= 30.0:
		set_pose("point")
	else:
		set_pose("idle")
	if live_changed and not is_smashing:
		_playing = ""
		_play_locomotion(_was_moving)


func _play_locomotion(moving: bool) -> void:
	var flip := false
	var anim := ""
	if moving:
		match facing:
			"ne":
				anim = _walk_anim("ne")
			"se":
				anim = _walk_anim("se")
			"sw":
				## WALK_LOCK: SW is the SE cycle with flip_h. No SW sheet.
				## Same wardrobe as SE: no phone unless LIVE.
				var se_walk := _walk_anim("se")
				if se_walk.begins_with("walk_"):
					anim = se_walk
					flip = true
				else:
					anim = _idle_anim("sw")
			"nw":
				## Own cycle. Never mirror NE to make NW.
				anim = _walk_anim("nw")
			_:
				## N, E, S, W have no drawn cycle. LIVE borrows the nearest phone idle.
				anim = _idle_anim(facing)
	else:
		anim = _idle_anim(facing)
	if is_live and (facing == "sw" or facing == "w") and anim == "idle_se_live":
		flip = true
	sprite.flip_h = flip
	_apply_foot_offset()
	# Never restart a playing cycle — that froze Jada on frame 0.
	if _playing == anim and sprite.is_playing():
		return
	if _has_anim(anim):
		_playing = anim
		sprite.play(anim)
		_apply_foot_offset()


func _walk_anim(dir: String) -> String:
	## Default locomotion is the no-phone set. LIVE / Outburst uses phone-up.
	var live_name := "walk_%s_live" % dir
	if is_live and _has_anim(live_name):
		return live_name
	var normal_name := "walk_%s" % dir
	if _has_anim(normal_name):
		return normal_name
	return _idle_anim(dir)


func _idle_anim(dir: String) -> String:
	if is_live:
		## SW and W use the SE phone idle mirrored. No separate SW phone sheet.
		if dir == "sw" or dir == "w":
			if _has_anim("idle_se_live"):
				return "idle_se_live"
		var live_name := "idle_%s_live" % dir
		if _has_anim(live_name):
			return live_name
		## Pass1 has no phone-up idle for N, E, or S. Nearest real cells:
		## N borrows NE (back), E and S borrow SE (front).
		if dir == "n" and _has_anim("idle_ne_live"):
			return "idle_ne_live"
		if _has_anim("idle_se_live"):
			return "idle_se_live"
	for d in IsoHelper.anim_fallbacks(dir):
		var name := "idle_%s" % d
		if _has_anim(name):
			return name
	return "idle_se"


func _apply_foot_offset() -> void:
	if sprite == null:
		return
	var y := IDLE_FOOT_OFFSET
	var anim_name := String(sprite.animation)
	## Walk cells and LIVE idles are 48×64 with the shoe on y=61.
	## Normal idles are the fitted Pass 2 sheets and keep the idle offset.
	if anim_name.begins_with("walk_") or anim_name.ends_with("_live"):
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

	var live_idle_dirs: Array[String] = ["se", "ne", "nw"]
	for dir in live_idle_dirs:
		var live_idle := "idle_%s_live" % dir
		frames.add_animation(live_idle)
		frames.set_animation_loop(live_idle, true)
		frames.set_animation_speed(live_idle, 1.0)
		var live_tex := IsoFrames.load_walk_file(str(LIVE_IDLE_FILES[dir]))
		if live_tex:
			frames.add_frame(live_idle, live_tex)

	## Normal (no phone) walks. SW reuses the SE cycle via flip_h.
	## N/E/S/W have no drawn cycle and stay on idle while moving.
	for dir in IsoHelper.FACINGS_8:
		var walk: Array[Texture2D] = []
		if dir == "se" or dir == "ne" or dir == "nw":
			walk = _plant_rest_cycle(IsoFrames.load_jada_walk(dir, "res://assets/jada/walk/normal/"))
		_add_walk(frames, "walk_%s" % dir, walk)
	## LIVE phone-up walks. Only the two phone plants. The feet-together rest
	## (se_2, live/ne_2, live/nw_2) has the phone down, so it is not a movement frame.
	## Each plant is held twice so the step rate matches the normal plant/rest cycle.
	## NE and NW are their own cuts. Never mirror NE to make NW.
	_add_walk(frames, "walk_se_live", _phone_plant_cycle(IsoFrames.load_jada_walk("se")))
	_add_walk(frames, "walk_ne_live", _phone_plant_cycle(IsoFrames.load_jada_walk("ne", "res://assets/jada/walk/live/")))
	_add_walk(frames, "walk_nw_live", _phone_plant_cycle(IsoFrames.load_jada_walk("nw", "res://assets/jada/walk/live/")))
	_add_smash_anims(frames)
	return frames


func _phone_plant_cycle(cells: Array[Texture2D]) -> Array[Texture2D]:
	## cells[0] and cells[1] are the opposite phone-up plants. Hold each twice.
	var cycle: Array[Texture2D] = []
	if cells.size() >= 2:
		cycle = [cells[0], cells[0], cells[1], cells[1]]
	else:
		cycle = cells
	return cycle


func _plant_rest_cycle(cells: Array[Texture2D]) -> Array[Texture2D]:
	## Three files are plant A, plant B, rest. Two files are one plant plus rest
	## (the sheet has no opposite-foot drawing). Play plant, rest, plant, rest.
	var cycle: Array[Texture2D] = []
	if cells.size() >= 3:
		cycle = [cells[0], cells[2], cells[1], cells[2]]
	elif cells.size() == 2:
		cycle = [cells[0], cells[1], cells[0], cells[1]]
	else:
		cycle = cells
	return cycle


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


func _add_walk(frames: SpriteFrames, walk_name: String, textures: Array[Texture2D]) -> void:
	frames.add_animation(walk_name)
	frames.set_animation_loop(walk_name, true)
	frames.set_animation_speed(walk_name, WALK_FPS)
	for tex in textures:
		if tex:
			frames.add_frame(walk_name, tex)
