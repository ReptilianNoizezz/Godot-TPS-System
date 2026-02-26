extends Node
class_name InputComponent

signal jump_requested
signal reload_requested
signal freemouse_requested

func _unhandled_key_input(event: InputEvent) -> void:
	if event.is_action_pressed(&"jump"):
		jump_requested.emit()
	elif event.is_action_pressed(&"reload"):
		reload_requested.emit()
	elif event.is_action_pressed(&"free_mouse"):
		freemouse_requested.emit()

func is_firing() -> bool:
	return Input.is_action_pressed(&"fire")

func get_direction() -> Vector2:
	return Input.get_vector(
		&"move_left",
		&"move_right",
		&"move_forward",
		&"move_back"
	)
