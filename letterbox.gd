extends CanvasLayer

const RATIO = 4.0 / 3.0

var region := Rect2()

@onready var left: ColorRect = $Left
@onready var right: ColorRect = $Right
@onready var top: ColorRect = $Top
@onready var bottom: ColorRect = $Bottom

@export var color: Color = "#a047ff"


func _ready() -> void:
	left.color = color
	right.color = color
	top.color = color
	bottom.color = color
	get_viewport().size_changed.connect(fit)
	fit()


func fit() -> void:
	var view := get_viewport().get_visible_rect().size
	var wide := maxf((view.x - view.y * RATIO) * 0.5, 0.0)
	var tall := maxf((view.y - view.x / RATIO) * 0.5, 0.0)
	region = Rect2(wide, tall, view.x - wide * 2.0, view.y - tall * 2.0)
	left.position = Vector2.ZERO
	left.size = Vector2(wide, view.y)
	right.position = Vector2(view.x - wide, 0.0)
	right.size = Vector2(wide, view.y)
	top.position = Vector2.ZERO
	top.size = Vector2(view.x, tall)
	bottom.position = Vector2(0.0, view.y - tall)
	bottom.size = Vector2(view.x, tall)
