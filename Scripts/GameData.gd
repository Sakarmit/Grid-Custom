extends Node

var PLAYER_COUNT: int = 5

var game_pieces_loaded: Dictionary = {
	"pawn": {
		"path": "res://Scenes/World/Pieces/Pawn.tscn",
		"loaded": null,
		"moves": [Vector2i(-1,-1),Vector2i(0,-1),Vector2i(1,-1),
				  Vector2i(-1, 0),Vector2i(1, 0),
				  Vector2i(-1, 1),Vector2i(0, 1),Vector2i(1, 1)],
		"max_steps": 1
	},
	"rook": {
		"path": "res://Scenes/World/Pieces/Rook.tscn",
		"loaded": null,
		"moves": [Vector2i(0,-1), Vector2i(-1,0),Vector2i(1,0),Vector2i(0,1)],
		"max_steps": -1
	},
	"bishop": {
		"path": "res://Scenes/World/Pieces/Bishop.tscn",
		"loaded": null,
		"moves": [Vector2i(-1,-1), Vector2i(-1,1),Vector2i(1,-1),Vector2i(1,1)],
		"max_steps": -1
	},
	"knight": {
		"path": "res://Scenes/World/Pieces/Knight.tscn",
		"loaded": null,
		"moves": [Vector2i(-1,-2),Vector2i(1,-2),
				  Vector2i(-2,-1), Vector2i(-2,1),
				  Vector2i(-1,2), Vector2i(1,2),
				  Vector2i(2,-1),Vector2i(2,1)],
		"max_steps": 2
	},
	"queen": {
		"path": "res://Scenes/World/Pieces/Queen.tscn",
		"loaded": null,
		"moves": [Vector2i(-1,-1),Vector2i(0,-1), Vector2i(1,-1),
				  Vector2i(-1,0), Vector2i(1,0),
				  Vector2i(-1,1),Vector2i(0,1), Vector2i(1,1)],
		"max_steps": -1
	},
	"king": {
		"path": "res://Scenes/World/Pieces/King.tscn",
		"loaded": null,
		"moves": [Vector2i(-2,-2),Vector2i(0,-2), Vector2i(2,-2),
				  Vector2i(-2,0), Vector2i(2,0),
				  Vector2i(-2,2),Vector2i(0,2), Vector2i(2,2)],
		"max_steps": 1
	}
}


func generate_distinct_color(
	player_index: int,
	saturation: float = 0.85,
	value: float = 0.90
) -> Color:
	const GOLDEN_RATIO_CONJUGATE := 0.618033988749895
	var hue = fposmod(player_index * GOLDEN_RATIO_CONJUGATE, 1.0)
	
	return Color.from_hsv(hue, saturation, value)
