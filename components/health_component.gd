extends Node3D
class_name HealthComponent

signal health_changed(health: int)
signal health_depleted

const MAX_HEALTH: int = 50

var current_health: int:
	set = set_health

func _ready() -> void:
	set_health(MAX_HEALTH)

func set_health(value: int) -> void:
	current_health = clampi(value, 0, MAX_HEALTH)
	health_changed.emit(current_health)
	if current_health <= 0:
		health_depleted.emit()
		return
	var remapped := remap(
		current_health,
		0.0, MAX_HEALTH,
		0.0, 1.0
	)
	var full_color := Color.GREEN
	var empty_color := Color.RED
	%HealthSprite.modulate = empty_color.lerp(full_color, remapped)

func _on_hit_by_bullet(damage: int) -> void:
	current_health -= damage
