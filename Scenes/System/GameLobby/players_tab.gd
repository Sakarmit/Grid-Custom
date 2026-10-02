extends Control

const GameScene = "res://Scenes/System/Game.tscn"

@onready var PlayerNameField: LineEdit = $PlayerNameField
@onready var PlayerColorField: ColorPickerButton = $PlayerColorField
@onready var can_modify_name_check_box: CheckBox = $CanModifyNameCheckBox
@onready var can_modify_color_check_box: CheckBox = $CanModifyColorCheckBox

var current_name:String = ""

@onready var PlayerList: ItemList = $PlayerList
var lobby_players: Dictionary = {}
var unready_count:int = 0
const COLOR_ICON_X = preload("uid://c82md1y38uyys")
const COLOR_ICON_CHECK = preload("uid://x2nxclxb5y00")

var player_can_change_color = true
var player_can_change_name = true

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
	if multiplayer.is_server():
		# Admin can do what they want
		PlayerColorField.disabled = false
		PlayerNameField.editable = true
		can_modify_name_check_box.visible = true
		can_modify_color_check_box.visible = true

#region Player List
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
		give_player_info.rpc_id(id, {
			"index": index,
			"color": GameData.generate_distinct_color(index),
			"player_can_change_color": player_can_change_color,
			"player_can_change_name": player_can_change_name
		})

func delete_player(id):
	if (lobby_players.has(id)):
		PlayerList.remove_item(lobby_players[id]["index"])
		lobby_players.erase(id)
#endregion

#region Player Name
func _on_player_name_field_text_submitted(new_text: String) -> void:
	var cleanText = new_text.strip_edges()
	if (not cleanText): #If whitespace only
		PlayerNameField.text = current_name
		return
	
	PlayerNameField.text = cleanText
	if (current_name != cleanText):
		current_name = cleanText
		request_name_change.rpc_id(1, cleanText)

func _on_player_name_field_focus_exited() -> void:
	_on_player_name_field_text_submitted(PlayerNameField.text)

@rpc("any_peer", "call_local", "reliable")
func request_name_change(new_name:String):
	if not multiplayer.is_server() and player_can_change_name:
		return
	var player_id = multiplayer.get_remote_sender_id()
	update_player_name.rpc(player_id, new_name)

@rpc("authority", "call_local")
func update_player_name(player_id, new_name:String):
	LobbyManager.players[player_id]["name"] = new_name
	PlayerList.set_item_text(lobby_players[player_id]["index"], new_name)
#endregion

#region Player Color
var current_color:Color = Color.BLACK
var selected_color:Color = Color.BLACK

func _on_player_color_field_color_changed(color: Color) -> void:
	selected_color = color

func _on_player_color_field_popup_closed() -> void:
	if (current_color == selected_color):
		return
	request_color_change.rpc_id(1, selected_color)

@rpc("any_peer", "call_local", "reliable")
func request_color_change(new_color:Color):
	if not multiplayer.is_server() and player_can_change_color:
		return
	var player_id = multiplayer.get_remote_sender_id()
	update_player_color.rpc(player_id, new_color)

@rpc("authority", "call_local")
func update_player_color(player_id, new_color:Color):
	LobbyManager.players[player_id]["color"] = new_color
	PlayerList.set_item_icon_modulate(lobby_players[player_id]["index"], new_color)
#endregion

#region Player Readiness
func _on_ready_button_toggled(toggled_on: bool) -> void:
	update_player_state.rpc(toggled_on)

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
#endregion

@rpc("authority")
func give_player_info(data: Dictionary):
	if data.has("color"):
		# Sending this to server -> client -> server instead of directly server
		# is to ensure peers have finished connections/setup rpc's
		var color = data["color"]
		selected_color = color
		PlayerColorField.color = color
		request_color_change.rpc_id(1, color)
	if data.has("player_can_change_name"):
		PlayerNameField.editable = data["player_can_change_name"]
	if data.has("player_can_change_color"):
		PlayerColorField.disabled = not data["player_can_change_color"]

#region Checkboxes
func _on_can_modify_name_check_box_toggled(toggled_on: bool) -> void:
	if (multiplayer.is_server()):
		player_can_change_name = toggled_on
		give_player_info.rpc({"player_can_change_name": toggled_on})

func _on_can_modify_color_check_box_toggled(toggled_on: bool) -> void:
	if (multiplayer.is_server()):
		player_can_change_color = toggled_on
		give_player_info.rpc({"player_can_change_color": toggled_on})
#endregion

#region Readiness
func _on_ready_button_pressed() -> void:
	pass # Replace with function body.

@rpc("authority", "call_local", "reliable")
func everyone_ready():
	get_tree().change_scene_to_file(GameScene)
#endregion
