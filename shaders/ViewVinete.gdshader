shader_type spatial;

render_mode depth_draw_always;

uniform sampler2D object_texture;
uniform bool is_in_fog;

void fragment(){
	ALPHA=0.0;
	ALBEDO=texture(object_texture, UV).xyz;
}

void light(){
	if(LIGHT_IS_DIRECTIONAL){
			
		}
	else
	{
		ALPHA=1.0;
		
		if(is_in_fog){
			if(ATTENUATION==0.0){
				if(DIFFUSE_LIGHT!=ALBEDO){
					ALPHA=0.0;
					DIFFUSE_LIGHT=LIGHT_COLOR;
				}
				
			}
			else{
				ALPHA=1.0;
			}
		}
		else
		{
			ALPHA=1.0;
		}
		DIFFUSE_LIGHT=ALBEDO;
	}
	
}

