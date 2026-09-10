extends Node

signal changed

const MENU_SCENE := "res://main.tscn"
const GAME_SCENE := "res://game.tscn"
const TURN_API := "https://skedaddlers-turn.slavturtle.workers.dev"

@onready var client: TubeClient = $TubeClient

var players := {}
var local := {}
var spawn_seed := 0
var notice := ""
var mobile_web := OS.has_feature("web_android") or OS.has_feature("web_ios")


func _input(event: InputEvent) -> void:
	if not OS.has_feature("web_android") or get_viewport().gui_get_focus_owner() is LineEdit:
		return
	if event is InputEventScreenTouch and not event.pressed and DisplayServer.window_get_mode() != DisplayServer.WINDOW_MODE_FULLSCREEN:
		set_process_input(false)
		DisplayServer.window_set_mode(DisplayServer.WINDOW_MODE_FULLSCREEN)


func is_code_valid(code: String) -> bool:
	return client.context.is_session_id_valid(code)


func refresh_turn_servers() -> void:
	var request := HTTPRequest.new()
	request.timeout = 3.0
	add_child(request)
	if request.request(TURN_API) != OK:
		request.queue_free()
		return
	var response: Array = await request.request_completed
	request.queue_free()
	if response[1] != 200:
		return
	var data = JSON.parse_string(response[3].get_string_from_utf8())
	if not data is Dictionary or not data.has("iceServers"):
		return
	var servers: Array[Dictionary] = []
	for entry in data.iceServers:
		if entry is Dictionary and entry.has("credential"):
			servers.append(entry)
	client.context.turn_servers = servers


func host(info: Dictionary) -> void:
	local = info
	await refresh_turn_servers()
	client.create_session()


func join(code: String, info: Dictionary) -> void:
	local = info
	await refresh_turn_servers()
	client.join_session(code)


func start() -> void:
	enter_game.rpc(players, randi())


func end_game() -> void:
	game_over.rpc()


func on_session_created() -> void:
	players[1] = local
	changed.emit()


func on_peer_connected(peer_id: int) -> void:
	if client.is_server:
		request_info.rpc_id(peer_id)


func on_peer_disconnected(peer_id: int) -> void:
	players.erase(peer_id)
	changed.emit()


func on_session_left() -> void:
	players.clear()
	if get_tree().current_scene.scene_file_path != MENU_SCENE:
		get_tree().change_scene_to_file(MENU_SCENE)


@rpc("authority", "reliable")
func request_info() -> void:
	register.rpc_id(1, local)


@rpc("any_peer", "reliable")
func register(info: Dictionary) -> void:
	players[multiplayer.get_remote_sender_id()] = info
	changed.emit()


@rpc("authority", "call_local", "reliable")
func game_over() -> void:
	notice = "Everyone was caught."
	if client.is_server:
		await get_tree().create_timer(0.5).timeout
	client.leave_session()


@rpc("authority", "call_local", "reliable")
func enter_game(list: Dictionary, seed_value: int) -> void:
	players = list
	spawn_seed = seed_value
	get_tree().change_scene_to_file(GAME_SCENE)
