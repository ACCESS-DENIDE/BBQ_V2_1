shader_type spatial;

render_mode depth_prepass_alpha, unshaded;

uniform vec4 modelColor : source_color;
uniform int radialVertex;
uniform float timeScale;
uniform int maxRings;
uniform float delta;
uniform float width : hint_range(0.0, 15.) = 1.;


const vec3 vectors[3] = {
	vec3(1.0, 0.0 ,0.0),
	vec3(0.0, 1.0 ,0.0),
	vec3(0.0, 0.0 ,1.0)
};

varying vec3 baryCoord;
varying float dist;
void vertex()
{
	baryCoord = vectors[VERTEX_ID % 3];

	int vertRing=int(floor(float(VERTEX_ID)/float(radialVertex+1)));

	float scaler=mix(1.0+delta, 1.0-delta, (sin(TIME*timeScale)+1.0)/2.0);
	float scaler2=mix(1.0-delta, 1.0+delta, (sin(TIME*timeScale)+1.0)/2.0);
	if(vertRing % 2 ==0){
		VERTEX.xyz=VERTEX.xyz*scaler;
	}

	if(vertRing % 2 ==1){
		VERTEX.xyz=VERTEX.xyz*scaler2;
	}



	dist=length(CAMERA_POSITION_WORLD-NODE_POSITION_WORLD);
}

void fragment() {
	vec3 dBaryCoordX = dFdx(baryCoord);
	vec3 dBaryCoordY = dFdy(baryCoord);
	vec3 dBaryCoord  = sqrt(dBaryCoordX*dBaryCoordX + dBaryCoordY*dBaryCoordY);

	vec3 remap = smoothstep(
		vec3(0.0),
		dBaryCoord * width/dist,
		baryCoord
	);

	remap = step(.5, remap);

	float closestEdge = min(min(remap.x, remap.y), remap.z);

	ALBEDO = mix(vec4(0.0), modelColor, closestEdge).xyz;
	ALPHA = mix(0.0, 1.0, closestEdge);
}


/*

int vertRing=int(floor(float(VERTEX_ID)/float(radialVertex+1)));

	float scaler=mix(1.0+delta, 1.0-delta, (sin(TIME*timeScale)+1.0)/2.0);
	float scaler2=mix(1.0-delta, 1.0+delta, (sin(TIME*timeScale)+1.0)/2.0);
	if(vertRing % 2 ==0){
		VERTEX.xyz=VERTEX.xyz*scaler;
	}

	if(vertRing % 2 ==1){
		VERTEX.xyz=VERTEX.xyz*scaler2;
	}
*/




/*
int vertRing=int(floor(float(VERTEX_ID)/float(radialVertex+1)));
	float time_delt=fract(float(TIME/float(maxRings)));
	if(int(floor(TIME* timeScale)) % maxRings==vertRing){
		VERTEX.xyz=VERTEX.xyz*(((fract(TIME* timeScale))/float(maxRings)*8.0)/0.5);
	}
*/
