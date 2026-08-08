extends CharacterBody2D
class_name Thief

var stolen: LootItem = null
var target_item: LootItem = null
const SPEED := 180.0


func chase(item: LootItem) -> void:
	target_item = item


func _physics_process(delta: float) -> void:
	if stolen != null:
		velocity = Vector2(-180.0, -80.0)
		move_and_slide()
		stolen.global_position = global_position + Vector2(0, -24)
		if global_position.x < -200.0 or global_position.y < -200.0:
			queue_free()
		return

	if target_item == null or not is_instance_valid(target_item):
		velocity = Vector2.ZERO
		return

	var to_item := target_item.global_position - global_position
	if to_item.length() < 28.0:
		grab(target_item)
		return

	velocity = to_item.normalized() * SPEED
	move_and_slide()


func grab(item: LootItem) -> void:
	if stolen != null:
		return
	stolen = item
	target_item = null
	item.get_parent().remove_child(item)
	add_child(item)
	item.position = Vector2(0, -40)
