extends Control

var tutorial_step := 0
var pending_world_deletion := ""


func _ready() -> void:
	$Center/Menu/LineEdit.text = G.player_name
	$Center/Menu/LineEdit.grab_focus()
	$Center/Menu/LineEdit.select_all()
	apply_language()
	_setup_settings()
	G.language_changed.connect(apply_language)
	if not G.tutorial_completed:
		_show_tutorial()

func apply_language() -> void:
	$Center/Menu/Play.text = G.tr_key("play")
	$Center/Menu/Exit.text = G.tr_key("exit")
	$Center/Menu/LineEdit.placeholder_text = G.tr_key("name")
	$WorldBrowser/Content/Title.text = G.tr_key("worlds")
	$WorldBrowser/Content/Actions/NewWorld.text = G.tr_key("new_world")
	$WorldBrowser/Content/Actions/Back.text = G.tr_key("back")
	$WorldCreator/Content/Title.text = G.tr_key("new_world")
	$WorldCreator/Content/WorldName.placeholder_text = G.tr_key("world_name")
	$WorldCreator/Content/Seed.placeholder_text = G.tr_key("world_seed")
	$WorldCreator/Content/Actions/Create.text = G.tr_key("create")
	$WorldCreator/Content/Actions/Back.text = G.tr_key("back")
	$WorldBrowser/Content/Empty.text = G.tr_key("no_worlds")
	$WorldBrowser/Content/DeleteStatus.text = ""
	$DeleteWorldDialog.title = G.tr_key("delete_world_title")
	$DeleteWorldDialog.get_ok_button().text = G.tr_key("delete")
	$DeleteWorldDialog.get_cancel_button().text = G.tr_key("cancel")
	if $WorldBrowser.visible:
		_refresh_world_list()
	if has_node("BottomPanel/Bottom/LanguageLabel"):
		$"BottomPanel/Bottom/LanguageLabel".text = G.tr_key("language")
	if has_node("BottomPanel/Bottom/Language"):
		var language_indexes: Dictionary = {"en": 0, "ru": 1, "fr": 2}
		var index: int = int(language_indexes.get(G.language, 0))
		$"BottomPanel/Bottom/Language".selected = index
	_apply_dynamic_labels()

func _apply_dynamic_labels() -> void:
	if has_node("SettingsButton"):
		$BottomPanel/Bottom/SettingsButton.text = G.tr_key("settings")
	if has_node("Settings/VBox/Title"):
		$"Settings/VBox/Title".text = G.tr_key("settings")
	if has_node("Settings/VBox/ResolutionLabel"):
		$"Settings/VBox/ResolutionLabel".text = G.tr_key("resolution")
	if has_node("Settings/VBox/WindowModeLabel"):
		$"Settings/VBox/WindowModeLabel".text = G.tr_key("window_mode")
	if has_node("Settings/VBox/UIScaleLabel"):
		$"Settings/VBox/UIScaleLabel".text = G.tr_key("ui_scale")
	if has_node("Settings/VBox/RepeatTutorial"):
		$"Settings/VBox/RepeatTutorial".text = G.tr_key("repeat_tutorial")
	if has_node("Settings/VBox/Apply"):
		$"Settings/VBox/Apply".text = G.tr_key("apply")
	if has_node("Settings/VBox/Close"):
		$"Settings/VBox/Close".text = G.tr_key("close")
	if has_node("Tutorial/Panel/Title"):
		_update_tutorial_text()

func _setup_settings() -> void:
	if not has_node("Settings"):
		return
	$Settings.visible = false
	if has_node("Settings/VBox/Resolution"):
		$"Settings/VBox/Resolution".selected = 1 if G.resolution_width == 2560 else 0
	if has_node("Settings/VBox/WindowMode"):
		$"Settings/VBox/WindowMode".selected = 0 if G.window_mode == 0 else (1 if G.window_mode == 2 else 2)
	if has_node("Settings/VBox/UIScale"):
		$"Settings/VBox/UIScale".value = G.ui_scale

func _show_tutorial() -> void:
	tutorial_step = 0
	$Tutorial.visible = true
	_update_tutorial_text()

