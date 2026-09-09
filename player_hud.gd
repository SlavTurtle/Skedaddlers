extends Control

@onready var joystick: VirtualJoystick = $VirtualJoystick


func _ready() -> void:
	joystick.visible = Lobby.mobile_web


func _input(event: InputEvent) -> void:
	if event is InputEventScreenTouch or event is InputEventScreenDrag:
		if event.device != InputEvent.DEVICE_ID_EMULATION:
			joystick.visible = true
	elif event is InputEventKey or event is InputEventJoypadButton or event is InputEventJoypadMotion:
		joystick.visible = false
