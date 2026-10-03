extends Control

@onready var tab_container: TabContainer = $TabContainer
@onready var game_settings: VBoxContainer = $TabContainer/GameSettings
const GameScene = "res://Scenes/System/Game.tscn"

func _ready() -> void:
	if multiplayer.is_server():
		tab_container.set_tab_hidden(1, false)

#region Readiness

func everyone_ready():
	var data = game_settings.store_final_values()
	change_to_game.rpc(data["board_size"])

@rpc("authority", "call_local", "reliable")
func change_to_game(board_size: Vector2i):
	GameManager.board = Board.new(board_size.x, board_size.y)
	get_tree().change_scene_to_file(GameScene)

#endregion