func _update_tutorial_text() -> void:
	if not has_node("Tutorial/Panel/Title"):
		return
	var titles: Array[String] = []
	var bodies: Array[String] = []
	if G.language == "ru":
		titles = ["Управление", "Исследование мира", "Инвентарь и предметы", "Строительство", "Готово"]
		bodies = [
			"WASD или стрелки — движение. Space — прыжок. Левой мышью атакуйте, Q разрушает ближайший блок, правой мышью размещает блок.",
			"Исследуйте поверхность и пещеры, собирайте ресурсы, встречайте врагов и ищите сундуки.",
			"Нажмите E, чтобы открыть инвентарь. Перетаскивайте предметы по слотам и используйте найденное снаряжение.",
			"Подойдите к блоку и нажмите Q для разрушения. Нажмите правую кнопку мыши по соседней пустой позиции для размещения блока.",
			"Мир ждёт. Исследуй, собирай ресурсы и создавай собственную историю."
		]
	elif G.language == "fr":
		titles = ["Contrôles", "Explorer le monde", "Inventaire", "Construction", "Terminé"]
		bodies = [
			"WASD ou les flèches déplacent le personnage. Space saute. Clic gauche attaque, Q retire un bloc proche et clic droit place un bloc.",
			"Explorez la surface et les cavernes, collectez des ressources, affrontez les ennemis et cherchez des coffres.",
			"Appuyez sur E pour ouvrir l'inventaire. Déplacez les objets entre les emplacements et utilisez l'équipement trouvé.",
			"Approchez-vous d'un bloc et appuyez sur Q pour le retirer. Clic droit sur une position voisine pour placer un bloc.",
			"Le monde t'attend. Explore, collecte des ressources et crée ta propre histoire."
		]
	else:
		titles = ["Controls", "Explore the world", "Inventory and items", "Building", "Ready"]
		bodies = [
			"WASD or arrow keys move. Space jumps. Left mouse attacks, Q mines a nearby block, and right mouse places a block.",
			"Explore the surface and caves, gather resources, encounter enemies and search for treasure chests.",
			"Press E to open the inventory. Drag items between slots and use collected equipment.",
			"Stand near a block and press Q to mine it. Right-click a nearby empty position to place a block.",
			"The world awaits. Explore, gather resources and create your own story."
		]
	$Tutorial/Panel/Title.text = titles[tutorial_step]
	$Tutorial/Panel/Body.text = bodies[tutorial_step]
	$Tutorial/Panel/Buttons/Next.text = G.tr_key("next")
	$Tutorial/Panel/Buttons/Skip.text = G.tr_key("skip")

func _on_tutorial_next_pressed() -> void:
	tutorial_step += 1
	if tutorial_step >= 5:
		G.set_tutorial_completed(true)
		$Tutorial.visible = false
		return
	_update_tutorial_text()

func _on_tutorial_skip_pressed() -> void:
	G.set_tutorial_completed(true)
	$Tutorial.visible = false

func _on_settings_pressed() -> void:
	$Settings.visible = true

func _on_settings_close_pressed() -> void:
	$Settings.visible = false

func _on_repeat_tutorial_pressed() -> void:
	$Settings.visible = false
	_show_tutorial()

func _on_resolution_item_selected(index: int) -> void:
	G.resolution_width = 1920 if index == 0 else 2560
	G.resolution_height = 1080 if index == 0 else 1440

func _on_window_mode_item_selected(index: int) -> void:
	G.window_mode = 0 if index == 0 else (2 if index == 1 else 3)

func _on_ui_scale_changed(value: float) -> void:
	G.ui_scale = value

func _on_apply_settings_pressed() -> void:
	G.save_settings()
	G.apply_graphics_settings()

func _on_language_item_selected(index: int) -> void:
	G.set_language(["en", "ru", "fr"][index])
	apply_language()


func _on_play_pressed() -> void:
	G.player_name = $Center/Menu/LineEdit.text.strip_edges()
	if G.player_name.is_empty():
		G.player_name = "Player"
		$Center/Menu/LineEdit.text = G.player_name
	G.save_game()
	$Center.visible = false
	$BottomPanel.visible = false
	$WorldBrowser.visible = true
	_refresh_world_list()

func _refresh_world_list() -> void:
	var world_list: VBoxContainer = $WorldBrowser/Content/Scroll/WorldList
	for child in world_list.get_children():
		child.queue_free()

	var worlds_directory := "user://worlds"
	var directory_error := DirAccess.make_dir_recursive_absolute(
		ProjectSettings.globalize_path(worlds_directory)
	)
	if directory_error != OK and directory_error != ERR_ALREADY_EXISTS:
		push_error("Could not create worlds directory: %s" % error_string(directory_error))
		$WorldBrowser/Content/Empty.text = G.tr_key("world_load_error")
		$WorldBrowser/Content/Empty.visible = true
		return

	var world_names := DirAccess.get_directories_at(worlds_directory)
	world_names.sort()
	var found_world := false
	for world_name in world_names:
		var world_path := "%s/%s/worldd.tscn" % [worlds_directory, world_name]
		if not FileAccess.file_exists(world_path):
			continue

		var world_row := HBoxContainer.new()
		world_row.add_theme_constant_override("separation", 8)
		world_list.add_child(world_row)

		var world_button: Button = preload("res://scenes/world_display.tscn").instantiate()
		world_button.world_path = world_path
		world_button.world_name = world_name
		world_button.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		world_row.add_child(world_button)

		var delete_button := Button.new()
		delete_button.text = G.tr_key("delete")
		delete_button.custom_minimum_size = Vector2(150, 56)
		delete_button.pressed.connect(_on_delete_world_pressed.bind(world_name))
		world_row.add_child(delete_button)

		found_world = true
	$WorldBrowser/Content/Empty.visible = not found_world
	$WorldBrowser/Content/DeleteStatus.text = ""
	$WorldBrowser/Content/DeleteStatus.visible = false

