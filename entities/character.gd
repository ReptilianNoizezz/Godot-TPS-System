extends CharacterBody3D
class_name Character

signal hit_by_bullet(damage: int)

@export var input_component: InputComponent
@export var velocity_component: VelocityComponent
@export var health_component: HealthComponent
@export var gun_component: GunComponent
@export var camera: PlayerCamera

func _ready() -> void:
	_connect_component_signals()
	if is_instance_valid(camera):
		camera.global_position = global_position
		camera.global_rotation = global_rotation
		if is_instance_valid(gun_component):
			camera.raycast.set_enabled(true)

func _physics_process(delta: float) -> void:
	_handle_movement(delta)
	_handle_camera()
	_aim_raycast()
	_handle_firing()

func _connect_component_signals() -> void:
	if is_instance_valid(input_component):
		if is_instance_valid(camera):
			input_component.freemouse_requested.connect(camera._toggle_mouse_capture)
		if is_instance_valid(velocity_component):
			input_component.jump_requested.connect(velocity_component.jump)
		if is_instance_valid(gun_component):
			input_component.reload_requested.connect(gun_component.reload_weapon)
	if is_instance_valid(health_component):
		hit_by_bullet.connect(health_component._on_hit_by_bullet)
		health_component.health_depleted.connect(queue_free)

func _handle_movement(delta: float) -> void:
	if not is_instance_valid(velocity_component): return
	if is_instance_valid(input_component):
		var input_direction := input_component.get_direction()
		var direction := velocity_component.get_direction_from_input(input_direction)
		velocity_component.set_velocity_from_direction(direction, delta)
	velocity_component.move(delta)

func _handle_camera() -> void:
	if not is_instance_valid(camera): return
	camera.global_position = global_position
	global_rotation.y = camera.global_rotation.y

func _aim_raycast() -> void:
	if not is_instance_valid(camera): return
	if not is_instance_valid(gun_component): return
	var collision_point: Vector3 = camera.raycast.get_collision_point()
	var distance: float = camera.cam_node.global_position.distance_squared_to(collision_point)
	var min_distance: float = 6.5
	#print("distance: %s / %s" % [distance, min_distance])
	if camera.raycast.is_colliding() and distance >= min_distance:
		gun_component.look_at(collision_point)
	else:
		gun_component.rotation.y = 0.0
		gun_component.rotation.x = camera.rotation.x

func _handle_firing() -> void:
	if not is_instance_valid(input_component): return
	if not is_instance_valid(gun_component): return
	if not input_component.is_firing(): return
	gun_component.fire_weapon()
