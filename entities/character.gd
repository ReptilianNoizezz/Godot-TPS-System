extends CharacterBody3D
class_name PlayerCharacter

signal hit_by_bullet(damage: int)

const SPEED: float = 5.0
const JUMP_VELOCITY: float = 4.5

@export var health_component: HealthComponent
@export var gun_component: GunComponent

var look_vector := Vector2()
var is_mouse_captured: bool:
	set(new_value):
		is_mouse_captured = new_value
		Input.mouse_mode = (Input.MOUSE_MODE_CAPTURED
				if is_mouse_captured
				else Input.MOUSE_MODE_VISIBLE)

@onready var look: Node3D = $Look

func _ready() -> void:
	is_mouse_captured = true
	if is_instance_valid(health_component):
		hit_by_bullet.connect(health_component._on_hit_by_bullet)

func _process(_delta: float) -> void:
	look.rotation_degrees.x = look_vector.y
	rotation_degrees.y = look_vector.x
	if not %CameraRaycast.is_colliding(): return
	if Input.is_action_pressed(&"fire") and is_instance_valid(gun_component):
		if gun_component.can_fire():
			gun_component.fire_weapon()

func _physics_process(delta: float) -> void:
	_handle_movement(delta)
	_aim_raycast()

func _unhandled_input(event: InputEvent) -> void:
	if not is_mouse_captured: return
	if event is InputEventMouseMotion:
		look_vector.x -= event.relative.x
		look_vector.x = wrapf(look_vector.x, 0.0, 360.0)
		look_vector.y -= event.relative.y
		look_vector.y = clampf(look_vector.y, -45, 45)

func _unhandled_key_input(event: InputEvent) -> void:
	if event.is_action_pressed(&"free_mouse"):
		is_mouse_captured = not is_mouse_captured
	elif event.is_action_pressed(&"reload") and is_instance_valid(gun_component):
		gun_component.reload_weapon()

func _handle_movement(delta: float) -> void:
	if not is_on_floor():
		velocity += get_gravity() * delta
	
	if Input.is_action_just_pressed(&"jump") and is_on_floor():
		velocity.y = JUMP_VELOCITY
	
	var input_dir: Vector2 = Input.get_vector(
		&"move_left",
		&"move_right",
		&"move_forward",
		&"move_back"
	)
	var direction: Vector3 = (
			transform.basis * Vector3(input_dir.x, 0.0, input_dir.y)
		).normalized()
	var acceleration: float = SPEED if not is_on_floor() else (SPEED * 4)
	var smooth_velocity: Vector3 = velocity.move_toward(
		direction * SPEED, acceleration * delta
	)
	velocity.x = smooth_velocity.x
	velocity.z = smooth_velocity.z
	
	move_and_slide()

func _aim_raycast() -> void:
	var camera: Camera3D = %Camera3D
	var cam_raycast: RayCast3D = %CameraRaycast
	var gun_pivot: Node3D = %GunPivot
	var collision_point: Vector3 = cam_raycast.get_collision_point()
	var distance: float = camera.global_position.distance_squared_to(collision_point)
	var min_distance: float = 6.5
	#print("distance: %s / %s" % [distance, min_distance])
	if not cam_raycast.is_colliding() or distance <= min_distance:
		gun_pivot.rotation = look.rotation
	else:
		gun_pivot.look_at(collision_point)

#func _get_camera_raycast() -> Dictionary:
	#const COLLISION_MASK: int = (1 + 2)
	#var from: Vector3 = %Camera3D.global_position
	#var to: Vector3 = %Camera3D.to_global(Vector3.FORWARD * 1000.0)
	#var params := PhysicsRayQueryParameters3D.create(from, to, COLLISION_MASK)
	#return get_world_3d().direct_space_state.intersect_ray(params)
#
#func _get_model_raycast() -> Dictionary:
	#const COLLISION_MASK: int = (1 + 2)
	#var from: Vector3 = %Model.global_position + Vector3.UP
	#var to: Vector3 = %Model.to_global(Vector3.MODEL_FRONT * 1000.0)
	#var params := PhysicsRayQueryParameters3D.create(from, to, COLLISION_MASK)
	#return get_world_3d().direct_space_state.intersect_ray(params)
