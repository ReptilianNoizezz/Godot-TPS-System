extends Node3D
class_name PlayerCamera

#@export var mouse_sensitivity: float = 3.0

static var is_mouse_captured: bool:
	set = _set_mouse_captured
var _look_vector := Vector2()

@onready var cam_node: Camera3D = $CameraSpringArm/Camera3D
@onready var raycast: RayCast3D = $CameraSpringArm/Camera3D/CameraRaycast

func _ready() -> void:
	_set_mouse_captured(true)

func _physics_process(_delta: float) -> void:
	rotation_degrees.x = _look_vector.y
	rotation_degrees.y = _look_vector.x

func _unhandled_input(event: InputEvent) -> void:
	if not is_mouse_captured: return
	if event is InputEventMouseMotion:
		_look_vector.x -= event.relative.x# * mouse_sensitivity
		_look_vector.x = wrapf(_look_vector.x, 0.0, 360.0)
		_look_vector.y -= event.relative.y# * mouse_sensitivity
		_look_vector.y = clampf(_look_vector.y, -45, 45)

func _set_mouse_captured(value: bool) -> void:
	is_mouse_captured = value
	Input.mouse_mode = (Input.MOUSE_MODE_CAPTURED
			if is_mouse_captured
			else Input.MOUSE_MODE_VISIBLE)
	get_tree().paused = not is_mouse_captured

func _toggle_mouse_capture() -> void:
	_set_mouse_captured(not is_mouse_captured)
