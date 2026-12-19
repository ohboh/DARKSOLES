shader_type spatial;
render_mode unshaded, cull_disabled;
uniform sampler2D atlas : source_color, filter_nearest, repeat_enable, hint_default_white;
uniform vec4 pigment : source_color = vec4(1.);
global uniform float visual_mode;
void vertex() {
	vec4 clip = PROJECTION_MATRIX * MODELVIEW_MATRIX * vec4(VERTEX, 1.0);
	if (visual_mode > 2.5 && clip.w > 0.05) {
		vec2 snap_grid = vec2(270.0 * 0.56, 585.0 * 0.42) * 0.5;
		clip.xy = floor(clip.xy / clip.w * snap_grid + 0.5) / snap_grid * clip.w;
	}
	POSITION = clip;
}
void fragment() {
	vec3 tex = texture(atlas, UV).rgb * pigment.rgb;
	if (visual_mode < 0.5 || visual_mode > 2.5) {
		float ndotl = max(0.0, dot(normalize(NORMAL), normalize(vec3(-0.35, 0.55, 0.75))));
		vec3 key_col = vec3(1.12, 0.94, 0.78) * (0.45 + 0.65 * ndotl);
		vec3 fill_col = vec3(0.16, 0.14, 0.17);
		ALBEDO = clamp(pow(max(tex, vec3(0.001)), vec3(1.02)) * (key_col + fill_col), vec3(0.0), vec3(1.2));
	} else if (visual_mode > 1.5) {
		float ndotl = max(0.0, dot(normalize(NORMAL), normalize(vec3(-0.35, 0.55, 0.75))));
		ALBEDO = tex * (0.65 + 0.45 * ndotl);
	} else {
		float value = dot(tex, vec3(.3, .59, .11));
		ALBEDO = vec3(value);
	}
}
