shader_type spatial;
render_mode unshaded, cull_disabled;
uniform sampler2D atlas : source_color, filter_nearest, hint_default_white;
uniform vec4 pigment : source_color = vec4(1.);
void fragment() {
	vec3 tex = texture(atlas, UV).rgb * pigment.rgb;
	float value = dot(tex, vec3(.3,.59,.11));
	ALBEDO = vec3(value);
}
