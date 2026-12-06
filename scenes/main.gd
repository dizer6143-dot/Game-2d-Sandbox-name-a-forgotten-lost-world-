extends Control


# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	if not G.player_name == null:
		$LineEdit.text = G.player_name


# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	pass


func _on_play_pressed() -> void:
	G.save_game()
	if not G.player_name == null and not G.player_name == '':
		get_tree().change_scene_to_file("res://worldd.tscn")

func _on_exit_pressed() -> void:
	get_tree().quit()


func _on_line_edit_text_changed(new_text: String) -> void:
	G.player_name = new_text
