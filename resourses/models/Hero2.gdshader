shader_type spatial;
uniform sampler2D object_texture;

void fragment() {
	ALBEDO=texture(object_texture, UV).xyz;
}


