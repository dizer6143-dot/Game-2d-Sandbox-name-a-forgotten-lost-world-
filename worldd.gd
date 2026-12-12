extends Node2D

@export var new_game: bool = false
@export var seed: int = 0
@export var WorldName: String = "World"

func _ready() -> void:
	_apply_enemy_variants()
	_add_subsurface_landmarks()

func _apply_enemy_variants() -> void:
	var forest := get_node_or_null("ForestEnemy")
	if forest:
		forest.damage_to_deal = 5
		if forest.has_node("Sprite2D"):
			forest.get_node("Sprite2D").modulate = Color(0.35, 1.0, 0.45, 1.0)
	var cave := get_node_or_null("CaveEnemy")
	if cave:
		cave.health = 40
		cave.damage_to_deal = 6
		if cave.has_node("Sprite2D"):
			cave.get_node("Sprite2D").modulate = Color(0.55, 0.55, 1.0, 1.0)

func _add_subsurface_landmarks() -> void:
	var map := get_node_or_null("TileMapLayer")
	if not map is TileMapLayer:
		return
	for x in range(-34, 35):
		var depth := 24 + int(abs(sin(x * 0.17)) * 3)
		for y in range(depth, depth + 12):
			if y > 20 and x % 13 == 0:
				continue
			if map.get_cell_source_id(Vector2i(x, y)) == -1:
				map.set_cell(Vector2i(x, y), 0, Vector2i(1, 2))
