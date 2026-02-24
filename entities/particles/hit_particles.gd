extends GPUParticles3D

func _ready() -> void:
	finished.connect(func(): queue_free(), CONNECT_ONE_SHOT)
	emitting = true
