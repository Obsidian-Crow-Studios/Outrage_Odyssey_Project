extends Area2D
class_name GameNPC

enum Kind { WAITER, MANAGER, SECURITY, PATRON }

const SPRITES := {
	Kind.WAITER: "res://assets/npcs/waiter.png",
	Kind.MANAGER: "res://assets/npcs/manager.png",
	Kind.SECURITY: "res://assets/npcs/security.png",
	Kind.PATRON: "res://assets/npcs/waiter.png",
}

@export var kind: Kind = Kind.WAITER
@export var max_interactions := 2

var interact_count := 0
var is_frozen := false

@onready var sprite: Sprite2D = $Sprite2D
@onready var label: Label = $Label


func _ready() -> void:
	y_sort_enabled = true
	var path := str(SPRITES.get(kind, SPRITES[Kind.WAITER]))
	if ResourceLoader.exists(path):
		sprite.texture = load(path) as Texture2D
		sprite.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
		sprite.offset = Vector2(0, -28)
	match kind:
		Kind.WAITER:
			label.text = "Waiter"
		Kind.MANAGER:
			label.text = "Manager"
		Kind.SECURITY:
			label.text = "Security"
		Kind.PATRON:
			label.text = "Patron"


func can_talk() -> bool:
	return kind != Kind.SECURITY and interact_count < max_interactions and not is_frozen


func kind_name() -> String:
	match kind:
		Kind.WAITER: return "waiter"
		Kind.MANAGER: return "manager"
		Kind.SECURITY: return "security"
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
