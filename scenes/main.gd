extends Control

var tutorial_step := 0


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
	get_tree().change_scene_to_file("res://worldd.tscn")

func _on_exit_pressed() -> void:
	get_tree().quit()


func _on_line_edit_text_changed(new_text: String) -> void:
	G.player_name = new_text
