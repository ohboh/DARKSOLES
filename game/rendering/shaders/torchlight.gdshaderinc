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
	torch = max(torch, max(pool(point, torch_8, 3.8), pool(point, torch_9, 3.8)));
	torch = max(torch, max(pool(point, torch_10, 3.8), pool(point, torch_11, 3.8)));
	float flicker = 0.94 + 0.06 * sin(time * 13.0) * sin(time * 7.3);
	return 0.85 * torch * flicker + 0.60 * pool(point, eye, 12.5);
}

float torch_intensity(vec3 point, float time) {
	float torch = max(pool(point, torch_0, 4.4), pool(point, torch_1, 4.4));
	torch = max(torch, max(pool(point, torch_2, 4.4), pool(point, torch_3, 4.4)));
	torch = max(torch, max(pool(point, torch_4, 4.4), pool(point, torch_5, 4.4)));
	torch = max(torch, max(pool(point, torch_6, 4.4), pool(point, torch_7, 4.4)));
	torch = max(torch, max(pool(point, torch_8, 4.4), pool(point, torch_9, 4.4)));
	torch = max(torch, max(pool(point, torch_10, 4.4), pool(point, torch_11, 4.4)));
	float flicker = 0.91 + 0.09 * sin(time * 11.5) * sin(time * 6.7);
	return torch * flicker;
}

vec3 dark_fantasy_light(vec3 point, vec3 eye, float time) {
	float torch = torch_intensity(point, time);
	float near_lantern = pool(point, eye, 11.5);
	vec3 warm_fire = vec3(1.22, 0.72, 0.34) * torch * 1.15;
	vec3 player_glow = vec3(0.76, 0.68, 0.62) * near_lantern * 0.68;
	vec3 cold_ambient = vec3(0.055, 0.068, 0.095);
	return warm_fire + player_glow + cold_ambient;
}

vec3 dark_fantasy_fog(vec3 color, vec3 point, vec3 eye) {
	float dist = length(point - eye);
	float fog = smoothstep(3.5, 16.5, dist);
	vec3 fog_color = vec3(0.015, 0.018, 0.028);
	return mix(color, fog_color, fog * 0.94);
}

