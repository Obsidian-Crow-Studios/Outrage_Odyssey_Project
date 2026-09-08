extends Area2D
class_name GameNPC

enum Kind { WAITER, MANAGER, SECURITY, PATRON }

@export var kind: Kind = Kind.WAITER
@export var max_interactions := 2

var interact_count := 0
var is_frozen := false

@onready var body: ColorRect = $Body
@onready var label: Label = $Label


func _ready() -> void:
	match kind:
		Kind.WAITER:
			body.color = Color(0.2, 0.45, 0.9)
			label.text = "Waiter"
		Kind.MANAGER:
			body.color = Color(0.35, 0.25, 0.75)
			label.text = "Manager"
		Kind.SECURITY:
			body.color = Color(0.85, 0.2, 0.2)
			label.text = "Security"
		Kind.PATRON:
			body.color = Color(0.2, 0.7, 0.7)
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
