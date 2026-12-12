extends Node2D

@export var NoiseTexture :NoiseTexture2D
var noise :Noise
@onready var TerrainLayer = $terrain
@export var new_game = false
@export var seed :int
@export var WorldName :String
func _ready() -> void:
	noise = NoiseTexture.noise
	if !seed:
		noise.seed = randi()
	else:
		noise.seed = seed
	if new_game:
		generate_world()
		
	var thread = Thread.new()
	thread.start(_on_world_save)



# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	pass

func generate_world():
	for x in range(-512,512):
		var ground = abs(noise.get_noise_2d(x,0) * 40)
		for y in range(ground, 100):
			if noise.get_noise_2d(x,y) > -0.25: 
				TerrainLayer.set_cell(Vector2i(x,y), 2, Vector2(2,4))
				if TerrainLayer.get_cell_atlas_coords(Vector2i(x,y-1)) == Vector2i(-1,-1):
					TerrainLayer.set_cell(Vector2i(x,y), 2, Vector2(1,2))
				if randi()%2 == 1 and TerrainLayer.get_cell_atlas_coords(Vector2i(x,y-1)) == Vector2i(-1,-1):
					TerrainLayer.set_cell(Vector2i(x,y-1), 3, Vector2(5, 3))
				if randi()%5 == 3 and TerrainLayer.get_cell_atlas_coords(Vector2i(x,y-1)) == Vector2i(-1,-1):
					TerrainLayer.set_cell(Vector2i(x,y-1), 4, Vector2(1,0))



func _on_world_save():
	while true:
		await get_tree().create_timer(5).timeout
		var node_to_save = self
		var scene = PackedScene.new()
		scene.pack(node_to_save)
		if not DirAccess.open("user://worlds/" + WorldName):
			DirAccess.make_dir_absolute("user://worlds/" + WorldName)
		ResourceSaver.save(scene, "user://worlds/" + WorldName + "/worldd.tscn")
