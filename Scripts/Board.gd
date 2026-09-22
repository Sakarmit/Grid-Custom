extends Object
class_name Board

enum CellState {
	EMPTY = 0,
	FRIENDLY = 1,
	ENEMY = 2,
	OFFBOARD = 3
}

var width: int
var length: int
var grid: Dictionary = {}

func _init(w: int, l: int) -> void:
	width = w
	length = l
	grid.clear()

func is_inside_bounds(pos: Vector2i) -> bool:
	return pos.x >= 0 and pos.x < width and pos.y >= 0 and pos.y < length

func get_cell_state(pos: Vector2i, owner: int) -> CellState:
	if not is_inside_bounds(pos):
		return CellState.OFFBOARD
	
	if not grid.has(pos):
		return CellState.EMPTY
	
	var piece = grid[pos]
	if piece.owner_id == owner:
		return CellState.FRIENDLY
	else:
		return CellState.ENEMY

func move_piece(oldPos: Vector2i, newPos: Vector2i, node: Node):
	grid.erase(oldPos)
	grid.set(newPos, node)
