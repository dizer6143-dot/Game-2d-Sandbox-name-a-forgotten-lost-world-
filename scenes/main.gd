extends Control

@onready var worlds_list = $Worlds/ScrollContainer/VBoxContainer

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	if not G.player_name == null:
		$main/LineEdit.text = G.player_name
		
	var dir = DirAccess.open("user://worlds")
	if dir:
		dir.list_dir_begin()
		var file_name = dir.get_next()
		while file_name != "":
			if dir.current_is_dir():
				var world_display = preload("res://scenes/world_display.tscn").instantiate()
				world_display.world_path = str("user://worlds/" + file_name + "/worldd.tscn")
				world_display.text = file_name
				worlds_list.add_child(world_display)
			file_name = dir.get_next()
	else:
		DirAccess.make_dir_absolute("user://worlds")


# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	pass


func _on_play_pressed() -> void:
	$main.visible = !$main.visible
	$Worlds.visible = !$Worlds.visible

func _on_exit_pressed() -> void:
	get_tree().quit()


func _on_line_edit_text_changed(new_text: String) -> void:
	G.player_name = new_text


func _on_create_world_btn_pressed() -> void:
	$Worlds.visible = !$Worlds.visible
	$CreateWorld.visible = !$CreateWorld.visible


func _on_create_world_button_pressed() -> void:
	if $CreateWorld/worldName.text == "": return
	var world = preload("res://worldd.tscn").instantiate()
	world.new_game = true
	world.WorldName = $CreateWorld/worldName.text
	if not $CreateWorld/worldSeed.text == "":
		world.seed = int($CreateWorld/worldSeed.text)
	var scene = PackedScene.new()
	scene.pack(world)
	get_tree().change_scene_to_packed(scene)


func _on_back_to_worlds_pressed() -> void:
	$Worlds.visible = !$Worlds.visible
	$CreateWorld.visible = !$CreateWorld.visible


func _on_back_to_main_pressed() -> void:
	$main.visible = !$main.visible
	$Worlds.visible = !$Worlds.visible
