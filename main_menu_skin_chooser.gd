extends AnimatedSprite2D

var min_frame: int = 0
var max_frame: int


func _ready() -> void:
	max_frame = 22#sprite_frames.get_frame_count("default")


func _on_left_pressed() -> void:
	frame = (frame - 1) if frame > 0 else max_frame - 1


func _on_right_pressed() -> void:
	frame = (frame + 1) % max_frame
