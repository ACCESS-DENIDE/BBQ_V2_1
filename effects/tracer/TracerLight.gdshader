shader_type spatial;

uniform vec4 base_color : source_color;
uniform vec4 emmision_color : source_color;
uniform float max_lifetime;
uniform float lifetime ;




void light(){
	if(ATTENUATION==0.0)
	{
		if(ALPHA==0.0)
		{
			ALPHA=1.0;
		}
	}
	else
	{
		ALPHA=ATTENUATION;
	}
	
	if(LIGHT_IS_DIRECTIONAL){
		ALPHA=0.0;
	}
	
	if(lifetime>max_lifetime)
	{
		ALPHA=0.0;
	}
	else
	{
	DIFFUSE_LIGHT=base_color.xyz;
	float extarpolated_time=(lifetime/max_lifetime)*1.6;
	float grad_val=cos(extarpolated_time);
	SPECULAR_LIGHT=emmision_color.xyz*grad_val;
	ALPHA=ALPHA*grad_val;
	}
	
	
}