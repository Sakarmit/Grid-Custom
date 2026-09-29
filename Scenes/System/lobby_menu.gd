extends Control

var GameScene = "res://Scenes/System/Game.tscn"
@onready var PlayerNameField: LineEdit = $TabContainer/Players/LabelName/PlayerNameField
@onready var PlayerColorField: ColorPickerButton = $TabContainer/Players/LabelColor/PlayerColorField
var current_name:String = ""
var current_color:Color = Color.BLACK
var selected_color:Color = Color.BLACK

@onready var PlayerList: ItemList = $TabContainer/Players/PlayerList
var lobby_players: Dictionary = {}
var unready_count:int = 0
const COLOR_ICON_X = preload("uid://c82md1y38uyys")
const COLOR_ICON_CHECK = preload("uid://x2nxclxb5y00")

func _ready() -> void:
	var local_player = LobbyManager.local_player_info
	PlayerNameField.text = local_player["name"]
	current_name = local_player["name"]
	
	PlayerColorField.color = local_player["color"]
	current_color = local_player["color"]
	selected_color = current_color
	
	LobbyManager.player_connected.connect(show_player)
	LobbyManager.player_disconnected.connect(delete_player)
	show_player(multiplayer.get_unique_id(), local_player)

func _on_player_name_field_text_submitted(new_text: String) -> void:
	var cleanText = new_text.strip_edges()
	if (not cleanText): #If whitespace only
		PlayerNameField.text = current_name
		return
	
	PlayerNameField.text = cleanText
	if (current_name != cleanText):
		current_name = cleanText
		update_player_name.rpc(cleanText)

func _on_player_name_field_focus_exited() -> void:
	_on_player_name_field_text_submitted(PlayerNameField.text)

func _on_player_color_field_color_changed(color: Color) -> void:
	selected_color = color

func _on_player_color_field_popup_closed() -> void:
	if (current_color == selected_color):
		return
	update_player_color.rpc(selected_color)

func _on_ready_button_toggled(toggled_on: bool) -> void:
	update_player_state.rpc(toggled_on)

func show_player(id, player):
	if (lobby_players.has(id)):
		pass
	
	var index = PlayerList.add_item(player["name"], COLOR_ICON_X)
	PlayerList.set_item_icon_modulate(index, player["color"])
	lobby_players[id] = {
		"index": index,
		"ready": false
	}
	unready_count += 1
	if (multiplayer.is_server() and id != 1):
		player_starting_info.rpc_id(id, {
			"color": GameData.generate_distinct_color(index)
		})

func delete_player(id):
	if (lobby_players.has(id)):
		PlayerList.remove_item(lobby_players[id]["index"])
		lobby_players.erase(id)

@rpc("any_peer", "call_local", "reliable")
func update_player_name(new_name:String):
	var player_id = multiplayer.get_remote_sender_id()
	LobbyManager.players[player_id]["name"] = new_name
	PlayerList.set_item_text(lobby_players[player_id]["index"], new_name)

@rpc("any_peer", "call_local", "reliable")
func update_player_color(new_color:Color):
	var player_id = multiplayer.get_remote_sender_id()
	LobbyManager.players[player_id]["color"] = new_color
	PlayerList.set_item_icon_modulate(lobby_players[player_id]["index"], new_color)
	
@rpc("any_peer", "call_local", "reliable")
func update_player_state(state: bool):
	var player_id = multiplayer.get_remote_sender_id()
	if (lobby_players[player_id]["ready"] != state):
		lobby_players[player_id]["ready"] = state
		
		PlayerList.set_item_icon(lobby_players[player_id]["index"],
		COLOR_ICON_CHECK if state else COLOR_ICON_X)
		
		if multiplayer.is_server():
			unready_count += (-1 if state else 1)
			if (unready_count == 0):
				everyone_ready.rpc()

@rpc("authority")
func player_starting_info(data: Dictionary):
	if data.has("color"):
		var color = data["color"]
		selected_color = color
		PlayerColorField.color = color
		update_player_color.rpc(color)

@rpc("authority", "call_local", "reliable")
func everyone_ready():
	get_tree().change_scene_to_file(GameScene)
