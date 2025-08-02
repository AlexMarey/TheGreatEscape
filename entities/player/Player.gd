extends CharacterBody2D

signal caught_by_keeper()

@onready var dash_timer = $DashTimer
@onready var stamina_bar = $StaminaBar

enum MovementStates { IDLE, RUN, SPRINT, DASH }

const SPEED: float = 300.0 #Start at 200 -> stat increase by 50 up to ???
const ROTATION_SPEED: float = 3.0 #Start at 1.5 -> stat increase by .5 up to 5
const DASH_SPEED: float = 4000.0
const STAMINA_COST: float = 0.5
const FRICTION: float = 1000.0

var max_stamina: float = 100.0
var p_stamina: float = max_stamina
var on_boost_cooldown: bool = false
var boost_cooldown_limit: float = 20.0
var boost_power: float = 250.0
var current_state: MovementStates
var can_dash: bool = true
var hold_state: bool = false
var stamina_bar_theme

func _ready():
	set_state(MovementStates.IDLE)
	stamina_bar.max_value = max_stamina
	stamina_bar_theme = stamina_bar.get("theme_override_styles/fill")

func _physics_process(delta):
	var power_input = get_movement_input()
	
	#if not dash_timer.is_stopped():
		#print(dash_timer.time_left)
	
	#if is_dashing() and p_stamina >= 20:
		#set_state(MovementStates.DASH)

	if power_input > 0 and is_sprinting() and not on_boost_cooldown:
		set_state(MovementStates.SPRINT)
	elif power_input:
		set_state(MovementStates.RUN)
	elif power_input == 0 and velocity.is_zero_approx(): 
		set_state(MovementStates.IDLE)
	
	# What happens while in the state
	if current_state == MovementStates.IDLE:
		set_turning_rotation(delta)
		recharge_stamina()
	if current_state == MovementStates.RUN:
		recharge_stamina()
		set_turning_rotation(delta)
		set_speed(delta, power_input)	
	elif current_state == MovementStates.SPRINT:
		p_stamina -= STAMINA_COST
		set_turning_rotation(delta)
		set_speed(delta, power_input, boost_power)
	elif current_state == MovementStates.DASH:
		p_stamina -= 20.0
		dash()
	
	# Happens all the time
	update_cooldowns()
	update_stamina_bar()
	move_and_slide()

func set_state(new_state: MovementStates) -> void:
	var prev_state = current_state
	current_state = new_state
	
	if prev_state == current_state or hold_state:
		return
	
	match prev_state:
		MovementStates.IDLE:
			pass
		MovementStates.RUN:
			pass
		MovementStates.SPRINT:
			pass
		MovementStates.DASH:
			pass
	
	match current_state:
		MovementStates.IDLE:
			print("NEW STATE: IDLE")
			pass
		MovementStates.RUN:
			print("NEW STATE: RUN")
			pass
		MovementStates.SPRINT:
			print("NEW STATE: SPRINT")
			pass
		MovementStates.DASH:
			print("NEW STATE: DASH")
			pass

func get_rotation_input(): 
	return Input.get_axis("left", "right")
	
func get_movement_input(): 
	return Input.get_axis("down", "up")

func is_sprinting():
	return Input.is_action_pressed("sprint")

func is_dashing():
	return Input.is_action_just_pressed("dash")

func set_speed(delta, p_movement: float, boost_speed: int = 1):
	if p_movement != 0: 
		velocity = transform.x * p_movement * (SPEED + boost_speed)
	else: 
		velocity = velocity.move_toward(Vector2.ZERO, FRICTION * delta)

func dash():
	can_dash = false
	hold_state = true
	velocity = transform.x * DASH_SPEED
	dash_timer.start()

func update_cooldowns():
	if p_stamina <= 0 and not on_boost_cooldown: 
		on_boost_cooldown = true
	elif p_stamina >= boost_cooldown_limit and on_boost_cooldown:
		on_boost_cooldown = false

func recharge_stamina():
	if p_stamina < max_stamina:
		p_stamina += STAMINA_COST

func set_turning_rotation(delta):
	var p_rotation = get_rotation_input()
	rotation += p_rotation * ROTATION_SPEED * delta 

func _on_dash_timer_timeout():
	can_dash = true
	hold_state = false

func update_stamina_bar():
	if on_boost_cooldown and p_stamina < boost_cooldown_limit:
		# Orange
		stamina_bar_theme.bg_color = Color(255, 165, 0)
	else:
		#Green
		stamina_bar_theme.bg_color = Color(0, 255, 0)	
	stamina_bar.value = p_stamina


func _on_detection_area_body_entered(body):
	if body.is_in_group("enemy"):
		caught_by_keeper.emit()
