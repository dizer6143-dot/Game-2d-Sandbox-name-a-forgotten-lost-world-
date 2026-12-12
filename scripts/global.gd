extends Node

var player_name := "Player"
var data := ConfigFile.new()
var enemyDamageAmount: int = 4
var language: String = "en"

const TRANSLATIONS := {
	"en": {
		"play": "Play", "exit": "Exit", "name": "Name",
		"restart": "Restart", "main_menu": "Main Menu", "you_died": "YOU DIED",
		"language": "Language", "inventory": "Inventory",
		"settings": "Settings", "world": "World"
	},
	"ru": {
		"play": "Играть", "exit": "Выход", "name": "Имя",
		"restart": "Перезапуск", "main_menu": "Главное меню", "you_died": "ВЫ ПОГИБЛИ",
		"language": "Язык", "inventory": "Инвентарь",
		"settings": "Настройки", "world": "Мир"
	},
	"fr": {
		"play": "Jouer", "exit": "Quitter", "name": "Nom",
		"restart": "Recommencer", "main_menu": "Menu principal", "you_died": "VOUS ÊTES MORT",
		"language": "Langue", "inventory": "Inventaire",
		"settings": "Paramètres", "world": "Monde"
	}
}


func _ready() -> void:
	load_game()
	load_language()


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

func tr_key(key: String) -> String:
	var table: Dictionary = TRANSLATIONS.get(language, TRANSLATIONS["en"])
	var result: Variant = table.get(key, key)
	return str(result)
