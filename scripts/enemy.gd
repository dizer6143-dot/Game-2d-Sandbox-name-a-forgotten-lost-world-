extends CharacterBody2D

class_name Enemy

const speed = 30
const jump_velocity = -300


var health = 30
var health_max = 30

var dir :Vector2
var is_chase = false
var player :CharacterBody2D

var damage_to_deal = 4

var time1 = 0

func _process(delta: float) -> void:
	if not is_in_group("enemies"):
		add_to_group("enemies")
	if not is_on_floor():
		velocity += get_gravity() * delta
	if time1 > 0.5 and velocity.x == 0 and is_on_floor():
		velocity.y = jump_velocity
		time1 = 0
	time1 += delta
	G.enemyDamageAmount = damage_to_deal
	move(delta)
	move_and_slide()
	if is_chase and player and global_position.distance_to(player.global_position) < 28.0:
		if player.has_method("take_damage"):
			player.take_damage(damage_to_deal)


func move(delta):
	if !is_chase:
		velocity += dir * speed * delta
	elif is_chase:
		var dir_to_player = position.direction_to(player.position) * speed
		velocity.x = dir_to_player.x
		chase_cooldown()
		
func chase_cooldown():
	await get_tree().create_timer(10).timeout
	is_chase = false



func _on_direction_timer_timeout() -> void:
	$DirectionTimer.wait_time = choose([5, 8, 10])
	dir = choose([Vector2.RIGHT, Vector2.LEFT])
	time1 = 0
	velocity.x = 0
	
func choose(array):
	array.shuffle()
	return array.front()


func _on_enemy_hitbox_body_entered(body: Node2D) -> void:
	if body is CharacterBody2D:
		player = body
		is_chase = true 


func _on_enemy_hitbox_body_exited(body: Node2D) -> void:
	if body is CharacterBody2D:
		pass
		


func take_damage(damage):
	health -= damage
	if health <= 0:
		queue_free()
	print("Enemy health:", health)
