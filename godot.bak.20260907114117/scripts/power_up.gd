extends Area2D
class_name GamePowerUp

enum PowerType { LAWYER }

@export var power_type: PowerType = PowerType.LAWYER

@onready var label: Label = $Label


func _ready() -> void:
	label.text = "Lawyer" if power_type == PowerType.LAWYER else "Power"
