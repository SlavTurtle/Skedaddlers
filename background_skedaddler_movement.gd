extends AnimatedSprite2D

@export var SPEED: float = 300
@export var random: bool = true
var s: float

@onready var letterbox := get_tree().get_first_node_in_group("letterbox")


func _ready() -> void:
	if !random:
		frame = 22
	s = SPEED


func _process(delta: float) -> void:
	global_position.x += s * delta
	var region: Rect2 = letterbox.region if letterbox else get_viewport_rect()
	if global_position.x >= region.end.x + 240.0:
		global_position.x = region.position.x - 200.0

		if random:
			global_position.y = randf_range(region.position.y + 100.0, region.position.y + 650.0)
			frame = randi_range(0, 21)
			s = SPEED * randf_range(0.5, 2.0)
	
	if !random:
		global_position.y = get_viewport_rect().size.y/2
		
