extends CharacterBody2D 


const SPEED = 150.0
const JUMP_VELOCITY = -400.0
const ACCELERATION = 900.0
const AIR_ACCELERATION = 450.0
const FRICTION = 1200.0
const COYOTE_TIME = 0.12
const JUMP_BUFFER_TIME = 0.12

@onready var sprite = $AnimatedSprite2D
var facing: int = 1
var hp = 20
var coyote_timer := 0.0
var jump_buffer_timer := 0.0

func _ready() -> void:
	$display_name.text = G.player_name.strip_edges() if not G.player_name.strip_edges().is_empty() else "Player"


func _physics_process(delta: float) -> void:
	if not is_on_floor():
		velocity += get_gravity() * delta
		coyote_timer = maxf(coyote_timer - delta, 0.0)
	else:
		coyote_timer = COYOTE_TIME

	if Input.is_action_just_pressed("jump"):
		jump_buffer_timer = JUMP_BUFFER_TIME
	else:
		jump_buffer_timer = maxf(jump_buffer_timer - delta, 0.0)

	if jump_buffer_timer > 0.0 and coyote_timer > 0.0:
		velocity.y = JUMP_VELOCITY
		coyote_timer = 0.0
		jump_buffer_timer = 0.0

	if Input.is_action_just_released("jump") and velocity.y < -200.0:
		velocity.y *= 0.55

	var direction := Input.get_axis("move_left", "move_right")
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
		var acceleration := ACCELERATION if is_on_floor() else AIR_ACCELERATION
		velocity.x = move_toward(velocity.x, direction * SPEED, acceleration * delta)
	else:
		velocity.x = move_toward(velocity.x, 0.0, FRICTION * delta)

	move_and_slide()
	
	
