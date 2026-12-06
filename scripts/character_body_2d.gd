extends CharacterBody2D 


const SPEED = 150.0
const JUMP_VELOCITY = -400.0

@onready var sprite = $AnimatedSprite2D
var facing: int = 1
var hp = 20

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

	move_and_slide()
	
	
