extends Node

var game_fullscreen: bool = false
var game_started: bool = false

var environment: Node3D = null
var multiplayer_spawner: MultiplayerSpawner = null
var pieces_container: Node = null

var board: Board = Board.new(20, 20)
var active_piece: InteractivePiece = null
var active_movements:  Dictionary[Vector2i, bool] = {}

func start_game() -> void:
	for piece in GameData.game_pieces_loaded:
		load_piece(piece, GameData.game_pieces_loaded[piece]["path"])
	environment.set_floor_sizing(GameManager.board.width, GameManager.board.length)
	game_started = true

func _unhandled_input(event: InputEvent) -> void:
	if event is InputEventKey and event.pressed:
		if event.keycode == KEY_F11:
			# Dev Note: Embedded window only supports Windowed mode.
			if (game_fullscreen):
				DisplayServer.window_set_mode(DisplayServer.WINDOW_MODE_WINDOWED)
				game_fullscreen = false
			else:
				DisplayServer.window_set_mode(DisplayServer.WINDOW_MODE_FULLSCREEN)
				game_fullscreen = true
		if not game_started:
			return
		if event.keycode == KEY_T:
			var type = GameData.game_pieces_loaded.keys().pick_random()
			request_spawn_piece.rpc(type, Vector2(0,0))

func load_piece(piece_name: String, path: String) -> void:
	var piece_data = GameData.game_pieces_loaded[piece_name]
	var scene = load(path)
	if scene:
		piece_data['loaded'] = scene
		multiplayer_spawner.add_spawnable_scene(path)

#TODO - Remove
var counter = 0
@rpc("any_peer", "call_local", "reliable")
func request_spawn_piece(piece_type: String, spawn_pos: Vector2i):
	if not multiplayer.is_server():
		return
	#TODO - Remove
	spawn_pos.x += counter % board.width
	spawn_pos.y += floor(counter / board.width)
	counter += 1
	# Check spawn_pos is on the board
	if (not board.is_inside_bounds(spawn_pos)):
			return
	#Instantiate piece and set basic values
	if not GameData.game_pieces_loaded.has(piece_type):
		push_warning("Unknown piece type requested: ", piece_type)
		piece_type = "pawn"
	var piece_data = GameData.game_pieces_loaded[piece_type]
	var scene = piece_data['loaded'] as PackedScene
	var instance = scene.instantiate() as InteractivePiece
	instance.position = Vector3(spawn_pos.x, 0, spawn_pos.y)
	
	var sender_id = multiplayer.get_remote_sender_id()
	# If func is called directly with rpc treat is as server spawned
	if sender_id == 0:
		sender_id = 1
	# Define piece owner and data
	instance.owner_id = sender_id
	instance.type_data = piece_data

	instance.name = "Piece_%s_%s" % [sender_id, Time.get_ticks_msec()]
	pieces_container.add_child(instance, true)

func click_location(position: Vector2i) -> void:
	if (active_movements.has(position)):
		var active = active_piece
		active_piece.stop_dragging()
		active.move.rpc(position)

	elif GameManager.active_piece:
		GameManager.active_piece.stop_dragging()
