shader_type spatial;

uniform vec4 base_color : source_color;
uniform vec4 emmision_color : source_color;
uniform float max_lifetime;
uniform float lifetime ;


void fragment() {
	if(lifetime>max_lifetime)
	{
		ALPHA=0.0;
	}
	else
	{
	ALBEDO=base_color.xyz;
	float extarpolated_time=(lifetime/max_lifetime)*1.6;
	float grad_val=cos(extarpolated_time);
	EMISSION=emmision_color.xyz*grad_val;
	ALPHA=grad_val;
	}
}

