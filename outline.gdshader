shader_type spatial;
render_mode unshaded, cull_front, shadows_disabled;
uniform float width = 0.009;
uniform vec4 ink : source_color = vec4(0.045,0.055,0.075,1.0);
void vertex(){
	VERTEX += NORMAL * width;
}
void fragment(){
	ALBEDO=ink.rgb;
}
