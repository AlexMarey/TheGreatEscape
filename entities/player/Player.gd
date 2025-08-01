extends CharacterBody2D

@onready var label = $Label

const SPEED: float = 300.0 #Start at 200 -> stat increase by 50 up to ???
const ROTATION_SPEED: float = 3.0 #Start at 1.5 -> stat increase by .5 up to 5
const STAMINA_COST: float = 0.5
const FRICTION: float = 300.0


var max_stamina: float = 100.0
var p_stamina: float = max_stamina
var on_boost_cooldown: bool = false

func _physics_process(delta):
	set_speed(delta)
	set_turning_rotation(delta)
	label.text = str(p_stamina)
	move_and_slide()

func get_rotation_input(): 
	return Input.get_axis("left", "right")
	
func get_movement_input(): 
	return Input.get_axis("down", "up")

func is_running():
	return Input.is_action_pressed("sprint")

func set_speed(delta):
	var p_movement = get_movement_input()	
	var boost_speed = get_boost_speed(p_movement)
	
	if p_movement != 0: 
		velocity = transform.x * p_movement * (SPEED + boost_speed)
	else: 
		velocity = velocity.move_toward(Vector2.ZERO, FRICTION * delta)

func get_boost_speed(move_speed: float):
	var boost_speed: float = 1

	# Set the boost speed and drain stamina
	if move_speed != 0 and not on_boost_cooldown and is_running(): 
		boost_speed = 250.0
		p_stamina -= STAMINA_COST
	
	# Recharge the player's stamina
	if p_stamina < max_stamina and (not is_running() or move_speed == 0 or on_boost_cooldown):
		p_stamina += STAMINA_COST
	
	# Determine if boost can be used
	if p_stamina <= 0 and not on_boost_cooldown: 
		on_boost_cooldown = true
	elif p_stamina >= 20 and on_boost_cooldown:
		on_boost_cooldown = false
	
	return boost_speed

func set_turning_rotation(delta):
	var p_rotation = get_rotation_input()
	rotation += p_rotation * ROTATION_SPEED * delta 

