extends Area2D
class_name LootItem

const PROP_DIR := "res://assets/props/"
const ICONS := {
	"Fries": "plate.png",
	"Drink": "cup.png",
	"Tip Jar": "glass.png",
}

@export var value := 10
@export var item_name := "Loot"

@onready var sprite: Sprite2D = $Sprite2D
@onready var label: Label = $Label


func _ready() -> void:
	label.text = "$%d" % value
	var filename := str(ICONS.get(item_name, "plate.png"))
	var path := PROP_DIR + filename
	if ResourceLoader.exists(path):
		sprite.texture = load(path) as Texture2D
		sprite.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
		sprite.offset = Vector2(0, -12)
		sprite.scale = Vector2(0.45, 0.45)
