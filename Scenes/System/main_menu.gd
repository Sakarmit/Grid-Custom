extends Control

func _on_start_button_pressed() -> void:
	LobbyManager.create_game()

func _on_join_button_pressed() -> void:
	LobbyManager.join_game("127.0.0.1")
