extends CanvasLayer

@onready var resume_button: Button = $Center/Panel/Content/Resume
@onready var menu_button: Button = $Center/Panel/Content/SaveMainMenu
@onready var status_label: Label = $Center/Panel/Content/Status


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	visible = false
	_apply_language()
	G.language_changed.connect(_apply_language)


func _unhandled_input(event: InputEvent) -> void:
	if not event.is_action_pressed("ui_cancel") or event.is_echo():
		return
	var player := get_parent().get_node_or_null("CharacterBody2D")
	if player and player.get("is_dead"):
		return

	visible = not visible
	get_tree().paused = visible
	if visible:
		status_label.text = ""
		resume_button.grab_focus()
	get_viewport().set_input_as_handled()


func _apply_language() -> void:
	$Center/Panel/Content/Title.text = G.tr_key("paused")
	resume_button.text = G.tr_key("resume")
	menu_button.text = G.tr_key("save_main_menu")


func _on_resume_pressed() -> void:
	visible = false
	get_tree().paused = false


func _on_save_main_menu_pressed() -> void:
	var save_result: Variant = get_parent().call("save_world")
	if save_result != OK:
		status_label.text = G.tr_key("world_save_error")
		return

	get_tree().paused = false
	var change_error := get_tree().change_scene_to_file("res://scenes/main.tscn")
	if change_error != OK:
		push_error("Could not return to the main menu: %s" % error_string(change_error))
