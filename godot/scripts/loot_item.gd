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
	_seat_visual()


func _seat_visual() -> void:
	if sprite == null:
		return
	sprite.centered = true
	var h := float(sprite.texture.get_height()) if sprite.texture else 32.0
	if bool(get_meta("on_table", false)):
		## Origin is the tabletop. Feet of the prop sit there (not floating / not floor).
		y_sort_enabled = false
		z_index = 1
		sprite.z_index = 1
		var s := 0.44
		if item_name == "Drink":
			s = 0.32
		elif item_name == "Tip Jar":
			s = 0.40
		sprite.scale = Vector2(s, s)
		sprite.offset = Vector2(0.0, -h * s * 0.5)
		if label:
			label.position = Vector2(-20.0, -h * s - 8.0)
	else:
		sprite.offset = Vector2(0.0, -12.0)
		sprite.scale = Vector2(0.45, 0.45)
