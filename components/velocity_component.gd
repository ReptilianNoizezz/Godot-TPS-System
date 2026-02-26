extends Node
class_name VelocityComponent

@export var speed: float = 5.0
@export var jump_velocity: float = 4.5
@export var acceleration: float = 16.0
@export var _character: Character

var velocity := Vector3.ZERO

func jump() -> void:
	if not _character.is_on_floor(): return
	velocity.y = jump_velocity

func move(delta: float) -> void:
	if not _character.is_on_floor():
		var gravity := _character.get_gravity()
		velocity += gravity * delta
	
	_character.velocity = velocity
	_character.move_and_slide()

func get_direction_from_input(input_dir: Vector2) -> Vector3:
	var direction: Vector3 = (_character.transform.basis \
		* Vector3(input_dir.x, 0.0, input_dir.y)).normalized()
	return direction

func set_velocity_from_direction(direction: Vector3, delta: float) -> void:
	var accelerated_speed: float = speed if not _character.is_on_floor() \
		else (speed * acceleration)
	var smooth_velocity: Vector3 = velocity.move_toward(
		direction * speed, accelerated_speed * delta
	)
	velocity.x = smooth_velocity.x
	velocity.z = smooth_velocity.z
