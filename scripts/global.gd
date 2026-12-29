extends Node

var player_name := "Player"
var data := ConfigFile.new()
var enemyDamageAmount: int = 4
var language: String = "en"
var tutorial_completed: bool = false
var resolution_width: int = 1920
var resolution_height: int = 1080
var window_mode: int = 0
var ui_scale: float = 1.0
signal language_changed

const TRANSLATIONS := {
	"en": {
		"play": "Play", "exit": "Exit", "name": "Name",
		"restart": "Restart", "main_menu": "Main Menu", "you_died": "YOU DIED",
		"language": "Language", "inventory": "Inventory",
		"settings": "Settings", "world": "World"
		, "worlds": "Worlds", "new_world": "New world", "back": "Back",
		"world_name": "World name", "world_seed": "Seed (optional)", "create": "Create",
		"no_worlds": "No saved worlds yet.",
		"delete": "Delete", "cancel": "Cancel",
		"delete_world_title": "Delete world?",
		"delete_world_confirmation": "Delete \"%s\"? This cannot be undone.",
		"world_delete_error": "Could not delete this world.",
		"resume": "Resume", "save_main_menu": "Save and main menu",
		"paused": "Paused",
		"world_name_required": "Enter a world name.",
		"world_exists": "A world with this name already exists.",
		"invalid_world_name": "Use 1-32 letters, numbers, spaces, _ or -.",
		"invalid_seed": "Enter a valid integer seed.",
		"world_load_error": "Could not load this world.",
		"world_save_error": "Could not save this world.",
		"next": "Next", "skip": "Skip", "repeat_tutorial": "Repeat tutorial",
		"apply": "Apply", "close": "Close", "resolution": "Resolution",
		"window_mode": "Window mode", "ui_scale": "Interface scale",
		"ascii_quote": "Hello, beautiful 🌸"
	},
	"ru": {
		"play": "Играть", "exit": "Выход", "name": "Имя",
		"restart": "Перезапуск", "main_menu": "Главное меню", "you_died": "ВЫ ПОГИБЛИ",
		"language": "Язык", "inventory": "Инвентарь",
		"settings": "Настройки", "world": "Мир"
		, "worlds": "Миры", "new_world": "Новый мир", "back": "Назад",
		"world_name": "Название мира", "world_seed": "Сид (необязательно)", "create": "Создать",
		"no_worlds": "Пока нет сохранённых миров.",
		"delete": "Удалить", "cancel": "Отмена",
		"delete_world_title": "Удалить мир?",
		"delete_world_confirmation": "Удалить «%s»? Это действие нельзя отменить.",
		"world_delete_error": "Не удалось удалить этот мир.",
		"resume": "Продолжить", "save_main_menu": "Сохранить и в меню",
		"paused": "Пауза",
		"world_name_required": "Введите название мира.",
		"world_exists": "Мир с таким названием уже существует.",
		"invalid_world_name": "Допустимы 1–32 буквы, цифры, пробел, _ или -.",
		"invalid_seed": "Введите корректное целое число для сида.",
		"world_load_error": "Не удалось загрузить этот мир.",
		"world_save_error": "Не удалось сохранить этот мир.",
		"next": "Далее", "skip": "Пропустить", "repeat_tutorial": "Повторить обучение",
		"apply": "Применить", "close": "Закрыть", "resolution": "Разрешение",
		"window_mode": "Режим окна", "ui_scale": "Масштаб интерфейса",
		"ascii_quote": "Привет, красота 🌸"
	},
	"fr": {
		"play": "Jouer", "exit": "Quitter", "name": "Nom",
		"restart": "Recommencer", "main_menu": "Menu principal", "you_died": "VOUS ÊTES MORT",
		"language": "Langue", "inventory": "Inventaire",
		"settings": "Paramètres", "world": "Monde"
		, "worlds": "Mondes", "new_world": "Nouveau monde", "back": "Retour",
		"world_name": "Nom du monde", "world_seed": "Graine (facultative)", "create": "Créer",
		"no_worlds": "Aucun monde sauvegardé.",
		"delete": "Supprimer", "cancel": "Annuler",
		"delete_world_title": "Supprimer le monde ?",
		"delete_world_confirmation": "Supprimer « %s » ? Cette action est irréversible.",
		"world_delete_error": "Impossible de supprimer ce monde.",
		"resume": "Reprendre", "save_main_menu": "Sauvegarder et menu",
		"paused": "Pause",
		"world_name_required": "Saisissez un nom de monde.",
		"world_exists": "Un monde portant ce nom existe déjà.",
		"invalid_world_name": "Utilisez 1 à 32 lettres, chiffres, espaces, _ ou -.",
		"invalid_seed": "Saisissez une graine entière valide.",
		"world_load_error": "Impossible de charger ce monde.",
		"world_save_error": "Impossible de sauvegarder ce monde.",
		"next": "Suivant", "skip": "Passer", "repeat_tutorial": "Revoir le tutoriel",
		"apply": "Appliquer", "close": "Fermer", "resolution": "Résolution",
		"window_mode": "Mode fenêtre", "ui_scale": "Échelle de l'interface",
		"ascii_quote": "Bonjour, belle 🌸"
	}
}


