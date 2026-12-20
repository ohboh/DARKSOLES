shader_type spatial;
render_mode unshaded, cull_disabled;
#include "res://game/rendering/shaders/torchlight.gdshaderinc"

uniform sampler2D atlas : source_color, filter_nearest, repeat_enable, hint_default_white;
uniform vec4 pigment : source_color = vec4(1.0);
uniform float emissive : hint_range(0.0, 1.0) = 0.0;
uniform float alpha_cutout : hint_range(0.0, 1.0) = 0.0;
uniform float contrast : hint_range(0.5, 2.5) = 1.25;
uniform float lift : hint_range(0.0, 0.5) = 0.04;
uniform float black_point : hint_range(0.0, 0.35) = 0.02;
uniform float vertex_ao : hint_range(0.0, 1.0) = 0.45;
uniform float ceiling_fade : hint_range(0.0, 1.0) = 1.0;
uniform float preserve_red : hint_range(0.0, 1.0) = 0.0;
uniform float light_boost : hint_range(0.5, 2.5) = 1.0;
uniform float rim_strength : hint_range(0.0, 1.0) = 0.0;
uniform vec2 uv_scroll = vec2(0.0);
global uniform float visual_mode;

varying vec3 world_point;
varying vec3 v_color;

void vertex() {
	world_point = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
	v_color = COLOR.rgb;
	vec4 clip = PROJECTION_MATRIX * MODELVIEW_MATRIX * vec4(VERTEX, 1.0);
	if (visual_mode > 2.5 && clip.w > 0.05) {
		vec2 snap_grid = vec2(270.0, 585.0) * 0.5;
		clip.xy = floor(clip.xy / clip.w * snap_grid + 0.5) / snap_grid * clip.w;
	}
	POSITION = clip;
}

void fragment() {
	vec4 tex_sample = texture(atlas, UV + uv_scroll * TIME);
	if (alpha_cutout > 0.5 && tex_sample.a < 0.42) {
		discard;
	}
	vec3 tex = tex_sample.rgb * pigment.rgb;
	float ao = mix(1.0, clamp(dot(v_color, vec3(0.30, 0.59, 0.11)), 0.25, 1.15), vertex_ao);
	float luma = dot(tex, vec3(0.30, 0.59, 0.11));
	bool is_red = preserve_red > 0.5 && (tex.r - max(tex.g, tex.b)) > 0.14;
	if (visual_mode < 0.5 || visual_mode > 2.5) {
		if (emissive > 0.85) {
			vec3 flame_tint = mix(vec3(1.15, 0.52, 0.14), vec3(1.05, 0.92, 0.58), clamp(layer_mood, 0.0, 1.0));
			ALBEDO = mix(tex, flame_tint, 0.28) * 1.25;
		} else {
			vec3 nrm = normalize(NORMAL);
			float ndotl = max(0.0, dot(nrm, normalize(vec3(-0.35, 0.72, 0.55))));
			float facing = mix(0.62 + 0.38 * ndotl, 0.45 + 0.55 * ndotl, step(0.01, rim_strength));
			vec3 df_light = dark_fantasy_light(world_point, CAMERA_POSITION_WORLD, TIME);
			float boost = mix(1.0, light_boost, 0.65);
			float fresnel = pow(1.0 - clamp(abs(dot(nrm, normalize(VIEW))), 0.0, 1.0), 2.2);
			vec3 rim = vec3(rim_strength * fresnel * 0.45) * df_light;
			float vault_shadow = 1.0 - ceiling_fade * 0.35 * smoothstep(1.1, 2.8, world_point.y - CAMERA_POSITION_WORLD.y);
			vec3 base_col = pow(max(tex, vec3(0.001)), vec3(0.92)) * mix(vec3(1.0), v_color, 0.60);
			vec3 lit = (base_col * ao * facing * df_light * boost + rim) * vault_shadow;
			if (emissive > 0.25) {
				lit += tex * 0.62;
			}
			ALBEDO = clamp(dark_fantasy_fog(lit, world_point, CAMERA_POSITION_WORLD), vec3(0.0), vec3(1.2));
		}
	} else if (visual_mode > 1.5) {
		if (emissive > 0.85) {
			ALBEDO = tex;
		} else {
			float raw_light = illumination(world_point, CAMERA_POSITION_WORLD, TIME);
			vec3 nrm = normalize(NORMAL);
			float ndotl = max(0.0, dot(nrm, normalize(vec3(-0.35, 0.72, 0.55))));
			ALBEDO = tex * ao * (0.48 + 0.52 * ndotl) * clamp(raw_light * 1.05 + 0.25, 0.0, 1.35) + (emissive > 0.25 ? tex * 0.45 : vec3(0.0));
		}
	} else if (emissive > 0.85) {
		ALBEDO = is_red
			? vec3(clamp(tex.r * 1.4, 0.4, 1.0), 0.0, 0.0)
			: vec3(clamp(pow(max(luma, 0.001), 0.55) * 1.25, 0.35, 1.0));
	} else {
		float raw_light = illumination(world_point, CAMERA_POSITION_WORLD, TIME) + 0.20 * pool(world_point, CAMERA_POSITION_WORLD, 18.0);
		float light = min(1.25, raw_light * light_boost);
		vec3 nrm = normalize(NORMAL);
		float ndotl = max(0.0, dot(nrm, normalize(vec3(-0.35, 0.72, 0.55))));
		float is_prop = step(0.01, rim_strength);
		float facing = mix(0.68 + 0.32 * ndotl, 0.42 + 0.58 * ndotl, is_prop);
		float tone = clamp((pow(max(luma, 0.001), 0.72) - black_point) * contrast + lift, 0.0, 1.0);
		float height_fade = 1.0 - ceiling_fade * smoothstep(0.95, 2.65, world_point.y - CAMERA_POSITION_WORLD.y);
		float fresnel = pow(1.0 - clamp(abs(dot(nrm, normalize(VIEW))), 0.0, 1.0), 2.1);
		float rim = rim_strength * fresnel * clamp(raw_light * 1.8, 0.0, 1.0);
		float shade = (tone * ao * facing * light + rim) * height_fade;
		float max_val = mix(0.56, 0.88, is_prop);
		ALBEDO = is_red
			? vec3(clamp(shade * 1.55, 0.0, 1.0), 0.0, 0.0)
			: vec3(clamp(shade, 0.0, max_val));
	}
}
