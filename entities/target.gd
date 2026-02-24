extends StaticBody3D
class_name Target

signal hit_by_bullet(damage: int)

@export var health_component: HealthComponent

func _ready() -> void:
	if is_instance_valid(health_component):
		hit_by_bullet.connect(health_component._on_hit_by_bullet)
		health_component.health_depleted.connect(queue_free)
