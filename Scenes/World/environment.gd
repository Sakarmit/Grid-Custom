extends Node3D

@export var floorCollision: CollisionShape3D
@export var floorMesh: MeshInstance3D
@onready var movement_markers_mesh: MultiMesh = $MovementMarkers.multimesh

func _ready() -> void:
	GameManager.environment = self

func set_floor_sizing(w: int, l: int) -> void:
	floorCollision.position = Vector3(w * 0.5 - 0.5, 0,
								 l * 0.5 - 0.5)
	floorCollision.shape.size = Vector3(w, 0.1, l)
	floorMesh.mesh.size = Vector2(w, l)
	
	var floorShader: Material = floorMesh.get_active_material(0)
	floorShader.set_shader_parameter("squares_x", w)
	floorShader.set_shader_parameter("squares_y", l)

# Position as a Dictionary Set
func show_movement_markers(positions: Dictionary[Vector2i, bool]) -> void:
	movement_markers_mesh.instance_count = positions.size()
	
	var index = 0
	for pos:Vector2i in positions.keys():
		var t = Transform2D(0.0, Vector2(pos.x, -pos.y))
		movement_markers_mesh.set_instance_transform_2d(index, t)
		index+=1

func clear_movement_markers() -> void:
	movement_markers_mesh.instance_count = 0

func _on_floor_input_event(_camera: Node, event: InputEvent, event_position: Vector3, _normal: Vector3, _shape_idx: int) -> void:
	if event is InputEventMouseButton and event.is_pressed() and event.button_index == MOUSE_BUTTON_LEFT:
		GameManager.click_location(Vector2i(event_position.x + 0.5, event_position.z + 0.5))
