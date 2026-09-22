extends CharacterBody3D
class_name Player

var move_speed:float = 20.0
var target_location: Vector3 
var min_height: int = 3

var is_rotating:bool = false
var rotation_speed:float = 0.005

var zoom_speed: float = 1.0
var zoom_min: float = 30
var zoom_max: float = 90

@onready var Camera = $Camera3D as Camera3D
var center_height_offset: float = 20

var color: Color = Color(randf(), randf(), randf())

func _ready() -> void:
	position = Vector3(	20 * 0.5,
								center_height_offset,
								20 * 0.5)
	target_location = position
	rotation.x = deg_to_rad(-89)
	

func _unhandled_input(event: InputEvent) -> void:
	if event is InputEventMouseButton:
		# Detect rotating mode on and off
		if event.button_index == MOUSE_BUTTON_RIGHT:
			is_rotating = event.is_pressed()
		
		# Camera FOV
		if event.button_index == MOUSE_BUTTON_WHEEL_UP:
			Camera.fov = clampf(Camera.fov - zoom_speed, zoom_min, zoom_max)
		elif event.button_index == MOUSE_BUTTON_WHEEL_DOWN:
			Camera.fov = clampf(Camera.fov + zoom_speed, zoom_min, zoom_max)
		elif event.button_index == MOUSE_BUTTON_MIDDLE:
			Camera.fov = 60
	# Rotate Camera if in rotation mode 
	if event is InputEventMouseMotion and is_rotating:
		rotate_y(-event.relative.x * rotation_speed)
		var pitch = rotation.x - event.relative.y * rotation_speed
		rotation.x = clamp(pitch, deg_to_rad(-89), deg_to_rad(89))

func _physics_process(_delta):
	# Move Camera (rotation relative)
	var input_vector = Input.get_vector("move_left", "move_right", "move_forward", "move_backward")
	if input_vector != Vector2.ZERO:
		var movement = (
			transform.basis.x * input_vector.x +
			transform.basis.z * input_vector.y
			).normalized()
		velocity = movement * move_speed
		move_and_slide()
		global_position.y = max(global_position.y, 2.0)
