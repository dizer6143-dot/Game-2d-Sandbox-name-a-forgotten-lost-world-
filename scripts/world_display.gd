extends Button

@export var world_path = ""

func _ready() -> void:
	text = G.tr_key("world")

func _on_pressed() -> void:
	get_tree().change_scene_to_file(world_path)