func _on_delete_world_pressed(world_name: String) -> void:
	pending_world_deletion = world_name
	$DeleteWorldDialog.dialog_text = G.tr_key("delete_world_confirmation") % world_name
	$DeleteWorldDialog.popup_centered()

func _on_delete_world_confirmed() -> void:
	if pending_world_deletion.is_empty():
		return

	var world_directory := "user://worlds/%s" % pending_world_deletion
	var directory := DirAccess.open(world_directory)
	if directory == null:
		_show_world_delete_error()
		return

	directory.include_hidden = true
	directory.list_dir_begin()
	var entry := directory.get_next()
	var contains_only_world_file := true
	var found_world_file := false
	while not entry.is_empty():
		if entry != "." and entry != "..":
			if entry != "worldd.tscn" or directory.current_is_dir():
				contains_only_world_file = false
				break
			found_world_file = true
		entry = directory.get_next()
	directory.list_dir_end()
	if not contains_only_world_file or not found_world_file:
		_show_world_delete_error()
		return

	var file_path := "%s/worldd.tscn" % world_directory
	var remove_file_error := DirAccess.remove_absolute(ProjectSettings.globalize_path(file_path))
	if remove_file_error != OK:
		push_error("Could not remove saved world file '%s': %s" % [file_path, error_string(remove_file_error)])
		_show_world_delete_error()
		return

	var remove_directory_error := DirAccess.remove_absolute(
		ProjectSettings.globalize_path(world_directory)
	)
	if remove_directory_error != OK:
		push_error("Could not remove world directory '%s': %s" % [world_directory, error_string(remove_directory_error)])
		_show_world_delete_error()
		return

	pending_world_deletion = ""
	_refresh_world_list()

func _show_world_delete_error() -> void:
	$WorldBrowser/Content/DeleteStatus.text = G.tr_key("world_delete_error")
	$WorldBrowser/Content/DeleteStatus.visible = true

func _on_new_world_pressed() -> void:
	$WorldBrowser.visible = false
	$WorldCreator.visible = true
	$WorldCreator/Content/Status.text = ""
	$WorldCreator/Content/WorldName.grab_focus()

func _on_back_to_menu_pressed() -> void:
	$WorldBrowser.visible = false
	$WorldCreator.visible = false
	$Center.visible = true
	$BottomPanel.visible = true

func _on_back_to_worlds_pressed() -> void:
	$WorldCreator.visible = false
	$WorldBrowser.visible = true

func _on_create_world_pressed() -> void:
	var world_name: String = $WorldCreator/Content/WorldName.text.strip_edges()
	var status: Label = $WorldCreator/Content/Status
	if world_name.is_empty():
		status.text = G.tr_key("world_name_required")
		return

	var name_validator := RegEx.new()
	name_validator.compile("^[\\p{L}\\p{N} _-]{1,32}$")
	if name_validator.search(world_name) == null:
		status.text = G.tr_key("invalid_world_name")
		return

	var world_directory := "user://worlds/%s" % world_name
	if FileAccess.file_exists("%s/worldd.tscn" % world_directory):
		status.text = G.tr_key("world_exists")
		return

	var seed_text: String = $WorldCreator/Content/Seed.text.strip_edges()
	if not seed_text.is_empty() and not seed_text.is_valid_int():
		status.text = G.tr_key("invalid_seed")
		return

	var world: Node = preload("res://worldd.tscn").instantiate()
	world.set("WorldName", world_name)
	world.set("seed", int(seed_text) if not seed_text.is_empty() else 0)
	world.set("new_game", true)
	var packed_world := PackedScene.new()
	var pack_error := packed_world.pack(world)
	if pack_error != OK:
		push_error("Could not prepare new world '%s': %s" % [world_name, error_string(pack_error)])
		status.text = G.tr_key("world_save_error")
		return

	$WorldCreator/Content/WorldName.clear()
	$WorldCreator/Content/Seed.clear()
	status.text = ""
	var change_error := get_tree().change_scene_to_packed(packed_world)
	if change_error != OK:
		push_error("Could not start new world '%s': %s" % [world_name, error_string(change_error)])
		status.text = G.tr_key("world_load_error")

func _on_exit_pressed() -> void:
	get_tree().quit()


func _on_line_edit_text_changed(new_text: String) -> void:
	G.player_name = new_text
