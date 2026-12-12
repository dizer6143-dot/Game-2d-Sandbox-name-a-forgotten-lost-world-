extends Control


func _can_drop_data(at_position: Vector2, data: Variant) -> bool:
	return data is Slot
	
func _drop_data(at_position: Vector2, data: Variant) -> void:
	var world = get_tree().current_scene
	var itemNode = preload("res://scenes/item.tscn").instantiate()
	itemNode.item = data.item
	var playerPos = world.get_node("CharacterBody2D").position
	itemNode.position = Vector2(playerPos.x + 16, playerPos.y - 16)
	world.add_child(itemNode)
	data.item = null
	data.count = 1
