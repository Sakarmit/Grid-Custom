extends Node

signal player_connected(peer_id, player_info)
signal player_disconnected(peer_id)
#TODO: Remove if unused in the end currently unused
#TODO: Also remove its emits
#signal server_disconnected

const PORT = 7000
const DEFAULT_SERVER_IP = "127.0.0.1"
const MAX_CONNECTIONS = 20

var players: Dictionary = {}

var local_player_info = {
	"name": "Host",
	"color": GameData.generate_distinct_color(0)
}

var LobbyScene = "res://Scenes/System/GameLobby/LobbyMenu.tscn"
var MainMenu = "res://Scenes/System/MainMenu.tscn"

func _ready():
	multiplayer.peer_connected.connect(_on_player_connected)
	multiplayer.peer_disconnected.connect(_on_player_disconnected)
	multiplayer.connected_to_server.connect(_on_connected_ok)
	multiplayer.connection_failed.connect(_on_connected_fail)
	multiplayer.server_disconnected.connect(_on_server_disconnected)

func create_game():
	var peer = ENetMultiplayerPeer.new()
	var error = peer.create_server(PORT, MAX_CONNECTIONS)
	if error:
		return error
	multiplayer.multiplayer_peer = peer

	players[1] = local_player_info
	player_connected.emit(1, local_player_info)
	
	get_tree().change_scene_to_file(LobbyScene)

func join_game(address = ""):
	if address.is_empty():
		address = DEFAULT_SERVER_IP
	var peer = ENetMultiplayerPeer.new()
	var error = peer.create_client(address, PORT)
	if error:
		return error
	multiplayer.multiplayer_peer = peer

# When someone connects, this player sends them their info.
# IF self new player still send data to all others
func _on_player_connected(id):
	_register_player.rpc_id(id, local_player_info)
	if multiplayer.is_server():
		pass

@rpc("any_peer", "reliable")
func _register_player(new_player_info):
	var new_player_id = multiplayer.get_remote_sender_id()
	players[new_player_id] = new_player_info
	if (multiplayer.is_server()):
		players[new_player_id]["ready_state"] = false
	player_connected.emit(new_player_id, new_player_info)

func _on_player_disconnected(id):
	players[id]['disconnected'] = true
	player_disconnected.emit(id)

func _on_connected_ok():
	var peer_id = multiplayer.get_unique_id()
	if (local_player_info["name"] == "Host"):
		local_player_info["name"] = "Guest_" + str(multiplayer.get_unique_id())
	players[peer_id] = local_player_info
	player_connected.emit(peer_id, local_player_info)
	
	get_tree().change_scene_to_file(LobbyScene)

func _on_connected_fail():
	print("TODO:FAILED TO CONNECT TO HOST MESSAGE")
	players.clear()

func _on_server_disconnected():
	print("TODO:CONNECTION TO SERVER BROKEN MESSAGE")
	players.clear()
	get_tree().change_scene_to_file(MainMenu)
	#server_disconnected.emit()
