extends AnimatedSprite2D

var min_frame:int = 0
var max_frame:int
# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	max_frame = sprite_frames.get_frame_count("default")
	print(max_frame)
	pass # Replace with function body.


# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	pass


func _on_left_pressed() -> void:
	frame = (frame-1) if frame>0 else max_frame
	pass # Replace with function body.


func _on_right_pressed() -> void:
	frame = (frame+1) % max_frame
	pass # Replace with function body.
