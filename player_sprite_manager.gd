@tool
extends AnimatedSprite2D

@export var anim_amplitude_multiplier: float = 0.15
@export var anim_frequency_multiplier: float = 0.00004
@export var speed_particle_threshold: float = 5.0
@export var boost_color := Color(1, 0.85, 0.2)
@export var slow_color := Color(0.7, 0.3, 1)

@onready var player_instance: CharacterBody2D = $".."
@onready var walk_particles: CPUParticles2D = $WalkParticles

var BASE_SCALE: Vector2
var BASE_OFFSET: Vector2
var facing := 1.0


func _ready() -> void:
	BASE_SCALE = scale * player_instance.visual_scale
	BASE_OFFSET = offset
	scale = BASE_SCALE


func _process(_delta: float) -> void:
	if Engine.is_editor_hint():
		frame = player_instance.SKIN
	else:
		movement_anim(player_instance.velocity)


func movement_anim(velocity: Vector2) -> void:
	if velocity.x > 0:
		facing = 1.0
	elif velocity.x < 0:
		facing = -1.0

	var stretch: Vector2 = player_instance.stretch()
	var walk := 1.0
	if player_instance.air_time <= 0.0:
		walk -= sin(Time.get_ticks_msec() * abs(velocity.length()) * anim_frequency_multiplier) * anim_amplitude_multiplier
	scale.x = facing * lerpf(absf(scale.x), BASE_SCALE.x * stretch.x, 0.3)
	scale.y = lerpf(scale.y, walk * BASE_SCALE.y * stretch.y, 0.3)
	offset.y = BASE_OFFSET.y - player_instance.hop()

	walk_particles.emitting = velocity.length() > speed_particle_threshold
	if player_instance.boosted():
		walk_particles.color = boost_color
	elif player_instance.slow_time > 0.0:
		walk_particles.color = slow_color
	else:
		walk_particles.color = Color.WHITE
