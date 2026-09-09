extends Node2D

const PLAYER_SCENE := preload("res://player_instance.tscn")
const BLOOD_SCENE := preload("res://blood_particles.tscn")
const HOST_SCALE := 1.5
const HOST_SPEED := 1.1

@onready var ground: TileMapLayer = $Ground
@onready var decorations: TileMapLayer = $Decorations


func _ready() -> void:
	var rng := RandomNumberGenerator.new()
	rng.seed = Lobby.spawn_seed
	var cells := open_cells()
	var edge := int(cells.size() * 0.75)
	for id in Lobby.players:
		var player := PLAYER_SCENE.instantiate()
		player.name = str(id)
		player.SKIN = Lobby.players[id]["skin"]
		player.nickname = Lobby.players[id]["nick"]
		if id == 1:
			player.visual_scale = HOST_SCALE
			player.speed_multiplier = HOST_SPEED
			player.position = ground.map_to_local(cells[0])
		else:
			player.position = ground.map_to_local(cells[rng.randi_range(edge, cells.size() - 1)])
		add_child(player)


func open_cells() -> Array:
	var mid := ground.get_used_rect().get_center()
	var cells := []
	for cell in ground.get_used_cells():
		if not is_blocked(cell):
			cells.append(cell)
	cells.sort_custom(func(a, b): return [a.distance_squared_to(mid), a.x, a.y] < [b.distance_squared_to(mid), b.x, b.y])
	return cells


func is_blocked(cell: Vector2i) -> bool:
	for layer in [ground, decorations]:
		var data: TileData = layer.get_cell_tile_data(cell)
		if data and data.get_collision_polygons_count(0) > 0:
			return true
	return false


func runners_left() -> int:
	var count := 0
	for child in get_children():
		if child is CharacterBody2D and child.name != "1" and not child.is_queued_for_deletion():
			count += 1
	return count


func spectate() -> void:
	var host := get_node_or_null("1")
	if not host:
		return
	var camera: Camera2D = host.get_node("Camera")
	camera.enabled = true
	camera.make_current()


@rpc("authority", "call_local", "reliable")
func kill(id: int) -> void:
	var player := get_node_or_null(str(id))
	if not player:
		return
	var blood := BLOOD_SCENE.instantiate()
	blood.position = player.position
	add_child(blood)
	blood.emitting = true
	player.queue_free()
	if id == multiplayer.get_unique_id():
		spectate()
	if multiplayer.is_server() and runners_left() == 0:
		Lobby.end_game()
