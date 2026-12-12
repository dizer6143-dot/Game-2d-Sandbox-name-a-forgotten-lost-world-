extends CharacterBody2D 


const SPEED = 150.0
const JUMP_VELOCITY = -400.0
const ACCELERATION = 900.0
const AIR_ACCELERATION = 450.0
const FRICTION = 1200.0
const COYOTE_TIME = 0.12
const JUMP_BUFFER_TIME = 0.12
const DEFAULT_FALL_DEATH_Y := 650.0

@onready var sprite = $AnimatedSprite2D
var facing: int = 1
var hp = 20
var health: int = 20
var health_max: int = 20
var is_dead: bool = false
var can_take_damage: bool = true
var can_attack: bool = true
var damage_to_deal: int = 2
var enemy: Node = null
var death_screen: CanvasLayer = null
var coyote_timer := 0.0
var jump_buffer_timer := 0.0
@export var fall_death_y := DEFAULT_FALL_DEATH_Y

func _ready() -> void:
	$display_name.text = G.player_name.strip_edges() if not G.player_name.strip_edges().is_empty() else "Player"
	death_screen = preload("res://scenes/death_screen.tscn").instantiate()
	call_deferred("_attach_death_screen")

func _attach_death_screen() -> void:
	var current_scene := get_tree().current_scene
	if current_scene:
		current_scene.add_child(death_screen)
	death_screen.restart_requested.connect(_on_restart_requested)
	death_screen.main_menu_requested.connect(_on_main_menu_requested)


func _physics_process(delta: float) -> void:
	if is_dead:
		velocity = Vector2.ZERO
		move_and_slide()
		return

	if global_position.y > fall_death_y:
		health = 0
		hp = 0
		die()
		return

	if not is_on_floor():
		velocity += get_gravity() * delta
		coyote_timer = maxf(coyote_timer - delta, 0.0)
	else:
		coyote_timer = COYOTE_TIME

	if Input.is_action_just_pressed("jump") or (Input.is_action_just_pressed("move_up") and is_on_floor()):
		jump_buffer_timer = JUMP_BUFFER_TIME
	else:
		jump_buffer_timer = maxf(jump_buffer_timer - delta, 0.0)

	if jump_buffer_timer > 0.0 and coyote_timer > 0.0:
		velocity.y = JUMP_VELOCITY
		coyote_timer = 0.0
		jump_buffer_timer = 0.0

	if Input.is_action_just_released("jump") and velocity.y < -200.0:
		velocity.y *= 0.55

	var direction_x := Input.get_axis("move_left", "move_right")
	var direction_y := Input.get_axis("move_up", "move_down")
	var direction := Vector2(direction_x, direction_y)
	if direction != Vector2.ZERO:
		direction = direction.normalized()
	if direction.x < 0:
		facing = -1
		sprite.play("Run_left_1")
	elif direction.x > 0:
		facing = 1
		sprite.play('Run_right')
	else:
		if facing == 1:
			sprite.play('idle_right')
		else:
			sprite.play('idle_left')

	if direction.x:
		var acceleration := ACCELERATION if is_on_floor() else AIR_ACCELERATION
		velocity.x = move_toward(velocity.x, direction.x * SPEED, acceleration * delta)
	else:
		velocity.x = move_toward(velocity.x, 0.0, FRICTION * delta)

	if direction.y < 0.0:
		velocity.y = move_toward(velocity.y, -SPEED * 0.75, ACCELERATION * delta)
	elif direction.y > 0.0:
		velocity.y = move_toward(velocity.y, SPEED * 1.4, ACCELERATION * delta)

	move_and_slide()

	if Input.is_action_just_pressed("mine_block"):
		_mine_nearby_tile()
	if Input.is_action_just_pressed("place_block"):
		_place_block_at_mouse()

	if Input.is_action_just_pressed("attack") and can_attack:
		can_attack = false
		var closest_enemy: Enemy = null
		var closest_distance := 80.0
		for node in get_tree().get_nodes_in_group("enemies"):
			if node is Enemy:
				var distance := global_position.distance_to(node.global_position)
				if distance < closest_distance:
					closest_distance = distance
					closest_enemy = node
		if closest_enemy:
			closest_enemy.take_damage(damage_to_deal)
		get_tree().create_timer(0.35).timeout.connect(func(): can_attack = true)

func _mine_nearby_tile() -> void:
	var map := get_tree().current_scene.find_child("TileMapLayer", true, false)
	if not map is TileMapLayer:
		return
	var center: Vector2i = map.local_to_map(map.to_local(get_global_mouse_position()))
	if global_position.distance_to(map.to_global(map.map_to_local(center))) > 128:
		return
	map.erase_cell(center)

func _place_block_at_mouse() -> void:
	var map := get_tree().current_scene.find_child("TileMapLayer", true, false)
	if not map is TileMapLayer:
		return
	var center: Vector2i = map.local_to_map(map.to_local(get_global_mouse_position()))
	var world_pos: Vector2 = map.to_global(map.map_to_local(center))
	if global_position.distance_to(world_pos) > 128:
		return
	if map.get_cell_source_id(center) == -1:
		map.set_cell(center, 0, Vector2i(1, 2))

func take_damage(amount: int) -> void:
	if is_dead or not can_take_damage:
		return
	health = maxi(health - amount, 0)
	hp = health
	can_take_damage = false
	get_tree().create_timer(0.35).timeout.connect(func(): can_take_damage = true)
	if health == 0:
		die()

func die() -> void:
	if is_dead:
		return
	is_dead = true
	velocity = Vector2.ZERO
	set_physics_process(false)
	sprite.flip_h = facing < 0
	sprite.play("death")
	var world_modulate := get_tree().current_scene
	if world_modulate:
		var tween := create_tween()
		tween.set_pause_mode(Tween.TWEEN_PAUSE_PROCESS)
		tween.tween_property(world_modulate, "modulate", Color(0.25, 0.25, 0.25, 1.0), 0.8)
	await sprite.animation_finished
	death_screen.show_death_screen()

func _on_restart_requested() -> void:
	get_tree().reload_current_scene()

func _on_main_menu_requested() -> void:
	get_tree().change_scene_to_file("res://scenes/main.tscn")
	
	
