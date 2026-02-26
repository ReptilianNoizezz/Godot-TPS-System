extends Node3D
class_name GunComponent

signal ammo_changed(ammo: int)

enum States {
	IDLE, FIRING, RELOADING
}
enum ParticleTypes {
	WORLD, FLESH
}

const MAG_SIZE: int = 10
const _HIT_PARTICLES_WORLD: PackedScene = preload("uid://hjlrc8yxg88")
const _HIT_PARTICLES_FLESH: PackedScene = preload("uid://jfh5qxnih5h7")
const _SND_SHOOT: AudioStream = preload("uid://60cpqisxjikn")
const _SND_EMPTY: AudioStream = preload("uid://d1fxde82n3fxx")
const _SND_RELOAD_START: AudioStream = preload("uid://f2gjkqgud26u")
const _SND_RELOAD_END: AudioStream = preload("uid://bx7vrkj7pi0ay")

var state: States:
	set = set_state
var current_ammo: int:
	set = set_ammo

func _ready() -> void:
	set_state(States.IDLE)
	set_ammo(MAG_SIZE)

func set_state(new_state: States) -> void:
	#print("state from %s to %s" % [ States.find_key(state), States.find_key(new_state) ])
	state = new_state

func is_in_state(query_state: States) -> bool:
	return state == query_state

func can_fire() -> bool:
	return is_in_state(States.IDLE)

func set_ammo(value: int) -> void:
	current_ammo = clampi(value, 0, MAG_SIZE)
	ammo_changed.emit(current_ammo)

func has_ammo() -> bool:
	return current_ammo > 0

func fire_weapon() -> void:
	if not can_fire(): return
	
	set_state(States.FIRING)
	var raycast: RayCast3D = %GunRaycast
	raycast.force_raycast_update()
	if not raycast.is_colliding(): return
	
	var point: Vector3 = raycast.get_collision_point()
	var collider: Node3D = raycast.get_collider()
	var interval := create_tween().tween_interval(0.15)
	interval.finished.connect(func _on_finished_firing() -> void:
		if is_in_state(States.RELOADING): return
		set_state(States.IDLE),
		CONNECT_ONE_SHOT
	)
	
	if not has_ammo():
		_play_sound(_SND_EMPTY)
		return
	if point == Vector3.ZERO:
		printerr("Gun raycast returned no position.")
		return
	if not is_instance_valid(collider):
		printerr("Gun raycast returned no collider.")
		return
	
	_handle_bullet_impact(point, collider)
	current_ammo -= 1
	_play_sound(_SND_SHOOT)

func _handle_bullet_impact(point: Vector3, collider: Node3D) -> void:
	if collider is Character:
		var damage: int = randi_range(1, 5)
		collider.hit_by_bullet.emit(damage)
		print("damage: ", damage)
		_spawn_particles(point, ParticleTypes.FLESH)
	else:
		_spawn_particles(point, ParticleTypes.WORLD)

func reload_weapon() -> void:
	if is_in_state(States.RELOADING): return
	if current_ammo == MAG_SIZE: return
	set_state(States.RELOADING)
	await _reload_weapon_begin()
	await _reload_weapon_finish()
	set_state(States.IDLE)

func _reload_weapon_begin() -> void:
	_play_sound(_SND_RELOAD_START)
	print("Reloading...")
	var timer := get_tree().create_timer(1.0)
	await timer.timeout

func _reload_weapon_finish() -> void:
	set_ammo(MAG_SIZE)
	_play_sound(_SND_RELOAD_END)
	var sound_length := _SND_RELOAD_END.get_length()
	print("Reloaded!")
	var timer := get_tree().create_timer(sound_length)
	await timer.timeout

func _play_sound(sound: AudioStream) -> void:
	var playback: AudioStreamPlaybackPolyphonic = %GunSound.get_stream_playback()
	playback.play_stream(sound)

func _spawn_particles(point: Vector3, type: ParticleTypes) -> void:
	var particles: Node3D
	match type:
		ParticleTypes.WORLD:
			particles = _HIT_PARTICLES_WORLD.instantiate()
		ParticleTypes.FLESH:
			particles = _HIT_PARTICLES_FLESH.instantiate()
	get_tree().current_scene.add_child(particles)
	particles.global_position = point
