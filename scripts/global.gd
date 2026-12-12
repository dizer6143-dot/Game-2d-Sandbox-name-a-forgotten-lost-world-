extends Node

var player_name = null

var enemyDamageAmount :int


var data :ConfigFile


func _ready() -> void:
	data = ConfigFile.new()
	load_game()


func save_game():
	data.set_value('GAME','player_name',player_name)
	data.save("user://data.cfg")
	
func load_game():
	data.load('user://data.cfg')
	player_name = data.get_value('GAME','player_name')
