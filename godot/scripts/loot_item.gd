extends Area2D
class_name LootItem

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
	var diner_path := "res://assets/tiles/diner/" + filename
	var props_path := "res://assets/props/" + filename
	var path := diner_path
	if not ResourceLoader.exists(path):
		path = props_path
	if ResourceLoader.exists(path):
		sprite.texture = load(path) as Texture2D
		sprite.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
		if bool(get_meta("on_table", false)):
			sprite.offset = Vector2(0, -20)
			sprite.scale = Vector2(0.38, 0.38)
		else:
			sprite.offset = Vector2(0, -12)
			sprite.scale = Vector2(0.45, 0.45)
