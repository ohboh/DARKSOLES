shader_type canvas_item;
global uniform float visual_mode;

void fragment() {
	vec3 tex = texture(TEXTURE, UV).rgb;
	float peak = max(tex.r, max(tex.g, tex.b));
	float alpha = smoothstep(0.06, 0.24, peak);
	if (alpha < 0.02) {
		discard;
	}
	float luma = dot(tex, vec3(0.30, 0.59, 0.11));
	if (visual_mode > 0.5 && visual_mode < 1.5) {
		COLOR = vec4(vec3(clamp(pow(max(luma, 0.001), 0.55) * 1.15, 0.45, 1.0)), alpha);
	} else {
		vec3 col = mix(tex * 1.15, vec3(0.76, 0.90, 1.0), 0.28);
		COLOR = vec4(clamp(col, vec3(0.0), vec3(1.0)), alpha);
	}
}
