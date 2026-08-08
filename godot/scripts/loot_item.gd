extends Area2D
class_name LootItem

@export var value := 10
@export var item_name := "Loot"

@onready var label: Label = $Label


func _ready() -> void:
	label.text = "$%d" % value
