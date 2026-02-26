extends Control

@onready var health_ui: ProgressBar = $HealthBar
@onready var gun_ui: Node = $GunUI
@onready var gun_ammo_bar: ProgressBar = %AmmoBar

func _ready() -> void:
	remove_child(health_ui)
	remove_child(gun_ui)

func set_health(health: int) -> void:
	health_ui.value = health

func set_ammo(ammo: int) -> void:
	gun_ammo_bar.value = ammo

func _init_health_ui() -> void:
	add_child(health_ui)

func _init_gun_ui() -> void:
	add_child(gun_ui)
