shader_type spatial;
render_mode diffuse_toon, specular_disabled;
uniform vec4 base : source_color = vec4(0.28,0.50,0.60,1.0);
uniform float rim = 0.14;
uniform float metal = 0.0;
uniform float awakened = 0.0;
uniform vec4 aura_color : source_color = vec4(0.20,0.90,1.0,1.0);
varying vec3 local_pos;
void vertex(){
	local_pos=VERTEX;
}
void fragment() {
	float edge = pow(1.0 - max(dot(normalize(NORMAL),normalize(VIEW)),0.0),3.2);
	vec3 form_color=mix(base.rgb*0.57,mix(base.rgb,aura_color.rgb,0.32),edge);
	ALBEDO=mix(base.rgb,form_color,awakened*0.76);
	ROUGHNESS=0.93;
	METALLIC=metal;
	float line=pow(0.5+0.5*sin(local_pos.y*19.0+local_pos.x*7.0-TIME*4.0),18.0);
	EMISSION=base.rgb*0.035+aura_color.rgb*(edge*rim+awakened*(edge*0.58+line*0.08));
}
