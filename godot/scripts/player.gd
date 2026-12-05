extends CharacterBody2D
class_name Player

const SPEED := 180.0
const WALK_FPS := 8.0
const PIXEL_SCALE := 1.0
const FOOT_OFFSET := -32.0
const SMASH_FPS := 10.0
## Locked NW normal cycle. Same rate as walk_ne. Bob is in the pixels — no code bounce.
const NW_NORMAL_WALK_ANIM := "walk_nw"
## A 64px sheet at FOOT_OFFSET plants its last row on the iso standing
## point. These frames plant the sole on row 61, so this cycle is dropped
## 2px. Not a per-frame bob.
const NW_NORMAL_FOOT_DROP := 2.0
const NW_NORMAL_WALK_FILES: Array[String] = [
	"res://assets/jada/normal/jada_normal_walk_nw_01.png",
	"res://assets/jada/normal/jada_normal_walk_nw_02.png",
	"res://assets/jada/normal/jada_normal_walk_nw_03.png",
	"res://assets/jada/normal/jada_normal_walk_nw_04.png",
	"res://assets/jada/normal/jada_normal_walk_nw_05.png",
	"res://assets/jada/normal/jada_normal_walk_nw_06.png",
	"res://assets/jada/normal/jada_normal_walk_nw_07.png",
	"res://assets/jada/normal/jada_normal_walk_nw_08.png",
]
## Locked NE normal cycle. Same rate as walk_nw. Bob is in the pixels — no code bounce.
const NE_NORMAL_WALK_ANIM := "walk_ne"
## These frames plant the sole on the same rows as the locked NW cycle
## (contact on row 61), so this cycle is dropped 2px while it plays.
## Not a per-frame bob.
const NE_NORMAL_FOOT_DROP := 2.0
const NE_NORMAL_WALK_FILES: Array[String] = [
	"res://assets/jada/normal/jada_normal_walk_ne_01.png",
	"res://assets/jada/normal/jada_normal_walk_ne_02.png",
	"res://assets/jada/normal/jada_normal_walk_ne_03.png",
	"res://assets/jada/normal/jada_normal_walk_ne_04.png",
	"res://assets/jada/normal/jada_normal_walk_ne_05.png",
	"res://assets/jada/normal/jada_normal_walk_ne_06.png",
	"res://assets/jada/normal/jada_normal_walk_ne_07.png",
	"res://assets/jada/normal/jada_normal_walk_ne_08.png",
]
## Locked LIVE NE cycle. Same rate as walk_ne / walk_nw. Bob is in the pixels — no code bounce.
## Selected only while moving, pose is live, and facing is ne. walk_ne stays the normal cycle.
const LIVE_NE_WALK_ANIM := "walk_live_ne"
## These frames plant the sole on the same rows as the locked NW/NE cycles
## (contact on row 61), so this cycle is dropped 2px while it plays.
## Not a per-frame bob.
const LIVE_NE_FOOT_DROP := 2.0
const LIVE_NE_WALK_FILES: Array[String] = [
	"res://assets/jada/live/jada_live_walk_ne_01.png",
	"res://assets/jada/live/jada_live_walk_ne_02.png",
	"res://assets/jada/live/jada_live_walk_ne_03.png",
	"res://assets/jada/live/jada_live_walk_ne_04.png",
	"res://assets/jada/live/jada_live_walk_ne_05.png",
	"res://assets/jada/live/jada_live_walk_ne_06.png",
	"res://assets/jada/live/jada_live_walk_ne_07.png",
	"res://assets/jada/live/jada_live_walk_ne_08.png",
]
## Locked SE normal cycle. Same rate as walk_ne / walk_nw. Bob is in the pixels — no code bounce.
## SW is these frames with flip_h. No SW file.
const SE_NORMAL_WALK_ANIM := "walk_se"
const SW_NORMAL_WALK_ANIM := "walk_sw"
## Contact frames (01, 02, 06) plant the sole on row 61, the same row as the
## locked idle, so y is -30 (FOOT_OFFSET plants row 63). Passing frames sit on
## rows 59 and 60. The 48px idle's head matches this 64px cell when the idle
## is drawn at x+4, not the centered x+8: the walk body sits 4px left of that
## paste. SE idle offset is +2, so this cycle is +6. SW mirrors that 4px gap
## (idle SW is -1), so flip_h uses -5. Not a per-frame bob.
const SE_NORMAL_WALK_OFFSET := Vector2(6.0, -30.0)
const SW_NORMAL_WALK_OFFSET := Vector2(-5.0, -30.0)
const SE_NORMAL_WALK_FILES: Array[String] = [
	"res://assets/jada/normal/jada_normal_walk_se_01.png",
	"res://assets/jada/normal/jada_normal_walk_se_02.png",
	"res://assets/jada/normal/jada_normal_walk_se_03.png",
	"res://assets/jada/normal/jada_normal_walk_se_04.png",
	"res://assets/jada/normal/jada_normal_walk_se_05.png",
	"res://assets/jada/normal/jada_normal_walk_se_06.png",
	"res://assets/jada/normal/jada_normal_walk_se_07.png",
	"res://assets/jada/normal/jada_normal_walk_se_08.png",
]
## Locked LIVE SE cycle. Same rate as walk_se. Bob is in the pixels — no code bounce.
## Selected only while moving, pose is live, and facing is se. walk_se stays the normal cycle.
## SW is these frames with flip_h. No SW file. The LIVE tint is already in the pixels.
## Frame 1 plants the sole on row 61 in the same columns as normal SE frame 1,
## so this cycle uses that walk's offsets. Not a per-frame bob.
const LIVE_SE_WALK_ANIM := "walk_live_se"
const LIVE_SW_WALK_ANIM := "walk_live_sw"
const LIVE_SE_WALK_OFFSET := Vector2(6.0, -30.0)
const LIVE_SW_WALK_OFFSET := Vector2(-5.0, -30.0)
const LIVE_SE_WALK_FILES: Array[String] = [
	"res://assets/jada/live/jada_live_walk_se_01.png",
	"res://assets/jada/live/jada_live_walk_se_02.png",
	"res://assets/jada/live/jada_live_walk_se_03.png",
	"res://assets/jada/live/jada_live_walk_se_04.png",
	"res://assets/jada/live/jada_live_walk_se_05.png",
	"res://assets/jada/live/jada_live_walk_se_06.png",
	"res://assets/jada/live/jada_live_walk_se_07.png",
	"res://assets/jada/live/jada_live_walk_se_08.png",
]

