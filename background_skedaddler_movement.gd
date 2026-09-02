extends AnimatedSprite2D

var SPEED:float = 300
var s:float
# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	s = SPEED
	pass # Replace with function body.


# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	global_position.x += s*delta
	
	if global_position.x >= 1200.0:
		global_position.x = -200
		global_position.y = randf_range(100.0, 650.0)
		frame = randi_range(0, 21)
		s = SPEED * randf_range(0.5, 2.0)
	pass
