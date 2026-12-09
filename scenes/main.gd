extends Control


func _ready() -> void:
	$LineEdit.text = G.player_name
	$LineEdit.grab_focus()
	$LineEdit.select_all()


func _on_play_pressed() -> void:
	G.player_name = $LineEdit.text.strip_edges()
	if G.player_name.is_empty():
		G.player_name = "Player"
		$LineEdit.text = G.player_name
	G.save_game()
	get_tree().change_scene_to_file("res://worldd.tscn")

func _on_exit_pressed() -> void:
	get_tree().quit()


func _on_line_edit_text_changed(new_text: String) -> void:
	G.player_name = new_text