## Locked 48x64 standing idles. Unscaled PNG bytes, same loader as the
## locked walks. Cardinals (n/e/s/w) stay on pass2. No SW file: standing
## SW is flip_h of the SE sheet.
const LOCKED_IDLE_FILES := {
	"se": "res://assets/jada/normal/jada_normal_idle_se.png",
	"ne": "res://assets/jada/normal/jada_normal_idle_ne.png",
	"nw": "res://assets/jada/normal/jada_normal_idle_nw.png",
}
## Sole is row 61, so these drop 2px from FOOT_OFFSET (that plants row 63).
## The x nudge is the sideways gap between this cell and the matching
## walk's planted foot: SE +2, SW (flipped SE) -1, NE 0, NW +2.
const LOCKED_IDLE_OFFSET := {
	"idle_se": Vector2(2.0, -30.0),
	"idle_sw": Vector2(-1.0, -30.0),
	"idle_ne": Vector2(0.0, -30.0),
	"idle_nw": Vector2(2.0, -30.0),
}

## Pass 2 Jada — 8-dir when `jada_idle_*` / `jada_walk_*_f0` land; 4-dir still works.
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
var _has_sw_walk := false
var _locked_se_walk := false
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
	sprite.y_sort_enabled = false
	texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	IsoFrames.apply_actor_opaque_draw(sprite)
	sprite.play("idle_se")
	_playing = "idle_se"
	sprite.offset = _foot_offset()
	force_opaque()
	_apply_pose_modulate()


