shader_type spatial;
render_mode diffuse_burley;
uniform vec4 leaf : source_color=vec4(0.27,0.43,0.26,1.0);
varying vec3 w;
float hash(vec3 p){return fract(sin(dot(p,vec3(23.1,127.2,74.7)))*43758.5453);}
float noise(vec3 p){vec3 i=floor(p),f=fract(p);f=f*f*(3.0-2.0*f);return mix(mix(mix(hash(i),hash(i+vec3(1,0,0)),f.x),mix(hash(i+vec3(0,1,0)),hash(i+vec3(1,1,0)),f.x),f.y),mix(mix(hash(i+vec3(0,0,1)),hash(i+vec3(1,0,1)),f.x),mix(hash(i+vec3(0,1,1)),hash(i+vec3(1,1,1)),f.x),f.y),f.z);}
void vertex(){
	w=(MODEL_MATRIX*vec4(VERTEX,1)).xyz;
	VERTEX.x+=sin(TIME*1.7+w.y*0.5+w.z*0.8)*0.018;
}
void fragment(){
	float n=noise(w*3.4)*0.65+noise(w*14.0)*0.35;
	float bands=smoothstep(0.38,0.58,n);
	ALBEDO=leaf.rgb*(0.64+bands*0.55)+vec3(0.035,0.025,0.0)*n;
	ROUGHNESS=1.0;
}
