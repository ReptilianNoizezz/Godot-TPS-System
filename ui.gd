extends Control

func _set_health(health: int) -> void:
	%HealthBar.value = health

func _set_ammo(ammo: int) -> void:
	%AmmoBar.value = ammo
