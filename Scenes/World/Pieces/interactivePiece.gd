extends Node3D
class_name InteractivePiece

@export var owner_id: int = 1:
	set(value):
		owner_id = value
		update_color()
@export var type_data: Dictionary

@onready var mesh_instance: MeshInstance3D = $MeshInstance3D
@onready var collision_shape_3d: CollisionShape3D = $CollisionShape3D

func _ready():
	update_color()
	GameManager.board.grid[Vector2i(int(position.x), int(position.z))] = self
	#Attach collider only on owned piece
	collision_shape_3d.disabled = owner_id != multiplayer.get_unique_id()

var starting_position: Vector3
func _on_input_event(_camera: Node, event: InputEvent, _event_position: Vector3, _normal: Vector3, _shape_idx: int) -> void:
	if event is InputEventMouseButton and \
		event.button_index == MOUSE_BUTTON_LEFT and event.is_pressed():
			if GameManager.active_piece:
				GameManager.active_piece.stop_dragging()
			start_dragging()

func update_color():
	if not is_inside_tree() or not mesh_instance:
		return
	
	var target_color = null
	if (owner_id in LobbyManager.players):
		target_color = LobbyManager.players[owner_id]['color']
	else:
		target_color = Color.BLACK
	mesh_instance.set_instance_shader_parameter("instance_albedo_tint", target_color)

## movement_vectors: (x, y) movement
## max_steps: Max steps along the slopes, -1 if infinite
func possible_movements(current_location: Vector2i) -> Dictionary[Vector2i, bool]:
	var movement_vectors = type_data.get("moves", [])
	var max_steps = type_data.get("max_steps", 1)
	
	var possible_next_grids:Dictionary[Vector2i, bool] = {}
	# Every starting movement step provided
	for vector: Vector2i in movement_vectors:
		var step = 1
		var move_position = current_location
		
		while (max_steps == -1 or step <= max_steps):
			move_position += vector
			
			var state = GameManager.board.get_cell_state(move_position, owner_id)
			match state:
				Board.CellState.OFFBOARD:
					break
				Board.CellState.FRIENDLY:
					break
				Board.CellState.ENEMY:
					possible_next_grids[move_position] = true
					break
				Board.CellState.EMPTY:
					possible_next_grids[move_position] = true
			step += 1
	return possible_next_grids

func start_dragging():
	starting_position = position
	mesh_instance.position.y += 0.5
	GameManager.active_piece = self
	var selected_movements = possible_movements(
		Vector2i(int(position.x), int(position.z)))
	GameManager.environment.show_movement_markers(selected_movements)
	GameManager.active_movements = selected_movements

func stop_dragging():
	position = starting_position
	mesh_instance.position.y -= 0.5
	GameManager.active_piece = null
	GameManager.environment.clear_movement_markers()

@rpc("any_peer", "call_local", "reliable")
func move(pos: Vector2i):
	if not multiplayer.is_server():
		return
	var originalPos = Vector2i(int(position.x), int(position.z))
	#Check if move is valid given current position
	if (not possible_movements(originalPos).has(pos)):
		return

	var newLocationState = GameManager.board.get_cell_state(pos, multiplayer.get_remote_sender_id())
	
	if (newLocationState == GameManager.board.CellState.ENEMY):
			GameManager.board.grid.get(pos).queue_free()
	
	position = Vector3(pos.x, 0, pos.y)
	update_grid.rpc(originalPos, pos, name)

@rpc("authority", "call_local", "reliable")
func update_grid(oldPos: Vector2i, newPos: Vector2i, node_name: StringName):
	var node = get_node(NodePath("../" + node_name))
	GameManager.board.move_piece(oldPos, newPos, node)
