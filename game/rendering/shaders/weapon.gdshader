shader_type spatial;
render_mode unshaded, cull_disabled;
#include "res://game/rendering/shaders/torchlight.gdshaderinc"
uniform sampler2D atlas : source_color, filter_nearest, repeat_enable, hint_default_white;
uniform vec4 pigment : source_color = vec4(1.);
uniform float view_depth_scale = 1.0;
global uniform float visual_mode;
varying vec3 point;
void vertex() {
	point = (MODEL_MATRIX * vec4(VERTEX, 1.)).xyz;
	vec4 view_position = MODELVIEW_MATRIX * vec4(VERTEX, 1.);
	view_position.xyz *= view_depth_scale;
	vec4 clip = PROJECTION_MATRIX * view_position;
	if (visual_mode > 2.5 && clip.w > 0.05) {
		vec2 snap_grid = vec2(270.0, 585.0) * 0.5;
		clip.xy = floor(clip.xy / clip.w * snap_grid + 0.5) / snap_grid * clip.w;
	}
	POSITION = clip;
}
void fragment() {
	vec3 tex = sample_filtered(atlas, UV).rgb * pigment.rgb;
	float value = dot(tex, vec3(.3, .59, .11));
	float contrast = clamp((value - .12) * 1.65, 0., 1.);
	float light = illumination(point, CAMERA_POSITION_WORLD, TIME);
	if (visual_mode < 0.5 || visual_mode > 2.5) {
		vec3 df_light = dark_fantasy_light(point, CAMERA_POSITION_WORLD, TIME) * 1.15 + vec3(0.16, 0.14, 0.14);
		ALBEDO = clamp(pow(max(tex, vec3(0.001)), vec3(1.05)) * df_light, vec3(0.0), vec3(1.2));
	} else if (visual_mode > 1.5) {
		ALBEDO = tex * clamp(light * 1.15 + 0.35, 0.35, 1.2);
	} else {
		ALBEDO = vec3(contrast) * clamp(light * 1.35, .40, 1.);
	}
}
