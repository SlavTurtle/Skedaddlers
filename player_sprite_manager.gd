@tool
extends AnimatedSprite2D
@onready var player_instance: CharacterBody2D = $".."

@export var anim_amplitude_multiplier: float = 0.15
@export var anim_frequency_multiplier: float = 0.00004
@onready var walk_particles: CPUParticles2D = $WalkParticles
@export var speed_particle_threshold: float = 5.0


func _process(delta: float) -> void:
	if Engine.is_editor_hint():
		frame = player_instance.SKIN
	
	
	if not Engine.is_editor_hint():
		movement_anim(player_instance.velocity)


## Animate player movement (squash and stretch) based on velocity
func movement_anim(velocity: Vector2) -> void:
	if velocity.x > 0:
		scale.x = 1.0
	elif velocity.x < 0:
		scale.x = -1.0

	scale.y = lerp(scale.y,1.0 - sin(Time.get_ticks_msec() * abs(velocity.length()) * anim_frequency_multiplier) * anim_amplitude_multiplier, 0.1)
	
	if velocity.length() > speed_particle_threshold:
		walk_particles.emitting = true
	else:
		walk_particles.emitting = false
	pass
