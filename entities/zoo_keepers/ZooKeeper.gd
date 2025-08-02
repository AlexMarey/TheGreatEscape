extends CharacterBody2D

@export var player: CharacterBody2D
@onready var navigation_agent_2d: NavigationAgent2D = $NavigationAgent2D
@onready var animated_sprite_2d = $AnimatedSprite2D

const SPEED = 300.0

func _physics_process(delta: float) -> void:
	var direction = to_local(navigation_agent_2d.get_next_path_position()).normalized()
	velocity = direction * SPEED
	#velocity = velocity.move_toward(direction * SPEED, delta * 200)
	rotate_sprite(direction)
	move_and_slide()

func make_path() -> void:
	navigation_agent_2d.target_position = player.global_position

func _on_timer_timeout():
	make_path()

func rotate_sprite(direction: Vector2) -> void:
	animated_sprite_2d.look_at(self.global_position + direction)