func _physics_process(delta: float) -> void:
	## Re-assert opaque every tick so invincible / LIVE / Outburst cannot ghost Jada.
	_apply_pose_modulate()
	if is_smashing:
		velocity = Vector2.ZERO
		move_and_slide()
		sprite.offset = _foot_offset()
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
	sprite.offset = _foot_offset()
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
	var changed := pose != new_pose
	pose = new_pose
	_apply_pose_modulate()
	## Going Live mid-stride swaps the NE phone-up cycle in immediately.
	## Smash keeps the kick it already started.
	if changed and not is_smashing and sprite and sprite.sprite_frames:
		_play_locomotion(_was_moving)
		sprite.offset = _foot_offset()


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
	## LIVE + moving on ne/se/sw only. Standing stays on idle_*. Other walks stay.
	if moving and pose == "live" and facing == "ne" and _has_anim(LIVE_NE_WALK_ANIM):
		anim = LIVE_NE_WALK_ANIM
		flip = false
	elif moving and pose == "live" and facing == "se" and _has_anim(LIVE_SE_WALK_ANIM):
		anim = LIVE_SE_WALK_ANIM
		flip = false
	elif moving and pose == "live" and facing == "sw" and _has_anim(LIVE_SW_WALK_ANIM):
		anim = LIVE_SW_WALK_ANIM
		flip = true
	else:
		for dir in IsoHelper.anim_fallbacks(facing):
			var candidate := ("walk_" if moving else "idle_") + dir
			if sprite.sprite_frames and sprite.sprite_frames.has_animation(candidate) and sprite.sprite_frames.get_frame_count(candidate) > 0:
				anim = candidate
				break
			if moving:
				var idle_candidate := "idle_" + dir
				if sprite.sprite_frames and sprite.sprite_frames.has_animation(idle_candidate) and sprite.sprite_frames.get_frame_count(idle_candidate) > 0:
					anim = idle_candidate
					break
	if anim == "" and moving and facing == "sw" and not _has_sw_walk:
		anim = "walk_se" if _has_anim("walk_se") else "idle_se"
		flip = true
	if anim == "":
		anim = "idle_se"
	if anim.ends_with("_se") and facing in ["sw", "w"] and not _has_sw_walk:
		flip = true
	## Standing SW is the locked SE sheet mirrored. No SW file.
	if anim == "idle_sw":
		flip = true
	## Normal SW walk is the locked SE cycle mirrored. No SW file.
	if _locked_se_walk and anim == SW_NORMAL_WALK_ANIM:
		flip = true
	## LIVE SW walk is the locked SE LIVE cycle mirrored. No SW file.
	if anim == LIVE_SW_WALK_ANIM:
		flip = true
	sprite.flip_h = flip
	# Never restart a playing cycle — that froze Jada on frame 0.
	if _playing == anim and sprite.is_playing():
		return
	if sprite.sprite_frames and sprite.sprite_frames.has_animation(anim) and sprite.sprite_frames.get_frame_count(anim) > 0:
		_playing = anim
		sprite.play(anim)
		_apply_pose_modulate()


func _has_anim(name: String) -> bool:
	return sprite.sprite_frames != null and sprite.sprite_frames.has_animation(name) and sprite.sprite_frames.get_frame_count(name) > 0


func _foot_offset() -> Vector2:
	var anim := ""
	if sprite:
		anim = String(sprite.animation)
	if LOCKED_IDLE_OFFSET.has(anim):
		var off: Vector2 = LOCKED_IDLE_OFFSET[anim]
		return off
	if anim == NW_NORMAL_WALK_ANIM:
		return Vector2(0.0, FOOT_OFFSET + NW_NORMAL_FOOT_DROP)
	if anim == NE_NORMAL_WALK_ANIM:
		return Vector2(0.0, FOOT_OFFSET + NE_NORMAL_FOOT_DROP)
	if anim == LIVE_NE_WALK_ANIM:
		return Vector2(0.0, FOOT_OFFSET + LIVE_NE_FOOT_DROP)
	if _locked_se_walk and anim == SE_NORMAL_WALK_ANIM:
		return SE_NORMAL_WALK_OFFSET
	if _locked_se_walk and anim == SW_NORMAL_WALK_ANIM:
		return SW_NORMAL_WALK_OFFSET
	if anim == LIVE_SE_WALK_ANIM:
		return LIVE_SE_WALK_OFFSET
	if anim == LIVE_SW_WALK_ANIM:
		return LIVE_SW_WALK_OFFSET
	return Vector2(0.0, FOOT_OFFSET)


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
			## Phone-up frames already carry the approved LIVE tint.
			## SE/SW tint v4 is in the pixels. Every other LIVE anim keeps the code tint.
			if sprite.animation == LIVE_NE_WALK_ANIM or sprite.animation == LIVE_SE_WALK_ANIM or sprite.animation == LIVE_SW_WALK_ANIM:
				sprite.modulate = Color.WHITE
			else:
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
	var idle_tex: Dictionary = {}
	for dir in IsoHelper.FACINGS_8:
		var idle_name := "idle_%s" % dir
		frames.add_animation(idle_name)
		frames.set_animation_loop(idle_name, true)
		frames.set_animation_speed(idle_name, 1.0)
		var tex: Texture2D = null
		if dir == "sw" or LOCKED_IDLE_FILES.has(dir):
			## SW reuses the SE sheet. flip_h is applied when idle_sw plays.
			var key := "se" if dir == "sw" else str(dir)
			tex = _load_locked_png(str(LOCKED_IDLE_FILES[key]))
		if tex == null:
			tex = IsoFrames.load_jada(str(IDLE_FILES.get(dir, "jada_idle_%s.png" % dir)))
		if tex == null:
			tex = IsoFrames.load_jada("idle_%s.png" % dir)
		if tex:
			idle_tex[dir] = tex
			frames.add_frame(idle_name, tex)

	var locked_se: Array[Texture2D] = []
	for dir in IsoHelper.FACINGS_8:
		var walk := IsoFrames.make_walk_cycle(IsoFrames.load_jada_walk(dir), idle_tex.get(dir) as Texture2D)
		if dir == "se":
			## Normal SE plays the locked 8 frames. LIVE SE is a separate cycle.
			locked_se = _load_se_normal_walk()
			if locked_se.size() == SE_NORMAL_WALK_FILES.size():
				walk = locked_se
				_locked_se_walk = true
		if dir == "sw":
			## Real 8-dir `jada_walk_sw_f0` counts even as a single frame (cycle is synthesized).
			_has_sw_walk = not IsoFrames.load_jada_walk("sw").is_empty()
			if _locked_se_walk:
				## Normal SW is the locked SE frames. flip_h is applied when it plays.
				walk = locked_se
				_has_sw_walk = true
			elif not _has_sw_walk:
				walk.clear()
		if dir == "nw":
			## Locked frames replace the old NW normal cycle. Other facings stay.
			var locked := _load_nw_normal_walk()
			if not locked.is_empty():
				walk = locked
		if dir == "ne":
			## Locked frames replace the old NE normal cycle. Other facings stay.
			var locked_ne := _load_ne_normal_walk()
			if not locked_ne.is_empty():
				walk = locked_ne
		_add_walk(frames, dir, walk)
	_add_live_ne_walk(frames)
	_add_live_se_walk(frames)
	_add_smash_anims(frames)
	return frames


