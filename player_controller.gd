# Player code. Only the owning peer simulates it, and motion is replicated to the rest.

extends CharacterBody2D

@export_range(0, 21) var SKIN: int
@export var nickname: String = ""

const SPEED = 300.0
@onready var nick_shower: RichTextLabel = $NickShower

@export var camera_lookahead: float = 100

@onready var hud: CanvasLayer = $CanvasLayer


func _enter_tree() -> void:
	var owner_id := name.to_int()
	if owner_id != 0:
		set_multiplayer_authority(owner_id)
	$MultiplayerSynchronizer.replication_config = _replication_config()


func _ready() -> void:
	nick_shower.text = nickname
	$Sprite.frame = SKIN
	var is_local := is_multiplayer_authority()
	$Camera.enabled = is_local
	hud.visible = is_local
	hud.process_mode = Node.PROCESS_MODE_INHERIT if is_local else Node.PROCESS_MODE_DISABLED
	set_physics_process(is_local)


func _physics_process(_delta: float) -> void:
	
	var direction := Vector2(
		Input.get_axis("move_left", "move_right"),
		Input.get_axis("move_up", "move_down"),
	)
	if direction.is_zero_approx():
		velocity = velocity.move_toward(Vector2.ZERO, SPEED)
	else:
		velocity = direction.limit_length(1.0) * SPEED
		
	$Camera.offset -= ($Camera.offset - direction * camera_lookahead) * 0.05
	
	move_and_slide()


func _replication_config() -> SceneReplicationConfig:
	var config := SceneReplicationConfig.new()
	for property in [^":position", ^":velocity"]:
		config.add_property(property)
		config.property_set_replication_mode(property, SceneReplicationConfig.REPLICATION_MODE_ALWAYS)
	return config
