extends Button

@export var world_path = ""
@export var world_name = ""

func _ready() -> void:
	text = world_name if not world_name.is_empty() else G.tr_key("world")

func _on_pressed() -> void:
	var error := get_tree().change_scene_to_file(world_path)
	if error != OK:
		push_error("%s: %s" % [G.tr_key("world_load_error"), world_path])
