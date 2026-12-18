shader_type spatial;
render_mode unshaded, cull_disabled, blend_add, depth_draw_never, shadows_disabled;
uniform vec4 tint : source_color = vec4(0.16,0.9,1.0,1.0);
uniform float strength = 0.7;
void vertex(){
	float pulse=sin(VERTEX.y*8.0+TIME*6.0)+sin(VERTEX.x*14.0+TIME*9.0);
	VERTEX.xz*=1.0+0.06*pulse;
}
void fragment(){
	float edge=pow(1.0-abs(dot(normalize(NORMAL),normalize(VIEW))),2.6);
	float flame=pow(0.5+0.5*sin(UV.y*38.0+sin(UV.x*25.0)*3.0-TIME*9.0),2.5);
	ALBEDO=tint.rgb*1.6;
	ALPHA=clamp((edge*0.34+flame*0.15)*strength,0.0,0.7);
}
