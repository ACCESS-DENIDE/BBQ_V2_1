shader_type spatial;

render_mode depth_draw_always;

uniform sampler2D object_texture;
uniform sampler2D noise;

uniform bool is_in_fog;
uniform bool is_in_transperent;
uniform bool is_in_cover;

uniform vec4 cover_color : source_color;

uniform vec2 distortion_scale;
uniform float distortion_trashhold : hint_range(0.0, 1.0, 0.01);
uniform float speed;

uniform sampler2D screen_texture : hint_screen_texture, repeat_disable, filter_nearest;

void fragment(){
	if(is_in_fog){
		ALPHA=0.0;
	}
	else
	{
		ALPHA=1.0;
	}
	
	ALBEDO=texture(object_texture, UV).xyz;
}

void light(){
	if(LIGHT_IS_DIRECTIONAL)
	{
		if(is_in_fog)
		{
			ALPHA=0.0;
		}
		else
		{
			if(is_in_transperent)
			{
				ALPHA=0.5;
				DIFFUSE_LIGHT=ALBEDO;
			}
			else
			{
				ALPHA=1.0;
				DIFFUSE_LIGHT=ALBEDO;
			}
			if(is_in_cover)
			{
				float distortion=texture(noise, UV*distortion_scale+TIME*speed).x;
				if(distortion>distortion_trashhold)
				{
					DIFFUSE_LIGHT=cover_color.xyz*1.0;
					if(is_in_transperent)
					{
						if(ALPHA==0.5)
						{
							ALPHA=1.0;
						}
					}
					
				}
				else
				{
					DIFFUSE_LIGHT=ALBEDO;
				}
			}
		}
	}
	else
	{
		if(is_in_fog)
		{
			if(ATTENUATION==0.0)
			{
				if(ALPHA==0.0)
				{
					ALPHA=0.0;
				}
			}
			else
			{
				ALPHA=ATTENUATION;
			}
		}
		else
		{
			ALPHA=1.0;
		}
		DIFFUSE_LIGHT=ALBEDO;
		if(is_in_transperent)
		{
			if(is_in_fog)
			{
				ALPHA=ALPHA/2.0;
			}
			else
			{
				ALPHA=0.5;
			}
		}
		if(is_in_cover)
		{
			if(ALPHA!=0.0)
			{
				float distortion=texture(noise, UV*distortion_scale+TIME*speed).x;
				if(distortion>distortion_trashhold)
				{
					DIFFUSE_LIGHT=cover_color.xyz*1.0;
				}
				else
				{
					DIFFUSE_LIGHT=ALBEDO;
				}
			}
		}
	}
}

