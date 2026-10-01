extends Control

@onready var tab_container: TabContainer = $TabContainer

func _ready() -> void:
	if multiplayer.is_server():
		tab_container.set_tab_hidden(1, false)
