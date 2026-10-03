extends VBoxContainer

func store_final_values() -> Dictionary:
	var board_x_field:SpinBox = $BoardSizeInputs/LengthInput
	var board_y_field:SpinBox = $BoardSizeInputs/WidthInput
	return {
		"board_size": Vector2i(board_x_field.value, board_y_field.value)	
	}
