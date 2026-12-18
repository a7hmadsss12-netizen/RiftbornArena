shader_type spatial;
render_mode diffuse_burley;
varying vec3 wpos;
uniform vec4 stone : source_color = vec4(0.49,0.48,0.43,1.0);
float hash(vec2 p){ return fract(sin(dot(p,vec2(127.1,311.7)))*43758.5453123); }
float noise(vec2 p){ vec2 i=floor(p),f=fract(p); vec2 u=f*f*(3.0-2.0*f); return mix(mix(hash(i),hash(i+vec2(1,0)),u.x),mix(hash(i+vec2(0,1)),hash(i+vec2(1,1)),u.x),u.y); }
void vertex(){ wpos=(MODEL_MATRIX*vec4(VERTEX,1.0)).xyz; }
void fragment(){
	vec2 uv=wpos.xz*0.71;
	uv.x+=floor(uv.y)*0.5;
	vec2 id=floor(uv), f=fract(uv);
	float edge=min(min(f.x,1.0-f.x),min(f.y,1.0-f.y));
	float seam=smoothstep(0.006,0.028,edge+0.009*(noise(uv*22.0)-0.5));
	float n=noise(wpos.xz*1.6)*0.55+noise(wpos.xz*6.0)*0.3+noise(wpos.xz*32.0)*0.15;
	float v=0.85+0.22*hash(id)+0.15*(n-0.5);
	vec3 col=stone.rgb*v;
	float lichen=smoothstep(0.66,0.86,noise(wpos.xz*0.62+vec2(32.0))*0.7+noise(wpos.xz*5.0)*0.3);
	col=mix(col,vec3(0.25,0.37,0.30),lichen*0.53);
	ALBEDO=mix(vec3(0.17,0.19,0.18),col,seam);
	ROUGHNESS=0.92;
}