func _load_live_ne_walk() -> Array[Texture2D]:
	var out: Array[Texture2D] = []
	for path in LIVE_NE_WALK_FILES:
		var tex := _load_locked_png(path)
		if tex:
			out.append(tex)
	return out


func _add_live_ne_walk(frames: SpriteFrames) -> void:
	frames.add_animation(LIVE_NE_WALK_ANIM)
	frames.set_animation_loop(LIVE_NE_WALK_ANIM, true)
	frames.set_animation_speed(LIVE_NE_WALK_ANIM, WALK_FPS)
	for tex in _load_live_ne_walk():
		if tex:
			frames.add_frame(LIVE_NE_WALK_ANIM, tex)


func _load_live_se_walk() -> Array[Texture2D]:
	var out: Array[Texture2D] = []
	for path in LIVE_SE_WALK_FILES:
		var tex := _load_locked_png(path)
		if tex:
			out.append(tex)
	return out


func _add_live_se_walk(frames: SpriteFrames) -> void:
	## One decode. SW reuses these frames; flip_h is applied when it plays.
	var textures := _load_live_se_walk()
	_add_named_walk(frames, LIVE_SE_WALK_ANIM, textures)
	_add_named_walk(frames, LIVE_SW_WALK_ANIM, textures)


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


func _load_nw_normal_walk() -> Array[Texture2D]:
	var out: Array[Texture2D] = []
	for path in NW_NORMAL_WALK_FILES:
		var tex := _load_locked_png(path)
		if tex:
			out.append(tex)
	return out


func _load_ne_normal_walk() -> Array[Texture2D]:
	var out: Array[Texture2D] = []
	for path in NE_NORMAL_WALK_FILES:
		var tex := _load_locked_png(path)
		if tex:
			out.append(tex)
	return out


func _load_se_normal_walk() -> Array[Texture2D]:
	var out: Array[Texture2D] = []
	for path in SE_NORMAL_WALK_FILES:
		var tex := _load_locked_png(path)
		if tex:
			out.append(tex)
	return out


func _add_named_walk(frames: SpriteFrames, anim_name: String, textures: Array[Texture2D]) -> void:
	frames.add_animation(anim_name)
	frames.set_animation_loop(anim_name, true)
	frames.set_animation_speed(anim_name, WALK_FPS)
	for tex in textures:
		if tex:
			frames.add_frame(anim_name, tex)


## Committed PNG bytes, decoded as-is. Not the actor harden/resize/stroke path.
func _load_locked_png(path: String) -> Texture2D:
	var bytes := PackedByteArray()
	var abs_path := ProjectSettings.globalize_path(path)
	if abs_path != "" and FileAccess.file_exists(abs_path):
		bytes = FileAccess.get_file_as_bytes(abs_path)
	elif FileAccess.file_exists(path):
		bytes = FileAccess.get_file_as_bytes(path)
	if bytes.is_empty():
		return null
	var img := Image.new()
	if img.load_png_from_buffer(bytes) != OK:
		return null
	return ImageTexture.create_from_image(img)


func _add_walk(frames: SpriteFrames, dir: String, textures: Array[Texture2D]) -> void:
	var walk_name := "walk_%s" % dir
	frames.add_animation(walk_name)
	frames.set_animation_loop(walk_name, true)
	frames.set_animation_speed(walk_name, WALK_FPS)
	for tex in textures:
		if tex:
			frames.add_frame(walk_name, tex)
