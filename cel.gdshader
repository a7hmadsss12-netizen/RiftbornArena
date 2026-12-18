shader_type spatial;
render_mode diffuse_toon, specular_toon;
uniform vec4 base : source_color = vec4(0.28,0.50,0.60,1.0);
uniform float rim = 0.26;
uniform float metal = 0.0;
void fragment() {
	ALBEDO = base.rgb;
	ROUGHNESS = 0.76;
	METALLIC = metal;
	float edge = pow(1.0 - max(dot(normalize(NORMAL),normalize(VIEW)),0.0),3.3);
	EMISSION = base.rgb * (0.04 + edge*rim);
}
