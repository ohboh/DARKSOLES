shader_type spatial;
render_mode unshaded, cull_disabled;
#include "res://game/rendering/shaders/torchlight.gdshaderinc"

uniform sampler2D atlas : source_color, filter_linear_mipmap, repeat_enable, hint_default_white;
uniform vec4 pigment : source_color = vec4(1.0);
uniform float emissive : hint_range(0.0, 1.0) = 0.0;
uniform float contrast : hint_range(0.5, 2.5) = 1.25;
uniform float lift : hint_range(0.0, 0.5) = 0.04;
uniform float black_point : hint_range(0.0, 0.35) = 0.02;
uniform float vertex_ao : hint_range(0.0, 1.0) = 0.45;
uniform float ceiling_fade : hint_range(0.0, 1.0) = 1.0;
uniform float preserve_red : hint_range(0.0, 1.0) = 0.0;

varying vec3 world_point;
varying vec3 v_color;

void vertex() {
	world_point = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
	v_color = COLOR.rgb;
}

void fragment() {
	vec3 tex = texture(atlas, UV).rgb * pigment.rgb;
	float ao = mix(1.0, clamp(dot(v_color, vec3(0.30, 0.59, 0.11)), 0.25, 1.15), vertex_ao);
	float luma = dot(tex, vec3(0.30, 0.59, 0.11));
	bool is_red = preserve_red > 0.5 && (tex.r - max(tex.g, tex.b)) > 0.14;
	if (emissive > 0.5) {
		ALBEDO = is_red
			? vec3(clamp(tex.r * 1.4, 0.4, 1.0), 0.0, 0.0)
			: vec3(clamp(pow(max(luma, 0.001), 0.55) * 1.25, 0.35, 1.0));
	} else {
		float light = illumination(world_point, CAMERA_POSITION_WORLD, TIME);
		float facing = 0.68 + 0.32 * max(0.0, dot(normalize(NORMAL), normalize(vec3(-0.35, 0.72, 0.55))));
		float tone = clamp((pow(max(luma, 0.001), 0.70) - black_point) * contrast + lift, 0.0, 1.0);
		float height_fade = 1.0 - ceiling_fade * smoothstep(0.90, 2.55, world_point.y - CAMERA_POSITION_WORLD.y);
		float shade = tone * ao * facing * light * height_fade;
		ALBEDO = is_red
			? vec3(clamp(shade * 1.45, 0.0, 1.0), 0.0, 0.0)
			: vec3(clamp(shade, 0.0, 1.0));
	}
}
