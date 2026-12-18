shader_type sky;
float hash(vec2 p){return fract(sin(dot(p,vec2(127.1,311.7)))*43758.5453);}
float noise(vec2 p){vec2 i=floor(p),f=fract(p);vec2 u=f*f*(3.0-2.0*f);return mix(mix(hash(i),hash(i+vec2(1,0)),u.x),mix(hash(i+vec2(0,1)),hash(i+vec2(1,1)),u.x),u.y);}
void sky(){
	float h=max(EYEDIR.y,0.0);
	vec3 horizon=vec3(0.89,0.59,0.40);
	vec3 upper=vec3(0.13,0.29,0.47);
	vec3 col=mix(horizon,upper,smoothstep(0.0,0.78,h));
	vec3 sun=normalize(vec3(-0.72,0.20,-0.44));
	float sd=max(0.0,dot(EYEDIR,sun));
	col+=vec3(1.0,0.52,0.20)*pow(sd,34.0)*0.62;
	col+=vec3(1.0,0.85,0.53)*smoothstep(0.997,0.9992,sd)*2.1;
	if(EYEDIR.y>0.035){
		vec2 p=EYEDIR.xz/(EYEDIR.y+0.21)*2.2+vec2(TIME*0.006,0);
		float n=noise(p*1.2)*0.52+noise(p*2.9)*0.28+noise(p*6.5)*0.13+noise(p*14.0)*0.07;
		float c=smoothstep(0.52,0.73,n)*(1.0-smoothstep(0.55,0.94,h))*smoothstep(0.035,0.16,h);
		col=mix(col,mix(vec3(0.67,0.66,0.68),vec3(1.0,0.78,0.58),pow(sd,3.0)),c*0.74);
	}
	if(EYEDIR.y<0.0)col=mix(horizon,vec3(0.2,0.28,0.32),smoothstep(0.0,0.5,-EYEDIR.y));
	COLOR=col;
}
