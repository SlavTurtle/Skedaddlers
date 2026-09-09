extends CharacterBody2D

@export_range(0, 21) var SKIN: int
@export var nickname: String = ""
@export var camera_lookahead: float = 50
@export var visual_scale: float = 1.0
@export var speed_multiplier: float = 1.0

const SPEED = 150.0
const HEAD_START = 5
const BOOST = 1.3
const BOOST_TIME = 1.0
const STAR_TIME = 0.25
const SLOW = 0.75
const SLOW_TIME = 1.0
const BOOST_COLOR = Color(1, 0.85, 0.2)
const MISS_COLOR = Color(0.7, 0.3, 1)

var boost_time := 0.0
var slow_time := 0.0

@onready var hud: CanvasLayer = $CanvasLayer
@onready var nick_shower: RichTextLabel = $NickShower
@onready var blindfold: ColorRect = $CanvasLayer/Control/Blindfold
@onready var boost_star: Sprite2D = $BoostStar


func _enter_tree() -> void:
	set_multiplayer_authority(name.to_int())


func _ready() -> void:
	nick_shower.text = nickname
	$Sprite.frame = SKIN
	var is_local := is_multiplayer_authority()
	var is_host := name == "1"
	$Camera.enabled = is_local
	$KillZone.monitoring = is_local and is_host
	hud.visible = is_local
	hud.process_mode = Node.PROCESS_MODE_INHERIT if is_local else Node.PROCESS_MODE_DISABLED
	set_physics_process(is_local)
	if is_local and is_host and Lobby.players.size()>1:
		head_start()


func _process(_delta: float) -> void:
	var boosted := boost_time > BOOST_TIME - STAR_TIME
	var missed := slow_time > SLOW_TIME - STAR_TIME
	boost_star.visible = boosted or missed
	boost_star.modulate = BOOST_COLOR if boosted else MISS_COLOR


func speed_boost() -> void:
	slow_time = 0.0
	boost_time = BOOST_TIME


func speed_penalty() -> void:
	boost_time = 0.0
	slow_time = SLOW_TIME


func _physics_process(delta: float) -> void:
	boost_time = maxf(boost_time - delta, 0.0)
	slow_time = maxf(slow_time - delta, 0.0)
	var direction := Vector2(
		Input.get_axis("move_left", "move_right"),
		Input.get_axis("move_up", "move_down"),
	)
	var speed := SPEED * speed_multiplier
	if boost_time > 0.0:
		speed *= BOOST
	if slow_time > 0.0:
		speed *= SLOW
	if direction.is_zero_approx():
		velocity = velocity.move_toward(Vector2.ZERO, speed)
	else:
		velocity = direction.limit_length(1.0) * speed

	$Camera.offset -= ($Camera.offset - direction * camera_lookahead) * 0.05
	move_and_slide()


func head_start() -> void:
	blindfold.show()
	$KillZone.monitoring = false
	set_physics_process(false)
	for remaining in range(HEAD_START, 0, -1):
		blindfold.get_node("Countdown").text = str(remaining)
		await get_tree().create_timer(1.0).timeout
	blindfold.hide()
	$KillZone.monitoring = true
	set_physics_process(true)


func on_kill_zone_body_entered(body: Node2D) -> void:
	if body == self or not body is CharacterBody2D:
		return
	get_parent().kill.rpc(body.name.to_int())
