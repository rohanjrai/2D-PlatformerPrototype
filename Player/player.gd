extends CharacterBody2D

const SPEED = 150.0
const JUMP_VELOCITY = -250.0

const ROLL_SPEED = 270.0
var is_rolling := false
var roll_direction := 1

const CROUCH_SPEED = 100.0
var is_crouching := false
var crouch_direction := 1

func start_roll():
	is_rolling = true
	
	# Save the direction the player is facing
	if $AnimatedSprite2D.flip_h:
		roll_direction = -1
	else:
		roll_direction = 1
	
	$AnimatedSprite2D.play("Roll")
	await $AnimatedSprite2D.animation_finished
	is_rolling = false

func _physics_process(delta: float) -> void:
	# Add the gravity.
	if not is_on_floor():
		velocity += get_gravity() * delta

	# Handle jump.
	if Input.is_action_just_pressed("Jump") and is_on_floor():
		velocity.y = JUMP_VELOCITY
		
	# Handle rolling
	if Input.is_action_just_pressed("Roll") and is_on_floor():
		start_roll()
		
	if Input.is_action_pressed("Crouch") and is_on_floor():
		is_crouching = true
	else:
		is_crouching = false

	# Get the input direction and handle the movement/deceleration.
	# As good practice, you should replace UI actions with custom gameplay actions.
	var direction := Input.get_axis("Left", "Right")
	if is_rolling:
		print("ROLLING")
		velocity.x = roll_direction * ROLL_SPEED
	else:
		if direction:
			if is_crouching:
				velocity.x = direction * CROUCH_SPEED
			else:
				velocity.x = direction * SPEED
				
			$AnimatedSprite2D.flip_h = direction < 0
			
			if direction < 0:
				if is_crouching:
					$LeftBasicHitbox.disabled = true
					$CrouchHitbox.disabled = true
					$LeftCrouchHitbox.disabled = false
				else:
					$BasicHitbox.disabled = true
					$LeftBasicHitbox.disabled = false
					$CrouchHitbox.disabled = true
					$LeftCrouchHitbox.disabled = true
			else:
				if is_crouching:
					$BasicHitbox.disabled = true
					$LeftCrouchHitbox.disabled = true
					$CrouchHitbox.disabled = false
				else:
					$BasicHitbox.disabled = false
					$LeftBasicHitbox.disabled = true
					$CrouchHitbox.disabled = true
					$LeftCrouchHitbox.disabled = true
		else:
			velocity.x = move_toward(velocity.x, 0, SPEED)
		
	# Detect which animation to play, according to the current input
	if !is_rolling:
		if is_on_floor():
			if !is_crouching and direction != 0:
				$AnimatedSprite2D.play("Run")
			elif is_crouching:	
				if direction != 0:
					$AnimatedSprite2D.play("Crouch")
				else:
					$AnimatedSprite2D.play("CrouchIdle")
			else:
				$AnimatedSprite2D.play("Idle")
		else:
			if velocity.y < 0:
				$AnimatedSprite2D.play("Jump")
			elif velocity.y > 0:
				$AnimatedSprite2D.play("Fall")
				
	move_and_slide()
