extends Control


func _ready() -> void:
	$LineEdit.text = G.player_name
	$LineEdit.grab_focus()
	$LineEdit.select_all()
	apply_language()

func apply_language() -> void:
	$Play.text = G.tr_key("play")
	$Exit.text = G.tr_key("exit")
	$LineEdit.placeholder_text = G.tr_key("name")
	if has_node("LanguageLabel"):
		$LanguageLabel.text = G.tr_key("language")
	if has_node("Language"):
		var language_indexes: Dictionary = {"en": 0, "ru": 1, "fr": 2}
		var index: int = int(language_indexes.get(G.language, 0))
		$Language.selected = index

func _on_language_item_selected(index: int) -> void:
	G.set_language(["en", "ru", "fr"][index])
	apply_language()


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
