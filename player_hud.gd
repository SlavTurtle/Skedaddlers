extends Control

@onready var joystick: VirtualJoystick = $VirtualJoystick
@onready var jump_button: Button = $JumpButton


func _ready() -> void:
	show_touch(Lobby.mobile_web)


func _input(event: InputEvent) -> void:
	if event is InputEventScreenTouch or event is InputEventScreenDrag:
		#if event.device != InputEvent.DEVICE_ID_EMULATION:
		show_touch(true)
	elif event is InputEventKey or event is InputEventJoypadButton or event is InputEventJoypadMotion:
		show_touch(false)


func show_touch(on: bool) -> void:
	joystick.visible = on
	jump_button.visible = on
