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
uniform float cave_stars : hint_range(0.0, 1.0) = 0.0;
uniform sampler2D detail_atlas : source_color, filter_nearest, repeat_enable, hint_default_white;
uniform float use_detail_blend : hint_range(0.0, 1.0) = 0.0;
global uniform float visual_mode;

varying vec3 world_point;
varying float local_y;
varying vec3 v_color;
varying float v_blend;

float hash21(vec2 p) {
	p = fract(p * vec2(123.34, 456.21));
	p += dot(p, p + 45.32);
	return fract(p.x * p.y);
}

vec3 cave_moss_stars(vec3 wp, float ly, float t) {
	float high_mask = smoothstep(5.4, 9.2, ly);
	if (high_mask <= 0.001) {
		return vec3(0.0);
	}
	vec2 g1 = wp.xz * 1.95;
	vec2 id1 = floor(g1);
	vec2 lv1 = fract(g1) - 0.5;
	float h1 = hash21(id1);
	float s1 = 0.0;
	if (h1 > 0.90) {
		vec2 off1 = (vec2(hash21(id1 + 7.1), hash21(id1 + 19.3)) - 0.5) * 0.55;
		float d1 = length(lv1 - off1);
		float tw1 = 0.65 + 0.35 * sin(t * (1.2 + h1 * 1.7) + h1 * 50.0);
		s1 = smoothstep(0.11, 0.015, d1) * tw1;
	}
	vec2 g2 = wp.xz * 0.85 + vec2(13.7, 5.1);
	vec2 id2 = floor(g2);
	vec2 lv2 = fract(g2) - 0.5;
	float h2 = hash21(id2);
	float s2 = 0.0;
	if (h2 > 0.93) {
		vec2 off2 = (vec2(hash21(id2 + 3.7), hash21(id2 + 27.9)) - 0.5) * 0.45;
		float d2 = length(lv2 - off2);
		float tw2 = 0.7 + 0.3 * sin(t * (0.8 + h2 * 1.2) + h2 * 37.0);
		s2 = smoothstep(0.15, 0.02, d2) * tw2 * 1.15;
	}
	float m3 = clamp(layer_mood - 2.0, 0.0, 1.0);
	vec3 col = mix(vec3(0.50, 0.92, 0.78), vec3(0.68, 0.62, 1.0), m3);
	return col * (s1 + s2) * high_mask * 0.95;
}

void vertex() {
	world_point = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
	local_y = VERTEX.y;
	v_color = COLOR.rgb;
	v_blend = COLOR.a;
	vec4 clip = PROJECTION_MATRIX * MODELVIEW_MATRIX * vec4(VERTEX, 1.0);
	if (visual_mode > 2.5 && clip.w > 0.05) {
		vec2 snap_grid = vec2(270.0, 585.0) * 0.5;
		clip.xy = floor(clip.xy / clip.w * snap_grid + 0.5) / snap_grid * clip.w;
	}
	POSITION = clip;
}

void fragment() {
	vec4 tex_sample = sample_filtered(atlas, UV + uv_scroll * TIME);
	if (alpha_cutout > 0.5 && tex_sample.a < 0.42) {
		discard;
	}
	vec3 tex = tex_sample.rgb * pigment.rgb;
	if (use_detail_blend > 0.5) {
		vec3 detail_tex = sample_filtered(detail_atlas, UV + uv_scroll * TIME).rgb * pigment.rgb;
		tex = mix(tex, detail_tex, clamp(v_blend, 0.0, 1.0));
	}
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
			vec3 rim = vec3(0.0);
			if (rim_strength > 0.001) {
				float fresnel = pow(1.0 - clamp(abs(dot(nrm, normalize(VIEW))), 0.0, 1.0), 2.2);
				rim = vec3(rim_strength * fresnel * 0.45) * df_light;
			}
			float vault_shadow = 1.0 - ceiling_fade * 0.35 * smoothstep(1.1, 2.8, world_point.y - CAMERA_POSITION_WORLD.y);
			float ao_df = mix(1.0, clamp(dot(v_color, vec3(0.30, 0.59, 0.11)), 0.55, 1.15), vertex_ao);
			vec3 base_col = mix(tex, sqrt(max(tex, vec3(0.0))), 0.16) * mix(vec3(1.0), v_color, 0.60);
			vec3 lit = (base_col * ao_df * facing * df_light * boost + rim) * vault_shadow;
			if (emissive > 0.25) {
				lit += tex * 0.62;
			}
			vec3 out_col = dark_fantasy_fog(lit, world_point, CAMERA_POSITION_WORLD, TIME);
			if (cave_stars > 0.5) {
				float dist_c = length(world_point - CAMERA_POSITION_WORLD);
				float star_fog = smoothstep(8.0, 30.0, dist_c);
				out_col += cave_moss_stars(world_point, local_y, TIME) * (1.0 - star_fog * 0.55);
			}
			ALBEDO = clamp(out_col, vec3(0.0), vec3(1.2));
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
