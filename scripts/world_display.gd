extends Button

@export var world_path = ""

func _on_pressed() -> void:
	get_tree().change_scene_to_file(world_path)
