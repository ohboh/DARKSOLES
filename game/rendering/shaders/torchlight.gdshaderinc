global uniform vec3 torch_0;
global uniform vec3 torch_1;
global uniform vec3 torch_2;
global uniform vec3 torch_3;
global uniform vec3 torch_4;
global uniform vec3 torch_5;
global uniform vec3 torch_6;
global uniform vec3 torch_7;
global uniform vec3 torch_8;
global uniform vec3 torch_9;
global uniform vec3 torch_10;
global uniform vec3 torch_11;
global uniform float layer_mood;
global uniform float bilinear_filter;

vec4 sample_filtered(sampler2D tex, vec2 uv) {
	if (bilinear_filter < 0.5) {
		return texture(tex, uv);
	}
	vec2 ts = vec2(textureSize(tex, 0));
	vec2 tc = uv * ts - 0.5;
	vec2 f = fract(tc);
	vec2 base = (floor(tc) + 0.5) / ts;
	vec2 step_uv = 1.0 / ts;
	vec4 c00 = texture(tex, base);
	vec4 c10 = texture(tex, base + vec2(step_uv.x, 0.0));
	vec4 c01 = texture(tex, base + vec2(0.0, step_uv.y));
	vec4 c11 = texture(tex, base + step_uv);
	return mix(mix(c00, c10, f.x), mix(c01, c11, f.x), f.y);
}

float pool(vec3 point, vec3 center, float radius) {
	vec3 offset = point - center;
	float falloff = max(0.0, 1.0 - dot(offset, offset) / (radius * radius));
	return falloff * falloff;
}

float illumination(vec3 point, vec3 eye, float time) {
	float torch = max(pool(point, torch_0, 3.8), pool(point, torch_1, 3.8));
	torch = max(torch, max(pool(point, torch_2, 3.8), pool(point, torch_3, 3.8)));
	torch = max(torch, max(pool(point, torch_4, 3.8), pool(point, torch_5, 3.8)));
	torch = max(torch, max(pool(point, torch_6, 3.8), pool(point, torch_7, 3.8)));
	float flicker = 0.94 + 0.06 * sin(time * 13.0) * sin(time * 7.3);
	return 0.85 * torch * flicker + 0.60 * pool(point, eye, 12.5);
}

float torch_intensity(vec3 point, float time) {
	float torch = max(pool(point, torch_0, 5.6), pool(point, torch_1, 5.6));
	torch = max(torch, max(pool(point, torch_2, 5.6), pool(point, torch_3, 5.6)));
	torch = max(torch, max(pool(point, torch_4, 5.6), pool(point, torch_5, 5.6)));
	torch = max(torch, max(pool(point, torch_6, 5.6), pool(point, torch_7, 5.6)));
	float flicker = 0.91 + 0.09 * sin(time * 11.5) * sin(time * 6.7);
	return torch * flicker;
}

vec3 dark_fantasy_light(vec3 point, vec3 eye, float time) {
	float m1 = clamp(layer_mood, 0.0, 1.0);
	float m2 = clamp(layer_mood - 1.0, 0.0, 1.0);
	float m3 = clamp(layer_mood - 2.0, 0.0, 1.0);
	float torch = torch_intensity(point, time);
	float lantern_rad = mix(14.5, 16.0, m2);
	float near_lantern = pool(point, eye, lantern_rad);
	vec3 fire_col = mix(vec3(1.26, 0.78, 0.40), vec3(1.02, 0.96, 0.78), m1);
	fire_col = mix(fire_col, vec3(1.10, 0.88, 0.56), m2);
	fire_col = mix(fire_col, vec3(0.92, 0.82, 1.18), m3);
	vec3 glow_col = mix(vec3(0.84, 0.76, 0.68), vec3(0.76, 0.80, 0.78), m1);
	glow_col = mix(glow_col, vec3(0.76, 0.84, 0.78), m2);
	glow_col = mix(glow_col, vec3(0.74, 0.82, 0.88), m3);
	vec3 amb_col = mix(vec3(0.11, 0.13, 0.17), vec3(0.08, 0.11, 0.11), m1);
	amb_col = mix(amb_col, vec3(0.08, 0.11, 0.11), m2);
	amb_col = mix(amb_col, vec3(0.09, 0.08, 0.14), m3);
	return fire_col * torch * 1.55 + glow_col * near_lantern * 0.98 + amb_col;
}

vec3 dark_fantasy_fog(vec3 color, vec3 point, vec3 eye, float time) {
	float m1 = clamp(layer_mood, 0.0, 1.0);
	float m2 = clamp(layer_mood - 1.0, 0.0, 1.0);
	float m3 = clamp(layer_mood - 2.0, 0.0, 1.0);
	float dist = length(point - eye);
	if (m3 > 0.01) {
		float height_above_floor = (point.y - eye.y) + 1.7;
		float h_mask = 1.0 - smoothstep(-0.05, 1.38, height_above_floor);
		h_mask *= (0.45 + 0.55 * h_mask);
		float w1 = sin(point.x * 0.42 + time * 0.48 + cos(point.z * 0.31 - time * 0.27));
		float w2 = cos(point.z * 0.58 - time * 0.36 + sin(point.x * 0.29 + time * 0.21));
		float wisp = clamp(0.55 + 0.25 * w1 + 0.20 * w2, 0.15, 1.0);
		float dist_mask = smoothstep(1.3, 6.8, dist);
		float floor_fog = clamp(h_mask * dist_mask * (0.58 + 0.42 * wisp) * m3 * 0.78, 0.0, 0.80);
		vec3 mist_col = mix(vec3(0.075, 0.06, 0.14), vec3(0.16, 0.13, 0.28), wisp);
		color = mix(color, mist_col, floor_fog);
	}
	float fog_start = mix(mix(mix(6.0, 5.0, m1), 7.5, m2), 7.0, m3);
	float fog_end = mix(mix(mix(22.0, 19.5, m1), 27.0, m2), 25.5, m3);
	float fog = smoothstep(fog_start, fog_end, dist);
	vec3 fog_color = mix(vec3(0.025, 0.030, 0.044), vec3(0.022, 0.030, 0.028), m1);
	fog_color = mix(fog_color, vec3(0.018, 0.028, 0.028), m2);
	fog_color = mix(fog_color, vec3(0.028, 0.018, 0.038), m3);
	return mix(color, fog_color, fog * 0.90);
}

