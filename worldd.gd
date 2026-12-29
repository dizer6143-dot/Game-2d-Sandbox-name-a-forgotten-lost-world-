extends Node2D

@export var NoiseTexture: NoiseTexture2D
@export var new_game := false
@export var seed: int = 0

var noise: Noise
@onready var TerrainLayer: TileMapLayer = $terrain


func _ready() -> void:
	if NoiseTexture == null:
		push_error("World generation requires a NoiseTexture2D resource.")
		return

	noise = NoiseTexture.noise
	noise.seed = seed if seed != 0 else randi()
	if new_game:
		generate_world()
		_position_world_objects()


func generate_world() -> void:
	TerrainLayer.clear()
	for x in range(-512, 512):
		var ground := int(abs(noise.get_noise_2d(x, 0) * 40.0))
		for y in range(ground, 100):
			if noise.get_noise_2d(x, y) <= -0.25:
				continue

			var cell := Vector2i(x, y)
			TerrainLayer.set_cell(cell, 2, Vector2i(2, 4))
			var above_cell := Vector2i(x, y - 1)
			if TerrainLayer.get_cell_source_id(above_cell) != -1:
				continue

			TerrainLayer.set_cell(cell, 2, Vector2i(1, 2))
			var decoration_roll := randi_range(0, 4)
			if decoration_roll == 0:
				TerrainLayer.set_cell(above_cell, 3, Vector2i(5, 3))
			elif decoration_roll == 1:
				TerrainLayer.set_cell(above_cell, 4, Vector2i(1, 0))


func _position_world_objects() -> void:
	for child in get_children():
		if child is CharacterBody2D:
			_position_above_surface(child, 30.0)
		elif child is Sprite2D and child.name.ends_with("Chest"):
			_position_above_surface(child, 16.0)


func _position_above_surface(node: Node2D, clearance: float) -> void:
	var tile_size := TerrainLayer.tile_set.tile_size
	var cell_x := floori(TerrainLayer.to_local(node.global_position).x / tile_size.x)
	var surface_y := int(abs(noise.get_noise_2d(cell_x, 0) * 40.0))
	while surface_y < 100 and noise.get_noise_2d(cell_x, surface_y) <= -0.25:
		surface_y += 1
	if surface_y >= 100:
		return

	var surface_center := TerrainLayer.to_global(TerrainLayer.map_to_local(Vector2i(cell_x, surface_y)))
	node.global_position.y = surface_center.y - tile_size.y * 0.5 - clearance
