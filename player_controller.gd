extends CharacterBody2D

@export_range(0, 21) var SKIN: int
@export var nickname: String = ""
@export var camera_lookahead: float = 50
@export var visual_scale: float = 1.0
@export var speed_multiplier: float = 1.0

const SPEED = 150.0
const HEAD_START = 5
const BOOST = 1.5
const SLOW = 0.75
const SLOW_TIME = 1.0
const JUMP_TIME_MIN = 0.5
const JUMP_TIME_MAX = 1.0
var jump_time:float = 0.5
const JUMP_HEIGHT = 25.0
const SQUASH_MAX = 0.5
const SQUASH_MIN = 0.15
const SQUASH_STEP = 0.05

var air_time := 0.0
var squash_time := 0.0
var slow_time := 0.0
var streak := 0

@onready var hud: CanvasLayer = $CanvasLayer
@onready var nick_shower: RichTextLabel = $NickShower
@onready var blindfold: ColorRect = $CanvasLayer/Control/Blindfold
@onready var fail_label: Label = $FailLabel


func _enter_tree() -> void:
	set_multiplayer_authority(name.to_int())


func _ready() -> void:
	nick_shower.text = nickname
	$Sprite.frame = SKIN
	var is_local := is_multiplayer_authority() or (self.get_parent()==get_tree().root)
	var is_host := name == "1"
	$Camera.enabled = is_local
	$KillZone.monitoring = is_local and is_host
	hud.visible = is_local
	hud.process_mode = Node.PROCESS_MODE_INHERIT if is_local else Node.PROCESS_MODE_DISABLED
	set_physics_process(is_local)
	set_process_unhandled_key_input(is_local)
	if not is_local:
		fail_label.queue_free()
	if is_local and is_host and Lobby.players.size()>1:
		head_start()


func _unhandled_key_input(event: InputEvent) -> void:
	if event.pressed and not event.echo and event.keycode == KEY_SPACE:
		jump()


func jump() -> void:
	if slow_time > 0.0:
		return
	if air_time > 0.0:
		fail("too early")
		return
	streak = streak + 1 if squash_time > 0.0 else 0
	squash_time = 0.0
	randomize_jump_length()
	air_time = jump_time

func randomize_jump_length() -> void:
	jump_time = randf_range(JUMP_TIME_MIN, JUMP_TIME_MAX)

func fail(reason: String) -> void:
	air_time = 0.0
	squash_time = 0.0
	streak = 0
	slow_time = SLOW_TIME
	fail_label.text = reason
	fail_label.show()


func boosted() -> bool:
	return air_time > 0.0 or squash_time > 0.0


func stretch() -> Vector2:
	if air_time > 0.0:
		return Vector2(0.8, 1.3)
	if squash_time > 0.0 or slow_time > 0.0:
		return Vector2(1.3, 0.7)
	return Vector2.ONE


func hop() -> float:
	if air_time <= 0.0:
		return 0.0
	return sin(air_time / jump_time * PI) * JUMP_HEIGHT


func _physics_process(delta: float) -> void:
	if air_time > 0.0:
		air_time -= delta
		if air_time <= 0.0:
			squash_time = maxf(SQUASH_MAX - streak * SQUASH_STEP, SQUASH_MIN)
	elif squash_time > 0.0:
		squash_time -= delta
		if squash_time <= 0.0:
			fail("too late")
	elif slow_time > 0.0:
		slow_time -= delta
		if slow_time <= 0.0:
			fail_label.hide()

	var direction := Vector2(
		Input.get_axis("move_left", "move_right"),
		Input.get_axis("move_up", "move_down"),
	)
	var speed := SPEED * speed_multiplier
	if boosted():
		speed *= BOOST
	elif slow_time > 0.0:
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