func _ready() -> void:
	load_game()
	load_language()
	load_settings()
	call_deferred("apply_graphics_settings")


func save_game() -> void:
	data.set_value("GAME", "player_name", player_name)
	data.save("user://data.cfg")


func load_game() -> void:
	var result := data.load("user://data.cfg")
	if result == OK:
		player_name = str(data.get_value("GAME", "player_name", "Player")).strip_edges()
		if player_name.is_empty():
			player_name = "Player"

func load_language() -> void:
	var result := data.load("user://data.cfg")
	if result == OK:
		language = str(data.get_value("GAME", "language", "en"))
	if not TRANSLATIONS.has(language):
		language = "en"

func set_language(code: String) -> void:
	if not TRANSLATIONS.has(code):
		code = "en"
	language = code
	data.set_value("GAME", "language", language)
	data.save("user://data.cfg")
	language_changed.emit()

func load_settings() -> void:
	var result := data.load("user://data.cfg")
	if result == OK:
		tutorial_completed = data.get_value("GAME", "tutorial_completed", false)
		resolution_width = int(data.get_value("GAME", "resolution_width", 1920))
		resolution_height = int(data.get_value("GAME", "resolution_height", 1080))
		window_mode = int(data.get_value("GAME", "window_mode", 0))
		ui_scale = float(data.get_value("GAME", "ui_scale", 1.0))
	if resolution_width not in [1920, 2560]:
		resolution_width = 1920
	if resolution_height not in [1080, 1440]:
		resolution_height = 1080
	ui_scale = clampf(ui_scale, 0.75, 1.25)

func save_settings() -> void:
	data.set_value("GAME", "tutorial_completed", tutorial_completed)
	data.set_value("GAME", "resolution_width", resolution_width)
	data.set_value("GAME", "resolution_height", resolution_height)
	data.set_value("GAME", "window_mode", window_mode)
	data.set_value("GAME", "ui_scale", ui_scale)
	data.save("user://data.cfg")

func set_tutorial_completed(value: bool) -> void:
	tutorial_completed = value
	save_settings()

func apply_graphics_settings() -> void:
	get_viewport().content_scale_factor = ui_scale
	if window_mode == 3:
		DisplayServer.window_set_mode(DisplayServer.WINDOW_MODE_FULLSCREEN)
	elif window_mode == 2:
		DisplayServer.window_set_mode(DisplayServer.WINDOW_MODE_MAXIMIZED)
	else:
		DisplayServer.window_set_mode(DisplayServer.WINDOW_MODE_WINDOWED)
		DisplayServer.window_set_size(Vector2i(resolution_width, resolution_height))

func tr_key(key: String) -> String:
	var table: Dictionary = TRANSLATIONS.get(language, TRANSLATIONS["en"])
	var result: Variant = table.get(key, key)
	return str(result)

func item_name(name: String) -> String:
	var names: Dictionary = {
		"en": {
			"Copper": "Copper", "Copper helmet": "Copper helmet", "Copper chestplate": "Copper chestplate",
			"Copper boots": "Copper boots", "Copper sword": "Copper sword",
			"Iron": "Iron", "Iron helmet": "Iron helmet", "Iron chestplate": "Iron chestplate",
			"Iron boots": "Iron boots", "Iron sword": "Iron sword",
			"Gold": "Gold", "Gold sword": "Gold sword", "Wood": "Wood", "Wooden sword": "Wooden sword"
		},
		"ru": {
			"Copper": "Медь", "Copper helmet": "Медный шлем", "Copper chestplate": "Медная кираса",
			"Copper boots": "Медные ботинки", "Copper sword": "Медный меч",
			"Iron": "Железо", "Iron helmet": "Железный шлем", "Iron chestplate": "Железная кираса",
			"Iron boots": "Железные ботинки", "Iron sword": "Железный меч",
			"Gold": "Золото", "Gold sword": "Золотой меч", "Wood": "Дерево", "Wooden sword": "Деревянный меч"
		},
		"fr": {
			"Copper": "Cuivre", "Copper helmet": "Casque en cuivre", "Copper chestplate": "Plastron en cuivre",
			"Copper boots": "Bottes en cuivre", "Copper sword": "Épée en cuivre",
			"Iron": "Fer", "Iron helmet": "Casque en fer", "Iron chestplate": "Plastron en fer",
			"Iron boots": "Bottes en fer", "Iron sword": "Épée en fer",
			"Gold": "Or", "Gold sword": "Épée en or", "Wood": "Bois", "Wooden sword": "Épée en bois"
		}
	}
	var table: Dictionary = names.get(language, names["en"])
	var result: Variant = table.get(name, name)
	return str(result)
