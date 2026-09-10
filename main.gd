extends Node

@onready var center: CenterContainer = %Center
@onready var host_button: Button = %HostButton
@onready var join_button: Button = %JoinButton
@onready var code_entry: LineEdit = %CodeEntry
@onready var status: Label = %Status
@onready var name_entry: LineEdit = %Name
@onready var skin_sprite: AnimatedSprite2D = %AnimSprite
@onready var session_code: Label = %SessionCode
@onready var lobby: CenterContainer = %Lobby
@onready var lobby_status: Label = %LobbyStatus
@onready var start_button: Button = %StartButton


func _ready() -> void:
	status.text = Lobby.notice
	Lobby.notice = ""
	Lobby.changed.connect(refresh_lobby)
	Lobby.client.session_created.connect(enter_lobby)
	Lobby.client.session_joined.connect(enter_lobby)
	Lobby.client.error_raised.connect(on_error_raised)


func on_host_button_pressed() -> void:
	set_busy(true)
	status.text = "Creating session..."
	Lobby.host(local_player())


func on_join_button_pressed() -> void:
	var code := code_entry.text.strip_edges().to_lower()
	if not Lobby.is_code_valid(code):
		status.text = "That code is not valid."
		return
	set_busy(true)
	status.text = "Joining session..."
	Lobby.join(code, local_player())


func on_code_entry_text_submitted(_text: String) -> void:
	on_join_button_pressed()


func on_error_raised(_code: TubeClient.SessionError, message: String) -> void:
	set_busy(false)
	status.text = message


func set_busy(busy: bool) -> void:
	host_button.disabled = busy
	join_button.disabled = busy
	code_entry.editable = not busy


func local_player() -> Dictionary:
	var nick := name_entry.text.strip_edges()
	return {"nick": nick if nick else "Skedaddler", "skin": skin_sprite.frame}


func enter_lobby() -> void:
	session_code.text = "Code  " + Lobby.client.session_id
	session_code.show()
	center.hide()
	lobby.show()
	start_button.visible = Lobby.client.is_server
	refresh_lobby()


func refresh_lobby() -> void:
	if Lobby.client.is_server:
		lobby_status.text = "Players joined: %d" % Lobby.players.size()
	else:
		lobby_status.text = "Connected.\nWaiting for the host..."


func on_start_button_pressed() -> void:
	Lobby.start()
