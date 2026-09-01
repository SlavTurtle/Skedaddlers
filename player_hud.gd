# Local player HUD. The joystick appears on touch and hides on keyboard or gamepad input.

extends Control

@onready var joystick: VirtualJoystick = $VirtualJoystick


func _ready() -> void:
	joystick.visible = OS.has_feature("mobile")


func _input(event: InputEvent) -> void:
	if event is InputEventScreenTouch or event is InputEventScreenDrag:
		joystick.visible = true
	elif event is InputEventKey and event.pressed and not event.echo:
		joystick.visible = false
	elif event is InputEventJoypadButton and event.pressed:
		joystick.visible = false
	elif event is InputEventJoypadMotion and absf(event.axis_value) > 0.5:
		joystick.visible = false
