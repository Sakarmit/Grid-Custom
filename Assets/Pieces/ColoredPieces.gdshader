shader_type spatial;

uniform sampler2D texture_albedo: source_color, hint_default_white;
uniform sampler2D texture_roughness: hint_roughness_g;
uniform float roughness_value: hint_range(0.0, 1.0, 0.1) = 1.0;

uniform sampler2D texture_normal: hint_normal;
uniform float normal_scale: hint_range(-16, 16) = 1.0;

instance uniform vec4 instance_albedo_tint : source_color = vec4(1.0);

void vertex() {
	// Called for every vertex the material is visible on.
}

void fragment() {
	vec4 albedo_tex = texture(texture_albedo, UV);
    ALBEDO = albedo_tex.rgb * instance_albedo_tint.rgb;

    float roughness_tex = texture(texture_roughness, UV).r;
    ROUGHNESS = roughness_tex * roughness_value;

    vec3 normal_tex = texture(texture_normal, UV).rgb;
    NORMAL_MAP = normal_tex;
    NORMAL_MAP_DEPTH = normal_scale;
}

//void light() {
//	// Called for every pixel for every light affecting the material.
//	// Uncomment to replace the default light processing function with this one.
//}
