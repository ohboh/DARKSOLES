shader_type spatial;
render_mode unshaded, cull_front;

uniform float outline_width : hint_range(1., 10.) = 7.;
uniform float view_depth_scale = 1.0;
uniform int imbue_mode = 0;
global uniform float visual_mode;

void vertex() {
	vec4 view_position = MODELVIEW_MATRIX * vec4(VERTEX, 1.0);
	view_position.xyz *= view_depth_scale;
	vec4 clip = PROJECTION_MATRIX * view_position;
	// Match the weapon's snapped vertices before expanding its silhouette.
	if (visual_mode > 2.5 && clip.w > 0.05) {
		vec2 grid = vec2(270.0, 585.0) * 0.5;
		clip.xy = floor(clip.xy / clip.w * grid + 0.5) / grid * clip.w;
	}
	vec2 n = (MODELVIEW_NORMAL_MATRIX * NORMAL).xy;
	float width = outline_width * (imbue_mode == 0 ? 1.0 : 1.25);
	if (imbue_mode == 1) {
		width *= 0.92 + 0.16 * sin(TIME * 9.0 + UV.y * 18.0 + UV.x * 7.0);
	} else if (imbue_mode == 2) {
		width *= 0.76 + 0.08 * sin(TIME * 2.4);
	} else if (imbue_mode == 3) {
		width *= 1.32;
	}
	clip.xy += n / max(length(n), 0.001) * (1.1 * width * VIEWPORT_SIZE.x / 540.0 / VIEWPORT_SIZE) * clip.w;
	POSITION = clip;
}

void fragment() {
	// Heavy keeps the solid black ink with a wider silhouette.
	vec3 ink = vec3(0.0);
	if (imbue_mode == 1) {
		float flicker = 0.5 + 0.5 * sin(TIME * 16.0 + UV.y * 12.0 + UV.x * 5.0);
		ink = mix(vec3(0.76, 0.025, 0.01), vec3(1.0, 0.48, 0.055), flicker);
	} else if (imbue_mode == 2) {
		float pulse = 0.5 + 0.5 * sin(TIME * 2.4);
		ink = mix(vec3(0.68, 0.61, 0.43), vec3(1.0, 0.99, 0.88), pulse);
	}
	ALBEDO = ink;
}
