@tool
extends AnimatedSprite2D

@export var anim_amplitude_multiplier: float = 0.15
@export var anim_frequency_multiplier: float = 0.00004
@export var speed_particle_threshold: float = 5.0

@onready var player_instance: CharacterBody2D = $".."
@onready var walk_particles: CPUParticles2D = $WalkParticles

var BASE_SCALE: Vector2


func _ready() -> void:
	BASE_SCALE = scale * player_instance.visual_scale
	scale = BASE_SCALE


func _process(_delta: float) -> void:
	if Engine.is_editor_hint():
		frame = player_instance.SKIN
	else:
		movement_anim(player_instance.velocity)


func movement_anim(velocity: Vector2) -> void:
	if velocity.x > 0:
		scale.x = BASE_SCALE.x
	elif velocity.x < 0:
		scale.x = -BASE_SCALE.x

	var squash := 1.0 - sin(Time.get_ticks_msec() * abs(velocity.length()) * anim_frequency_multiplier) * anim_amplitude_multiplier
	scale.y = lerp(scale.y, squash * BASE_SCALE.y, 0.1)
	walk_particles.emitting = velocity.length() > speed_particle_threshold
