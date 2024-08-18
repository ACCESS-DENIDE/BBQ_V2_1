shader_type spatial;
render_mode depth_prepass_alpha, unshaded;

uniform sampler2D object_texture;
uniform vec4 key_color : source_color;


void fragment()
{
	vec4 pixel=texture(object_texture, UV);
	ALBEDO=pixel.xyz;
	
	if(length(ALBEDO-key_color.xyz)<0.15){
		ALPHA=0.0;
	}
}
