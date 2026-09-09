extends AnimatedSprite2D

@export var SPEED: float = 300
@export var random: bool = true
var s: float


func _ready() -> void:
	if !random:
		frame = 22
	s = SPEED


func _process(delta: float) -> void:
	global_position.x += s * delta
	if global_position.x >= 1200.0:
		global_position.x = -200
		
		if random:
			global_position.y = randf_range(100.0, 650.0)
			frame = randi_range(0, 21)
			s = SPEED * randf_range(0.5, 2.0)
