extends Node3D

@onready var players_node: Node = $"Players"
@onready var spawner: MultiplayerSpawner = $MultiplayerSpawner

var player_scene: PackedScene = load("res://Scenes/Player/Player.tscn")

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	spawn_player(players_node, multiplayer.get_unique_id())
	GameManager.start_game()

func spawn_player(parent:Node, peer_id):
	var player:CharacterBody3D = player_scene.instantiate()
	player.name = str(peer_id) # Treat multiplayer id as name
	parent.add_child(player, true)
