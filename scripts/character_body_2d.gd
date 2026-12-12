extends CharacterBody2D 


const SPEED = 150.0
const JUMP_VELOCITY = -400.0

@onready var sprite = $AnimatedSprite2D
var facing: int = 1
var health = 20
var health_max = 20
var can_take_damage = true
var damage_to_deal = 2
var can_attack = true
var enemy

func _ready() -> void:
	$display_name.text = G.player_name







func _physics_process(delta: float) -> void:
	# Add the gravity.
	if not is_on_floor():
		velocity += get_gravity() * delta

	# Handle jump.
	if Input.is_action_just_pressed("ui_up") and is_on_floor():
		velocity.y = JUMP_VELOCITY

	# Get the input direction and handle the movement/deceleration.
	# As good practice, you should replace UI actions with custom gameplay actions.
	var direction := Input.get_axis("ui_left", "ui_right")
	if direction < 0:
		facing = -1
		sprite.play("Run_left_1")
	elif direction > 0:
		facing = 1
		sprite.play('Run_right')
	else:
		if facing == 1:
			sprite.play('idle_right')
		else:
			sprite.play('idle_left')
	if direction:
		velocity.x = direction * SPEED
	else:
		velocity.x = move_toward(velocity.x, 0, SPEED)
	
	if Input.is_action_just_pressed("attack"):
		if enemy and can_attack:
			enemy.take_damage(damage_to_deal)
			attack_cooldown(0.5)
		
		
	move_and_slide()
	check_hitbox()
	
func attack_cooldown(wait_time):
	can_attack = false
	await get_tree().create_timer(wait_time).timeout
	can_attack = true

	
	
func check_hitbox():
	var hitbox_areas = $HitboxPlayer.get_overlapping_areas()
	var damage :int 
	if hitbox_areas:
		var hitbox = hitbox_areas.front()
		if hitbox.get_parent() is Enemy:
			damage = G.enemyDamageAmount
			
	if can_take_damage:
		take_damage(damage)
		
func take_damage(damage):
	if damage != 0:
		if health > 0:
			health -= damage
			take_damage_cooldown(1.0)
			print("Player health:",health)
			
func take_damage_cooldown(wait_time):
	can_take_damage = false
	await get_tree().create_timer(wait_time).timeout
	can_take_damage = true
	




func _on_pick_item_body_entered(body: Node2D) -> void:
	if body.get('item'):
		if get_node("hud_ui").addItem(body.item):
			body.queue_free()
			
			
	if body is Enemy:
		enemy = body 


func _on_hitbox_player_body_exited(body: Node2D) -> void:
	if body is Enemy:
		enemy = null
		
		
