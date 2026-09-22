shader_type spatial;

uniform int squares_x = 20;
uniform int squares_y = 20;

void vertex() {
	// Called for every vertex the material is visible on.
}

void fragment() {
	float gridX = floor(UV.x * float(squares_x));
    float gridY = floor(UV.y * float(squares_y));

    float checkerX = mod(gridX, 2.0);
	float checkerY = mod(gridY, 2.0);
	
	if ((checkerX < 1.0) != (checkerY < 1.0)) {
		ALBEDO = vec3(0.0);
	} else {
		ALBEDO = vec3(1.0);
	}
}

//void light() {
//	// Called for every pixel for every light affecting the material.
//	// Uncomment to replace the default light processing function with this one.
//}
