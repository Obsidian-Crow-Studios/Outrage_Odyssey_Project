extends Area2D
class_name GameNPC

enum Kind { WAITER, MANAGER, SECURITY, PATRON, RIVAL }

@export var kind: Kind = Kind.WAITER
@export var max_interactions := 2
@export var facing := "se":
	set(value):
		facing = value
		if is_node_ready():
			_play_idle()

var interact_count := 0
var is_frozen := false

@onready var sprite: AnimatedSprite2D = $Anim
@onready var label: Label = $Label


func _ready() -> void:
	y_sort_enabled = true
	sprite.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	sprite.centered = true
	sprite.offset = Vector2(0, -28)
	sprite.sprite_frames = _build_frames()
	_play_idle()
	match kind:
		Kind.WAITER:
			label.text = "Waiter"
		Kind.MANAGER:
			label.text = "Manager"
		Kind.SECURITY:
			label.text = "Security"
		Kind.RIVAL:
			label.text = "Rival"
		Kind.PATRON:
			label.text = "Patron"


func role_id() -> String:
	match kind:
		Kind.WAITER: return "waiter"
		Kind.MANAGER: return "manager"
		Kind.SECURITY: return "security"
		Kind.RIVAL: return "rival"
		_: return "waiter"


func face_vector(dir: Vector2) -> void:
	if dir == Vector2.ZERO:
		return
	facing = IsoHelper.facing_from_vector(dir)
	_play_locomotion(dir.length() > 4.0)


func _play_idle() -> void:
	_play_locomotion(false)


func _has_anim(name: String) -> bool:
	return sprite.sprite_frames != null and sprite.sprite_frames.has_animation(name) and sprite.sprite_frames.get_frame_count(name) > 0


func _play_locomotion(moving: bool) -> void:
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
	var role := role_id()
	for dir in IsoHelper.FACINGS:
		var idle_name := "idle_%s" % dir
		frames.add_animation(idle_name)
		frames.set_animation_loop(idle_name, true)
		frames.set_animation_speed(idle_name, 1.0)
		var idle_tex := IsoFrames.load_npc(role, "idle", dir)
		if idle_tex:
			frames.add_frame(idle_name, idle_tex)
		var walk_name := "walk_%s" % dir
		frames.add_animation(walk_name)
		frames.set_animation_loop(walk_name, true)
		frames.set_animation_speed(walk_name, 6.0)
		var walk_tex := IsoFrames.load_npc(role, "walk", dir)
		if walk_tex:
			frames.add_frame(walk_name, walk_tex)
			frames.add_frame(walk_name, walk_tex)
	return frames


func can_talk() -> bool:
	return kind != Kind.SECURITY and kind != Kind.RIVAL and interact_count < max_interactions and not is_frozen


func kind_name() -> String:
	match kind:
		Kind.WAITER: return "waiter"
		Kind.MANAGER: return "manager"
		Kind.SECURITY: return "security"
		Kind.RIVAL: return "rival"
		_: return "patron"


func dialogue_options() -> PackedStringArray:
	match kind:
		Kind.WAITER:
			return PackedStringArray([
				'Neutral: "Can I get that refill?"',
				'Escalate: "I\'ve been waiting longer than that table."',
				'Extreme: "I\'m going Live. Get me the manager — now."',
			])
		Kind.MANAGER:
			return PackedStringArray([
				'Neutral: "Can we fix my order?"',
				'Escalate: "I paid for an experience. This isn\'t it."',
				'Extreme: "Chat\'s watching. Call corporate — and my lawyer."',
			])
		_:
			return PackedStringArray([
				'Neutral: "Excuse me?"',
				'Escalate: "Really? You\'re gonna do me like that?"',
				'Extreme: "Going Live. Everyone\'s about to see this."',
			])
