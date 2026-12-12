extends Node

var player_name := "Player"
var data := ConfigFile.new()
var enemyDamageAmount: int = 4


func _ready() -> void:
	load_game()


func save_game() -> void:
	data.set_value("GAME", "player_name", player_name)
	data.save("user://data.cfg")


func load_game() -> void:
	var result := data.load("user://data.cfg")
	if result == OK:
		player_name = str(data.get_value("GAME", "player_name", "Player")).strip_edges()
		if player_name.is_empty():
			player_name = "Player"
