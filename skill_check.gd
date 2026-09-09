extends Control

const SWEEP = 1.1
const ZONE_MAX = 0.32
const ZONE_MIN = 0.07
const ZONE_STEP = 0.05
const SPEED_STEP = 0.2

@onready var player: CharacterBody2D = owner
@onready var track: ColorRect = $Track
@onready var zone: ColorRect = $Track/Zone
@onready var cursor: ColorRect = $Track/Cursor

var time := 0.0
var pos := 0.0
var zone_start := 0.0
var zone_size := ZONE_MAX
var streak := 0


func _ready() -> void:
	place_zone()


func _process(delta: float) -> void:
	time += SWEEP * (1.0 + streak * SPEED_STEP) * delta
	pos = pingpong(time, 1.0)
	cursor.position.x = pos * (track.size.x - cursor.size.x)


func _unhandled_key_input(event: InputEvent) -> void:
	if event.pressed and not event.echo and event.keycode == KEY_SPACE:
		attempt()


func attempt() -> void:
	if pos >= zone_start and pos <= zone_start + zone_size:
		streak += 1
		player.speed_boost()
	else:
		streak = 0
		player.speed_penalty()
	place_zone()


func place_zone() -> void:
	zone_size = maxf(ZONE_MAX - streak * ZONE_STEP, ZONE_MIN)
	zone_start = randf() * (1.0 - zone_size)
	zone.position.x = zone_start * track.size.x
	zone.size.x = zone_size * track.size.x
